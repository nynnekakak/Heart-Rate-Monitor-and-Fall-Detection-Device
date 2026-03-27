import paho.mqtt.client as mqtt
import ssl
import certifi
# ====== THÔNG TIN BROKER ======
BROKER = "11060dbd13b54fc988ae8f9bfc43c089.s1.eu.hivemq.cloud"
PORT = 8883
USERNAME = "heart-rate"
PASSWORD = "aB123456"

# ====== CALLBACK ======
def on_connect(client, userdata, flags, rc):
    if rc == 0:
        print("✅ Connected to HiveMQ Cloud")

        # subscribe dữ liệu từ ESP32
        client.subscribe("test")

        # 👉 GỬI THÔNG BÁO TEST
        client.publish("health/server/status", "Hello - Ket noi thanh cong!")
        print("📤 Sent: Hello - Ket noi thanh cong!")

    else:
        print("❌ Failed to connect, code:", rc)

def on_message(client, userdata, msg):
    print("\n📩 Topic:", msg.topic)
    data = msg.payload.decode()
    print("📊 Data:", data)

    # tách user/device từ topic
    parts = msg.topic.split("/")
    if len(parts) >= 3:
        user_id = parts[1]
        device_id = parts[2]

        print("👤 User:", user_id)
        print("📟 Device:", device_id)

        # ví dụ gửi cảnh báo
        client.publish(f"health/{user_id}/{device_id}/alert", "OK")

# ====== CLIENT ======
client = mqtt.Client()

client.username_pw_set(USERNAME, PASSWORD)
client.tls_set(certifi.where(), tls_version=ssl.PROTOCOL_TLS)

client.on_connect = on_connect
client.on_message = on_message

# ====== KẾT NỐI ======
client.connect(BROKER, PORT)

client.loop_forever()