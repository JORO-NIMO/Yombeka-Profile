# Backend — I Will Be There Poster Creator

This backend provides simple endpoints for authentication, events storage, and file uploads.

Requirements:
- Node.js 18+ and npm
- PostgreSQL (optional for quick testing: you can use SQLite or a local Postgres)

Setup:

1. Install dependencies

```powershell
cd backend
npm install
```

2. Set environment variables (create a `.env` file)

```
PORT=4000
DATABASE_URL=postgres://postgres:postgres@localhost:5432/posters_db
JWT_SECRET=replace_this
```

3. Initialize DB schema (using psql)

```powershell
psql $env:DATABASE_URL -f schema.sql
```

4. Run server

```powershell
npm run dev
```

Endpoints:
- POST /register
- POST /login
- POST /events (protected, create event with `poster_data` JSON)
- GET /events/:id (public)
- POST /events/upload (multipart form upload, returns `/uploads/filename`)
