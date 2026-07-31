import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PulseyColors {
  static const backgroundTop = Color(0xFFF2F2F4);
  static const backgroundBottom = Color(0xFFECECEE);
  static const card = Color(0xFFFFFFFF);
  static const cardSoft = Color(0xFFF7F7F9);
  static const white = Color(0xFF1D1D1F);
  static const muted = Color(0xFF7E7E86);
  static const heart = Color(0xFFFF4B63);
  static const violet = Color(0xFF7D6BFF);
  static const cyan = Color(0xFF22C4D9);
  static const amber = Color(0xFFFFA726);
  static const red = Color(0xFFFF4B63);
  static const green = Color(0xFF4CAF50);
}

class PulseyBackground extends StatelessWidget {
  const PulseyBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [PulseyColors.backgroundTop, PulseyColors.backgroundBottom],
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}

class PulseyCard extends StatelessWidget {
  const PulseyCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: PulseyColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0F0F3)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class MetricMiniCard extends StatelessWidget {
  const MetricMiniCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PulseyColors.cardSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: accent, size: 19),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: PulseyColors.muted,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: PulseyColors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class BpmLineChart extends StatelessWidget {
  const BpmLineChart({
    super.key,
    required this.values,
    required this.height,
    this.showArea = true,
    this.lineColor = PulseyColors.heart,
  });

  final List<double> values;
  final double height;
  final bool showArea;
  final Color lineColor;

  @override
  Widget build(BuildContext context) {
    final data = values.isEmpty ? [72.0, 74.0, 73.0, 75.0, 74.0] : values;
    final maxY = data.reduce(math.max) + 8;
    final minY = data.reduce(math.min) - 8;

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (data.length - 1).toDouble(),
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: Color(0xFFECECF0),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: const FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => Colors.white,
              getTooltipItems: (spots) {
                return spots
                    .map(
                      (spot) => LineTooltipItem(
                        '${spot.y.toStringAsFixed(0)} BPM',
                        const TextStyle(
                          color: Color(0xFF1D1D1F),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                    .toList();
              },
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: data
                  .asMap()
                  .entries
                  .map((entry) => FlSpot(entry.key.toDouble(), entry.value))
                  .toList(),
              isCurved: true,
              color: lineColor,
              barWidth: 3,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  if (index == data.length - 1) {
                    return FlDotCirclePainter(
                      radius: 4,
                      color: lineColor,
                      strokeWidth: 1.5,
                      strokeColor: Colors.white,
                    );
                  }
                  return FlDotCirclePainter(
                    radius: 0,
                    color: Colors.transparent,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: showArea,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    lineColor.withValues(alpha: 0.30),
                    lineColor.withValues(alpha: 0.00),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PulseyHeartBadge extends StatelessWidget {
  const PulseyHeartBadge({
    super.key,
    required this.bpm,
    this.size = 200,
  });

  final int bpm;
  final double size;

  @override
  Widget build(BuildContext context) {
    final numberSize = size * 0.30;
    final unitSize = size * 0.14;

    return SizedBox(
      width: size * 1.3,
      height: size * 1.25,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            child: PulseyHeartGraphic(size: size),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$bpm',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: numberSize * 0.75,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  shadows: const [
                    Shadow(
                      color: Color(0x22000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'bpm',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: unitSize * 0.95,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PulseyHeartGraphic extends StatelessWidget {
  const PulseyHeartGraphic({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.3,
      height: size * 1.25,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // soft colored glow behind the heart (blurred)
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (rect) {
                return const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF08AA5), Color(0xFFE6124D)],
                ).createShader(rect);
              },
              child: Icon(
                Icons.favorite_rounded,
                size: size * 1.06,
                color: Colors.white.withValues(alpha: 0.95),
              ),
            ),
          ),
          // main heart shape with crisp gradient fill
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (rect) {
              return const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE6124D), Color(0xFFD81249)],
              ).createShader(rect);
            },
            child: Icon(
              Icons.favorite_rounded,
              size: size,
              color: Colors.white,
            ),
          ),
          // ground glow removed (no drop shadow)
        ],
      ),
    );
  }
}

// outlines removed — glow and shine layers added for a cleaner, realistic look

class HeartPulse extends StatefulWidget {
  const HeartPulse({
    super.key,
    required this.bpm,
    required this.onTap,
  });

  final int bpm;
  final VoidCallback onTap;

  @override
  State<HeartPulse> createState() => _HeartPulseState();
}

class _HeartPulseState extends State<HeartPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
      lowerBound: 0.94,
      upperBound: 1.06,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Column(
        children: [
          // Stack the animated heart graphic and static bpm text so only
          // the heart graphic scales while the numbers remain stable.
          Stack(
            alignment: Alignment.center,
            children: [
              ScaleTransition(
                scale: _controller,
                child: const Hero(
                  tag: 'pulsey-heart-hero',
                  child: PulseyHeartGraphic(size: 190),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${widget.bpm}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 190 * 0.30,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      shadows: [
                        Shadow(
                          color: Color(0x22000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'bpm',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 190 * 0.14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Chạm vào trái tim để xem Results',
            style: TextStyle(
              color: PulseyColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
