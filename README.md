# 🫀 IoT Health Monitoring System

A real-time, end-to-end health monitoring platform built on **ESP32 → MQTT → Python AI backend → Flutter mobile app**.

![Architecture](docs/architecture.md)

---

## 📐 Architecture

```
ESP32 (sensors)
    │  publishes JSON every 2 s
    │  topic: health/data
    ▼
HiveMQ Public Broker (broker.hivemq.com:1883)
    │  forwards to Python backend
    ▼
Python Backend (AI classification)
    │  publishes result
    │  topic: health/result
    ▼
Flutter Mobile App (real-time dashboard)
```

Full ASCII architecture diagram → [`docs/architecture.md`](docs/architecture.md)

---

## 🛠 Tech Stack

| Layer       | Technology                     |
|-------------|-------------------------------- |
| Firmware    | ESP32 · Arduino IDE · PubSubClient · ArduinoJson |
| Broker      | HiveMQ Public MQTT (free, no auth) |
| Backend     | Python 3.11 · paho-mqtt        |
| AI/ML       | Rule-based classifier (`model.py`) |
| Mobile      | Flutter 3 · mqtt_client · provider |
| CI/CD       | GitHub Actions                 |

---

## 📁 Repository Structure

```
.
├── esp32/
│   └── health_monitor.ino        # Arduino sketch for ESP32
├── backend/
│   ├── app.py                    # MQTT subscriber + publisher
│   ├── model.py                  # Health classification logic
│   └── requirements.txt
├── frontend/
│   ├── lib/
│   │   ├── main.dart             # App entry-point
│   │   ├── health_provider.dart  # State management
│   │   ├── mqtt_service.dart     # MQTT client wrapper
│   │   └── home_screen.dart      # UI
│   └── pubspec.yaml
├── docs/
│   └── architecture.md
├── .github/
│   └── workflows/
│       ├── backend-ci.yml
│       └── flutter-ci.yml
├── .gitignore
└── README.md
```

---

## 📡 MQTT Topics

| Topic           | Direction          | Payload example |
|-----------------|--------------------|-----------------|
| `health/data`   | ESP32 → Backend    | `{"bpm":72,"temp":36.5,"ax":0.1,"ay":0.0,"az":0.98}` |
| `health/result` | Backend → Flutter  | `{"status":"NORMAL","bpm":72,"temp":36.5}` |

### Health Status Values

| Value             | Condition              | UI Color |
|-------------------|------------------------|----------|
| `NORMAL`          | All readings normal    | 🟢 Green |
| `HIGH_HEART_RATE` | BPM > 120              | 🟡 Yellow|
| `FEVER`           | Temperature > 38 °C    | 🔴 Red   |

---

## ⚡ Quick Start

### 1 — ESP32 Firmware

1. Open `esp32/health_monitor.ino` in Arduino IDE.
2. Install libraries via Library Manager:
   - **PubSubClient** (Nick O'Leary)
   - **ArduinoJson** (Benoit Blanchon)
3. Set your WiFi credentials:
   ```cpp
   const char* WIFI_SSID     = "YOUR_WIFI_SSID";
   const char* WIFI_PASSWORD = "YOUR_WIFI_PASSWORD";
   ```
4. Flash to your ESP32.

### 2 — Python Backend

```bash
cd backend
python -m venv .venv
source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt
python app.py
```

### 3 — Flutter App

```bash
cd frontend
flutter pub get
flutter run
```

> **Note:** The app works on Android, iOS, and Web. For mobile, ensure your device has internet access to reach the public MQTT broker.

---

## 🧪 Running Tests

### Backend (model unit test)

```bash
cd backend
python -c "
from model import classify
assert classify(70, 36.5) == 'NORMAL'
assert classify(70, 38.5) == 'FEVER'
assert classify(130, 36.5) == 'HIGH_HEART_RATE'
print('All tests passed ✓')
"
```

### Flutter

```bash
cd frontend
flutter test
```

---

## 🔄 CI/CD Pipelines

| Workflow           | Trigger                    | Steps |
|--------------------|----------------------------|-------|
| `backend-ci.yml`   | Push / PR to `backend/**`  | Install Python → Install deps → Smoke test |
| `flutter-ci.yml`   | Push / PR to `frontend/**` | Install Flutter → `pub get` → `flutter analyze` → `flutter test` |

---

## 📄 License

MIT — feel free to use, modify and distribute.