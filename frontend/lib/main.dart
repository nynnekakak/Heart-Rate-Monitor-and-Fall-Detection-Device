import 'package:flutter/material.dart';

import 'core/app/pulsey_app.dart';
import 'features/health_monitoring/data/datasources/mqtt_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final mqttService = MqttService();
  await mqttService.connect();
  runApp(PulseyV2App(mqttService: mqttService));
}
