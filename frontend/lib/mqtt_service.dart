import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  final String broker = "11060dbd13b54fc988ae8f9bfc43c089.s1.eu.hivemq.cloud";
  final int port = 8883;

  final String username = "heart-rate";
  final String password = "aB123456";

  late MqttServerClient client;

  void Function(String topic, String message)? onMessage;

  Future<void> connect() async {
    client = MqttServerClient(broker, '');

    client.port = port;
    client.secure = true;
    client.keepAlivePeriod = 20;

    // message khi connect thành công
    client.onConnected = () {
      print("✅ Connected");
      subscribe("test");

      publish("test", "Frontend connected");
    };

    client.onDisconnected = () {
      print("⚠️ Disconnected");
    };

    final connMess = MqttConnectMessage()
        .withClientIdentifier("flutter_client")
        .authenticateAs(username, password)
        .startClean();

    client.connectionMessage = connMess;

    try {
      await client.connect();

      if (client.connectionStatus?.state == MqttConnectionState.connected) {
        client.updates
            ?.listen((List<MqttReceivedMessage<MqttMessage?>> messages) {
          for (final received in messages) {
            final payload = received.payload as MqttPublishMessage;
            final message = MqttPublishPayload.bytesToStringAsString(
              payload.payload.message,
            );
            print("📩 ${received.topic}: $message");
            onMessage?.call(received.topic, message);
          }
        });
      } else {
        print("❌ Connect failed: ${client.connectionStatus}");
        client.disconnect();
      }
    } catch (e) {
      print("❌ Error: $e");
      client.disconnect();
    }
  }

  void subscribe(String topic) {
    client.subscribe(topic, MqttQos.atMostOnce);
    print("📡 Subscribed: $topic");
  }

  void publish(String topic, String msg) {
    final builder = MqttClientPayloadBuilder();
    builder.addString(msg);

    client.publishMessage(topic, MqttQos.atMostOnce, builder.payload!);
  }
}
