import 'dart:convert';

import 'package:flutter/material.dart';
import 'mqtt_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final mqttService = MqttService();
  await mqttService.connect();

  runApp(MyApp(mqttService: mqttService));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.mqttService});

  final MqttService mqttService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(mqttService: mqttService),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.mqttService});

  final MqttService mqttService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String topic = '-';
  String rawMessage = 'Chua co du lieu';

  int? bpm;
  double? temp;
  double? ax;
  double? ay;
  double? az;

  @override
  void initState() {
    super.initState();
    widget.mqttService.onMessage = _handleIncomingMessage;
  }

  void _handleIncomingMessage(String incomingTopic, String message) {
    if (!mounted) return;

    setState(() {
      topic = incomingTopic;
      rawMessage = message;

      try {
        final decoded = jsonDecode(message);
        if (decoded is Map<String, dynamic>) {
          bpm = (decoded['bpm'] as num?)?.toInt();
          temp = (decoded['temp'] as num?)?.toDouble();
          ax = (decoded['ax'] as num?)?.toDouble();
          ay = (decoded['ay'] as num?)?.toDouble();
          az = (decoded['az'] as num?)?.toDouble();
        }
      } catch (_) {
        // Keep previous numeric values if message is not JSON.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Heart Rate Monitor'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Topic: $topic'),
            const SizedBox(height: 8),
            Text('Raw: $rawMessage'),
            const SizedBox(height: 16),
            Text('BPM: ${bpm?.toString() ?? '-'}',
                style: const TextStyle(fontSize: 20)),
            Text('Temp: ${temp?.toStringAsFixed(2) ?? '-'} C',
                style: const TextStyle(fontSize: 20)),
            Text('AX: ${ax?.toStringAsFixed(2) ?? '-'}',
                style: const TextStyle(fontSize: 20)),
            Text('AY: ${ay?.toStringAsFixed(2) ?? '-'}',
                style: const TextStyle(fontSize: 20)),
            Text('AZ: ${az?.toStringAsFixed(2) ?? '-'}',
                style: const TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}
