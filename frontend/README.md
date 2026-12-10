# BriefReady Frontend (Flutter Web)

## Local Development

Ensure the FastAPI backend is running on `http://127.0.0.1:8000`, then run:

```powershell
cd frontend
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

## Production Build

```powershell
flutter build web --release --dart-define=API_BASE_URL=https://YOUR-BACKEND-DOMAIN
```
