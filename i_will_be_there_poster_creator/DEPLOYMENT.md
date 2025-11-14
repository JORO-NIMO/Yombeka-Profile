# Deployment guide — I Will Be There Poster Creator

This document explains how to containerize and run the backend and frontend locally and gives a quick path to deploy to cloud providers.

Summary of artifacts added:
- `backend/Dockerfile` — container for Node.js backend (includes Chromium deps for puppeteer)
- `frontend/Dockerfile` — serves `build/new` static files with nginx
- `docker-compose.yml` — run both services locally
- `.dockerignore` — ignore common build artifacts

Local quick start (Windows PowerShell):

1. Build and run with docker-compose

```powershell
docker compose build
docker compose up
```

- Backend will be available at http://localhost:4000
- Frontend will be available at http://localhost:8080

Notes and recommendations:
- The backend reads `process.env.PORT` and defaults to `4000`.
- Puppeteer is included as a dependency; the Dockerfile installs the minimal system packages needed by Chromium. If you have a different environment or need headless Chrome remote debugging, update the Dockerfile accordingly.
- If you prefer to deploy to Cloud Run, build images, push to a registry (Docker Hub / GitHub Container Registry / Google Container Registry) and deploy each service individually. For Cloud Run you may want to remove Puppeteer system packages to reduce image size if you don't use Puppeteer.

CI/CD (GitHub Actions) suggestion:
- Build images in GitHub Actions, push to a registry, and deploy to your target platform (e.g., Cloud Run, Render, Railway). Use `docker/build-push-action` and `google-github-actions/deploy-cloud-run` or provider-specific actions.

Environment and secrets:
- Store DB connection strings, Cloudinary keys, JWT secret, and other secrets in your deployment environment (Cloud Run secrets, Render env vars, etc.). Do NOT commit `.env` to the repo.

If you want, I can:
- Create GitHub Actions workflows for automated builds and deploys.
- Add a small healthcheck endpoint or readiness probe to the backend.
- Optimize the backend Dockerfile image size by using multi-stage builds.
