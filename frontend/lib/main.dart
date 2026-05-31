import 'package:flutter/material.dart';

import 'core/app/pulsey_app.dart';
import 'features/health_monitoring/data/datasources/realtime_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final realtimeService =
      RealtimeService(baseUrl: 'https://sever-m5z3.onrender.com');
  realtimeService.connect();
  runApp(PulseyV2App(realtimeService: realtimeService));
}
