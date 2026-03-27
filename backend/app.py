import paho.mqtt.client as mqtt
import ssl
import certifi

BROKER = "11060dbd13b54fc988ae8f9bfc43c089.s1.eu.hivemq.cloud"
PORT = 8883
USERNAME = "heart-rate"
PASSWORD = "aB123456"

# ====== CALLBACK ======
def on_connect(client, userdata, flags, rc):
    if rc == 0:
        print("✅ Connected to HiveMQ Cloud")

        # 👉 Subscribe nhiều topic để test
        client.subscribe("test")
        client.subscribe("health/#")   # nhận tất cả health

        print("📡 Subscribed to topics")

        # 👉 Gửi test message
        client.publish("test", "Hello from Python Backend")

    else:
        print("❌ Failed to connect, code:", rc)


def on_message(client, userdata, msg):
    print("\n📩 ===== NEW MESSAGE =====")
    print("📌 Topic:", msg.topic)

    try:
        data = msg.payload.decode()
        print("📊 Payload:", data)
    except:
        print("❌ Cannot decode message")

# ====== CLIENT ======
client = mqtt.Client()

client.username_pw_set(USERNAME, PASSWORD)
client.tls_set(certifi.where(), tls_version=ssl.PROTOCOL_TLS)

client.on_connect = on_connect
client.on_message = on_message

# ====== CONNECT ======
client.connect(BROKER, PORT)

client.loop_forever()