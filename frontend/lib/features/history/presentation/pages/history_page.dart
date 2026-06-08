import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../shared/widgets/pulsey_ui.dart';
import '../../../health_monitoring/presentation/cubit/health_data_controller.dart';

enum _HistoryTab { week, month, year }

const _lowBpmThreshold = 60;
const _highBpmThreshold = 100;
const _abnormalMinDuration = Duration(minutes: 5);

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  _HistoryTab _activeTab = _HistoryTab.week;
  DateTime _anchorDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HealthDataController>();
    final viewModel = _buildViewModel(controller);

    return PulseyBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
        children: [
          const Text(
            'Lịch sử dữ liệu',
            style: TextStyle(
              color: PulseyColors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Dữ liệu được lưu local theo thời gian đo.',
            style: TextStyle(
              color: PulseyColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _HistoryRangeSegment(
            activeTab: _activeTab,
            onChanged: (tab) => setState(() => _activeTab = tab),
          ),
          const SizedBox(height: 12),
          _HistoryPeriodPicker(
            label: viewModel.periodLabel,
            canGoNext: _canMoveNext(),
            onPrevious: () => setState(() => _anchorDate = _shiftAnchor(-1)),
            onNext: () => setState(() => _anchorDate = _shiftAnchor(1)),
            onPickDate: () => _pickAnchorDate(context),
          ),
          const SizedBox(height: 14),
          _HistoryAverageCard(value: viewModel.averageBpmLabel),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _HistoryStatCard(
                  label: 'CAO NHẤT',
                  value: viewModel.maxBpmLabel,
                  accent: const Color(0xFFE42B3A),
                  icon: Icons.trending_up,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HistoryStatCard(
                  label: 'THẤP NHẤT',
                  value: viewModel.minBpmLabel,
                  accent: const Color(0xFF3C5CF0),
                  icon: Icons.trending_down,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PulseyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 12, top: 12),
                  child: Text(
                    viewModel.chartTitle,
                    style: const TextStyle(
                      color: PulseyColors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 220,
                  child: _HistoryLabeledLineChart(
                    values: viewModel.chartValues,
                    labels: viewModel.chartLabels,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            viewModel.detailSectionTitle,
            style: const TextStyle(
              color: PulseyColors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          if (viewModel.details.isEmpty)
            const PulseyCard(
              child: Text(
                'Chưa có dữ liệu trong mốc thời gian này.',
                style: TextStyle(
                  color: PulseyColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            ...viewModel.details.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _HistoryDetailCard(item: item),
              ),
            ),
        ],
      ),
    );
  }

  _HistoryViewModel _buildViewModel(HealthDataController controller) {
    final period = _periodForTab(_anchorDate, _activeTab);
    final periodSamples = controller.samples
        .where((sample) =>
            !sample.time.isBefore(period.start) &&
            sample.time.isBefore(period.end))
        .toList()
      ..sort((a, b) => a.time.compareTo(b.time));
    final chartData = _chartDataByTab(periodSamples, period, _activeTab);
    final episodes = _detectAbnormalEpisodes(periodSamples);

    final average = periodSamples.isEmpty
        ? 0.0
        : periodSamples.map((sample) => sample.bpm).reduce((a, b) => a + b) /
            periodSamples.length;
    final max = periodSamples.isEmpty
        ? 0
        : periodSamples.map((sample) => sample.bpm).reduce(math.max);
    final min = periodSamples.isEmpty
        ? 0
        : periodSamples.map((sample) => sample.bpm).reduce(math.min);

    return _HistoryViewModel(
      periodLabel: _periodLabel(period, _activeTab),
      averageBpmLabel:
          periodSamples.isEmpty ? '--' : average.toStringAsFixed(0),
      maxBpmLabel: periodSamples.isEmpty ? '--' : '$max',
      minBpmLabel: periodSamples.isEmpty ? '--' : '$min',
      chartTitle: _chartTitleByTab(_activeTab),
      chartValues: chartData.values,
      chartLabels: chartData.labels,
      detailSectionTitle:
          'Chi tiết (${_abnormalMinDuration.inMinutes} phút trở lên)',
      details: _detailItemsByTab(periodSamples, episodes, period, _activeTab),
    );
  }

  _HistoryPeriod _periodForTab(DateTime anchor, _HistoryTab tab) {
    return switch (tab) {
      _HistoryTab.week => () {
          final startOfDay = DateTime(anchor.year, anchor.month, anchor.day);
          final start = startOfDay.subtract(Duration(days: anchor.weekday - 1));
          return _HistoryPeriod(start, start.add(const Duration(days: 7)));
        }(),
      _HistoryTab.month => () {
          final start = DateTime(anchor.year, anchor.month);
          return _HistoryPeriod(start, DateTime(anchor.year, anchor.month + 1));
        }(),
      _HistoryTab.year => () {
          final start = DateTime(anchor.year);
          return _HistoryPeriod(start, DateTime(anchor.year + 1));
        }(),
    };
  }

  bool _canMoveNext() {
    final nextPeriod = _periodForTab(_shiftAnchor(1), _activeTab);
    final today = DateTime.now();
    return !nextPeriod.start
        .isAfter(DateTime(today.year, today.month, today.day));
  }

  DateTime _shiftAnchor(int direction) {
    return switch (_activeTab) {
      _HistoryTab.week => _anchorDate.add(Duration(days: 7 * direction)),
      _HistoryTab.month =>
        _clampedDate(_anchorDate.year, _anchorDate.month + direction),
      _HistoryTab.year =>
        _clampedDate(_anchorDate.year + direction, _anchorDate.month),
    };
  }

  DateTime _clampedDate(int year, int month) {
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, math.min(_anchorDate.day, lastDay));
  }

  Future<void> _pickAnchorDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _anchorDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null) {
      return;
    }
    setState(() => _anchorDate = picked);
  }

  _HistoryChartData _chartDataByTab(
    List<HealthSample> samples,
    _HistoryPeriod period,
    _HistoryTab tab,
  ) {
    return switch (tab) {
      _HistoryTab.week => _buildWeeklyChart(samples, period),
      _HistoryTab.month => _buildMonthlyChart(samples, period),
      _HistoryTab.year => _buildYearlyChart(samples, period),
    };
  }

  _HistoryChartData _buildWeeklyChart(
    List<HealthSample> samples,
    _HistoryPeriod period,
  ) {
    final labels = <String>[];
    final values = <double>[];
    final dailyAgg = _aggregateByDay(samples);

    for (var offset = 0; offset < 7; offset++) {
      final day = period.start.add(Duration(days: offset));
      final key = DateTime(day.year, day.month, day.day);
      values.add(_avgFromAgg(dailyAgg[key]));
      labels.add(_weekdayLabel(day.weekday));
    }

    return _HistoryChartData(values: values, labels: labels);
  }

  _HistoryChartData _buildMonthlyChart(
    List<HealthSample> samples,
    _HistoryPeriod period,
  ) {
    final labels = <String>[];
    final values = <double>[];
    final dailyAgg = _aggregateByDay(samples);
    var bucketStart = period.start;
    var index = 1;

    while (bucketStart.isBefore(period.end)) {
      final bucketEnd = bucketStart.add(const Duration(days: 7));
      values
          .add(_avgFromAgg(_aggregateRange(dailyAgg, bucketStart, bucketEnd)));
      labels.add('T$index');
      bucketStart = bucketEnd;
      index += 1;
    }

    return _HistoryChartData(values: values, labels: labels);
  }

  _HistoryChartData _buildYearlyChart(
    List<HealthSample> samples,
    _HistoryPeriod period,
  ) {
    const labels = [
      'T1',
      'T2',
      'T3',
      'T4',
      'T5',
      'T6',
      'T7',
      'T8',
      'T9',
      'T10',
      'T11',
      'T12',
    ];
    final values = List<double>.filled(12, 0);
    final monthAgg = _aggregateByMonth(samples, period.start.year);

    for (var month = 1; month <= 12; month++) {
      values[month - 1] = _avgFromAgg(monthAgg[month]);
    }

    return _HistoryChartData(values: values, labels: labels);
  }

  List<_HistoryEpisode> _detectAbnormalEpisodes(List<HealthSample> samples) {
    final episodes = <_HistoryEpisode>[];
    if (samples.isEmpty) {
      return episodes;
    }

    _AbnormalKind? activeKind;
    HealthSample? startSample;
    HealthSample? previousSample;
    var peakBpm = 0;

    void closeEpisode(HealthSample endSample) {
      final kind = activeKind;
      final start = startSample;
      if (kind == null || start == null) {
        return;
      }
      final duration = endSample.time.difference(start.time);
      if (duration >= _abnormalMinDuration) {
        episodes.add(
          _HistoryEpisode(
            kind: kind,
            start: start.time,
            end: endSample.time,
            peakBpm: peakBpm,
          ),
        );
      }
    }

    for (final sample in samples) {
      final kind = _abnormalKind(sample.bpm);
      if (kind == null) {
        if (activeKind != null && previousSample != null) {
          closeEpisode(previousSample);
        }
        activeKind = null;
        startSample = null;
        previousSample = sample;
        continue;
      }

      if (activeKind == null || activeKind != kind) {
        if (activeKind != null && previousSample != null) {
          closeEpisode(previousSample);
        }
        activeKind = kind;
        startSample = sample;
        peakBpm = sample.bpm;
      } else if (kind == _AbnormalKind.high) {
        peakBpm = math.max(peakBpm, sample.bpm);
      } else {
        peakBpm = math.min(peakBpm, sample.bpm);
      }
      previousSample = sample;
    }

    if (activeKind != null && previousSample != null) {
      closeEpisode(previousSample);
    }
    return episodes;
  }

  _AbnormalKind? _abnormalKind(int bpm) {
    if (bpm > _highBpmThreshold) {
      return _AbnormalKind.high;
    }
    if (bpm < _lowBpmThreshold) {
      return _AbnormalKind.low;
    }
    return null;
  }

  List<_HistoryDetailItem> _detailItemsByTab(
    List<HealthSample> samples,
    List<_HistoryEpisode> episodes,
    _HistoryPeriod period,
    _HistoryTab tab,
  ) {
    final warningItems = episodes.reversed.map(_episodeDetailItem).take(12);
    final normalItems = switch (tab) {
      _HistoryTab.week => _buildDailyContextDetails(samples, period).take(4),
      _HistoryTab.month => _buildWeeklyContextDetails(samples, period).take(4),
      _HistoryTab.year => _buildMonthlyContextDetails(samples, period).take(4),
    };

    return [...warningItems, ...normalItems];
  }

  _HistoryDetailItem _episodeDetailItem(_HistoryEpisode episode) {
    final isHigh = episode.kind == _AbnormalKind.high;
    return _HistoryDetailItem(
      title: isHigh ? 'Cảnh báo nhịp tim cao' : 'Cảnh báo nhịp tim thấp',
      subtitle:
          '${_formatRange(episode.start, episode.end)} • kéo dài ${_formatDuration(episode.duration)}',
      value: '${episode.peakBpm}',
      isWarning: true,
    );
  }

  List<_HistoryDetailItem> _buildDailyContextDetails(
    List<HealthSample> samples,
    _HistoryPeriod period,
  ) {
    final dailyAgg = _aggregateByDay(samples);
    final items = <_HistoryDetailItem>[];
    for (var offset = 6; offset >= 0; offset--) {
      final day = period.start.add(Duration(days: offset));
      final key = DateTime(day.year, day.month, day.day);
      final agg = dailyAgg[key];
      if (agg == null || agg.count == 0) {
        continue;
      }
      items.add(_contextItem(_weekdayText(day.weekday), agg));
    }
    return items;
  }

  List<_HistoryDetailItem> _buildWeeklyContextDetails(
    List<HealthSample> samples,
    _HistoryPeriod period,
  ) {
    final dailyAgg = _aggregateByDay(samples);
    final items = <_HistoryDetailItem>[];
    var bucketStart = period.start;
    var index = 1;
    while (bucketStart.isBefore(period.end)) {
      final agg = _aggregateRange(
        dailyAgg,
        bucketStart,
        bucketStart.add(const Duration(days: 7)),
      );
      if (agg.count > 0) {
        items.add(_contextItem('Tuần $index', agg));
      }
      bucketStart = bucketStart.add(const Duration(days: 7));
      index += 1;
    }
    return items.reversed.toList();
  }

  List<_HistoryDetailItem> _buildMonthlyContextDetails(
    List<HealthSample> samples,
    _HistoryPeriod period,
  ) {
    final monthAgg = _aggregateByMonth(samples, period.start.year);
    final items = <_HistoryDetailItem>[];
    for (var month = 12; month >= 1; month--) {
      final agg = monthAgg[month];
      if (agg == null || agg.count == 0) {
        continue;
      }
      items.add(_contextItem('Tháng $month', agg));
    }
    return items;
  }

  _HistoryDetailItem _contextItem(String title, _HistoryAggregate agg) {
    return _HistoryDetailItem(
      title: title,
      subtitle: 'Ngữ cảnh bình thường • ${agg.count} mẫu',
      value: _avgFromAgg(agg).toStringAsFixed(0),
      isWarning: false,
    );
  }

  Map<DateTime, _HistoryAggregate> _aggregateByDay(List<HealthSample> samples) {
    final map = <DateTime, _HistoryAggregate>{};
    for (final sample in samples) {
      final key =
          DateTime(sample.time.year, sample.time.month, sample.time.day);
      map.putIfAbsent(key, _HistoryAggregate.new).add(sample.bpm.toDouble());
    }
    return map;
  }

  Map<int, _HistoryAggregate> _aggregateByMonth(
    List<HealthSample> samples,
    int year,
  ) {
    final map = <int, _HistoryAggregate>{};
    for (final sample in samples) {
      if (sample.time.year != year) {
        continue;
      }
      map
          .putIfAbsent(sample.time.month, _HistoryAggregate.new)
          .add(sample.bpm.toDouble());
    }
    return map;
  }

  _HistoryAggregate _aggregateRange(
    Map<DateTime, _HistoryAggregate> dailyAgg,
    DateTime start,
    DateTime end,
  ) {
    final agg = _HistoryAggregate();
    var cursor = DateTime(start.year, start.month, start.day);
    final last = DateTime(end.year, end.month, end.day);
    while (cursor.isBefore(last)) {
      final bucket = dailyAgg[cursor];
      if (bucket != null) {
        agg.merge(bucket);
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return agg;
  }

  double _avgFromAgg(_HistoryAggregate? agg) {
    if (agg == null || agg.count == 0) {
      return 0;
    }
    return agg.total / agg.count;
  }

  String _chartTitleByTab(_HistoryTab tab) {
    return switch (tab) {
      _HistoryTab.week => 'Biểu đồ nhịp tim theo ngày',
      _HistoryTab.month => 'Biểu đồ nhịp tim theo tuần',
      _HistoryTab.year => 'Biểu đồ nhịp tim theo tháng',
    };
  }

  String _periodLabel(_HistoryPeriod period, _HistoryTab tab) {
    return switch (tab) {
      _HistoryTab.week =>
        '${_formatDate(period.start)} - ${_formatDate(period.end.subtract(const Duration(days: 1)))}',
      _HistoryTab.month => 'Tháng ${period.start.month}/${period.start.year}',
      _HistoryTab.year => 'Năm ${period.start.year}',
    };
  }

  String _formatRange(DateTime start, DateTime end) {
    final sameDay = start.year == end.year &&
        start.month == end.month &&
        start.day == end.day;
    if (sameDay) {
      return '${_formatTime(start)} - ${_formatTime(end)} ${_formatDate(start)}';
    }
    return '${_formatTime(start)} ${_formatDate(start)} - ${_formatTime(end)} ${_formatDate(end)}';
  }

  String _formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      final minutes = duration.inMinutes.remainder(60);
      return minutes == 0
          ? '${duration.inHours} giờ'
          : '${duration.inHours}g ${minutes}p';
    }
    return '${duration.inMinutes} phút';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  String _weekdayLabel(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'T2';
      case DateTime.tuesday:
        return 'T3';
      case DateTime.wednesday:
        return 'T4';
      case DateTime.thursday:
        return 'T5';
      case DateTime.friday:
        return 'T6';
      case DateTime.saturday:
        return 'T7';
      default:
        return 'CN';
    }
  }

  String _weekdayText(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Thứ Hai';
      case DateTime.tuesday:
        return 'Thứ Ba';
      case DateTime.wednesday:
        return 'Thứ Tư';
      case DateTime.thursday:
        return 'Thứ Năm';
      case DateTime.friday:
        return 'Thứ Sáu';
      case DateTime.saturday:
        return 'Thứ Bảy';
      default:
        return 'Chủ Nhật';
    }
  }
}

class _HistoryRangeSegment extends StatelessWidget {
  const _HistoryRangeSegment({
    required this.activeTab,
    required this.onChanged,
  });

  final _HistoryTab activeTab;
  final ValueChanged<_HistoryTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: PulseyColors.cardSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _HistoryRangeChip(
            label: 'Tuần',
            active: activeTab == _HistoryTab.week,
            onTap: () => onChanged(_HistoryTab.week),
          ),
          _HistoryRangeChip(
            label: 'Tháng',
            active: activeTab == _HistoryTab.month,
            onTap: () => onChanged(_HistoryTab.month),
          ),
          _HistoryRangeChip(
            label: 'Năm',
            active: activeTab == _HistoryTab.year,
            onTap: () => onChanged(_HistoryTab.year),
          ),
        ],
      ),
    );
  }
}

