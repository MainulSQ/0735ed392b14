# Device Vitals Monitor 

This project demonstrates a full-stack implementation for collecting, storing and visualizing device vitals using:

- **Node.js + Express + SQLite** (Backend)
- **Flutter** with **Clean Architecture** (Frontend)
- **Native MethodChannel integration** (Android + iOS)
- **Offline queue + manual sync**
- **Unit tests**

---

## Project Structure

```
.
├── backend/
│   ├── src/
│   │   ├── routes/
│   │   ├── validators/
│   │   ├── services/
│   │   └── db/
│   ├── tests/
│   └── README.md
│
├── flutter_app/
│   ├── lib/
│   │   ├── core/
│   │   └── features/
│   │       └── vitals/
│   │           ├── presentation/
│   │           ├── domain/
│   │           └── data/
│   ├── test/
│   └── pubspec.yaml
│
├── DECISIONS.md
├── ai_log.md
└── OFFLINE_SYNC.md
```

---

## Backend

### Features

- **`POST /api/vitals`**
  - Validates input (thermal, battery, memory ranges)
  - Rejects future timestamps beyond allowed skew
  - Persists to SQLite

- **`GET /api/vitals`**
  - Fetches latest vitals by `device_id`
  - Default limit: 100 (capped)

- **`GET /api/vitals/analytics`**
  - Rolling averages
  - Min / max / latest values

### Run Backend

```bash
cd backend
npm install
npm test
npm run dev
```
If didn't run on first try, must use 
```bash
cd backend
npm ci
npm test
npm run dev
```
Backend runs on:

```
http://localhost:3000
```
---

## Flutter App

### Architecture

The Flutter app follows **Clean Architecture**:

- **Presentation**: UI + Cubits (state only)
- **Domain**: Entities, repositories (interfaces), use cases
- **Data**: Repository implementations, remote & local data sources

No platform logic or IO is placed in UI files.

---

## Backend URL Configuration (Important)

The Flutter app uses a **configurable API base URL**.

### Default behavior

- **Android Emulator**  
  Uses:
  ```
  http://10.0.2.2:3000
  ```
  _(Android emulator loopback to host machine)_

### Override for Physical Device

When running on a **real Android device**, pass your LAN IP:

```bash
flutter run --dart-define=API_BASE_URL=http://<YOUR_LAN_IP>:3000
```

**Example:**

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.0.100:3000
```

### Override for iOS Simulator

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

---

## Native Platform Integration (MethodChannel)

### Channel Contract

- **Channel name**: `device_vitals`
- **Method**: `getVitals`

Returns a single payload:

```json
{
  "device_id": "string",
  "thermal_value": 0-3,
  "battery_level": 0-100,
  "memory_usage": 0-100,
  "timestamp": "ISO8601 UTC"
}
```

### Platforms

- ✅ **Android**: `MainActivity.kt`
- ✅ **iOS**: `AppDelegate.swift`

No sensor plugins are used.

---

## Offline Save + Sync (Bonus)

When submitting vitals:

- If device is **offline** or POST fails:
  - The reading is saved locally in a JSON file (`pending_vitals.json`)
- Data **persists across app restarts**
- Sync is manual only via **Sync now**

Details are fully documented in:

```
OFFLINE_SYNC.md
```

---

## UI Features

### Dashboard

- Shows current vitals from native platform
- Visual indicators for:
  - Thermal state
  - Battery percentage
  - Memory usage
- Buttons:
  - **Log Status** (submit or queue)
  - **Refresh Data**
  - **Sync now** (offline queue)

### History

- Fetches backend vitals
- Shows rolling averages
- Handles empty, loading, and error states

---

## Testing

### Backend Tests

- Validation tests
- Analytics service tests
- API route tests (SQLite isolated)

**Run:**

```bash
npm test
```

### Flutter Tests

- Platform data source tests
- Repository logic tests
- Offline queue + sync tests

**Run:**

```bash
cd flutter_app
flutter test
```

---

## Design Decisions & AI Usage

- **DECISIONS.md**  
  Documents ambiguities, options considered, final decisions and trade-offs.

- **ai_log.md**  
  Records AI usage, prompts, and how AI-generated output was reviewed and refined.

---

## Submission Notes

- Repository name follows assignment rules
- Project runs without code edits
- Bonus features implemented:
  - Offline save + sync
  - Native Android + iOS MethodChannel

---
