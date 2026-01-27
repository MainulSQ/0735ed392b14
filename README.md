# Optimizely Take-Home Assignment

A full-stack IoT device monitoring solution featuring a Node.js backend API and Flutter mobile application with native platform integration.

**Author:** Mainul Islam 
**Submission Date:** 01/28/2026 
**Platform Implemented:** Android (Kotlin)

---

## 📋 Overview

This project implements a complete system for monitoring device vital statistics (thermal state, battery level, memory usage) with:
- REST API backend for data ingestion and analytics
- Flutter mobile app with native Android integration
- Real-time sensor data collection via MethodChannels
- Persistent data storage with SQLite
- Offline queue with automatic sync
- Comprehensive unit test coverage

---

## 🏗️ Repository Structure
```
.
├── backend/                    # Node.js + Express backend
│   ├── src/
│   │   ├── routes/            # API endpoints
│   │   ├── validators/        # Zod validation schemas
│   │   ├── services/          # Business logic (analytics)
│   │   └── db/                # SQLite database setup
│   ├── tests/                 # Unit & integration tests
│   └── data/                  # SQLite database file
├── flutter_app/               # Flutter application
│   ├── lib/
│   │   ├── core/              # Core utilities & network
│   │   └── features/          # Feature modules (Clean Architecture)
│   ├── android/               # Native Android code (MethodChannels)
│   └── test/                  # Unit tests
├── AI.md                      # AI collaboration log
├── DECISIONS.md               # Design decisions & ambiguity handling
├── OFFLINE_SYNC.md           # Offline queue documentation
└── README.md                  # This file
```

---

## 🚀 Quick Start

### Prerequisites

**Backend:**
- Node.js 18+ (recommended)
- npm

**Flutter App:**
- Flutter SDK 3.0+
- Android Studio
- Android SDK (API 29+)
- Physical Android device or emulator

### Installation & Setup

**1. Backend Setup:**
```bash
cd backend
npm ci
npm run dev
```

Backend starts at: `http://localhost:3000`

**2. Flutter Setup:**
```bash
cd flutter_app
flutter pub get
flutter run
```

---

## 📡 API Documentation

### Base URL
```
http://localhost:3000
```

### Endpoints

#### 1. Health Check
```http
GET /health
```

**Response:**
```json
{ "ok": true }
```

**Example:**
```bash
curl http://localhost:3000/health
```

---

#### 2. Ingest Device Vitals
```http
POST /api/vitals
```

**Request Body:**
```json
{
  "device_id": "string",
  "timestamp": "ISO8601 datetime",
  "thermal_value": 0-3,
  "battery_level": 0-100,
  "memory_usage": 0-100
}
```

**Validation Rules:**
- `device_id`: Required, non-empty string
- `timestamp`: Required, ISO8601 format, not more than 2 minutes in future
- `thermal_value`: Required, integer 0-3
- `battery_level`: Required, integer 0-100
- `memory_usage`: Required, number 0-100

**Success Response:**
```json
{ "ok": true }
```

**Error Response:**
```json
{
  "ok": false,
  "error": "thermal_value must be between 0 and 3"
}
```

**Example:**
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

---

#### 3. Get Historical Vitals
```http
GET /api/vitals
```

**Query Parameters:**
- `device_id` (optional): Filter by device ID
- `limit` (optional): Max records to return (default: 100, max: 1000)

**Response:**
```json
{
  "ok": true,
  "items": [
    {
      "id": 1,
      "device_id": "dev-1",
      "timestamp": "2026-01-23T11:55:29.000Z",
      "thermal_value": 1,
      "battery_level": 77,
      "memory_usage": 63.5
    }
  ]
}
```

**Empty Response:**
```json
{
  "ok": true,
  "items": []
}
```

**Example:**
```bash
curl "http://localhost:3000/api/vitals?device_id=dev-1&limit=5"
```

---

#### 4. Analytics (Rolling Averages)
```http
GET /api/vitals/analytics
```

**Query Parameters:**
- `device_id` (required): Device to analyze
- `window` (optional): Number of recent records (default: 10, max: 100)

