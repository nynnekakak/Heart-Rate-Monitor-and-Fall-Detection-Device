import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/realtime_service.dart';
import '../../data/models/realtime_packets.dart';

class HealthSample {
  const HealthSample({
    required this.time,
    required this.bpm,
    required this.spo2,
    required this.temperature,
    required this.fallDetected,
  });

  final DateTime time;
  final int bpm;
  final int spo2;
  final double temperature;
  final bool fallDetected;

  Map<String, dynamic> toJson() {
    return {
      'time': time.millisecondsSinceEpoch,
      'bpm': bpm,
      'spo2': spo2,
      'temperature': temperature,
      'fallDetected': fallDetected,
    };
  }

  static HealthSample? fromJson(Map<String, dynamic> json) {
    final timeValue = json['time'];
    final bpmValue = json['bpm'];
    final spo2Value = json['spo2'];
    final temperatureValue = json['temperature'];
    if (timeValue is! num || bpmValue is! num) {
      return null;
    }

    return HealthSample(
      time: DateTime.fromMillisecondsSinceEpoch(timeValue.toInt()),
      bpm: bpmValue.toInt(),
      spo2: spo2Value is num ? spo2Value.toInt() : 97,
      temperature: temperatureValue is num ? temperatureValue.toDouble() : 36.8,
      fallDetected: json['fallDetected'] == true,
    );
  }
}

class FallAlertEvent {
  const FallAlertEvent({required this.time, required this.message});

  final DateTime time;
  final String message;
}

class HealthDataController extends ChangeNotifier {
  HealthDataController({required RealtimeService realtimeService})
      : _realtimeService = realtimeService {
    _realtimeService.onHealthUpdate = _handleHealthUpdate;
    _realtimeService.onFallUpdate = _handleFallUpdate;
    _realtimeService.onBuzzResponse = _handleBuzzResponse;
    _realtimeService.onHealthError = _handleHealthError;
    // Listen to connection status and last message time to update UI
    _realtimeService.status.addListener(_onRealtimeStatusChanged);
    _realtimeService.lastMessageAt.addListener(_onRealtimeLastMessageChanged);
    unawaited(_loadLocalHistory());
    unawaited(fetchHistory());
  }

  static final Uri _historyUri =
      Uri.parse('https://sever-m5z3.onrender.com/api/history');
  static const String _localSamplesKey = 'pulsey.health.samples.v1';
  static const int _maxLocalSamples = 20000;

  final RealtimeService _realtimeService;
  bool _realtimeConnected = false;
  DateTime? _lastRealtimeMessage;

