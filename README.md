# Optimizely Take-Home Assignment

This repository contains the take-home assignment implementation for Optimizely.

- Backend API: Node.js + Express + SQLite (completed)
- Flutter App (Android): in `flutter_app/`

---

## Repository Structure
```
.
|-- backend/                # Node.js + Express backend
|-- flutter_app/            # Flutter app (Android)
|-- AI.md                   # AI usage and reasoning log
`-- README.md               # Project overview and run instructions
```

---

## Backend (Node.js + Express + SQLite)

### Prerequisites
- Node.js 18+ recommended (tested with Node.js 20.17.0)
- npm

### Install (Backend)
```bash
cd backend
npm ci   # clean, reproducible install from package-lock
```

### Run (Development)
```bash
npm run dev
```

Backend starts at:
```
http://localhost:3000
```

### Run Tests
```bash
npm test
```

### Common Issues
- **"Cannot find module …/node_modules/minimatch/minimatch.js"**  
  Your previous install is corrupted. Re-run a clean install:  
  ```bash
  cd backend
  npm ci
  npm run dev
  ```
- **EPERM or spawn errors from `nodemon` in restricted PowerShell**  
  Start without file watching:  
  ```bash
  cd backend
  npm start
  ```

---

## API Endpoints

### Health Check
```http
GET /health
```

Example:
```bash
curl http://localhost:3000/health
```

Response:
```json
{ "ok": true }
```

---

### Ingest Device Vitals
```http
POST /api/vitals
```

Example:
```bash
curl -X POST "http://localhost:3000/api/vitals" \
  -H "Content-Type: application/json" \
  -d '{
    "device_id": "dev-1",
    "timestamp": "2026-01-23T11:55:29Z",
    "thermal_value": 1,
    "battery_level": 77,
    "memory_usage": 63.5
  }'
```

Notes:
- Required fields and value ranges are validated.
- Future timestamps are rejected with a small tolerance.
- Data is stored in SQLite.

Success response:
```json
{ "ok": true }
```

---

### Get Latest Vitals
```http
GET /api/vitals
```

Example:
```bash
curl "http://localhost:3000/api/vitals?device_id=dev-1&limit=5"
```

Response:
```json
{
  "ok": true,
  "items": []
}
```

Notes:
- `device_id` and `limit` are optional.
- If no data exists, an empty array is returned with HTTP 200.

---

### Analytics (Rolling Averages)
```http
GET /api/vitals/analytics
```

Example:
```bash
curl "http://localhost:3000/api/vitals/analytics?device_id=dev-1&window=10"
```

Response:
```json
{
  "ok": true,
  "device_id": "dev-1",
  "window": 10,
  "count_used": 0,
  "rolling_avg": null,
  "latest": null,
  "min": null,
  "max": null
}
```

Notes:
- `device_id` is required.
- `window` defaults to 10 and is capped to prevent misuse.
- Handles edge cases such as empty datasets and partial windows.

---

## Flutter App (Android)

From the repository root:
```bash
cd flutter_app
flutter pub get
flutter run
```

## Offline Queue + Sync

See `OFFLINE_SYNC.md` for design, storage, and test steps.

---

## AI Usage

See `AI.md` for detailed documentation of AI-assisted development process, reasoning, and decision-making throughout this project.
