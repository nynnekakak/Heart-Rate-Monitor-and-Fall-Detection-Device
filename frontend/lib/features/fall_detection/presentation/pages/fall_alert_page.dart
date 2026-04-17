import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';

import '../../../health_monitoring/presentation/cubit/health_data_controller.dart';
import '../../../../../shared/widgets/pulsey_ui.dart';
import '../widgets/fall_alert_widgets.dart';

class FallAlertPage extends StatefulWidget {
  const FallAlertPage({super.key});

  @override
  State<FallAlertPage> createState() => _FallAlertPageState();
}

class _FallAlertPageState extends State<FallAlertPage> {
  static const int _countdownSeconds = 29;

  Timer? _countdownTimer;
  Timer? _sentNoticeTimer;
  int _remainingSeconds = _countdownSeconds;
  bool _simulatedAlert = false;
  bool _hideEmergencyDialog = false;
  bool _isVibrating = false;
  bool _lastEffectiveAlert = false;
  bool _alertSent = false;
  bool _showSentNotice = false;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _sentNoticeTimer?.cancel();
    _stopVibration();
    super.dispose();
  }

  void _syncAlertState({required bool effectiveAlert}) {
    if (effectiveAlert == _lastEffectiveAlert) {
      return;
    }

    _lastEffectiveAlert = effectiveAlert;
    if (effectiveAlert) {
      _hideEmergencyDialog = false;
      _remainingSeconds = _countdownSeconds;
      _startCountdown();
      _startVibration();
    } else {
      _countdownTimer?.cancel();
      _stopVibration();
      _remainingSeconds = _countdownSeconds;
      _alertSent = false;
      _showSentNotice = false;
      _sentNoticeTimer?.cancel();
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
        });
        return;
      }

      setState(() {
        _remainingSeconds -= 1;
      });
    });
  }

  Future<void> _startVibration() async {
    if (_isVibrating) {
      return;
    }
    final hasVibrator = await Vibration.hasVibrator();
    if (!hasVibrator) {
      return;
    }

    _isVibrating = true;
    final hasCustomSupport = await Vibration.hasCustomVibrationsSupport();
    if (hasCustomSupport) {
      await Vibration.vibrate(pattern: [0, 900, 600], repeat: 0);
      return;
    }

    await Vibration.vibrate(duration: 1200);
  }

  Future<void> _stopVibration() async {
    _isVibrating = false;
    await Vibration.cancel();
  }

  void _triggerSimulatedAlert() {
    setState(() {
      _simulatedAlert = true;
      _hideEmergencyDialog = false;
      _alertSent = false;
    });
    _syncAlertState(effectiveAlert: true);
  }

  void _dismissAlertFromUser() {
    setState(() {
      _simulatedAlert = false;
      _hideEmergencyDialog = true;
      _alertSent = false;
      _showSentNotice = false;
    });
    _sentNoticeTimer?.cancel();
    _countdownTimer?.cancel();
    _stopVibration();
  }

  void _sendAlertNow() {
    setState(() {
      _hideEmergencyDialog = true;
      _alertSent = true;
      _showSentNotice = true;
    });
    _countdownTimer?.cancel();
    _stopVibration();

    _sentNoticeTimer?.cancel();
    _sentNoticeTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) {
        return;
      }
      setState(() {
        _showSentNotice = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HealthDataController>();
    final hasActiveAlert = controller.fallDetected || _simulatedAlert;
    final spo2 = controller.spo2Display;
    final signalPercent = (spo2.clamp(0, 100)) / 100;
    final accelX = hasActiveAlert ? 0.83 : 0.12;
    final accelY = hasActiveAlert ? 10.03 : 9.68;
    final accelZ = hasActiveAlert ? -0.78 : 0.64;
    final gyroX = hasActiveAlert ? 3.72 : 0.23;
    final gyroY = hasActiveAlert ? -1.48 : -2.55;
    final gyroZ = hasActiveAlert ? -1.56 : -3.99;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _syncAlertState(effectiveAlert: hasActiveAlert);
    });

    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFEFF3FB), Color(0xFFE9EEF8)],
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                const Text(
                  'Fall Detection Sensor',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF0F1C3A),
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Advanced wearable technology for fall detection and emergency response',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF5B6988),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                if (hasActiveAlert)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFFA6AB)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFD7373F),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Fall Detected - Emergency Mode',
                                style: TextStyle(
                                  color: Color(0xFF901E24),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _alertSent
                                    ? 'Emergency contacts have been alerted'
                                    : 'Preparing to alert emergency contacts',
                                style: const TextStyle(
                                  color: Color(0xFFB13D44),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: _dismissAlertFromUser,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF901E24),
                            side: const BorderSide(color: Color(0xFFFFA6AB)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Mark as Resolved'),
                        ),
                      ],
                    ),
                  ),
                SensorStatusCard(
                  isAlert: hasActiveAlert,
                  signalPercent: signalPercent,
                ),
                const SizedBox(height: 14),
                PulseyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Test & Demo',
                        style: TextStyle(
                          color: Color(0xFF121B30),
                          fontSize: 28 / 1.4,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: _triggerSimulatedAlert,
                          icon: const Icon(Icons.warning_amber_rounded),
                          label: const Text('Simulate Fall Event'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDE1A43),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Last update: ${formatTimeAgo(controller.lastUpdate)}',
                        style: const TextStyle(
                          color: Color(0xFF72809C),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Test the fall detection and alert system',
                        style: TextStyle(
                          color: Color(0xFF8A95AB),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                PulseyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Real-Time Sensor Data',
                        style: TextStyle(
                          color: Color(0xFF121B30),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const MetricSectionTitle(title: 'Accelerometer'),
                      const SizedBox(height: 8),
                      MetricBarRow(
                        label: 'X-Axis',
                        value: '${accelX.toStringAsFixed(2)} m/s²',
                        percent: (accelX.abs() / 12).clamp(0, 1).toDouble(),
                        danger: false,
                      ),
                      const SizedBox(height: 10),
                      MetricBarRow(
                        label: 'Y-Axis',
                        value: '${accelY.toStringAsFixed(2)} m/s²',
                        percent: (accelY.abs() / 12).clamp(0, 1).toDouble(),
                        danger: true,
                      ),
                      const SizedBox(height: 10),
                      MetricBarRow(
                        label: 'Z-Axis',
                        value: '${accelZ.toStringAsFixed(2)} m/s²',
                        percent: (accelZ.abs() / 12).clamp(0, 1).toDouble(),
                        danger: hasActiveAlert,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: Color(0xFFDDE1EA)),
                      const SizedBox(height: 12),
                      const MetricSectionTitle(title: 'Gyroscope'),
                      const SizedBox(height: 8),
                      MetricBarRow(
                        label: 'X-Axis',
                        value: '${gyroX.toStringAsFixed(2)} °/s',
                        percent: (gyroX.abs() / 8).clamp(0, 1).toDouble(),
                        danger: false,
                      ),
                      const SizedBox(height: 10),
                      MetricBarRow(
                        label: 'Y-Axis',
                        value: '${gyroY.toStringAsFixed(2)} °/s',
                        percent: (gyroY.abs() / 8).clamp(0, 1).toDouble(),
                        danger: false,
                      ),
                      const SizedBox(height: 10),
                      MetricBarRow(
                        label: 'Z-Axis',
                        value: '${gyroZ.toStringAsFixed(2)} °/s',
                        percent: (gyroZ.abs() / 8).clamp(0, 1).toDouble(),
                        danger: false,
                      ),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Recent Alerts',
                  style: TextStyle(
                    color: Color(0xFF17233C),
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                if (controller.alerts.isEmpty)
                  const PulseyCard(
                    child: Text(
                      'No active incidents in this session.',
                      style: TextStyle(
                        color: Color(0xFF72809C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  ...controller.alerts.take(3).map(
                        (event) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: PulseyCard(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: Color(0xFFE7333D),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${formatDateTime(event.time)}\n${event.message}',
                                    style: const TextStyle(
                                      color: Color(0xFF2A3550),
                                      fontWeight: FontWeight.w600,
                                      height: 1.32,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
        if (hasActiveAlert && !_hideEmergencyDialog)
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.35),
              child: Center(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 64,
                        color: Color(0xFFFF404B),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Fall Detected!',
                        style: TextStyle(
                          color: Color(0xFF171C2A),
                          fontSize: 34 / 1.4,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'A fall has been detected by your wearable sensor. Are you okay?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF79839A),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: 98,
                        height: 98,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFE9EB),
                          border: Border.all(color: const Color(0xFFFFCDD2)),
                        ),
                        child: Text(
                          '$_remainingSeconds',
                          style: const TextStyle(
                            color: Color(0xFFE02635),
                            fontSize: 42 / 1.4,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Emergency contacts will be alerted unless you cancel.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF707C95),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _dismissAlertFromUser,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF2D3A56),
                                side:
                                    const BorderSide(color: Color(0xFFD8DDE8)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text('I\'m Okay - Cancel Alert'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _sendAlertNow,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE7143A),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text('Send Alert Now'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (_showSentNotice)
          Positioned(
            top: 10,
            left: 12,
            right: 12,
            child: SafeArea(
              bottom: false,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 14,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle,
                        color: Color(0xFF101010), size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Alert sent to emergency contacts',
                            style: TextStyle(
                              color: Color(0xFF202020),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Notification was sent successfully',
                            style: TextStyle(
                              color: Color(0xFF666666),
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
