import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../models/realtime_packets.dart';

enum RealtimeConnectionStatus { disconnected, connecting, connected }

class RealtimeService {
  RealtimeService({this.baseUrl = 'http://127.0.0.1:5050'});

  final String baseUrl;

  IO.Socket? _socket;

  void Function(HealthUpdatePacket packet)? onHealthUpdate;
  void Function(FallUpdatePacket packet)? onFallUpdate;
  void Function(BuzzResponsePacket packet)? onBuzzResponse;
  void Function(HealthErrorPacket packet)? onHealthError;

  // Notifiers for UI/controllers to observe connection and last message time
  final ValueNotifier<RealtimeConnectionStatus> status =
      ValueNotifier(RealtimeConnectionStatus.disconnected);
  final ValueNotifier<DateTime?> lastMessageAt = ValueNotifier(null);

  void connect() {
    status.value = RealtimeConnectionStatus.connecting;

    if (kDebugMode) {
      print('RealtimeService.connect() -> baseUrl=$baseUrl');
    }

    final socket = IO.io(
      baseUrl,
      IO.OptionBuilder()
          .setPath('/socket.io')
          .setTransports(['websocket', 'polling'])
          .enableReconnection()
          .setReconnectionAttempts(10)
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(5000)
          .setTimeout(20000)
          .build(),
    );

    socket.onConnect((_) {
      status.value = RealtimeConnectionStatus.connected;
      // Always print connect events so logs are visible in non-debug runs too
      print('Socket connected: ${socket.id}');
    });

    socket.onDisconnect((reason) {
      status.value = RealtimeConnectionStatus.disconnected;
      print('Socket disconnected: $reason');
    });

    // Connection error handlers
    socket.on('connect_error', (err) {
      print('Socket connect_error: $err');
    });
    socket.on('connect_timeout', (err) {
      print('Socket connect_timeout: $err');
    });
    socket.on('error', (err) {
      print('Socket error: $err');
    });
    socket.on('reconnect_attempt', (attempt) {
      print('Socket reconnect_attempt: $attempt');
    });
    socket.on('reconnect_failed', (err) {
      print('Socket reconnect_failed: $err');
    });

    socket.on('health_update', (data) {
      print('Socket event health_update (raw): $data');
      if (data is! Map) {
        return;
      }
      final packet = HealthUpdatePacket.fromJson(
        Map<String, dynamic>.from(data),
      );
      lastMessageAt.value = DateTime.now();
      onHealthUpdate?.call(packet);
    });

    socket.on('fall_update', (data) {
      print('Socket event fall_update (raw): $data');
      if (data is! Map) {
        return;
      }
      final packet = FallUpdatePacket.fromJson(
        Map<String, dynamic>.from(data),
      );
      lastMessageAt.value = DateTime.now();
      onFallUpdate?.call(packet);
    });

    socket.on('buzz_response', (data) {
      print('Socket event buzz_response (raw): $data');
      if (data is! Map) {
        return;
      }
      final packet = BuzzResponsePacket.fromJson(
        Map<String, dynamic>.from(data),
      );
      lastMessageAt.value = DateTime.now();
      onBuzzResponse?.call(packet);
    });

    socket.on('health_error', (data) {
      print('Socket event health_error (raw): $data');
      if (data is! Map) {
        return;
      }
      final packet = HealthErrorPacket.fromJson(
        Map<String, dynamic>.from(data),
      );
      lastMessageAt.value = DateTime.now();
      onHealthError?.call(packet);
    });

    socket.connect();
    _socket = socket;
  }

  void dispose() {
    _socket?.dispose();
    _socket = null;
    status.dispose();
    lastMessageAt.dispose();
  }
}
