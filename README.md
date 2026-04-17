# IoT Health Monitoring System

A real-time IoT system that collects health data from ESP32 sensors, processes it in a Python backend, and visualizes results in a Flutter app.

## Architecture

ESP32 -> MQTT -> Python Backend (AI/Rule Logic) -> Flutter App

## Tech Stack

- Embedded: ESP32 (Arduino)
- Communication: MQTT
- Backend: Python 3.11
- Frontend: Flutter
- CI: GitHub Actions

## Branch Model

- `main`: integration/release branch (contains both backend and frontend)
- `backend`: backend-only development branch
- `frontend`: frontend-only development branch

Recommended workflow:

1. Develop features in `backend` or `frontend`.
2. Open PR to `main` when ready.
3. Resolve conflicts (if any), make sure CI passes, then merge.

## Repository Structure (main)

- `backend/`: backend service and model logic
- `frontend/`: Flutter application
- `.github/workflows/backend-ci.yml`: backend CI
- `.github/workflows/flutter-ci.yml`: frontend CI

## Local Setup

### Backend

```bash
cd backend
pip install -r requirements.txt
python -c "from model import classify; assert classify(70, 36.5) == 'NORMAL'; print('model.py OK')"
python app.py
```

### Frontend

```bash
cd frontend
flutter pub get
flutter analyze --no-pub
flutter run
```

## CI Workflows

- Backend CI triggers on changes under `backend/**` and `.github/workflows/backend-ci.yml`.
- Flutter CI triggers on changes under `frontend/**` and `.github/workflows/flutter-ci.yml`.

## Notes

- Keep API contract changes documented in PR descriptions.
- If backend payload changes, update frontend parsing in the same integration cycle.
