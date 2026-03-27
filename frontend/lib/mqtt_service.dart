import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  final String broker = "11060dbd13b54fc988ae8f9bfc43c089.s1.eu.hivemq.cloud";
  final int port = 8883;

  final String username = "heart-rate";
  final String password = "aB123456";

  late MqttServerClient client;

  Future<void> connect() async {
    client = MqttServerClient(broker, '');

    client.port = port;
    client.secure = true;

    // message khi connect thành công
    client.onConnected = () {
      print("✅ Connected");

      publish("test", "Frontend connected");
    };

    final connMess = MqttConnectMessage()
        .withClientIdentifier("flutter_client")
        .authenticateAs(username, password)
        .startClean();

    client.connectionMessage = connMess;

    try {
      await client.connect();
    } catch (e) {
      print("❌ Error: $e");
      client.disconnect();
    }
  }

  void publish(String topic, String msg) {
    final builder = MqttClientPayloadBuilder();
    builder.addString(msg);

    client.publishMessage(topic, MqttQos.atMostOnce, builder.payload!);
  }
}
