// mqtt_service.dart – MQTT client wrapper using mqtt_client package.
//
// Connects to broker.hivemq.com, subscribes to "health/result", and
// exposes a stream of incoming payloads.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  static const String _broker = 'broker.hivemq.com';
  static const int _port = 1883;
  static const String _clientId = 'flutter-health-monitor';
  static const String topicResult = 'health/result';

  late MqttServerClient _client;

  final _controller = StreamController<Map<String, dynamic>>.broadcast();

  /// Stream of decoded JSON payloads from [topicResult].
  Stream<Map<String, dynamic>> get messageStream => _controller.stream;

  Future<void> connect() async {
    _client = MqttServerClient.withPort(_broker, _clientId, _port);
    _client.keepAlivePeriod = 60;
    _client.autoReconnect = true;
    _client.logging(on: false);

    _client.onConnected = _onConnected;
    _client.onDisconnected = _onDisconnected;
    _client.onAutoReconnect = () => debugPrint('[MQTT] Auto-reconnecting ...');

    final connMessage = MqttConnectMessage()
        .withClientIdentifier(_clientId)
        .withWillQos(MqttQos.atLeastOnce)
        .startClean();
    _client.connectionMessage = connMessage;

    try {
      await _client.connect();
    } on Exception catch (e) {
      debugPrint('[MQTT] Connection exception: $e');
      _client.disconnect();
      return;
    }

    if (_client.connectionStatus?.state == MqttConnectionState.connected) {
      _client.subscribe(topicResult, MqttQos.atMostOnce);
      _client.updates?.listen(_onMessage);
    } else {
      debugPrint('[MQTT] Connect failed - '
          'status: ${_client.connectionStatus?.state}');
    }
  }

  void _onConnected() {
    debugPrint('[MQTT] Connected to $_broker');
  }

  void _onDisconnected() {
    debugPrint('[MQTT] Disconnected from $_broker');
  }

  void _onMessage(List<MqttReceivedMessage<MqttMessage?>> messages) {
    for (final msg in messages) {
      final pubMsg = msg.payload as MqttPublishMessage;
      final raw =
          MqttPublishPayload.bytesToStringAsString(pubMsg.payload.message);
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _controller.add(data);
      } catch (e) {
        debugPrint('[MQTT] Failed to parse message: $raw');
      }
    }
  }

  void disconnect() {
    _controller.close();
    _client.disconnect();
  }
}
