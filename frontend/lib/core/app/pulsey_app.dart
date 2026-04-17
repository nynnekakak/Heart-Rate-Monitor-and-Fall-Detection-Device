import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/health_monitoring/data/datasources/mqtt_service.dart';
import '../../features/health_monitoring/presentation/cubit/health_data_controller.dart';
import '../router/dashboard_shell.dart';
import '../theme/app_theme.dart';

class PulseyV2App extends StatelessWidget {
  const PulseyV2App({super.key, required this.mqttService});

  final MqttService mqttService;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HealthDataController(mqttService: mqttService),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Pulsey',
        theme: AppTheme.light(),
        home: const DashboardShellV2(),
      ),
    );
  }
}
