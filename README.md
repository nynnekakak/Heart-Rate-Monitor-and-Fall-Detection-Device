# IoT Health Monitoring System

A real-time IoT system that collects health data from ESP32 sensors and visualizes it in a Flutter app.

## Architecture

ESP32 sensors -> MQTT broker -> Flutter app

## Tech Stack

- Embedded: ESP32 (Arduino)
- Communication: MQTT
- Frontend: Flutter

## Branch Model

- `main`: integration/release branch for firmware and the Flutter app
- `iot`: firmware development branch
- `frontend`: Flutter app development branch

Recommended workflow:

1. Develop firmware changes in `health/` and app changes in `frontend/`.
2. Open a PR to `main` when ready.
3. Resolve conflicts, verify the affected project, then merge.

## Repository Structure

- `health/`: ESP32 firmware and sensor/MQTT logic
- `frontend/`: Flutter application
- `IOT_WORKFLOW.md`: firmware branch workflow and branch-scope pipeline notes
- `FRONTEND_WORKFLOW.md`: frontend branch workflow notes
- `.github/workflows/iot-branch-scope.yml`: validates that `iot` branch changes stay under `health/`

## Local Setup

### Firmware

Open `health/health.ino` in Arduino IDE or your ESP32 toolchain, configure the board and required libraries, then upload to the device.

### Frontend

```bash
cd frontend
flutter pub get
flutter analyze --no-pub
flutter run
```

## Notes

- The Flutter app receives live data from MQTT.
- Keep MQTT topic/payload changes documented when updating both `health/` and `frontend/`.
