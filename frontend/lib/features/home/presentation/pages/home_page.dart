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
    final screenWidth = MediaQuery.sizeOf(context).width;
    final veryCompact = screenWidth < 360;
    final compact = screenWidth < 420;
    final scale = compact ? (veryCompact ? 0.78 : 0.86) : 0.94;
    final controller = context.watch<HealthDataController>();
    final bpm = controller.bpmDisplay;
    final spo2 = controller.spo2Display;
    final temp = controller.temperatureDisplay;
    final trendValues = controller.currentWeekBpmAverages;
    final averageBpmText = controller.samples.isEmpty
        ? '--'
        : controller.averageBpm.toStringAsFixed(0);
    final maxBpmText =
        controller.samples.isEmpty ? '--' : controller.maxBpm.toString();
    final minBpmText =
        controller.samples.isEmpty ? '--' : controller.minBpm.toString();

    return PulseyBackground(
      child: ListView(
        padding: EdgeInsets.fromLTRB(12 * scale, 6 * scale, 12 * scale, 16),
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(2, 2, 2, 8 * scale),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFE1E1E5)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  radius: 17 * scale,
                  backgroundColor: const Color(0xFF0E141A),
                  child: CircleAvatar(
                    radius: 13 * scale,
                    backgroundColor:
                        const Color(0xFF27C2E8).withValues(alpha: 0.25),
                    child: Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 15 * scale,
                    ),
                  ),
                ),
                Text(
                  'Pulsey',
                  style: TextStyle(
                    color: const Color(0xFFC50F3A),
                    fontSize: 20 * scale,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Icon(
                    Icons.notifications,
                    color: Color(0xFFC50F3A),
                    size: 20 * scale,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10 * scale),
          PulseyCard(
            padding: EdgeInsets.fromLTRB(
                11 * scale, 11 * scale, 11 * scale, 12 * scale),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ResultsPage(),
                  ),
                );
              },
              child: Column(
                children: [
                  Container(
                    width: compact ? 148 : 168,
                    height: compact ? 148 : 168,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF9E6EC),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFFE92E59).withValues(alpha: 0.15),
                          blurRadius: 22,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: _PulsingHeartBadge(
                      size: compact ? 104 : 118,
                      iconSize: compact ? 40 : 46,
                    ),
                  ),
                  SizedBox(height: 10 * scale),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$bpm',
                            style: TextStyle(
                              color: const Color(0xFF10141C),
                              fontWeight: FontWeight.w900,
                              fontSize: compact ? 44 : 50,
                              height: 1,
                            ),
                          ),
                          TextSpan(
                            text: ' bpm',
                            style: TextStyle(
                              color: const Color(0xFF5B3538),
                              fontWeight: FontWeight.w500,
                              fontSize: compact ? 20 : 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 6 * scale),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: const Color(0xFF067A3F),
                        size: compact ? 16 : 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Bình thường',
                        style: TextStyle(
                          color: const Color(0xFF067A3F),
                          fontWeight: FontWeight.w600,
                          fontSize: compact ? 16 : 18,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10 * scale),
                  const Divider(height: 1, color: Color(0xFFE8E1E4)),
                  SizedBox(height: 8 * scale),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryMetricColumn(
                          value: averageBpmText,
                          label: 'Trung bình',
                          compact: compact,
                        ),
                      ),
                      const SizedBox(
                        height: 52,
                        child: VerticalDivider(
                          thickness: 1,
                          color: Color(0xFFE6DDE0),
                        ),
                      ),
                      Expanded(
                        child: _SummaryMetricColumn(
                          value: maxBpmText,
                          label: 'Cao nhất',
                          compact: compact,
                        ),
                      ),
                      const SizedBox(
                        height: 52,
                        child: VerticalDivider(
                          thickness: 1,
                          color: Color(0xFFE6DDE0),
                        ),
                      ),
                      Expanded(
                        child: _SummaryMetricColumn(
                          value: minBpmText,
                          label: 'Thấp nhất',
                          compact: compact,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 10 * scale),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  icon: Icons.air_rounded,
                  iconBg: const Color(0xFFE2E1FA),
                  iconColor: const Color(0xFF4A43D6),
                  title: 'SPO2',
                  value: '$spo2',
                  unit: '%',
                  compact: compact,
                  onTap: () => _showSpo2TrendSheet(context, controller),
                ),
              ),
              SizedBox(width: 8 * scale),
              Expanded(
                child: _MetricCard(
                  icon: Icons.thermostat_rounded,
                  iconBg: const Color(0xFFD4EADF),
                  iconColor: const Color(0xFF047138),
                  title: 'NHIỆT ĐỘ',
                  value: temp.toStringAsFixed(1),
                  unit: '°C',
                  compact: compact,
                  onTap: () => _showTempTrendSheet(context, controller),
                ),
              ),
            ],
          ),
          SizedBox(height: 10 * scale),
          PulseyCard(
            padding: EdgeInsets.fromLTRB(
                11 * scale, 11 * scale, 11 * scale, 11 * scale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'BPM beats/min',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF10151E),
                          fontWeight: FontWeight.w800,
                          fontSize: compact ? 20 : 24,
                        ),
                      ),
                    ),
                    SizedBox(width: 8 * scale),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 14 : 18,
                        vertical: compact ? 7 : 9,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F1F3),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Tuần này',
                        style: TextStyle(
                          color: const Color(0xFF5E4043),
                          fontWeight: FontWeight.w600,
                          fontSize: compact ? 12.5 : 14,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8 * scale),
                SizedBox(
                  height: compact ? 190 : 220,
                  child: _BpmStyledChart(values: trendValues),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Cập nhật: ${formatTimeAgo(controller.lastUpdate)}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF8E8F98),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showSpo2TrendSheet(
      BuildContext context, HealthDataController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _Spo2SheetWidget(controller: controller),
    );
  }

  void _showTempTrendSheet(
      BuildContext context, HealthDataController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _TempSheetWidget(controller: controller),
    );
  }
}

