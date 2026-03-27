// home_screen.dart – Main UI for the IoT Health Monitor app.
//
// Displays:
//   • Color-coded status indicator (green / yellow / red)
//   • Human-readable health status label
//   • Live BPM and temperature readings

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'health_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HealthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        title: const Text(
          'IoT Health Monitor',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ── Color indicator ─────────────────────────────────────────
              _StatusIndicator(status: provider.status),
              const SizedBox(height: 32),

              // ── Status label ────────────────────────────────────────────
              Text(
                provider.rawStatus,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: _statusColor(provider.status),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 48),

              // ── Metric cards ─────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _MetricCard(
                    icon: Icons.favorite,
                    iconColor: Colors.redAccent,
                    label: 'Heart Rate',
                    value: '${provider.bpm.toStringAsFixed(0)} bpm',
                  ),
                  _MetricCard(
                    icon: Icons.thermostat,
                    iconColor: Colors.orangeAccent,
                    label: 'Temperature',
                    value: '${provider.temp.toStringAsFixed(1)} °C',
                  ),
                ],
              ),

              const SizedBox(height: 48),
              const Text(
                'Live data via MQTT · broker.hivemq.com',
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(HealthStatus status) {
    switch (status) {
      case HealthStatus.normal:
        return Colors.greenAccent;
      case HealthStatus.fever:
      case HealthStatus.highHeartRate:
        return Colors.redAccent;
      case HealthStatus.unknown:
        return Colors.white54;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated pulsing circle that changes color based on health status
// ─────────────────────────────────────────────────────────────────────────────
class _StatusIndicator extends StatefulWidget {
  final HealthStatus status;

  const _StatusIndicator({required this.status});

  @override
  State<_StatusIndicator> createState() => _StatusIndicatorState();
}

class _StatusIndicatorState extends State<_StatusIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double>   _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _scaleAnim = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _color {
    switch (widget.status) {
      case HealthStatus.normal:
        return Colors.greenAccent;
      case HealthStatus.fever:
        return Colors.redAccent;
      case HealthStatus.highHeartRate:
        return Colors.yellowAccent;
      case HealthStatus.unknown:
        return Colors.white24;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _color.withOpacity(0.15),
          border: Border.all(color: _color, width: 4),
          boxShadow: [
            BoxShadow(
              color: _color.withOpacity(0.4),
              blurRadius: 24,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Icon(
          Icons.favorite,
          color: _color,
          size: 56,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Simple metric card widget
// ─────────────────────────────────────────────────────────────────────────────
class _MetricCard extends StatelessWidget {
  final IconData iconData;
  final Color    iconColor;
  final String   label;
  final String   value;

  const _MetricCard({
    required IconData icon,
    required this.iconColor,
    required this.label,
    required this.value,
  }) : iconData = icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Icon(iconData, color: iconColor, size: 32),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
