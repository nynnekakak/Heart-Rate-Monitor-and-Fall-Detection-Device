import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../health_monitoring/presentation/cubit/health_data_controller.dart';
import '../../../results/presentation/pages/results_page.dart';
import '../../../../../shared/widgets/pulsey_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HealthDataController>();
    final bpm = controller.bpmDisplay;
    final spo2 = controller.spo2Display;
    final temp = controller.temperatureDisplay;
    final trendValues = controller.bpmTrend.map((e) => e.toDouble()).toList();
    final averageBpmText = controller.samples.isEmpty
        ? '--'
        : controller.averageBpm.toStringAsFixed(1);
    final maxBpmText = trendValues.isEmpty
        ? '--'
        : trendValues.reduce((a, b) => a > b ? a : b).toStringAsFixed(1);
    final minBpmText = trendValues.isEmpty
        ? '--'
        : trendValues.reduce((a, b) => a < b ? a : b).toStringAsFixed(1);

    return PulseyBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pulsey',
                    style: TextStyle(
                      color: PulseyColors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'Heart Rate Monitor',
                    style: TextStyle(
                      color: PulseyColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: PulseyColors.cardSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  formatTimeAgo(controller.lastUpdate),
                  style: const TextStyle(
                    color: PulseyColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          PulseyCard(
            child: Center(
              child: HeartPulse(
                bpm: bpm,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ResultsPage(),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 14),
          PulseyCard(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: _SummaryMetricColumn(
                    value: averageBpmText,
                    label: 'Average',
                  ),
                ),
                const SizedBox(
                  height: 46,
                  child: VerticalDivider(
                    thickness: 1,
                    color: Color(0xFFECECF0),
                  ),
                ),
                Expanded(
                  child: _SummaryMetricColumn(
                    value: maxBpmText,
                    label: 'Maximum',
                  ),
                ),
                const SizedBox(
                  height: 46,
                  child: VerticalDivider(
                    thickness: 1,
                    color: Color(0xFFECECF0),
                  ),
                ),
                Expanded(
                  child: _SummaryMetricColumn(
                    value: minBpmText,
                    label: 'Minimum',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: PulseyCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: PulseyColors.violet.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.bloodtype_rounded,
                            color: PulseyColors.violet),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'SpO2',
                              style: TextStyle(
                                color: PulseyColors.muted,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$spo2%',
                              style: const TextStyle(
                                color: PulseyColors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PulseyCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: PulseyColors.cyan.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.thermostat_rounded,
                            color: PulseyColors.cyan),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nhiệt độ',
                              style: TextStyle(
                                color: PulseyColors.muted,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${temp.toStringAsFixed(1)}°C',
                              style: const TextStyle(
                                color: PulseyColors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PulseyCard(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'BPM (beats/min)',
                      style: TextStyle(
                        color: PulseyColors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 28 / 1.4,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F3F5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.bar_chart_rounded,
                            size: 16,
                            color: Color(0xFFA0A0A8),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: PulseyColors.heart,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.cached_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEDEDF1)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Icon(Icons.chevron_left_rounded,
                        color: PulseyColors.muted, size: 22),
                    Text(
                      'Dec 16 - Dec 22, 2024',
                      style: TextStyle(
                        color: PulseyColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 22 / 1.4,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        color: PulseyColors.muted, size: 22),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 230,
                  child: _BpmStyledChart(values: trendValues),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetricColumn extends StatelessWidget {
  const _SummaryMetricColumn({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: PulseyColors.white,
            fontWeight: FontWeight.w800,
            fontSize: 36 / 1.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: PulseyColors.muted,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class _BpmStyledChart extends StatefulWidget {
  const _BpmStyledChart({required this.values});

  final List<double> values;

  @override
  State<_BpmStyledChart> createState() => _BpmStyledChartState();
}

class _BpmStyledChartState extends State<_BpmStyledChart> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final data = widget.values.isEmpty
        ? <double>[128, 112, 140, 113, 129, 140, 105, 126]
        : widget.values;
    final pointCount = data.length;
    final minY = 40.0;
    final rawMax = data.reduce((a, b) => a > b ? a : b);
    final maxY = rawMax > 140 ? (rawMax + 10) : 140.0;
    final selectedIndex = _selectedIndex;

    return LayoutBuilder(
      builder: (context, constraints) {
        const leftPad = 30.0;
        const rightPad = 12.0;
        const topPad = 8.0;
        const bottomPad = 24.0;
        final chartWidth = constraints.maxWidth - leftPad - rightPad;
        final chartHeight = constraints.maxHeight - topPad - bottomPad;

        double? bubbleLeft;
        double? bubbleTop;
        double? selectedValue;

        if (selectedIndex != null &&
            selectedIndex >= 0 &&
            selectedIndex < pointCount) {
          selectedValue = data[selectedIndex];
          final xFraction =
              pointCount > 1 ? selectedIndex / (pointCount - 1) : 0.5;
          final yFraction =
              ((maxY - selectedValue) / (maxY - minY)).clamp(0.0, 1.0);
          bubbleLeft = leftPad + chartWidth * xFraction - 20;
          bubbleTop = topPad + chartHeight * yFraction - 34;
        }

        return Stack(
          clipBehavior: Clip.none,
          children: [
            LineChart(
              LineChartData(
                minX: 0,
                maxX: (pointCount - 1).toDouble(),
                minY: minY,
                maxY: maxY,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: 20,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(
                            color: PulseyColors.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      getTitlesWidget: (value, meta) {
                        final label = 16 + value.toInt();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '$label',
                            style: const TextStyle(
                              color: PulseyColors.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: data
                        .asMap()
                        .entries
                        .map((entry) =>
                            FlSpot(entry.key.toDouble(), entry.value))
                        .toList(),
                    isCurved: true,
                    color: PulseyColors.heart,
                    barWidth: 3,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        if (index == selectedIndex) {
                          return FlDotCirclePainter(
                            radius: 5,
                            color: PulseyColors.heart,
                            strokeWidth: 0,
                          );
                        }
                        return FlDotCirclePainter(
                          radius: 5,
                          color: Colors.white,
                          strokeWidth: 2.6,
                          strokeColor: PulseyColors.heart,
                        );
                      },
                    ),
                    showingIndicators: selectedIndex == null
                        ? const <int>[]
                        : <int>[selectedIndex],
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          PulseyColors.heart.withValues(alpha: 0.22),
                          PulseyColors.heart.withValues(alpha: 0.04),
                        ],
                      ),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  enabled: true,
                  handleBuiltInTouches: false,
                  touchSpotThreshold: 26,
                  touchCallback:
                      (FlTouchEvent event, LineTouchResponse? response) {
                    if (!mounted) {
                      return;
                    }

                    final touchedSpot =
                        response?.lineBarSpots?.isNotEmpty == true
                            ? response!.lineBarSpots!.first
                            : null;

                    if (event is FlTapUpEvent ||
                        event is FlPanEndEvent ||
                        event is FlLongPressEnd) {
                      setState(() {
                        _selectedIndex = touchedSpot?.spotIndex;
                      });
                    }
                  },
                ),
              ),
            ),
            if (selectedValue != null &&
                bubbleLeft != null &&
                bubbleTop != null)
              Positioned(
                left: bubbleLeft,
                top: bubbleTop,
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE7E7EC)),
                  ),
                  child: Text(
                    selectedValue.toStringAsFixed(0),
                    style: const TextStyle(
                      color: Color(0xFF2F3035),
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