class _SummaryMetricColumn extends StatelessWidget {
  const _SummaryMetricColumn({
    required this.value,
    required this.label,
    required this.compact,
  });

  final String value;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF1D1F26),
            fontWeight: FontWeight.w700,
            fontSize: 28 / 1.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: const Color(0xFF8A6E72),
            fontWeight: FontWeight.w600,
            fontSize: compact ? 11.5 : 13,
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.unit,
    required this.compact,
    this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String value;
  final String unit;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PulseyCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.fromLTRB(9, compact ? 10 : 12, 9, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: compact ? 38 : 48,
                    height: compact ? 38 : 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: iconBg,
                    ),
                    child:
                        Icon(icon, color: iconColor, size: compact ? 20 : 24),
                  ),
                  SizedBox(width: compact ? 8 : 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF8B686D),
                        fontWeight: FontWeight.w600,
                        fontSize: compact ? 12 : 13,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: compact ? 8 : 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: value,
                        style: TextStyle(
                          color: const Color(0xFF0F141D),
                          fontWeight: FontWeight.w800,
                          fontSize: compact ? 24 : 28,
                        ),
                      ),
                      TextSpan(
                        text: ' $unit',
                        style: TextStyle(
                          color: const Color(0xFF3D1F24),
                          fontWeight: FontWeight.w500,
                          fontSize: compact ? 16 : 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BpmStyledChart extends StatelessWidget {
  const _BpmStyledChart({required this.values});

  final List<double?> values;

  @override
  Widget build(BuildContext context) {
    var data = values;
    if (data.isEmpty) {
      data = List.generate(7, (_) => null);
    }

    // Convert to valid spots with x = index
    final spots = <FlSpot>[];
    for (int i = 0; i < data.length && i < 7; i++) {
      if (data[i] != null) {
        spots.add(FlSpot(i.toDouble(), data[i]!));
      }
    }

    // For maxY / minY calculation
    final validData = data.whereType<double>().toList();
    final dataMax =
        validData.isEmpty ? 80.0 : validData.reduce((a, b) => a > b ? a : b);
    final minY = 40.0;
    final maxY =
        dataMax > 120.0 ? ((dataMax / 10).ceil() * 10.0 + 10.0) : 125.0;
    const dayLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    return SizedBox(
        height: 200,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: 6,
            minY: minY,
            maxY: maxY,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 30,
              getDrawingHorizontalLine: (value) {
                return FlLine(
                  color: const Color(0xFFEED4DA),
                  strokeWidth: 1,
                  dashArray: [4, 3],
                );
              },
            ),
            borderData: FlBorderData(
              show: true,
              border: const Border(
                bottom: BorderSide(color: Color(0xFFD9C4CA), width: 1),
              ),
            ),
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
                  interval:
                      maxY > 125.0 ? ((maxY - minY) / 3).ceilToDouble() : 30,
                  getTitlesWidget: (value, meta) {
                    if (maxY <= 125.0 &&
                        value != 60 &&
                        value != 90 &&
                        value != 120) {
                      return const SizedBox.shrink();
                    } else if (maxY > 125.0 && value == minY) {
                      return const SizedBox.shrink();
                    }
                    return Text(
                      value.toInt().toString(),
                      style: const TextStyle(
                        color: Color(0xFF8A6E72),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < dayLabels.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              dayLabels[index],
                              style: const TextStyle(
                                color: Color(0xFF8A6E72),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      })),
            ),
            lineTouchData: LineTouchData(
              enabled: true,
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => Colors.white,
                fitInsideHorizontally: true,
                tooltipRoundedRadius: 12,
                tooltipPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                getTooltipItems: (spots) {
                  return spots
                      .map(
                        (spot) => LineTooltipItem(
                          '${spot.y.toStringAsFixed(0)} bpm',
                          const TextStyle(
                            color: Color(0xFF2A2C33),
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
                spots: spots.isEmpty ? [const FlSpot(0, 72)] : spots,
                isCurved: true,
                curveSmoothness: 0.28,
                color: const Color(0xFFD70F43),
                barWidth: 3.2,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) {
                    if (index == barData.spots.length - 1) {
                      return FlDotCirclePainter(
                        radius: 6.5,
                        color: const Color(0xFFE32953),
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      );
                    }
                    return FlDotCirclePainter(
                      radius: 5.8,
                      color: Colors.white,
                      strokeWidth: 3,
                      strokeColor: const Color(0xFFE32953),
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFFE7194D).withValues(alpha: 0.32),
                      const Color(0xFFE7194D).withValues(alpha: 0.02),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ));
  }
}

class _PulsingHeartBadge extends StatefulWidget {
  const _PulsingHeartBadge({required this.size, required this.iconSize});

  final double size;
  final double iconSize;

  @override
  State<_PulsingHeartBadge> createState() => _PulsingHeartBadgeState();
}

class _PulsingHeartBadgeState extends State<_PulsingHeartBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.08), weight: 16),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 0.97), weight: 14),
      TweenSequenceItem(tween: Tween(begin: 0.97, end: 1.04), weight: 12),
      TweenSequenceItem(tween: Tween(begin: 1.04, end: 1.0), weight: 14),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 44),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      builder: (context, child) {
        return Transform.scale(
          scale: _scale.value,
          child: child,
        );
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE6124D), Color(0xFFD81249)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE6124D).withValues(alpha: 0.22),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(
          Icons.favorite_rounded,
          color: Colors.white,
          size: widget.iconSize,
        ),
      ),
    );
  }
}

