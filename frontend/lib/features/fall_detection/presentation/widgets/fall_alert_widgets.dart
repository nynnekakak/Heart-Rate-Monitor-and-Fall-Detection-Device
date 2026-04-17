import 'package:flutter/material.dart';

import '../../../../shared/widgets/pulsey_ui.dart';

class SensorStatusCard extends StatelessWidget {
  const SensorStatusCard({
    super.key,
    required this.isAlert,
    required this.signalPercent,
  });

  final bool isAlert;
  final double signalPercent;

  @override
  Widget build(BuildContext context) {
    return PulseyCard(
      child: Column(
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3385FF), Color(0xFF1E49E5)],
              ),
              border: Border.all(
                color:
                    isAlert ? const Color(0xFFE94959) : const Color(0xFF2BC586),
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isAlert
                          ? const Color(0xFFE94959)
                          : const Color(0xFF2BC586))
                      .withValues(alpha: 0.25),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.show_chart_rounded,
                  color: Colors.white,
                  size: 44,
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: signalPercent,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${(signalPercent * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Wearable Sensor',
            style: TextStyle(
              color: Color(0xFF121B30),
              fontSize: 32 / 1.4,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.circle,
                size: 12,
                color:
                    isAlert ? const Color(0xFFE94959) : const Color(0xFF2BC586),
              ),
              const SizedBox(width: 6),
              Text(
                isAlert ? 'Status: Fall Detected' : 'Status: Monitoring',
                style: const TextStyle(
                  color: Color(0xFF5F6C88),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MetricBarRow extends StatelessWidget {
  const MetricBarRow({
    super.key,
    required this.label,
    required this.value,
    required this.percent,
    required this.danger,
  });

  final String label;
  final String value;
  final double percent;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final Color barColor =
        danger ? const Color(0xFFFF2F40) : const Color(0xFF2F74EA);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF4B5875),
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color:
                    danger ? const Color(0xFFCF1F2E) : const Color(0xFF2E3A58),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: percent,
            minHeight: 8,
            backgroundColor: const Color(0xFFE5E9F1),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}

class MetricSectionTitle extends StatelessWidget {
  const MetricSectionTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF2C3957),
        fontSize: 18 / 1.4,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
