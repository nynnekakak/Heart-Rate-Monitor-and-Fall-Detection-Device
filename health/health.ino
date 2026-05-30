#include <Arduino.h>
#include <WiFi.h>
#include <WiFiClientSecure.h>
#include <PubSubClient.h>
#include <Wire.h>

#include "MAX30105.h"
#include <ClosedCube_MAX30205.h>
#include <MPU6050_tockn.h>
#include <ArduinoJson.h>
#include <string>
#include <unordered_map>

#include "secrets.h"

#define SAMPLE_INTERVAL_MS 10
#define BASELINE_WINDOW 50
#define CB_SIZE 1200
#define JSON_BUF_SIZE 1024
#define BUZZER_PIN 19
#define BUZZER_CMD_MS 60000

std::unordered_map<std::string, std::string> wifiMap = WIFI_NETWORKS;

TwoWire I2C_MAX = TwoWire(1);
MAX30105 max30102;
ClosedCube_MAX30205 max30205;
MPU6050 mpu6050(Wire);
WiFiClientSecure espClient;
PubSubClient mqttClient(espClient);

struct Sample {
  uint32_t ir;
  uint32_t red;
  float ax;
  float ay;
  float az;
  float gx;
  float gy;
  float gz;
  float mag;
  float jerk;
  float theta;
  unsigned long ts;
};

Sample circBuf[CB_SIZE];
int writeIdx = 0;
int readIdx = 0;

float baselineG = 1.0f;
float baselineSumG = 0.0f;
int baselineCount = 0;
float prevMag = 1.0f;
float temperature = 36.5f;

bool buzzerOn = false;
unsigned long buzzerTimer = 0;
int buzzerDuration = 0;
unsigned long lastSample = 0;
unsigned long lastTempRead = 0;
unsigned long lastPublish = 0;
unsigned long lastLog = 0;

inline int cbCount() {
  return (writeIdx - readIdx + CB_SIZE) % CB_SIZE;
}

void cbPush(const Sample& s) {
  circBuf[writeIdx] = s;
  writeIdx = (writeIdx + 1) % CB_SIZE;

  if (writeIdx == readIdx) {
    readIdx = (readIdx + 1) % CB_SIZE;
  }
}

inline float calcTheta(float ax, float ay, float az) {
  float lateral = sqrtf(ax * ax + ay * ay);
  return degrees(atan2f(lateral, fabsf(az)));
}

void buzzerBip(int durationMs) {
  digitalWrite(BUZZER_PIN, HIGH);
  buzzerOn = true;
  buzzerTimer = millis();
  buzzerDuration = durationMs;
}

void buzzerUpdate() {
  if (buzzerOn && millis() - buzzerTimer > (unsigned long)buzzerDuration) {
    digitalWrite(BUZZER_PIN, LOW);
    buzzerOn = false;
  }
}

void updateBaseline(float totalG) {
  baselineSumG += totalG;
  baselineCount++;

  if (baselineCount >= BASELINE_WINDOW) {
    float avg = baselineSumG / baselineCount;
    baselineG = constrain(avg, 0.9f, 1.1f);
    baselineSumG = 0.0f;
    baselineCount = 0;
  }
}

void setupWiFi() {
  WiFi.mode(WIFI_STA);

  for (auto const& wifi : wifiMap) {
    const char* ssid = wifi.first.c_str();
    const char* pass = wifi.second.c_str();

    Serial.printf("\n[WIFI] Connecting: %s\n", ssid);
    WiFi.begin(ssid, pass);

    unsigned long start = millis();
    while (WiFi.status() != WL_CONNECTED && millis() - start < 10000) {
      delay(500);
      Serial.print(".");
    }

    if (WiFi.status() == WL_CONNECTED) {
      Serial.printf("\n[WIFI] Connected: %s\n", ssid);
      Serial.printf("[WIFI] IP: %s\n", WiFi.localIP().toString().c_str());
      return;
    }

    Serial.printf("\n[WIFI] Failed: %s\n", ssid);
  }

  Serial.println("\n[WIFI] No configured network is available");
}

void mqttCallback(char* topic, byte* payload, unsigned int length) {
  String message;
  for (unsigned int i = 0; i < length; i++) {
    message += (char)payload[i];
  }

  Serial.printf("[MQTT] %s => %s\n", topic, message.c_str());
  if (String(topic) == TOPIC_COMMAND && message == "buzzer_on") {
    buzzerBip(BUZZER_CMD_MS);
  }
}

void reconnectMQTT() {
  if (mqttClient.connected()) {
    return;
  }

  String clientId = "health-device-" + String((uint32_t)ESP.getEfuseMac(), HEX);
  Serial.printf("[MQTT] Connecting as %s...", clientId.c_str());

  if (mqttClient.connect(clientId.c_str(), MQTT_USER, MQTT_PASS)) {
    Serial.println(" OK");
    mqttClient.subscribe(TOPIC_COMMAND);
  } else {
    Serial.printf(" FAIL (%d). Retry later.\n", mqttClient.state());
    delay(3000);
  }
}