**Response:**
```json
{
  "ok": true,
  "device_id": "dev-1",
  "window": 10,
  "count_used": 10,
  "rolling_avg": {
    "thermal_value": 1.5,
    "battery_level": 75.3,
    "memory_usage": 58.7
  },
  "latest": {
    "thermal_value": 2,
    "battery_level": 70,
    "memory_usage": 65.0
  },
  "min": {
    "thermal_value": 0,
    "battery_level": 50,
    "memory_usage": 30.5
  },
  "max": {
    "thermal_value": 3,
    "battery_level": 95,
    "memory_usage": 85.2
  }
}
```

**No Data Response:**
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

**Example:**
```bash
curl "http://localhost:3000/api/vitals/analytics?device_id=dev-1&window=10"
```

---

## 📱 Flutter Application

### Architecture

**Clean Architecture** with three layers:
- **Presentation Layer:** UI, Cubits (state management)
- **Domain Layer:** Entities, Repository interfaces, Use cases
- **Data Layer:** Models, Repository implementations, Data sources

**State Management:** flutter_bloc (Cubit pattern)

**Key Features:**
- Real-time sensor data collection via native MethodChannels
- Automatic offline queue with sync
- Error handling with user-friendly messages
- Material Design UI

### Native Platform Integration (Android)

**Platform:** Android (Kotlin)  
**Minimum SDK:** API 29 (Android 10)

**Implemented Sensors:**
1. **Thermal State** - `PowerManager.getCurrentThermalStatus()`
   - Maps: NONE=0, LIGHT=1, MODERATE=2, SEVERE+=3
2. **Battery Level** - `BatteryManager.BATTERY_PROPERTY_CAPACITY`
   - Returns: 0-100 percentage
3. **Memory Usage** - `ActivityManager.MemoryInfo`
   - Calculates: (used/total) * 100

**MethodChannel Implementation:**
- Channel: `com.example.vitals/native`
- Methods: `getThermalState`, `getBatteryLevel`, `getMemoryUsage`
- Location: `android/app/src/main/kotlin/.../MainActivity.kt`

**Error Handling:**
- Returns sensible defaults for unsupported APIs
- Graceful degradation on older Android versions
- Platform exceptions caught and displayed to user

### Screens

**1. Dashboard Screen:**
- Real-time display of all sensor readings
- Visual indicators (color-coded thermal, battery gauge, memory chart)
- "Log Status" button to submit to backend
- "Refresh" button to update readings
- Success/error feedback (SnackBar)

**2. History Screen:**
- List of past 100 vital logs
- Pull-to-refresh functionality
- Filter by device ID
- Displays timestamp, device ID, and all metrics

**3. Analytics Screen:**
- Rolling average charts
- Min/max values
- Trend visualization
- Configurable time window

### Running the App

**Prerequisites:**
1. Start the backend server (see Backend section)
2. Ensure Android device/emulator is connected
3. Update base URL if needed (default: `http://10.0.2.2:3000` for emulator)

**Commands:**
```bash
cd flutter_app

# Install dependencies
flutter pub get

# Run on connected device
flutter run

# Build APK
flutter build apk
```

**Configuration:**
- Base URL: `lib/core/network/api_client.dart`
- Change `http://10.0.2.2:3000` to your backend URL if not using emulator

---

## 🧪 Testing

### Backend Tests

**Test Coverage:**
- ✅ Validation logic (Zod schemas)
- ✅ Rolling average calculations
- ✅ Data validation (thermal, battery, memory ranges)
- ✅ Future timestamp rejection
- ✅ Missing field rejection
- ✅ API endpoint integration tests

**Running Tests:**
```bash
cd backend

# Run all tests
npm test

# Run with coverage
npm run test:coverage

# Watch mode
npm run test:watch
```

**Coverage Report:**
```
----------------------|---------|----------|---------|---------|
File                  | % Stmts | % Branch | % Funcs | % Lines |
----------------------|---------|----------|---------|---------|
vitalsValidator.js    |   94.73 |       75 |     100 |   94.73 |
analyticsService.js   |   95.83 |    66.66 |     100 |     100 |
vitalsRoutes.js       |   76.47 |       55 |     100 |   76.47 |
----------------------|---------|----------|---------|---------|
```

**Total:** 26 tests passing

**HTML Report:** `backend/coverage/index.html`

---

### Flutter Tests

