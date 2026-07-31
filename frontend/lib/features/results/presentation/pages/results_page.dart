import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../health_monitoring/presentation/cubit/health_data_controller.dart';
import '../../../../../shared/widgets/pulsey_ui.dart';

class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HealthDataController>();
    final bpm = controller.bpmDisplay;
    final spo2 = controller.spo2Display;
    final temp = controller.temperatureDisplay;
    final resultState = _heartState(bpm);
    final indicatorPosition = _indicatorPositionForBpm(bpm);
    const primaryRed = Color(0xFFC50F3A);
    const normalGreen = Color(0xFF067A3F);
    const moderateAmber = Color(0xFFE39A2D);
    final stateColor = bpm < 60
        ? const Color(0xFF4A43D6)
        : bpm <= 100
            ? normalGreen
            : primaryRed;

    return Scaffold(
      backgroundColor: PulseyColors.backgroundTop,
      body: PulseyBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 26),
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF10141C)),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const Expanded(
                  child: Text(
                    'Result',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 38,
                      color: Color(0xFFC50F3A),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFC50F3A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            const Center(
              child: Text(
                'Dec 23 · 09:41 AM',
                style: TextStyle(
                  color: PulseyColors.muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 14),
            PulseyCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Heart Rate',
                              style: TextStyle(
                                color: Color(0xFF10141C),
                                fontWeight: FontWeight.w800,
                                fontSize: 22,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Results summary',
                              style: TextStyle(
                                color: PulseyColors.muted,
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Hero(
                        tag: 'pulsey-heart-hero',
                        child: PulseyHeartBadge(bpm: bpm, size: 125),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Row(
              children: [
                Expanded(
                  child: _InputInfoCard(
                    title: 'State',
                    value: 'Sitting',
                    icon: Icons.accessibility_new_rounded,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _InputInfoCard(
                    title: 'Gender',
                    value: 'Male',
                    icon: Icons.group_outlined,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _InputInfoCard(
                    title: 'Age',
                    value: '28',
                    icon: Icons.person_outline_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const _NoteCard(),
            const SizedBox(height: 14),
            PulseyCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resultState,
                    style: TextStyle(
                      color: stateColor,
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const _RangeBar(),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment(indicatorPosition, 0),
                    child: const Icon(
                      Icons.arrow_drop_up_rounded,
                      color: Color(0xFFC50F3A),
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const _RangeLegend(),
                ],
              ),
            ),
            const SizedBox(height: 14),
            PulseyCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  _MetricRow(
                    value: '${(spo2 / 2).toStringAsFixed(0)} / %',
                    name: 'Stress',
                    normalRange: 'Normal range: < 60%',
                    level: 'Normal',
                    levelColor: normalGreen,
                  ),
                  _MetricRow(
                    value: '${(bpm + 36)} / ms',
                    name: 'HRV',
                    normalRange: 'Normal range: > 100 ms',
                    level: 'High',
                    levelColor: primaryRed,
                  ),
                  _MetricRow(
                    value: '${((temp / 40) * 100).toStringAsFixed(0)} / %',
                    name: 'Energy',
                    normalRange: 'Normal range: > 75%',
                    level: 'High',
                    levelColor: primaryRed,
                  ),
                  _MetricRow(
                    value: '${(bpm + 38)} / ms',
                    name: 'SDNN',
                    normalRange: 'Normal range: > 100 ms',
                    level: 'High',
                    levelColor: primaryRed,
                  ),
                  _MetricRow(
                    value: '${(bpm + 62)} / ms',
                    name: 'RMSSD',
                    normalRange: 'Normal range: > 60 ms',
                    level: 'High',
                    levelColor: primaryRed,
                  ),
                  _MetricRow(
                    value: '${(1000 * 60 / bpm).toStringAsFixed(0)} / ms',
                    name: 'Mean RR',
                    normalRange: 'Normal range: ≈ 800 ms',
                    level: bpm > 95 ? 'Moderate' : 'Normal',
                    levelColor: bpm > 95 ? moderateAmber : normalGreen,
                  ),
                  _MetricRow(
                    value: '${(spo2 - 25).clamp(40, 90)} / %',
                    name: 'pNN50',
                    normalRange: 'Normal range: > 50%',
                    level: 'High',
                    levelColor: primaryRed,
                  ),
                  _MetricRow(
                    value: '${(bpm / 2).toStringAsFixed(0)} / %',
                    name: 'AMO',
                    normalRange: 'Normal range: < 27%',
                    level: (bpm / 2) > 40 ? 'Moderate' : 'Normal',
                    levelColor: (bpm / 2) > 40 ? moderateAmber : normalGreen,
                    showBottomDivider: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 58),
                backgroundColor: primaryRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Done',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 21),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _heartState(int bpm) {
  if (bpm < 60) {
    return 'Slow';
  }
  if (bpm <= 100) {
    return 'Normal';
  }
  return 'Fast';
}

double _indicatorPositionForBpm(int bpm) {
  final normalized = ((bpm - 50) / 70).clamp(0, 1).toDouble();
  return -1 + (normalized * 2);
}

class _InputInfoCard extends StatelessWidget {
  const _InputInfoCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return PulseyCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFC50F3A), size: 17),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              color: PulseyColors.muted,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF10141C),
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
              const Icon(Icons.edit_outlined,
                  color: PulseyColors.muted, size: 16),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard();

  @override
  Widget build(BuildContext context) {
    return const PulseyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.sticky_note_2_outlined,
                  color: Color(0xFFC50F3A), size: 18),
              SizedBox(width: 7),
              Text(
                'Note',
                style: TextStyle(
                  color: PulseyColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            'Add your note here ...',
            style: TextStyle(
              color: Color(0xFF8E8F98),
              fontWeight: FontWeight.w500,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeBar extends StatelessWidget {
  const _RangeBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 14,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF12BBD4),
            Color(0xFF72BF44),
            Color(0xFFFFC233),
            Color(0xFFF44336)
          ],
        ),
      ),
    );
  }
}

class _RangeLegend extends StatelessWidget {
  const _RangeLegend();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _LegendRow(color: Color(0xFF12BBD4), name: 'Slow', range: '< 60 BPM'),
        SizedBox(height: 8),
        _LegendRow(
            color: Color(0xFF72BF44),
            name: 'Normal',
            range: '60-100 BPM',
            bold: true),
        SizedBox(height: 8),
        _LegendRow(color: Color(0xFFF44336), name: 'Fast', range: '>100 BPM'),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.name,
    required this.range,
    this.bold = false,
  });

  final Color color;
  final String name;
  final String range;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            name,
            style: TextStyle(
              color: const Color(0xFF10141C),
              fontSize: 15,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          range,
          style: TextStyle(
            color: const Color(0xFF4A2A2F),
            fontSize: 15,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.value,
    required this.name,
    required this.normalRange,
    required this.level,
    required this.levelColor,
    this.showBottomDivider = true,
  });

  final String value;
  final String name;
  final String normalRange;
  final String level;
  final Color levelColor;
  final bool showBottomDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: showBottomDivider
            ? const Border(
                bottom: BorderSide(color: Color(0xFFE6DDE0)),
              )
            : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 94,
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF10141C),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Color(0xFF10141C),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  normalRange,
                  style: const TextStyle(
                    color: Color(0xFF8A6E72),
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: levelColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              level,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
