# System Architecture

## Overview

```
┌──────────────────────────────────────────────────────────────────────────────┐
│                         IoT Health Monitoring System                          │
└──────────────────────────────────────────────────────────────────────────────┘

  ┌─────────────┐       MQTT publish        ┌──────────────────────────────┐
  │   ESP32     │   "health/data" (JSON)    │     Python Backend           │
  │  Sensor Node│ ─────────────────────────▶│  app.py  +  model.py         │
  │             │                           │                              │
  │ • BPM       │                           │  1. Subscribe "health/data"  │
  │ • Temp °C   │                           │  2. Classify reading:        │
  │ • Accel XYZ │                           │     temp > 38  → FEVER       │
  └─────────────┘                           │     bpm  > 120 → HIGH_HR     │
         │                                  │     else       → NORMAL      │
         │                                  │  3. Publish "health/result"  │
         │                                  └──────────────┬───────────────┘
         │                                                 │ MQTT publish
         │                                                 │ "health/result" (JSON)
         ▼                                                 ▼
  ┌──────────────────────────────────────────────────────────┐
  │                   HiveMQ Public Broker                    │
  │            broker.hivemq.com : 1883                       │
  └──────────────────────────────────────────────────────────┘
                                                             │
                                                             │ MQTT subscribe
                                                             │ "health/result"
                                                             ▼
                                              ┌──────────────────────────┐
                                              │  Flutter Mobile App      │
                                              │                          │
                                              │ • Real-time status card  │
                                              │ • Color indicator        │
                                              │   🟢 NORMAL              │
                                              │   🟡 HIGH_HEART_RATE     │
                                              │   🔴 FEVER               │
                                              │ • Live BPM / Temp values │
                                              └──────────────────────────┘
```

---

## Data Flow

```
ESP32 sensor reading
      │
      ▼
JSON payload ──► MQTT topic: health/data
      │
      ▼
Python backend receives message
      │
      ├─ temp > 38 °C ──► status = "FEVER"
      ├─ bpm  > 120   ──► status = "HIGH_HEART_RATE"
      └─ else          ──► status = "NORMAL"
      │
      ▼
JSON result ──► MQTT topic: health/result
      │
      ▼
Flutter app receives result ──► Updates UI in real-time
```

---

## MQTT Topics

| Topic           | Publisher      | Subscriber       | Payload                                     |
|-----------------|----------------|------------------|---------------------------------------------|
| `health/data`   | ESP32          | Python backend   | `{"bpm":72,"temp":36.5,"ax":0.1,"ay":0.0,"az":0.98}` |
| `health/result` | Python backend | Flutter app      | `{"status":"NORMAL","bpm":72,"temp":36.5}`  |

---

## Component Breakdown

### ESP32 (`esp32/health_monitor.ino`)
- Connects to WiFi and MQTT broker
- Reads sensor data every 2 seconds
- Serialises to JSON and publishes to `health/data`
- Implements auto-reconnect for both WiFi and MQTT

### Python Backend (`backend/`)
| File              | Responsibility                              |
|-------------------|---------------------------------------------|
| `app.py`          | MQTT client, message loop, I/O handling     |
| `model.py`        | Pure classification logic (easily testable) |
| `requirements.txt`| Pinned dependencies                         |

### Flutter App (`frontend/lib/`)
| File                | Responsibility                        |
|---------------------|---------------------------------------|
| `main.dart`         | App entry-point, Provider setup       |
| `health_provider.dart` | State management (ChangeNotifier)  |
| `mqtt_service.dart` | MQTT connection and message parsing   |
| `home_screen.dart`  | UI – status indicator, metric cards   |

---

## Deployment

```
Local / Dev
  └── Python backend   → python backend/app.py
  └── Flutter (web/mobile) → flutter run

Production
  └── Backend          → containerise with Docker, deploy to cloud VM / Fly.io
  └── ESP32            → flash firmware, connect to production WiFi
  └── Flutter          → build release APK / iOS archive
```
