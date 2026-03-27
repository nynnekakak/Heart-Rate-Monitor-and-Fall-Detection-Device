# 🚑 IoT Health Monitoring System

A real-time IoT system that collects health data from ESP32 sensors, processes it using a Python AI backend, and visualizes results on a Flutter mobile app.

---

## 🧠 Architecture

ESP32 → MQTT → Python Backend (AI) → Flutter App

---

## ⚙️ Tech Stack

* Embedded: ESP32 (Arduino)
* Communication: MQTT
* Backend: Python (paho-mqtt, ML)
* Frontend: Flutter
* Broker: HiveMQ

---

## 🚀 Features

* Real-time sensor data streaming
* Heart rate & temperature monitoring
* AI-based anomaly detection
* Cross-platform mobile app (Android/iOS)
* MQTT-based lightweight communication

---

## 📦 Project Structure

* `esp32/` → Embedded code
* `backend/` → AI + MQTT processing
* `frontend/` → Flutter mobile app

---

## 🛠 Setup Instructions

### 1. Backend

```bash
cd backend
pip install -r requirements.txt
python app.py
```

### 2. Flutter

```bash
cd frontend
flutter pub get
flutter run
```

### 3. ESP32

* Open `esp32/main.ino` in Arduino IDE
* Upload to board

---

## 📡 MQTT Topics

* Publish: `health/data`
* Subscribe: `health/result`

---

## 🎯 Future Improvements

* Add database (MongoDB)
* Push notifications
* Advanced ML model
* Dashboard analytics

---

## 👨‍💻 Author

Your Name
