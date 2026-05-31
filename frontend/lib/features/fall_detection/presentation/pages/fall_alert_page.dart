import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';

import '../../../health_monitoring/presentation/cubit/health_data_controller.dart';
import '../../../../../shared/widgets/pulsey_ui.dart';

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
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compact = screenWidth < 420;
    final scale = compact ? 0.84 : 0.94;
    final controller = context.watch<HealthDataController>();
    final hasActiveAlert = controller.fallDetected || _simulatedAlert;
    final spo2 = controller.spo2Display;
    final signalPercent = spo2.clamp(0, 100) / 100;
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
        PulseyBackground(
          child: ListView(
            padding: EdgeInsets.fromLTRB(14 * scale, 8, 14 * scale, 20),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    radius: 17 * scale,
                    backgroundColor: const Color(0xFF0D1522),
                    child: Icon(Icons.person,
                        color: Colors.white, size: 18 * scale),
                  ),
                  Text(
                    'Pulsey',
                    style: TextStyle(
                      color: Color(0xFFEA1D4A),
                      fontSize: 22 * scale,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.notifications,
                      color: Color(0xFFEA1D4A),
                      size: 22 * scale,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10 * scale),
              Text(
                'Cảnh báo ngã',
                style: TextStyle(
                  color: const Color(0xFF141922),
                  fontSize: compact ? 29 : 33,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 4 * scale),
              Text(
                'Giám sát an toàn 24/7',
                style: TextStyle(
                  color: const Color(0xFF4A2F32),
                  fontWeight: FontWeight.w500,
                  fontSize: compact ? 16.5 : 18.5,
                ),
              ),
              SizedBox(height: 12 * scale),
              if (hasActiveAlert)
                Container(
                  margin: EdgeInsets.only(bottom: 12 * scale),
                  padding: EdgeInsets.symmetric(
                      horizontal: 12 * scale, vertical: 10 * scale),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEFF1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFF7B2B8)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Color(0xFFD62A3B)),
                      SizedBox(width: 8 * scale),
                      Expanded(
                        child: Text(
                          _alertSent
                              ? 'Đã gửi cảnh báo đến người thân'
                              : 'Đang chuẩn bị gửi cảnh báo khẩn cấp',
                          style: TextStyle(
                            color: const Color(0xFF8A2131),
                            fontWeight: FontWeight.w700,
                            fontSize: compact ? 12 : 13,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _dismissAlertFromUser,
                        child: const Text('Đóng'),
                      ),
                    ],
                  ),
                ),
              PulseyCard(
                padding: EdgeInsets.fromLTRB(
                    11 * scale, 11 * scale, 11 * scale, 11 * scale),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                '(•◦•)',
                                style: TextStyle(
                                  color: Color(0xFFD5142E),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(width: 6 * scale),
                              Expanded(
                                child: Text(
                                  'Cảm biến đeo',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: const Color(0xFF171C25),
                                    fontWeight: FontWeight.w800,
                                    fontSize: compact ? 20 : 22,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10 * scale),
                          Row(
                            children: [
                              Icon(Icons.circle,
                                  color: const Color(0xFF007834),
                                  size: 10 * scale),
                              SizedBox(width: 6 * scale),
                              Text(
                                'Đang theo dõi',
                                style: TextStyle(
                                  color: const Color(0xFF007834),
                                  fontWeight: FontWeight.w800,
                                  fontSize: compact ? 17.5 : 19,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 5 * scale),
                          Text(
                            'Kết nối Bluetooth: Ổn định',
                            style: TextStyle(
                              color: const Color(0xFF4B2E32),
                              fontWeight: FontWeight.w500,
                              fontSize: compact ? 13 : 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8 * scale),
                    SizedBox(
                      width: compact ? 74 : 82,
                      height: compact ? 74 : 82,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: signalPercent,
                            strokeWidth: 7,
                            backgroundColor: const Color(0xFFD5DED8),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              hasActiveAlert
                                  ? const Color(0xFFD72639)
                                  : const Color(0xFF007834),
                            ),
                          ),
                          Center(
                            child: Text(
                              '${(signalPercent * 100).round()}%',
                              style: TextStyle(
                                color: const Color(0xFF1B2028),
                                fontWeight: FontWeight.w800,
                                fontSize: compact ? 19 : 23,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12 * scale),
              PulseyCard(
                padding: EdgeInsets.fromLTRB(
                    11 * scale, 11 * scale, 11 * scale, 11 * scale),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'KIỂM TRA & CHẨN ĐOÁN',
                      style: TextStyle(
                        color: const Color(0xFF4A2E31),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        fontSize: compact ? 12 : 13,
                      ),
                    ),
                    SizedBox(height: 12 * scale),
                    SizedBox(
                      width: double.infinity,
                      height: compact ? 50 : 54,
                      child: ElevatedButton.icon(
                        onPressed: _triggerSimulatedAlert,
                        icon: Icon(Icons.warning_rounded,
                            size: compact ? 22 : 24),
                        label: Text(
                          'Mô phỏng sự cố ngã',
                          style: TextStyle(
                            fontSize: compact ? 16.5 : 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE71E48),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    SizedBox(height: 12 * scale),
                    Text(
                      'Sử dụng nút này để kiểm tra quy trình cảnh báo khẩn cấp tới người thân.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFF4B3438),
                        fontWeight: FontWeight.w500,
                        fontSize: compact ? 11.5 : 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12 * scale),
              PulseyCard(
                padding: EdgeInsets.fromLTRB(
                    11 * scale, 11 * scale, 11 * scale, 11 * scale),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DỮ LIỆU CẢM BIẾN (THỜI GIAN THỰC)',
                      style: TextStyle(
                        color: const Color(0xFF3D282B),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        fontSize: compact ? 12 : 13,
                      ),
                    ),
                    SizedBox(height: 12 * scale),
                    const _SensorSectionHeader(
                      title: 'Gia tốc kế',
                      unit: 'm/s²',
                    ),
                    SizedBox(height: 8 * scale),
                    _SensorBarRow(
                      axis: 'X',
                      value: accelX,
                      denominator: 12,
                      barColor: const Color(0xFFE6234C),
                    ),
                    SizedBox(height: 8 * scale),
                    _SensorBarRow(
                      axis: 'Y',
                      value: accelY,
                      denominator: 12,
                      barColor: const Color(0xFFE6234C),
                    ),
                    SizedBox(height: 8 * scale),
                    _SensorBarRow(
                      axis: 'Z',
                      value: accelZ,
                      denominator: 12,
                      barColor: const Color(0xFFE6234C),
                    ),
                    SizedBox(height: 12 * scale),
                    const Divider(height: 1, color: Color(0xFFDADADA)),
                    SizedBox(height: 12 * scale),
                    const _SensorSectionHeader(
                      title: 'Con quay hồi chuyển',
                      unit: 'deg/s',
                    ),
                    SizedBox(height: 8 * scale),
                    _SensorBarRow(
                      axis: 'X',
                      value: gyroX,
                      denominator: 8,
                      barColor: const Color(0xFF007834),
                    ),
                    SizedBox(height: 8 * scale),
                    _SensorBarRow(
                      axis: 'Y',
                      value: gyroY,
                      denominator: 8,
                      barColor: const Color(0xFF007834),
                    ),
                    SizedBox(height: 8 * scale),
                    _SensorBarRow(
                      axis: 'Z',
                      value: gyroZ,
                      denominator: 8,
                      barColor: const Color(0xFF007834),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12 * scale),
              PulseyCard(
                padding: EdgeInsets.fromLTRB(
                    11 * scale, 11 * scale, 11 * scale, 11 * scale),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sự cố gần đây',
                      style: TextStyle(
                        color: const Color(0xFF151921),
                        fontWeight: FontWeight.w800,
                        fontSize: compact ? 20 : 24,
                      ),
                    ),
                    SizedBox(height: 10 * scale),
                    if (controller.alerts.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                            horizontal: 14 * scale, vertical: 20 * scale),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFD8D8DC),
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.history_toggle_off,
                                color: Color(0xFFC6C8CE), size: 34),
                            SizedBox(height: 6),
                            Text(
                              'Không có sự cố nào gần đây',
                              style: TextStyle(
                                color: Color(0xFF5A3A3D),
                                fontWeight: FontWeight.w500,
                                fontSize: 20 / 1.4,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...controller.alerts.take(3).map(
                            (event) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded,
                                      color: Color(0xFFE7333D)),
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
                  ],
                ),
              ),
            ],
          ),
        ),
        if (hasActiveAlert && !_hideEmergencyDialog)
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.35),
              child: Center(
                child: Container(
                  margin: EdgeInsets.all(18 * scale),
                  padding: EdgeInsets.fromLTRB(
                      14 * scale, 14 * scale, 14 * scale, 12 * scale),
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
                      Icon(
                        Icons.warning_amber_rounded,
                        size: compact ? 50 : 60,
                        color: const Color(0xFFFF404B),
                      ),
                      SizedBox(height: 6 * scale),
                      Text(
                        'Fall Detected!',
                        style: TextStyle(
                          color: const Color(0xFF171C2A),
                          fontSize: compact ? 21 : 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 6 * scale),
                      Text(
                        'A fall has been detected by your wearable sensor. Are you okay?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF79839A),
                          fontWeight: FontWeight.w500,
                          fontSize: compact ? 12.5 : 13.5,
                        ),
                      ),
                      SizedBox(height: 10 * scale),
                      Container(
                        width: compact ? 84 : 94,
                        height: compact ? 84 : 94,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFE9EB),
                          border: Border.all(color: const Color(0xFFFFCDD2)),
                        ),
                        child: Text(
                          '$_remainingSeconds',
                          style: TextStyle(
                            color: const Color(0xFFE02635),
                            fontSize: compact ? 24 : 29,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      SizedBox(height: 10 * scale),
                      Text(
                        'Emergency contacts will be alerted unless you cancel.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF707C95),
                          fontWeight: FontWeight.w500,
                          fontSize: compact ? 12.5 : 13,
                        ),
                      ),
                      SizedBox(height: 12 * scale),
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
                              child: Text(
                                'I\'m Okay - Cancel Alert',
                                textAlign: TextAlign.center,
                                style:
                                    TextStyle(fontSize: compact ? 11.5 : 12.5),
                              ),
                            ),
                          ),
                          SizedBox(width: 8 * scale),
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
                              child: Text(
                                'Send Alert Now',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: compact ? 12 : 13),
                              ),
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

class _SensorSectionHeader extends StatelessWidget {
  const _SensorSectionHeader({required this.title, required this.unit});

  final String title;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 420;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: const Color(0xFF151922),
              fontWeight: FontWeight.w700,
              fontSize: compact ? 20 / 1.4 : 22 / 1.4,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          unit,
          style: TextStyle(
            color: const Color(0xFF4B2F33),
            fontWeight: FontWeight.w500,
            fontSize: compact ? 14 : 16,
          ),
        ),
      ],
    );
  }
}

class _SensorBarRow extends StatelessWidget {
  const _SensorBarRow({
    required this.axis,
    required this.value,
    required this.denominator,
    required this.barColor,
  });

  final String axis;
  final double value;
  final double denominator;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 420;
    final percent = (value.abs() / denominator).clamp(0.02, 1.0).toDouble();
    return Row(
      children: [
        SizedBox(
          width: compact ? 14 : 18,
          child: Text(
            axis,
            style: TextStyle(
              color: const Color(0xFF171B23),
              fontWeight: FontWeight.w600,
              fontSize: compact ? 16.5 : 18,
            ),
          ),
        ),
        SizedBox(width: compact ? 8 : 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: compact ? 7 : 8,
              backgroundColor: const Color(0xFFD0D3D8),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ),
        SizedBox(width: compact ? 8 : 10),
        SizedBox(
          width: compact ? 44 : 52,
          child: Text(
            value.toStringAsFixed(2),
            textAlign: TextAlign.right,
            style: TextStyle(
              color: const Color(0xFF3B2327),
              fontWeight: FontWeight.w500,
              fontSize: compact ? 12.5 : 14,
            ),
          ),
        ),
      ],
    );
  }
}