void readTemperature() {
  if (millis() - lastTempRead < 1000) {
    return;
  }

  float t = max30205.readTemperature();
  if (!isnan(t) && t > 20 && t < 45) {
    temperature = 0.5f * temperature + 0.5f * t;
  }
  lastTempRead = millis();
}

void sampleSensors() {
  if (millis() - lastSample < SAMPLE_INTERVAL_MS) {
    return;
  }

  unsigned long now = millis();
  lastSample = now;

  mpu6050.update();
  max30102.check();

  Sample s;
  s.ts = now;

  if (max30102.available()) {
    s.ir = max30102.getFIFOIR();
    s.red = max30102.getFIFORed();
    max30102.nextSample();
  } else {
    s.ir = 0;
    s.red = 0;
  }

  s.ax = mpu6050.getAccX();
  s.ay = mpu6050.getAccY();
  s.az = mpu6050.getAccZ();
  s.gx = mpu6050.getGyroX();
  s.gy = mpu6050.getGyroY();
  s.gz = mpu6050.getGyroZ();
  s.mag = sqrtf(s.ax * s.ax + s.ay * s.ay + s.az * s.az);
  s.jerk = fabsf(s.mag - prevMag) / (SAMPLE_INTERVAL_MS / 1000.0f);
  s.theta = calcTheta(s.ax, s.ay, s.az);
  prevMag = s.mag;

  cbPush(s);
  updateBaseline(s.mag);
}

void publishLatestSample() {
  if (!mqttClient.connected() || cbCount() == 0 || millis() - lastPublish < 1000) {
    return;
  }

  lastPublish = millis();
  const Sample& s = circBuf[(writeIdx - 1 + CB_SIZE) % CB_SIZE];

  StaticJsonDocument<JSON_BUF_SIZE> doc;
  doc["type"] = "sensor_sample";
  doc["ts"] = s.ts;
  doc["temp"] = temperature;
  doc["ir"] = s.ir;
  doc["red"] = s.red;
  doc["ax"] = s.ax;
  doc["ay"] = s.ay;
  doc["az"] = s.az;
  doc["g"] = s.mag;
  doc["theta"] = s.theta;

  char payload[JSON_BUF_SIZE];
  size_t size = serializeJson(doc, payload, sizeof(payload));
  mqttClient.publish(TOPIC_SENSOR, (uint8_t*)payload, size, false);
}

void setup() {
  Serial.begin(115200);
  delay(1000);

  pinMode(BUZZER_PIN, OUTPUT);
  digitalWrite(BUZZER_PIN, LOW);

  Wire.begin(21, 22);
  Wire.setClock(400000);
  I2C_MAX.begin(32, 33);
  I2C_MAX.setClock(400000);

  if (!max30102.begin(I2C_MAX, I2C_SPEED_FAST)) {
    Serial.println("[SETUP] MAX30102 failed");
  } else {
    max30102.setup(60, 4, 2, 100, 411, 4096);
    max30102.setPulseAmplitudeRed(0x24);
    max30102.setPulseAmplitudeIR(0x24);
    Serial.println("[SETUP] MAX30102 ready");
  }

  max30205.begin(0x48);
  Serial.println("[SETUP] MAX30205 ready");

  mpu6050.begin();
  mpu6050.setGyroOffsets(0.00, 0.00, 0.00);
  Serial.println("[SETUP] MPU6050 ready");

  setupWiFi();
  espClient.setInsecure();
  mqttClient.setServer(MQTT_SERVER, MQTT_PORT);
  mqttClient.setCallback(mqttCallback);
  mqttClient.setBufferSize(20000);
  mqttClient.setKeepAlive(30);
  mqttClient.setSocketTimeout(10);

  lastSample = millis();
}

void loop() {
  if (WiFi.status() != WL_CONNECTED) {
    setupWiFi();
  }
  if (!mqttClient.connected()) {
    reconnectMQTT();
  }

  mqttClient.loop();
  buzzerUpdate();
  readTemperature();
  sampleSensors();
  publishLatestSample();

  if (millis() - lastLog >= 2000) {
    lastLog = millis();
    const Sample& s = circBuf[(writeIdx - 1 + CB_SIZE) % CB_SIZE];
    Serial.printf(
      "[STATUS] WiFi=%s MQTT=%s G=%.3fg theta=%.1f temp=%.1fC\n",
      WiFi.status() == WL_CONNECTED ? "OK" : "NO",
      mqttClient.connected() ? "OK" : "NO",
      s.mag,
      s.theta,
      temperature
    );
  }
}
