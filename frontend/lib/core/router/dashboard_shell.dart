import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/fall_detection/presentation/pages/fall_alert_page.dart';
import '../../features/history/presentation/pages/history_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/health_monitoring/presentation/cubit/health_data_controller.dart';
import '../../shared/widgets/pulsey_ui.dart';

class DashboardShellV2 extends StatefulWidget {
  const DashboardShellV2({super.key});

  @override
  State<DashboardShellV2> createState() => _DashboardShellV2State();
}

class _DashboardShellV2State extends State<DashboardShellV2> {
  int _selectedIndex = 0;
  int _lastAlertCount = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = context.read<HealthDataController>();
    controller.removeListener(_onControllerChanged);
    controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (!mounted) {
      return;
    }

    final controller = context.read<HealthDataController>();
    final currentCount = controller.alerts.length;
    if (currentCount > _lastAlertCount && controller.fallDetected) {
      _lastAlertCount = currentCount;
      if (_selectedIndex != 1) {
        setState(() {
          _selectedIndex = 1;
        });
      }
      _showFallDialog();
      return;
    }
    _lastAlertCount = currentCount;
  }

  Future<void> _showFallDialog() async {
    if (!mounted) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: PulseyColors.card,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text(
            '⚠️ Cảnh báo té ngã',
            style: TextStyle(color: PulseyColors.white),
          ),
          content: const Text(
            'Thiết bị vừa gửi cảnh báo té ngã. Hãy kiểm tra người dùng ngay.',
            style: TextStyle(color: PulseyColors.muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Đã hiểu'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    context.read<HealthDataController>().removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const HomePage(),
      const FallAlertPage(),
      const HistoryPage(),
    ];

    return Scaffold(
      backgroundColor: PulseyColors.backgroundTop,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.favorite_outline_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.warning_amber_outlined),
            selectedIcon: Icon(Icons.warning_amber_rounded),
            label: 'Fall Alert',
          ),
          NavigationDestination(
            icon: Icon(Icons.query_stats_rounded),
            selectedIcon: Icon(Icons.query_stats),
            label: 'History',
          ),
        ],
      ),
    );
  }
}
