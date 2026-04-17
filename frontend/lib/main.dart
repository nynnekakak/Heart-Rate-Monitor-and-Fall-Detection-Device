import 'dart:convert';
import 'dart:math' as math;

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
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1A1F2B),
      ),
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
  String rawMessage = 'Chưa có dữ liệu';

  int? bpm;
  double? temp;
  double? ax;
  double? ay;
  double? az;
  int? oxygen;
  int? steps;
  int? sysBP;
  int? diaBP;

  List<int> bpmHistory = [];
  DateTime lastBpmUpdate = DateTime.now();
  DateTime lastTempUpdate = DateTime.now();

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

          // Default values for other metrics
          oxygen = (decoded['oxygen'] as num?)?.toInt() ?? 98;
          steps = (decoded['steps'] as num?)?.toInt() ?? 8542;
          sysBP = (decoded['sysBP'] as num?)?.toInt() ?? 120;
          diaBP = (decoded['diaBP'] as num?)?.toInt() ?? 80;

          if (bpm != null) {
            bpmHistory.add(bpm!);
            if (bpmHistory.length > 20) {
              bpmHistory.removeAt(0);
            }
            lastBpmUpdate = DateTime.now();
          }
          if (temp != null) {
            lastTempUpdate = DateTime.now();
          }
        }
      } catch (_) {
        // Keep previous values if message is not valid
      }
    });
  }

  String _getTimeAgo(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return '${diff.inHours}h ago';
  }

  @override
  Widget build(BuildContext context) {
    final safeBpm = bpm ?? 72;
    final safeTemp = temp ?? 36.8;
    final safeOxygen = oxygen ?? 98;
    final safeSteps = steps ?? 8542;
    final safeSysBP = sysBP ?? 120;
    final safeDiaBP = diaBP ?? 80;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1A1F2B),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              // Header - HealthSync
              _Header(),
              const SizedBox(height: 20),

              // Heart Rate Card
              _HeartRateCard(
                bpm: safeBpm,
                history: bpmHistory,
                lastUpdate: _getTimeAgo(lastBpmUpdate),
              ),
              const SizedBox(height: 12),

              // Body Temperature Card
              _TemperatureCard(
                temp: safeTemp,
                lastUpdate: _getTimeAgo(lastTempUpdate),
              ),
              const SizedBox(height: 20),

              // Three Circular Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CircularIndicator(
                    value: safeOxygen,
                    label: 'Oxygen',
                    unit: '%',
                    color: const Color(0xFF00BCD4),
                  ),
                  _CircularIndicator(
                    value: safeSteps,
                    label: 'Steps',
                    unit: '',
                    color: const Color(0xFFFFC107),
                  ),
                  _BPIndicator(
                    systolic: safeSysBP,
                    diastolic: safeDiaBP,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFC107),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.favorite,
                color: Colors.black,
                size: 24,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'HealthSync',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
        CircleAvatar(
          radius: 20,
          backgroundColor: const Color(0xFF2A2F3B),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFFFC107),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.person,
              color: Color(0xFFFFC107),
              size: 24,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeartRateCard extends StatelessWidget {
  const _HeartRateCard({
    required this.bpm,
    required this.history,
    required this.lastUpdate,
  });

  final int bpm;
  final List<int> history;
  final String lastUpdate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF252B38),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF3A4048),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Heart Rate',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFB0BEC5),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3A4048),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.favorite,
                  color: Color(0xFFFFC107),
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                bpm.toString(),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'BPM',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFFC107),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Mini line chart
          Container(
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1F2B),
              borderRadius: BorderRadius.circular(12),
            ),
            child: CustomPaint(
              painter: _LineChartPainter(
                dataPoints: history.isEmpty ? [72] : history,
                lineColor: const Color(0xFFFFC107),
              ),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Last updated: $lastUpdate',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF90A4AE),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B5E20),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Normal',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4CAF50),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TemperatureCard extends StatelessWidget {
  const _TemperatureCard({
    required this.temp,
    required this.lastUpdate,
  });

  final double temp;
  final String lastUpdate;

  @override
  Widget build(BuildContext context) {
    final progress = (temp / 40).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF252B38),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF3A4048),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Body Temperature',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFB0BEC5),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3A4048),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.thermostat,
                  color: Color(0xFF42A5F5),
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                temp.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                '°C',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF42A5F5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFF1A1F2B),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF42A5F5)),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Last updated: $lastUpdate',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF90A4AE),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B5E20),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Normal',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4CAF50),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CircularIndicator extends StatelessWidget {
  const _CircularIndicator({
    required this.value,
    required this.label,
    required this.unit,
    required this.color,
  });

  final int value;
  final String label;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: CustomPaint(
                painter: _CircularProgressPainter(
                  progress: (value / 100).clamp(0, 1),
                  backgroundColor: const Color(0xFF3A4048),
                  progressColor: color,
                  strokeWidth: 6,
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value.toString(),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                if (unit.isNotEmpty)
                  Text(
                    unit,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF90A4AE),
                    ),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFFB0BEC5),
          ),
        ),
      ],
    );
  }
}

class _BPIndicator extends StatelessWidget {
  const _BPIndicator({
    required this.systolic,
    required this.diastolic,
  });

  final int systolic;
  final int diastolic;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: CustomPaint(
                painter: _CircularProgressPainter(
                  progress: ((systolic + diastolic) / 300).clamp(0, 1),
                  backgroundColor: const Color(0xFF3A4048),
                  progressColor: const Color(0xFFEC407A),
                  strokeWidth: 6,
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$systolic/$diastolic',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'BP',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFFB0BEC5),
          ),
        ),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.dataPoints,
    required this.lineColor,
  });

  final List<int> dataPoints;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final minBpm = dataPoints.reduce(math.min).toDouble();
    final maxBpm = dataPoints.reduce(math.max).toDouble();
    final range = maxBpm - minBpm == 0 ? 1 : maxBpm - minBpm;

    List<Offset> points = [];
    for (int i = 0; i < dataPoints.length; i++) {
      final x = (i / (dataPoints.length - 1)) * size.width;
      final normalized = (dataPoints[i] - minBpm) / range;
      final y = size.height - (normalized * (size.height - 8)) - 4;
      points.add(Offset(x, y));
    }

    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], paint);
    }
  }

  @override
  bool shouldRepaint(_LineChartPainter oldDelegate) {
    return oldDelegate.dataPoints != dataPoints;
  }
}

class _CircularProgressPainter extends CustomPainter {
  _CircularProgressPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color backgroundColor;
  final Color progressColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - (strokeWidth / 2);

    // Background circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = backgroundColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