class _HistoryRangeChip extends StatelessWidget {
  const _HistoryRangeChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? const Color(0xFFC91C39) : const Color(0xFF4F2F34),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryPeriodPicker extends StatelessWidget {
  const _HistoryPeriodPicker({
    required this.label,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    required this.onPickDate,
  });

  final String label;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _PeriodIconButton(icon: Icons.chevron_left, onTap: onPrevious),
        const SizedBox(width: 8),
        Expanded(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPickDate,
              borderRadius: BorderRadius.circular(14),
              child: Ink(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: PulseyColors.card,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: Color(0xFFC91C39),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: PulseyColors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _PeriodIconButton(
          icon: Icons.chevron_right,
          onTap: canGoNext ? onNext : null,
        ),
      ],
    );
  }
}

class _PeriodIconButton extends StatelessWidget {
  const _PeriodIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: PulseyColors.card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: onTap == null ? const Color(0xFFB9A6AA) : PulseyColors.white,
          ),
        ),
      ),
    );
  }
}

class _HistoryAverageCard extends StatelessWidget {
  const _HistoryAverageCard({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return PulseyCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'NHỊP TIM TRUNG BÌNH',
                    style: TextStyle(
                      color: PulseyColors.muted,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        value,
                        style: const TextStyle(
                          color: PulseyColors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 58,
                          height: 0.9,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: Text(
                          'BPM',
                          style: TextStyle(
                            color: Color(0xFF5A3A3F),
                            fontWeight: FontWeight.w700,
                            fontSize: 30,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.favorite,
              size: 76,
              color: Color(0xFFE694A7),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryStatCard extends StatelessWidget {
  const _HistoryStatCard({
    required this.label,
    required this.value,
    required this.accent,
    required this.icon,
  });

  final String label;
  final String value;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: PulseyColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: accent),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF4A2A2F),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: const TextStyle(
                      color: PulseyColors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 21,
                    ),
                  ),
                  const TextSpan(
                    text: ' BPM',
                    style: TextStyle(
                      color: Color(0xFF4A2A2F),
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryLabeledLineChart extends StatelessWidget {
  const _HistoryLabeledLineChart({
    required this.values,
    required this.labels,
  });

  final List<double> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[];
    for (var i = 0; i < values.length; i++) {
      if (values[i] > 0) {
        spots.add(FlSpot(i.toDouble(), values[i]));
      }
    }

    if (spots.isEmpty) {
      return const Center(
        child: Text(
          'Chưa có dữ liệu biểu đồ',
          style: TextStyle(
            color: PulseyColors.muted,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    final yValues = spots.map((spot) => spot.y).toList();
    final minY = math.max(40.0, yValues.reduce(math.min) - 8);
    final maxY = math.max(120.0, yValues.reduce(math.max) + 8);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (labels.length - 1).toDouble(),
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
        titlesData: FlTitlesData(
          leftTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if ((value - index).abs() > 0.01 ||
                    index < 0 ||
                    index >= labels.length) {
                  return const SizedBox.shrink();
                }

                final step = labels.length > 12
                    ? 3
                    : labels.length > 8
                        ? 2
                        : 1;
                if (index % step != 0) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    labels[index],
                    style: const TextStyle(
                      color: Color(0xFF6D5C60),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => Colors.white,
            getTooltipItems: (spots) => spots
                .map(
                  (spot) => LineTooltipItem(
                    '${spot.y.toStringAsFixed(0)} BPM',
                    const TextStyle(
                      color: Color(0xFF1D1D1F),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFFE02445),
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                radius: index == spots.length - 1 ? 4 : 3,
                color: const Color(0xFFE02445),
                strokeWidth: 0,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x40E02445), Color(0x00E02445)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryDetailCard extends StatelessWidget {
  const _HistoryDetailCard({required this.item});

  final _HistoryDetailItem item;

  @override
  Widget build(BuildContext context) {
    final iconBg =
        item.isWarning ? const Color(0xFFFFECEE) : const Color(0xFFEFF9F1);
    final iconColor =
        item.isWarning ? const Color(0xFFE73A47) : const Color(0xFF168041);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: PulseyColors.card,
        borderRadius: BorderRadius.circular(16),
        border:
            item.isWarning ? Border.all(color: const Color(0xFFF6C6CD)) : null,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item.isWarning ? Icons.warning_rounded : Icons.check_circle,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: PulseyColors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.subtitle,
                  style: TextStyle(
                    color: iconColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.value,
                style: const TextStyle(
                  color: PulseyColors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
              const Text(
                'BPM',
                style: TextStyle(
                  color: Color(0xFF4A2A2F),
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryViewModel {
  const _HistoryViewModel({
    required this.periodLabel,
    required this.averageBpmLabel,
    required this.maxBpmLabel,
    required this.minBpmLabel,
    required this.chartTitle,
    required this.chartValues,
    required this.chartLabels,
    required this.detailSectionTitle,
    required this.details,
  });

  final String periodLabel;
  final String averageBpmLabel;
  final String maxBpmLabel;
  final String minBpmLabel;
  final String chartTitle;
  final List<double> chartValues;
  final List<String> chartLabels;
  final String detailSectionTitle;
  final List<_HistoryDetailItem> details;
}

class _HistoryPeriod {
  const _HistoryPeriod(this.start, this.end);

  final DateTime start;
  final DateTime end;
}

class _HistoryChartData {
  const _HistoryChartData({required this.values, required this.labels});

  final List<double> values;
  final List<String> labels;
}

class _HistoryDetailItem {
  const _HistoryDetailItem({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.isWarning,
  });

  final String title;
  final String subtitle;
  final String value;
  final bool isWarning;
}

enum _AbnormalKind { low, high }

class _HistoryEpisode {
  const _HistoryEpisode({
    required this.kind,
    required this.start,
    required this.end,
    required this.peakBpm,
  });

  final _AbnormalKind kind;
  final DateTime start;
  final DateTime end;
  final int peakBpm;

  Duration get duration => end.difference(start);
}

class _HistoryAggregate {
  _HistoryAggregate();

  double total = 0;
  int count = 0;

  void add(double value) {
    total += value;
    count += 1;
  }

  void merge(_HistoryAggregate other) {
    total += other.total;
    count += other.count;
  }
}