**Test Coverage:**
- ✅ Model layer (toJson/fromJson)
- ✅ Repository layer (business logic)
- ✅ Data source layer (API calls)
- ✅ Cubit layer (state management)
- ❌ Widget/UI tests (intentionally not included)

**Running Tests:**
```bash
cd flutter_app

# Generate mocks (first time only)
dart run build_runner build --delete-conflicting-outputs

# Run all tests
flutter test

# Generate coverage
flutter test --coverage
```

**View Coverage:**

*Option 1 - VS Code:*
```bash
# Install "Coverage Gutters" extension
code coverage/lcov.info
```

*Option 2 - HTML Report (requires lcov):*
```bash
genhtml coverage/lcov.info -o coverage/html
# Open coverage/html/index.html in browser
```

*Option 3 - Online Viewer:*
```bash
# Upload coverage/lcov.info to https://lcov-viewer.netlify.app/
```

**Coverage Summary:**
```
File                              Coverage  Status
vital_model.dart                 100%      ✅
device_vitals_model.dart         100%      ✅
vitals_repository_impl.dart      93.75%    ✅
vitals_history_cubit.dart        100%      ✅
vitals_remote_datasource.dart    73.9%     ✅
```

**Total:** 33 tests passing

---

## 🏛️ Backend Architecture

### Design Decisions

**Tech Stack:**
- **Runtime:** Node.js (JavaScript/CommonJS)
- **Framework:** Express.js
- **Database:** SQLite (better-sqlite3)
- **Validation:** Zod
- **Testing:** Jest + Supertest

**Why SQLite?**
- Zero configuration, file-based database
- Perfect for embedded/local applications
- ACID compliant with transactions
- No external dependencies
- Easy to backup (single file)
- Sufficient for assignment scope

**Architecture Principles:**
- **Separation of Concerns:** Routes, validators, services, database access separated
- **Pure Business Logic:** Analytics service has no I/O dependencies
- **Prepared Statements:** SQL injection protection
- **Validation at Edge:** Zod validates all inputs before processing
- **Consistent API:** All responses follow `{ok, ...}` pattern

**Data Validation:**
- Schema-based validation with Zod
- Strict type checking (thermal: 0-3, battery: 0-100, memory: 0-100)
- Timestamp validation (ISO8601 format, not >2min future)
- Required field checking
- No auto-correction of invalid data (reject explicitly)

**Database Schema:**
```sql
CREATE TABLE vitals (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    device_id TEXT NOT NULL,
    timestamp TEXT NOT NULL,
    thermal_value INTEGER NOT NULL,
    battery_level INTEGER NOT NULL,
    memory_usage REAL NOT NULL
);

CREATE INDEX idx_device_timestamp ON vitals(device_id, timestamp DESC);
```

---

## 🎨 Flutter Architecture

### Clean Architecture Implementation

**Layer Separation:**
```
Presentation → Domain ← Data
    ↓           ↓        ↓
   UI      Interfaces  Implementation
```

**Domain Layer (Business Rules):**
- Entities: Pure data objects (VitalEntity)
- Repository Interfaces: Contracts for data access
- Use Cases: Single-responsibility business operations

**Data Layer (Implementation):**
- Models: JSON serialization (API format)
- Repository Implementations: Bridge domain ↔ data
- Data Sources: Remote (API) and Local (SQLite)

**Presentation Layer (UI):**
- Cubits: State management
- Pages: Screen widgets
- Widgets: Reusable UI components

**Benefits:**
- ✅ Testable (mock dependencies)
- ✅ Maintainable (clear boundaries)
- ✅ Scalable (easy to add features)
- ✅ Platform-independent business logic

### State Management (Cubit)

**Why Cubit over Bloc?**
- Simpler API (methods instead of events)
- Less boilerplate
- Still reactive and testable
- Sufficient for this app's complexity

**Cubit Structure:**
```dart
VitalsCubit {
  submitVitals() → [Loading, Success|Error]
  loadHistory() → [Loading, Loaded|Error]
  refreshData() → [Loading, Loaded|Error]
}
```

---

## 📂 Offline Queue & Sync

**Feature:** Save vitals locally when API is unreachable, sync when online.

**Implementation:**
- Local storage: SQLite (via sqflite package)
- Queue table: `pending_vitals`
- Auto-retry: On app resume and manual trigger
- Conflict resolution: Last-write-wins

