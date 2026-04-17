import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../health_monitoring/presentation/cubit/health_data_controller.dart';
import '../../../../../shared/widgets/pulsey_ui.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HealthDataController>();
    final dailyAverage = controller.dailyAverageBpm;

    return PulseyBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
        children: [
          const Text(
            'Lịch sử theo dõi',
            style: TextStyle(
              color: PulseyColors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'BPM TB',
                  value: controller.samples.isEmpty
                      ? '--'
                      : controller.averageBpm.toStringAsFixed(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'BPM max',
                  value: controller.maxBpm == 0 ? '--' : '${controller.maxBpm}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'SpO2 TB',
                  value: controller.samples.isEmpty
                      ? '--'
                      : '${controller.averageSpo2.toStringAsFixed(1)}%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PulseyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BPM trung bình theo ngày',
                  style: TextStyle(
                    color: PulseyColors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Thống kê dao động nhịp tim qua từng ngày',
                  style: TextStyle(
                    color: PulseyColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                BpmLineChart(values: dailyAverage, height: 160),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PulseyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Biểu đồ nhiệt độ trung bình',
                  style: TextStyle(
                    color: PulseyColors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: _TempBarChart(samples: controller.samples),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Các lần đo gần đây',
            style: TextStyle(
              color: PulseyColors.white,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),
          if (controller.samples.isEmpty)
            const PulseyCard(
              child: Text(
                'Chưa có dữ liệu. Hãy gửi dữ liệu từ server để bắt đầu theo dõi.',
                style: TextStyle(
                  color: PulseyColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            ...controller.samples.reversed.take(25).map(
                  (sample) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PulseyCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            formatDateTime(sample.time),
                            style: const TextStyle(
                              color: PulseyColors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${sample.bpm} BPM • ${sample.spo2}% • ${sample.temperature.toStringAsFixed(1)}°C',
                            style: const TextStyle(
                              color: PulseyColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: PulseyColors.cardSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: PulseyColors.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: PulseyColors.white,
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _TempBarChart extends StatelessWidget {
  const _TempBarChart({required this.samples});

  final List<HealthSample> samples;

  @override
  Widget build(BuildContext context) {
    final bars = (samples.isEmpty
            ? [36.7, 36.9, 37.0, 36.8, 36.9]
            : samples.reversed
                .take(5)
                .toList()
                .reversed
                .map((item) => item.temperature)
                .toList())
        .asMap()
        .entries
        .map(
          (entry) => BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value,
                width: 18,
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [PulseyColors.amber, Color(0xFFFFD27D)],
                ),
              ),
            ],
          ),
        )
        .toList();

    return BarChart(
      BarChartData(
        minY: 35.5,
        maxY: 38.5,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
        titlesData: const FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        barGroups: bars,
      ),
    );
  }
}
