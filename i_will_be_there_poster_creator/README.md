# I Will Be There — Poster Creator

This repository contains a minimal full-stack MVP for a poster creator app:

- Frontend: Flutter (web + mobile) located in `frontend/`
- Backend: Node.js + Express located in `backend/`

Main features implemented in MVP:
- Poster canvas editor with draggable, resizable, rotatable text and images (`frontend/lib/screens/editor_screen.dart`).
- Export canvas to PNG bytes (example-only, upload/save to backend is stubbed).
- Backend endpoints for register/login (JWT), create events, fetch event by id, and upload file (`backend/routes`).

See `frontend/README.md` and `backend/README.md` for per-part instructions.