**See:** `OFFLINE_SYNC.md` for full design and testing steps.

---

## 🛠️ Error Handling

### Backend
- **Validation Errors:** 400 with detailed message
- **Missing Device:** 404 with clear error
- **Server Errors:** 500 with generic message (no stack traces exposed)
- **Database Errors:** Caught and logged

### Flutter
- **Network Errors:** SnackBar with "Check your connection"
- **Timeout:** SnackBar with "Request timed out, retrying..."
- **Platform Errors:** Dialog with sensor unavailability message
- **Validation Errors:** Inline error messages on forms

**Graceful Degradation:**
- Empty states with helpful messages
- Offline mode with queue indicator
- Fallback values for unavailable sensors

---

## 📝 Design Decisions & Ambiguity Handling

See `DECISIONS.md` for comprehensive documentation of:
- Identified ambiguities in requirements
- Options considered for each decision
- Final decisions with reasoning
- Trade-offs accepted
- Assumptions made
- Questions for product manager

**Example Topics:**
- Analytics endpoint response format
- Sensor failure handling
- Timestamp tolerance values
- Offline queue behavior
- Platform prioritization (Android vs iOS)

---

## 🤖 AI Collaboration

See `AI.md` for detailed documentation of AI-assisted development:
- Specific prompts used (verbatim)
- Tasks where AI accelerated development
- Examples where AI output was incorrect
- Line-by-line explanation of AI-generated code
- Lessons learned about AI collaboration

**AI Tools Used:**
- Claude (Anthropic) for architecture decisions
- GitHub Copilot for code completion
- ChatGPT for debugging assistance

---

## ✅ Assignment Requirements Checklist

### Core Requirements
- ✅ Backend API with persistent storage (SQLite)
- ✅ Data validation (thermal, battery, memory, timestamp)
- ✅ Rolling average analytics
- ✅ Flutter app with clean UI
- ✅ Native MethodChannel implementation (Android)
- ✅ State management (Cubit)
- ✅ Error handling (API down, sensor unavailable)
- ✅ Unit tests (backend validation + analytics)
- ✅ Unit tests (Flutter repository/service layer)
- ✅ README.md with setup instructions
- ✅ DECISIONS.md with ambiguity handling
- ✅ AI.md with collaboration log

### Bonus Features (Implemented)
- ✅ Offline Support with local queue + sync
- ⚠️ Both Platforms (Android only - no macOS for iOS)
- ⚠️ Auto-Logging (not implemented)
- ⚠️ Advanced UI Charts (basic visualization only)

### Platform Implementation
- ✅ **Android:** Fully implemented with Kotlin MethodChannels
- ❌ **iOS:** Not implemented (requires macOS/Xcode)

**Rationale:** Assignment requires "at least ONE platform" - Android chosen as it can be developed and tested on Windows.

---

## 🚀 Deployment Considerations

**Backend:**
- Recommended platforms: Railway, Fly.io, Render
- Environment variables: `PORT`, `NODE_ENV`
- Database: SQLite file in persistent volume
- No additional dependencies needed

**Flutter App:**
- Build release APK: `flutter build apk --release`
- Minimum Android version: API 29 (Android 10)
- Update base URL for production backend
- Consider Play Store deployment guidelines

---

## 📚 Additional Documentation

- `DECISIONS.md` - Design decisions and ambiguity handling
- `AI.md` - AI collaboration story and learnings
- `OFFLINE_SYNC.md` - Offline queue implementation details

---

## 🐛 Known Issues & Limitations

1. **iOS Not Implemented:** Requires macOS/Xcode environment
2. **Thermal Sensor:** Only available on API 29+ (Android 10+)
3. **Emulator Limitations:** Thermal readings may always return 0 on emulator
4. **Network Timeout:** Fixed at 5 seconds (not configurable via UI)
5. **Concurrent Writes:** SQLite has limited concurrency (acceptable for this use case)

---

## 🙏 Acknowledgments

This project was completed as part of the Optimizely SE1 take-home assignment. Special thanks to the Anthropic Claude AI for assistance with architecture decisions, code generation, and debugging throughout development.

---

## 📧 Contact

For questions or issues regarding this submission, please contact via the email address used for application.

**Repository Hash:** [First 12 chars of SHA256 hash of your email]

---

**Last Updated:** January 2026