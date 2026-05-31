class HealthUpdatePacket {
  HealthUpdatePacket({
    required this.type,
    required this.sourceTopic,
    required this.serverTimestamp,
    required this.data,
  });

  final String type;
  final String sourceTopic;
  final DateTime? serverTimestamp;
  final HealthUpdateData data;

  factory HealthUpdatePacket.fromJson(Map<String, dynamic> json) {
    return HealthUpdatePacket(
      type: json['type']?.toString() ?? 'health_update',
      sourceTopic: json['source_topic']?.toString() ?? '',
      serverTimestamp: _readTimestamp(json['server_timestamp']),
      data: HealthUpdateData.fromJson(
        _readMap(json['data']),
      ),
    );
  }
}

class HealthUpdateData {
  HealthUpdateData({
    required this.timestamp,
    required this.bpm,
    required this.spo2,
    required this.temp,
    required this.status,
  });

  final DateTime? timestamp;
  final int bpm;
  final double spo2;
  final double temp;
  final String status;

  factory HealthUpdateData.fromJson(Map<String, dynamic> json) {
    return HealthUpdateData(
      timestamp: _readTimestamp(json['ts']),
      bpm: _readInt(json['bpm']) ?? 0,
      spo2: _readDouble(json['spo2']) ?? 0,
      temp: _readDouble(json['temp']) ?? 0,
      status: json['status']?.toString() ?? '',
    );
  }
}

class FallInfo {
  FallInfo({required this.detected, required this.confidence});

  final bool detected;
  final double confidence;

  factory FallInfo.fromJson(Map<String, dynamic> json) {
    return FallInfo(
      detected: _readBool(json['detected']) ?? false,
      confidence: _readDouble(json['confidence']) ?? 0,
    );
  }
}

class FallUpdatePacket {
  FallUpdatePacket({
    required this.type,
    required this.sourceTopic,
    required this.serverTimestamp,
    required this.fall,
  });

  final String type;
  final String sourceTopic;
  final DateTime? serverTimestamp;
  final FallInfo fall;

  factory FallUpdatePacket.fromJson(Map<String, dynamic> json) {
    return FallUpdatePacket(
      type: json['type']?.toString() ?? 'fall_update',
      sourceTopic: json['source_topic']?.toString() ?? '',
      serverTimestamp: _readTimestamp(json['server_timestamp']),
      fall: FallInfo.fromJson(
        _readMap(json['fall']),
      ),
    );
  }
}

class BuzzResponsePacket {
  BuzzResponsePacket({
    required this.type,
    required this.status,
    required this.action,
    required this.serverTimestamp,
    required this.message,
  });

  final String type;
  final String status;
  final String action;
  final DateTime? serverTimestamp;
  final String? message;

  factory BuzzResponsePacket.fromJson(Map<String, dynamic> json) {
    return BuzzResponsePacket(
      type: json['type']?.toString() ?? 'buzz_response',
      status: json['status']?.toString() ?? 'success',
      action: json['action']?.toString() ?? 'off',
      serverTimestamp: _readTimestamp(json['server_timestamp']),
      message: json['message']?.toString(),
    );
  }
}

class HealthErrorPacket {
  HealthErrorPacket({
    required this.type,
    required this.sourceTopic,
    required this.message,
  });

  final String type;
  final String sourceTopic;
  final String message;

  factory HealthErrorPacket.fromJson(Map<String, dynamic> json) {
    return HealthErrorPacket(
      type: json['type']?.toString() ?? 'health_error',
      sourceTopic: json['source_topic']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
    );
  }
}

Map<String, dynamic> _readMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.cast<String, dynamic>();
  }
  return <String, dynamic>{};
}

bool? _readBool(dynamic value) {
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }
  if (value is String) {
    final normalized = value.toLowerCase().trim();
    if (normalized == 'true' || normalized == 'yes') {
      return true;
    }
    if (normalized == 'false' || normalized == 'no') {
      return false;
    }
  }
  return null;
}

int? _readInt(dynamic value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value);
  }
  return null;
}

double? _readDouble(dynamic value) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value);
  }
  return null;
}

DateTime? _readTimestamp(dynamic value) {
  if (value is DateTime) {
    return value;
  }
  if (value is int) {
    return _epochToDateTime(value);
  }
  if (value is num) {
    return _epochToDateTime(value.toInt());
  }
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) {
      return _epochToDateTime(parsed);
    }
  }
  return null;
}

DateTime _epochToDateTime(int epoch) {
  if (epoch > 999999999999) {
    return DateTime.fromMillisecondsSinceEpoch(epoch);
  }
  if (epoch > 999999999) {
    return DateTime.fromMillisecondsSinceEpoch(epoch * 1000);
  }
  return DateTime.fromMillisecondsSinceEpoch(epoch * 1000);
}