  bool get realtimeConnected => _realtimeConnected;
  DateTime? get lastRealtimeMessage => _lastRealtimeMessage;
  Future<void> fetchHistory() async {
    try {
      final response = await http.get(_historyUri);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return;
      }

      final decoded = jsonDecode(response.body);
      final items = _extractHistoryItems(decoded);
      if (items.isEmpty) {
        return;
      }

      final parsedSamples = <HealthSample>[];
      final parsedAlerts = <FallAlertEvent>[];

      for (final item in items) {
        final itemType = item['type']?.toString();

        if (itemType == 'fall_update') {
          final fallMap = _extractFallMap(item);
          final fallDetected = _readBool(fallMap, ['detected']) ?? false;
          if (fallDetected) {
            parsedAlerts.add(
              FallAlertEvent(
                time: _readTimestamp(item, const {}) ?? DateTime.now(),
                message: _alertMessageFromPayload(item, fallMap),
              ),
            );
          }
          continue;
        }

        final measurement = _extractMeasurementMap(item);
        final sample = _sampleFromMaps(
          measurementMap: measurement,
          fallMap: null,
          rootMap: item,
        );
        if (sample == null) {
          continue;
        }
        parsedSamples.add(sample);
      }

      if (parsedSamples.isEmpty) {
        return;
      }

      parsedSamples.sort((a, b) => a.time.compareTo(b.time));
      parsedAlerts.sort((a, b) => b.time.compareTo(a.time));

      _mergeSamples(parsedSamples);

      _alerts
        ..clear()
        ..addAll(parsedAlerts.take(100));

      final latest = _samples.last;
      bpm = latest.bpm;
      spo2 = latest.spo2;
      temperature = latest.temperature;
      fallDetected = latest.fallDetected;
      lastUpdate = latest.time;

      unawaited(_saveLocalHistory());
      notifyListeners();
    } catch (_) {
      return;
    }
  }

  Future<void> _loadLocalHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localSamplesKey);
      if (raw == null || raw.isEmpty) {
        return;
      }

      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return;
      }

      final cachedSamples = decoded
          .whereType<Map>()
          .map((item) => HealthSample.fromJson(item.cast<String, dynamic>()))
          .whereType<HealthSample>()
          .toList()
        ..sort((a, b) => a.time.compareTo(b.time));
      if (cachedSamples.isEmpty) {
        return;
      }

      _mergeSamples(cachedSamples);

      final latest = _samples.last;
      bpm = latest.bpm;
      spo2 = latest.spo2;
      temperature = latest.temperature;
      fallDetected = latest.fallDetected;
      lastUpdate = latest.time;
      notifyListeners();
    } catch (_) {
      return;
    }
  }

  Future<void> _saveLocalHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final limitedSamples = _lastSamples(_samples, _maxLocalSamples);
      await prefs.setString(
        _localSamplesKey,
        jsonEncode(limitedSamples.map((sample) => sample.toJson()).toList()),
      );
    } catch (_) {
      return;
    }
  }

  void _mergeSamples(List<HealthSample> incomingSamples) {
    final byTime = <int, HealthSample>{
      for (final sample in _samples) sample.time.millisecondsSinceEpoch: sample,
    };
    for (final sample in incomingSamples) {
      byTime[sample.time.millisecondsSinceEpoch] = sample;
    }

    final merged = byTime.values.toList()
      ..sort((a, b) => a.time.compareTo(b.time));
    _samples
      ..clear()
      ..addAll(_lastSamples(merged, _maxLocalSamples));
  }

  List<HealthSample> _lastSamples(List<HealthSample> samples, int limit) {
    if (samples.length <= limit) {
      return List<HealthSample>.of(samples);
    }
    return samples.sublist(samples.length - limit);
  }

  List<Map<String, dynamic>> _extractHistoryItems(dynamic decoded) {
    if (decoded is List) {
      return decoded
          .whereType<Map>()
          .map((item) => item.cast<String, dynamic>())
          .toList();
    }

    if (decoded is! Map) {
      return const [];
    }

    final map = decoded.cast<String, dynamic>();
    final candidates = <dynamic>[
      map['history'],
      map['items'],
      map['data'],
      map['records'],
      map['result'],
    ];

    for (final candidate in candidates) {
      if (candidate is List) {
        return candidate
            .whereType<Map>()
            .map((item) => item.cast<String, dynamic>())
            .toList();
      }
    }
    return const [];
  }

  HealthSample? _sampleFromMaps({
    required Map<String, dynamic> measurementMap,
    required Map<String, dynamic>? fallMap,
    required Map<String, dynamic> rootMap,
  }) {
    final sampleBpm =
        _readInt(measurementMap, ['bpm', 'heartRate', 'hr']) ?? bpmDisplay;
    final sampleSpo2 = _readInt(
          measurementMap,
          ['spo2', 'spO2', 'oxygen'],
        ) ??
        spo2Display;
    final sampleTemp = _readDouble(
          measurementMap,
          ['temp', 'temperature', 'bodyTemp'],
        ) ??
        temperatureDisplay;

    final sampleFall =
        _readBool(fallMap, ['fall_detected', 'fallDetected', 'isFall']) ??
            _readBool(
              measurementMap,
              ['fall', 'fallDetected', 'fall_detected', 'isFall'],
            ) ??
            false;

    final sampleTime = _readTimestamp(rootMap, measurementMap);
    if (sampleTime == null) {
      return null;
    }

    return HealthSample(
      time: sampleTime,
      bpm: sampleBpm,
      spo2: sampleSpo2,
      temperature: sampleTemp,
      fallDetected: sampleFall,
    );
  }

  DateTime? _readTimestamp(
    Map<String, dynamic> rootMap,
    Map<String, dynamic> measurementMap,
  ) {
    final number = _readInt(rootMap, ['server_timestamp', 'saved_at']) ??
        _readInt(measurementMap, ['ts', 'timestamp', 'time']);
    if (number == null) {
      return DateTime.now();
    }
    if (number > 999999999999) {
      return DateTime.fromMillisecondsSinceEpoch(number);
    }
    if (number > 999999999) {
      return DateTime.fromMillisecondsSinceEpoch(number * 1000);
    }
    return DateTime.now();
  }

  String _alertMessageFromPayload(
    Map<String, dynamic> rootMap,
    Map<String, dynamic>? fallMap,
  ) {
    return rootMap['message']?.toString() ??
        fallMap?['label']?.toString() ??
        'Phát hiện té ngã từ thiết bị.';
  }

  Map<String, dynamic> _extractMeasurementMap(Map<String, dynamic> payload) {
    final nested = payload['data'];
    if (nested is Map) {
      return nested.cast<String, dynamic>();
    }
    return payload;
  }

  Map<String, dynamic>? _extractFallMap(Map<String, dynamic> payload) {
    final nested = payload['fall'];
    if (nested is Map) {
      return nested.cast<String, dynamic>();
    }
    return null;
  }

  bool? _readBool(Map<String, dynamic>? data, List<String> keys) {
    if (data == null) {
      return null;
    }
    for (final key in keys) {
      final value = data[key];
      if (value is bool) {
        return value;
      }
      if (value is num) {
        return value != 0;
      }
      if (value is String) {
        final normalized = value.toLowerCase().trim();
        if (normalized == 'true' ||
            normalized == 'fall' ||
            normalized == 'yes') {
          return true;
        }
        if (normalized == 'false' ||
            normalized == 'none' ||
            normalized == 'no') {
          return false;
        }
      }
    }
    return null;
  }

  int bpm = 0;
  int spo2 = 0;
  double temperature = 0;
  bool fallDetected = false;
  int errorCount = 0;
  String? lastErrorMessage;
  String status = '';
  String? lastBuzzStatus;
  String? lastBuzzAction;
  DateTime? lastUpdate;

  final List<HealthSample> _samples = <HealthSample>[];
  final List<FallAlertEvent> _alerts = <FallAlertEvent>[];

  List<HealthSample> get samples => List.unmodifiable(_samples);
  List<FallAlertEvent> get alerts => List.unmodifiable(_alerts);

  int get bpmDisplay => bpm == 0 ? 72 : bpm;
  int get spo2Display => spo2 == 0 ? 97 : spo2;
  double get temperatureDisplay => temperature == 0 ? 36.8 : temperature;

  List<int> get bpmTrend {
    final values = _samples.map((sample) => sample.bpm).toList();
    if (values.length > 30) {
      return values.sublist(values.length - 30);
    }
    return values;
  }

  List<double> get spo2Trend {
    final values = _samples.map((sample) => sample.spo2.toDouble()).toList();
    if (values.length > 30) {
      return values.sublist(values.length - 30);
    }
    return values;
  }

  List<double> get temperatureTrend {
    final values = _samples.map((sample) => sample.temperature).toList();
    if (values.length > 30) {
      return values.sublist(values.length - 30);
    }
    return values;
  }

  List<double?> get currentWeekBpmAverages {
    return _calculateCurrentWeekAverages((sample) => sample.bpm.toDouble());
  }

  List<double?> get currentWeekSpo2Averages {
    return _calculateCurrentWeekAverages((sample) => sample.spo2.toDouble());
  }

  List<double?> get currentWeekTemperatureAverages {
    return _calculateCurrentWeekAverages((sample) => sample.temperature);
  }

  List<double?> _calculateCurrentWeekAverages(
      double Function(HealthSample) valueSelector) {
    final now = DateTime.now();
    final startOfCurrentWeek = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));

    final grouped = <int, List<double>>{};
    for (final sample in _samples) {
      final sampleDate =
          DateTime(sample.time.year, sample.time.month, sample.time.day);
      if (!sampleDate.isBefore(startOfCurrentWeek)) {
        final dayIndex = sampleDate.difference(startOfCurrentWeek).inDays;
        if (dayIndex >= 0 && dayIndex < 7) {
          grouped
              .putIfAbsent(dayIndex, () => <double>[])
              .add(valueSelector(sample));
        }
      }
    }

    final values = <double?>[];
    for (int i = 0; i < 7; i++) {
      if (grouped.containsKey(i)) {
        final items = grouped[i]!;
        values.add(items.reduce((a, b) => a + b) / items.length);
      } else {
        values.add(null);
      }
    }
    return values;
  }

  List<double> get dailyAverageBpm {
    final grouped = <DateTime, List<int>>{};
    for (final sample in _samples) {
      final dateKey =
          DateTime(sample.time.year, sample.time.month, sample.time.day);
      grouped.putIfAbsent(dateKey, () => <int>[]).add(sample.bpm);
    }
    final sortedKeys = grouped.keys.toList()..sort((a, b) => a.compareTo(b));
    final values = <double>[];
    for (final key in sortedKeys) {
      final items = grouped[key]!;
      values.add(items.reduce((a, b) => a + b) / items.length);
    }
    return values;
  }

  double get averageBpm {
    if (_samples.isEmpty) {
      return 0;
    }
    final total = _samples.map((sample) => sample.bpm).reduce((a, b) => a + b);
    return total / _samples.length;
  }

  int get maxBpm {
    if (_samples.isEmpty) return 0;
    return _samples.map((sample) => sample.bpm).reduce((a, b) => a > b ? a : b);
  }

  int get minBpm {
    if (_samples.isEmpty) return 0;
    return _samples.map((sample) => sample.bpm).reduce((a, b) => a < b ? a : b);
  }

  int get maxSpo2 {
    if (_samples.isEmpty) return 0;
    return _samples
        .map((sample) => sample.spo2)
        .reduce((a, b) => a > b ? a : b);
  }

  int get minSpo2 {
    if (_samples.isEmpty) return 0;
    return _samples
        .map((sample) => sample.spo2)
        .reduce((a, b) => a < b ? a : b);
  }

  double get averageSpo2 {
    if (_samples.isEmpty) {
      return 0;
    }
    final total = _samples.map((sample) => sample.spo2).reduce((a, b) => a + b);
    return total / _samples.length;
  }

  double get averageTemp {
    if (_samples.isEmpty) {
      return 0;
    }
    final total =
        _samples.map((sample) => sample.temperature).reduce((a, b) => a + b);
    return total / _samples.length;
  }

  double get maxTemp {
    if (_samples.isEmpty) return 0;
    return _samples.map((s) => s.temperature).reduce((a, b) => a > b ? a : b);
  }

  double get minTemp {
    if (_samples.isEmpty) return 0;
    return _samples.map((s) => s.temperature).reduce((a, b) => a < b ? a : b);
  }

  void _handleHealthUpdate(HealthUpdatePacket packet) {
    final nextBpm = packet.data.bpm == 0 ? bpm : packet.data.bpm;
    final nextSpo2 = packet.data.spo2 == 0
        ? (spo2 == 0 ? 97 : spo2)
        : packet.data.spo2.toInt();
    final nextTemp = packet.data.temp == 0
        ? (temperature == 0 ? 36.8 : temperature)
        : packet.data.temp;

    bpm = nextBpm;
    spo2 = nextSpo2;
    temperature = nextTemp;
    status = packet.data.status;
    lastUpdate = packet.data.timestamp ?? DateTime.now();

    _samples.add(
      HealthSample(
        time: lastUpdate!,
        bpm: bpmDisplay,
        spo2: spo2Display,
        temperature: temperatureDisplay,
        fallDetected: fallDetected,
      ),
    );
    if (_samples.length > _maxLocalSamples) {
      _samples.removeRange(0, _samples.length - _maxLocalSamples);
    }

    unawaited(_saveLocalHistory());
    notifyListeners();
  }

  void _onRealtimeStatusChanged() {
    final connected =
        _realtimeService.status.value == RealtimeConnectionStatus.connected;
    if (connected != _realtimeConnected) {
      _realtimeConnected = connected;
      notifyListeners();
    }
  }

  void _onRealtimeLastMessageChanged() {
    final value = _realtimeService.lastMessageAt.value;
    if (value != _lastRealtimeMessage) {
      _lastRealtimeMessage = value;
      notifyListeners();
    }
  }

  void _handleFallUpdate(FallUpdatePacket packet) {
    fallDetected = packet.fall.detected;
    final shouldAppend = _alerts.isEmpty ||
        DateTime.now().difference(_alerts.first.time).inSeconds >= 5;
    if (packet.fall.detected && shouldAppend) {
      _alerts.insert(
        0,
        FallAlertEvent(
          time: packet.serverTimestamp ?? DateTime.now(),
          message:
              'Té ngã xác nhận (độ tin cậy ${packet.fall.confidence.toStringAsFixed(2)})',
        ),
      );
    }
    lastUpdate = packet.serverTimestamp ?? DateTime.now();
    notifyListeners();
  }

  void _handleBuzzResponse(BuzzResponsePacket packet) {
    lastBuzzStatus = packet.status;
    lastBuzzAction = packet.action;
    notifyListeners();
  }

  void _handleHealthError(HealthErrorPacket packet) {
    errorCount += 1;
    lastErrorMessage = packet.message;
    notifyListeners();
  }

  @override
  void dispose() {
    try {
      _realtimeService.status.removeListener(_onRealtimeStatusChanged);
      _realtimeService.lastMessageAt
          .removeListener(_onRealtimeLastMessageChanged);
    } catch (_) {}
    super.dispose();
  }

  int? _readInt(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value is num) {
        return value.toInt();
      }
      if (value is String) {
        final parsed = int.tryParse(value);
        if (parsed != null) {
          return parsed;
        }
      }
    }
    return null;
  }

  double? _readDouble(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        final parsed = double.tryParse(value);
        if (parsed != null) {
          return parsed;
        }
      }
    }
    return null;
  }
}

String heartStatusLabel(int bpm) {
  if (bpm < 60) {
    return 'Nhịp tim thấp';
  }
  if (bpm <= 100) {
    return 'Nhịp tim bình thường';
  }
  return 'Nhịp tim cao';
}

String formatTimeAgo(DateTime? timestamp) {
  if (timestamp == null) {
    return 'Chờ dữ liệu';
  }
  final diff = DateTime.now().difference(timestamp);
  if (diff.inSeconds < 60) {
    return '${diff.inSeconds}s trước';
  }
  if (diff.inMinutes < 60) {
    return '${diff.inMinutes}m trước';
  }
  return '${diff.inHours}h trước';
}

String formatDateTime(DateTime time) {
  final h = time.hour.toString().padLeft(2, '0');
  final m = time.minute.toString().padLeft(2, '0');
  final d = time.day.toString().padLeft(2, '0');
  final mo = time.month.toString().padLeft(2, '0');
  return '$h:$m  $d/$mo/${time.year}';
}