class _Spo2SheetWidget extends StatelessWidget {
  const _Spo2SheetWidget({required this.controller});
  final HealthDataController controller;

  @override
  Widget build(BuildContext context) {
    final data = controller.currentWeekSpo2Averages;
    final avg =
        controller.samples.isEmpty ? 97 : controller.averageSpo2.round();

    final maxHeight = MediaQuery.of(context).size.height * 0.86;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E1E5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Xu hướng SpO2',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF10141C),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          size: 18, color: Color(0xFF5B3538)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F7F9),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'TRUNG BÌNH TUẦN',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF6B474C),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '$avg',
                                        style: const TextStyle(
                                          fontSize: 42,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFFC50F3A),
                                          height: 1,
                                        ),
                                      ),
                                      const Padding(
                                        padding:
                                            EdgeInsets.only(bottom: 6, left: 2),
                                        child: Text(
                                          '%',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF5A3135),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE2F4EB),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  const Icon(Icons.check_circle_outline,
                                      color: Color(0xFF047A3E)),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Ổn định',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF047A3E),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 16),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFE6E6E9)),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: SizedBox(
                          height:
                              (MediaQuery.sizeOf(context).height * 0.24).clamp(
                            190.0,
                            240.0,
                          ),
                          child: _RawSpo2BarChart(values: data),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F2F5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.insights,
                                  color: Color(0xFFD70F43), size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Nhận xét sức khoẻ',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF10141C),
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Nồng độ oxy trong máu của bạn duy trì ổn định trong ngưỡng an toàn (95-100%) suốt cả tuần. Không có dấu hiệu bất thường nào được ghi nhận.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.5,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF4A4A52),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDE2953),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24)),
                            elevation: 0,
                          ),
                          onPressed: () {},
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.share, color: Colors.white, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Chia sẻ báo cáo',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFFF2F2F5),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24)),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            'Đóng',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF10141C)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RawSpo2BarChart extends StatelessWidget {
  const _RawSpo2BarChart({required this.values});
  final List<double?> values;

  @override
  Widget build(BuildContext context) {
    var data = values;
    if (data.isEmpty) {
      data = List.generate(7, (_) => null);
    }
    final validData = data.whereType<double>().toList();
    const dayLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    // Dynamic min/max with padding so small SpO2 changes remain visible.
    final dataMin =
        validData.isEmpty ? 95.0 : validData.reduce((a, b) => a < b ? a : b);
    final dataMax =
        validData.isEmpty ? 98.0 : validData.reduce((a, b) => a > b ? a : b);

    const maxSpo2Axis = 100.0;
    const minVisibleRange = 4.0;
    final variation = dataMax - dataMin;
    final padding =
        (variation <= 2.0 ? 3.0 : variation * 0.35).clamp(2.0, 6.0).toDouble();
    var minY =
        (dataMin - padding).floorToDouble().clamp(0.0, maxSpo2Axis).toDouble();
    var maxY =
        (dataMax + padding).ceilToDouble().clamp(0.0, maxSpo2Axis).toDouble();
    if (maxY - minY < minVisibleRange) {
      if (maxY >= maxSpo2Axis) {
        minY = maxSpo2Axis - minVisibleRange;
      } else {
        maxY = (minY + minVisibleRange).clamp(0.0, maxSpo2Axis).toDouble();
      }
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final chartHeight =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 190.0;
        final maxLabelCount = (chartHeight / 54).floor().clamp(3, 5);
        final yAxisTicks = _buildYAxisTicks(minY, maxY, maxLabelCount);

        return BarChart(
          BarChartData(
            minY: minY,
            maxY: maxY,
            gridData: FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 46,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final labelValue = value.round();
                    final shouldShow = (value - labelValue).abs() < 0.01 &&
                        yAxisTicks.contains(labelValue);
                    if (!shouldShow) {
                      return const SizedBox.shrink();
                    }

                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 8,
                      child: Text(
                        '$labelValue%',
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          color: Color(0xFF6B474C),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index >= 0 && index < dayLabels.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(dayLabels[index],
                            style: const TextStyle(
                                color: Color(0xFF4A4A52),
                                fontSize: 13,
                                fontWeight: FontWeight.w600)),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
            barGroups: data.asMap().entries.map((e) {
              if (e.value == null) {
                return BarChartGroupData(x: e.key, barRods: [
                  BarChartRodData(
                      toY: minY, color: Colors.transparent, width: 8)
                ]);
              }
              final height = e.value!.clamp(minY, maxY).toDouble();
              return BarChartGroupData(
                x: e.key,
                barRods: [
                  BarChartRodData(
                    toY: height,
                    color: const Color(0xFFEC5C70),
                    width: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  List<int> _buildYAxisTicks(double minY, double maxY, int maxLabelCount) {
    final minTick = minY.round();
    final maxTick = maxY.round();
    if (maxTick <= minTick) {
      return [maxTick];
    }

    final count = maxLabelCount.clamp(2, 5);
    final ticks = <int>{};
    for (var i = 0; i < count; i++) {
      final ratio = count == 1 ? 0.0 : i / (count - 1);
      ticks.add((minTick + (maxTick - minTick) * ratio).round());
    }

    return ticks.toList()..sort();
  }
}

class _TempSheetWidget extends StatelessWidget {
  const _TempSheetWidget({required this.controller});
  final HealthDataController controller;

  @override
  Widget build(BuildContext context) {
    final data = controller.currentWeekTemperatureAverages;
    final avg = controller.samples.isEmpty ? 36.8 : controller.averageTemp;
    final maxT = controller.samples.isEmpty ? 36.8 : controller.maxTemp;
    final minT = controller.samples.isEmpty ? 36.8 : controller.minTemp;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E1E5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Xu hướng Nhiệt độ',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF10141C),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF2F2F5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close,
                        size: 18, color: Color(0xFF5B3538)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Large weekly average banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    'TRUNG BÌNH TUẦN',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6B3338),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        avg.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFC50F3A)),
                      ),
                      const SizedBox(width: 6),
                      const Text('°C',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFC50F3A))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Chart card with left axis labels and safe-zone band
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.02), blurRadius: 6),
                ],
              ),
              child: SizedBox(
                height: (MediaQuery.sizeOf(context).height * 0.24).clamp(
                  190.0,
                  240.0,
                ),
                child: _RawTempDotChart(values: data),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Thấp nhất',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF4A4A52))),
                        const SizedBox(height: 6),
                        Text('${minT.toStringAsFixed(1)} °C',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF10141C))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Cao nhất',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF4A4A52))),
                        const SizedBox(height: 6),
                        Text('${maxT.toStringAsFixed(1)} °C',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF10141C))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC50F3A),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24)),
                  elevation: 0,
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Xác nhận',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _RawTempDotChart extends StatelessWidget {
  const _RawTempDotChart({required this.values});
  final List<double?> values;

  @override
  Widget build(BuildContext context) {
    var data = values;
    if (data.isEmpty) {
      data = List.generate(7, (_) => null);
    }
    final validData = data.whereType<double>().toList();
    const dayLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    // Dynamic Y-axis with decimal ticks so small temperature changes are visible.
    final dataMin =
        validData.isEmpty ? 36.6 : validData.reduce((a, b) => a < b ? a : b);
    final dataMax =
        validData.isEmpty ? 36.8 : validData.reduce((a, b) => a > b ? a : b);
    const minVisibleRange = 1.0;
    final variation = dataMax - dataMin;
    final padding =
        (variation <= 0.4 ? 0.4 : variation * 0.35).clamp(0.25, 1.2).toDouble();
    var minY = _roundDownToStep(dataMin - padding, 0.2);
    var maxY = _roundUpToStep(dataMax + padding, 0.2);
    if (maxY - minY < minVisibleRange) {
      final center = (dataMin + dataMax) / 2;
      minY = _roundDownToStep(center - minVisibleRange / 2, 0.2);
      maxY = _roundUpToStep(center + minVisibleRange / 2, 0.2);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final chartHeight =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 190.0;
        final maxLabelCount = (chartHeight / 54).floor().clamp(3, 5);
        final yAxisTicks = _buildYAxisTicks(minY, maxY, maxLabelCount);
        final gridInterval =
            yAxisTicks.length > 1 ? yAxisTicks[1] - yAxisTicks[0] : 1.0;

        return LineChart(
          LineChartData(
            minX: 0,
            maxX: 6,
            minY: minY,
            maxY: maxY,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: gridInterval,
              getDrawingHorizontalLine: (value) {
                return FlLine(color: const Color(0xFFE2E1E5), strokeWidth: 1);
              },
            ),
            rangeAnnotations: RangeAnnotations(
              horizontalRangeAnnotations: [
                HorizontalRangeAnnotation(
                  y1: 36.8,
                  y2: 37.2,
                  color: const Color(0xFFBEECCF).withValues(alpha: 0.25),
                ),
              ],
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 52,
                  interval: 0.1,
                  getTitlesWidget: (value, meta) {
                    final labelValue = _roundToStep(value, 0.1);
                    final shouldShow = yAxisTicks.any(
                      (tick) => (tick - labelValue).abs() < 0.01,
                    );
                    if (!shouldShow) {
                      return const SizedBox.shrink();
                    }

                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 8,
                      child: Text(
                        _formatTemperatureTick(labelValue),
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          color: Color(0xFF6B6B6B),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index >= 0 && index < dayLabels.length) {
                      final isHighlight = index == DateTime.now().weekday - 1;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          dayLabels[index],
                          style: TextStyle(
                            color: isHighlight
                                ? const Color(0xFFC50F3A)
                                : const Color(0xFF4A4A52),
                            fontSize: 13,
                            fontWeight:
                                isHighlight ? FontWeight.w800 : FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          softWrap: false,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: data
                    .asMap()
                    .entries
                    .where((e) => e.value != null)
                    .map((e) => FlSpot(e.key.toDouble(), e.value!))
                    .toList(),
                isCurved: false,
                color: Colors.transparent, // Hide line
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) {
                    return FlDotCirclePainter(
                      radius: 4,
                      color: const Color(0xFFC50F3A),
                      strokeWidth: 0,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<double> _buildYAxisTicks(double minY, double maxY, int maxLabelCount) {
    final count = maxLabelCount.clamp(2, 5);
    if (maxY <= minY || count <= 1) {
      return [maxY];
    }

    final ticks = <double>[];
    for (var i = 0; i < count; i++) {
      final ratio = i / (count - 1);
      ticks.add(_roundToStep(minY + (maxY - minY) * ratio, 0.1));
    }

    return ticks.toSet().toList()..sort();
  }

  double _roundDownToStep(double value, double step) {
    return (value / step).floor() * step;
  }

  double _roundUpToStep(double value, double step) {
    return (value / step).ceil() * step;
  }

  double _roundToStep(double value, double step) {
    return ((value / step).round() * step).toDouble();
  }

  String _formatTemperatureTick(double value) {
    final rounded = _roundToStep(value, 0.1);
    if ((rounded - rounded.round()).abs() < 0.01) {
      return '${rounded.round()}°';
    }
    return '${rounded.toStringAsFixed(1)}°';
  }
}
