# Frontend — I Will Be There Poster Creator (Flutter)

This Flutter project is configured for web + mobile. It contains a minimal poster editor demonstrating draggable, resizable, and rotatable text and images.

Quick run (Flutter must be installed):

```powershell
cd frontend
flutter pub get
flutter run -d chrome   # for web
flutter run -d emulator # or a connected device
```

Notes:
- The editor is at `lib/screens/editor_screen.dart` and demonstrates serialization of poster objects to JSON and export to PNG.
- The API client is in `lib/services/api_service.dart` for connecting to the backend at `http://localhost:4000` by default.
I Will Be There - Poster Creator (Frontend)

This is a minimal Flutter frontend scaffold for the "I Will Be There Poster Creator" MVP.

Quick run (assumes Flutter SDK installed):

1. cd frontend
2. flutter pub get
3. flutter run -d chrome   # for web
   or
   flutter run -d <device> # for mobile

Notes:
- The app uses a local backend at http://localhost:4000 by default. Update `ApiService` baseUrl if needed.
- Add a real image at `assets/sample_logo.png` if you want a proper logo.
- The editor shows draggable/resizable/rotatable text and a sample image.
- Export/Save will produce PNG bytes; implement upload to backend in `EditorScreen`.
