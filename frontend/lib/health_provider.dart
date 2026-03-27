// health_provider.dart – ChangeNotifier that holds the latest health status
// and notifies the UI whenever a new MQTT message arrives.

import 'package:flutter/foundation.dart';
import 'mqtt_service.dart';

enum HealthStatus { normal, fever, highHeartRate, unknown }

class HealthProvider extends ChangeNotifier {
  final MqttService _mqttService = MqttService();

  HealthStatus _status  = HealthStatus.unknown;
  double       _bpm     = 0;
  double       _temp    = 0;
  String       _rawStatus = '–';

  HealthStatus get status    => _status;
  double       get bpm       => _bpm;
  double       get temp      => _temp;
  String       get rawStatus => _rawStatus;

  Future<void> init() async {
    await _mqttService.connect();
    _mqttService.messageStream.listen(_handleMessage);
  }

  void _handleMessage(Map<String, dynamic> data) {
    _rawStatus = (data['status'] as String?) ?? 'UNKNOWN';
    _bpm       = (data['bpm']  as num?)?.toDouble() ?? 0;
    _temp      = (data['temp'] as num?)?.toDouble() ?? 0;

    switch (_rawStatus) {
      case 'FEVER':
        _status = HealthStatus.fever;
        break;
      case 'HIGH_HEART_RATE':
        _status = HealthStatus.highHeartRate;
        break;
      case 'NORMAL':
        _status = HealthStatus.normal;
        break;
      default:
        _status = HealthStatus.unknown;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _mqttService.disconnect();
    super.dispose();
  }
}
