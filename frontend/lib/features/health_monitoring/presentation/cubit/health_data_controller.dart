import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../data/datasources/mqtt_service.dart';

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
}

class FallAlertEvent {
  const FallAlertEvent({required this.time, required this.message});

  final DateTime time;
  final String message;
}

class HealthDataController extends ChangeNotifier {
  HealthDataController({required MqttService mqttService})
      : _mqttService = mqttService {
    _mqttService.onMessage = _onIncomingMessage;
    unawaited(fetchHistory());
  }

  static final Uri _historyUri =
      Uri.parse('https://sever-m5z3.onrender.com/api/health/history');

  final MqttService _mqttService;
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
        final measurement = _extractMeasurementMap(item);
        final fallMap = _extractFallMap(item);

        final sample = _sampleFromMaps(
          measurementMap: measurement,
          fallMap: fallMap,
          rootMap: item,
        );
        if (sample == null) {
          continue;
        }
        parsedSamples.add(sample);

        if (sample.fallDetected) {
          parsedAlerts.add(
            FallAlertEvent(
              time: sample.time,
              message: _alertMessageFromPayload(item, fallMap),
            ),
          );
        }
      }

      if (parsedSamples.isEmpty) {
        return;
      }

      parsedSamples.sort((a, b) => a.time.compareTo(b.time));
      parsedAlerts.sort((a, b) => b.time.compareTo(a.time));

      _samples
        ..clear()
        ..addAll(
          parsedSamples.length > 600
              ? parsedSamples.sublist(parsedSamples.length - 600)
              : parsedSamples,
        );

      _alerts
        ..clear()
        ..addAll(parsedAlerts.take(100));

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
    if (_samples.isEmpty) {
      return 0;
    }
    return _samples.map((sample) => sample.bpm).reduce((a, b) => a > b ? a : b);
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

  void _onIncomingMessage(String _, String message) {
    final payload = _decodePayload(message);
    if (payload == null) {
      return;
    }

    final map = _extractMeasurementMap(payload);
    final fallMap = _extractFallMap(payload);

    final nextBpm = _readInt(map, ['bpm', 'heartRate', 'hr']) ?? bpm;
    final nextSpo2 =
        _readInt(map, ['spo2', 'spO2', 'oxygen']) ?? (spo2 == 0 ? 97 : spo2);
    final nextTemp = _readDouble(map, ['temp', 'temperature', 'bodyTemp']) ??
        (temperature == 0 ? 36.8 : temperature);
    final nextFall = _readBool(
            fallMap, ['fall_detected', 'fallDetected', 'isFall']) ??
        _readBool(map, ['fall', 'fallDetected', 'fall_detected', 'isFall']) ??
        false;

    bpm = nextBpm;
    spo2 = nextSpo2;
    temperature = nextTemp;
    fallDetected = nextFall;
    lastUpdate = DateTime.now();

    _samples.add(
      HealthSample(
        time: lastUpdate!,
        bpm: bpmDisplay,
        spo2: spo2Display,
        temperature: temperatureDisplay,
        fallDetected: fallDetected,
      ),
    );
    if (_samples.length > 600) {
      _samples.removeAt(0);
    }

    if (fallDetected) {
      final messageText = _alertMessageFromPayload(payload, fallMap);
      final shouldAppend = _alerts.isEmpty ||
          DateTime.now().difference(_alerts.first.time).inSeconds >= 5;
      if (shouldAppend) {
        _alerts.insert(
          0,
          FallAlertEvent(
            time: DateTime.now(),
            message: messageText,
          ),
        );
      }
    }
    notifyListeners();
  }

  Map<String, dynamic>? _decodePayload(String message) {
    try {
      final decoded = jsonDecode(message);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } catch (_) {
      return null;
    }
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
