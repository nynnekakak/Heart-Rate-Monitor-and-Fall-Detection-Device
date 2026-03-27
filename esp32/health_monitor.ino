/**
 * IoT Health Monitor – ESP32 Sensor Node
 *
 * Reads simulated heart-rate, temperature and accelerometer data,
 * then publishes a JSON payload to the MQTT broker every 2 seconds.
 *
 * Hardware:
 *   - ESP32 dev-kit (any variant with WiFi)
 *   - MAX30102 (BPM / SpO2) – replace analogRead stubs with real sensor calls
 *   - DS18B20 or DHT22 (temperature)
 *   - MPU-6050 (accelerometer)
 *
 * Libraries required (install via Arduino Library Manager):
 *   - PubSubClient  (Nick O'Leary)
 *   - ArduinoJson   (Benoit Blanchon)
 */

#include <WiFi.h>
#include <PubSubClient.h>
#include <ArduinoJson.h>

// ─── WiFi credentials ────────────────────────────────────────────────────────
const char* WIFI_SSID     = "YOUR_WIFI_SSID";
const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD";

// ─── MQTT broker ─────────────────────────────────────────────────────────────
const char* MQTT_BROKER   = "broker.hivemq.com";
const int   MQTT_PORT     = 1883;
const char* MQTT_CLIENT_ID = "esp32-health-monitor";

// ─── Topics ──────────────────────────────────────────────────────────────────
const char* TOPIC_DATA   = "health/data";

// ─── Publish interval (ms) ───────────────────────────────────────────────────
const unsigned long PUBLISH_INTERVAL_MS = 2000;

// ─── Global objects ──────────────────────────────────────────────────────────
WiFiClient   wifiClient;
PubSubClient mqttClient(wifiClient);

unsigned long lastPublishTime = 0;

// ─────────────────────────────────────────────────────────────────────────────
// Connect to WiFi
// ─────────────────────────────────────────────────────────────────────────────
void connectWiFi() {
  Serial.print("[WiFi] Connecting to ");
  Serial.print(WIFI_SSID);

  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);

  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }

  Serial.println();
  Serial.print("[WiFi] Connected – IP: ");
  Serial.println(WiFi.localIP());
}

// ─────────────────────────────────────────────────────────────────────────────
// (Re)connect to MQTT broker
// ─────────────────────────────────────────────────────────────────────────────
void reconnectMQTT() {
  while (!mqttClient.connected()) {
    Serial.print("[MQTT] Attempting connection to ");
    Serial.print(MQTT_BROKER);
    Serial.print(" … ");

    if (mqttClient.connect(MQTT_CLIENT_ID)) {
      Serial.println("connected.");
    } else {
      Serial.print("failed (rc=");
      Serial.print(mqttClient.state());
      Serial.println("). Retrying in 5 s.");
      delay(5000);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Read sensor data
//
// Replace these stub functions with real sensor reads when hardware is attached.
// ─────────────────────────────────────────────────────────────────────────────
float readBPM() {
  // TODO: replace with MAX30102 library call, e.g. particleSensor.getBeatsPerMinute()
  return 60.0f + (float)(random(0, 80));   // 60–140 bpm simulation
}

float readTemperature() {
  // TODO: replace with DHT/DS18B20 library call
  return 36.0f + (float)(random(0, 40)) / 10.0f;  // 36.0–40.0 °C simulation
}

float readAccelX() {
  // TODO: replace with MPU6050 library call
  return (float)(random(-200, 200)) / 100.0f;
}

float readAccelY() {
  return (float)(random(-200, 200)) / 100.0f;
}

float readAccelZ() {
  return (float)(random(80, 120)) / 100.0f;  // ~1 g in vertical axis
}

// ─────────────────────────────────────────────────────────────────────────────
// Build and publish JSON payload
// ─────────────────────────────────────────────────────────────────────────────
void publishData() {
  // Gather readings
  float bpm  = readBPM();
  float temp = readTemperature();
  float ax   = readAccelX();
  float ay   = readAccelY();
  float az   = readAccelZ();

  // Serialise to JSON
  StaticJsonDocument<128> doc;
  doc["bpm"]  = bpm;
  doc["temp"] = temp;
  doc["ax"]   = ax;
  doc["ay"]   = ay;
  doc["az"]   = az;

  char payload[128];
  serializeJson(doc, payload);

  // Publish
  if (mqttClient.publish(TOPIC_DATA, payload)) {
    Serial.print("[MQTT] Published → ");
    Serial.println(payload);
  } else {
    Serial.println("[MQTT] Publish failed.");
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Arduino entry points
// ─────────────────────────────────────────────────────────────────────────────
void setup() {
  Serial.begin(115200);
  delay(500);

  Serial.println("=== IoT Health Monitor – ESP32 ===");

  connectWiFi();

  mqttClient.setServer(MQTT_BROKER, MQTT_PORT);
  mqttClient.setKeepAlive(60);
}

void loop() {
  // Maintain WiFi connection
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("[WiFi] Connection lost. Reconnecting …");
    connectWiFi();
  }

  // Maintain MQTT connection
  if (!mqttClient.connected()) {
    reconnectMQTT();
  }
  mqttClient.loop();

  // Publish at fixed interval
  unsigned long now = millis();
  if (now - lastPublishTime >= PUBLISH_INTERVAL_MS) {
    lastPublishTime = now;
    publishData();
  }
}
