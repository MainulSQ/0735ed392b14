# AI Collaboration Log

This document explains how and why AI tools were used during development.

**AI was used as a reasoning, drafting and review aid to accelerate development.**  
**All architectural decisions, final implementations, debugging and verification were performed by me.**

AI suggestions were treated as initial drafts, not authoritative output.

---

## Representative AI Prompts (Verbatim)

Below are 3 representative prompts that illustrate how AI was used during development.
Additional prompts were used during iteration and debugging but are omitted for clarity.

---

**Prompt 1**:
"Generate an Express.js route for POST /api/vitals with input validation and SQLite persistence."

**Prompt 2**:
"Draft a Flutter MethodChannel implementation to retrieve Android thermal state, battery level, and memory usage."

**Prompt 3**:
"Review this rolling average calculation logic and identify edge cases for small datasets."


## How AI Was Used (High-Value Areas)

### 1. Debugging Express Route Registration

AI assistance was used to reason about an issue where:
- `POST /api/vitals` worked correctly
- `GET /api/vitals` returned a 404

AI helped validate Express routing concepts, including:
- Router mounting via `app.use("/api", router)`
- Independent registration of HTTP method handlers
- Verifying which routes are actually registered at runtime

To isolate the issue, I temporarily added a direct route in `app.js` to confirm:
- The Express app was functioning
- The `/api` base path was resolving correctly

This confirmed the issue was limited to router-level handler registration.  
After identifying the root cause, all temporary debug code was removed.

---

### 2. Validation Rules & Edge-Case Reasoning

AI was used to sanity-check validation scenarios, including:
- Required fields and type enforcement
- Valid ranges for thermal, battery and memory values
- Rejection of future timestamps with a small tolerance window

Final validation logic was implemented using **Zod**.  
Behavior was manually verified by sending valid and invalid requests and confirming appropriate 400 responses.

---

### 3. Analytics Design & Rolling Averages

AI was used to review assumptions around analytics, such as:
- Empty datasets
- Fewer logs than the requested rolling window
- Safe defaults and window caps

Based on this, analytics were implemented as pure business logic in a dedicated service, separate from routing and persistence.  
Results were verified via unit tests and API calls.

---

### 4. Android MethodChannel (Kotlin)

AI was used to draft the initial Android MethodChannel implementation and to explore platform APIs for:
- Battery level (`BatteryManager`)
- Thermal state mapping (`PowerManager`, API 29+)
- Memory usage (`ActivityManager`)
- UTC timestamp generation

I reviewed and modified the code to:
- Normalize values into backend-expected ranges
- Clamp out-of-range values
- Handle unsupported APIs safely
- Ensure payload consistency with Flutter and backend models

Behavior was verified on a physical Android device with debug logging.

---

### 5. iOS MethodChannel (Swift)

AI was used to draft the Swift implementation of the same MethodChannel contract.

I ensured:
- Payload keys match Android and Flutter expectations
- Thermal state mapping is normalized to the same 0–3 scale
- Error handling is consistent with Flutter expectations

The Flutter side remained unchanged.

---

### 6. Offline Queue + Manual Sync (Bonus)

AI was used to propose approaches for offline handling and sync.

Final implementation decisions were made by me:
- Failed submissions are persisted locally in a JSON file
- Stored in the application documents directory via `path_provider`
- FIFO ordering is preserved
- Manual "Sync now" uploads queued items and stops on first failure

This approach was chosen to avoid background execution complexity while ensuring no data loss.

Persistence across app restarts and sync behavior were manually verified.

---

### 7. Testing (Backend + Flutter)

AI was used to generate test scaffolding and suggest edge cases.

I ensured tests are deterministic and meaningful by:
- Explicitly testing validation failures and boundaries
- Verifying analytics behavior on empty and small datasets
- Mocking MethodChannel responses in Flutter tests
- Testing offline queue persistence and sync removal logic

All tests were run locally (`npm test`, `flutter test`).

---

### 8. Cleanup & Documentation Pass

After functionality was complete, AI was used for a final cleanup and documentation review focused on clarity and maintainability.

Examples:
- Ordering routes and adding concise comments
- Clarifying validation intent
- Highlighting pure business logic files
- Removing all temporary debug logs, routes and scripts

**No runtime behavior or API contracts were changed during this phase.**

---

## What AI Was NOT Used For

- AI did not run code or access my filesystem
- AI did not execute tests
- AI did not deploy or submit the project
- AI did not make final architectural decisions

**All integration, debugging and verification were performed by me.**

---

## Verification Performed

### Backend
- Ran backend locally and verified SQLite persistence
- Manually tested POST, GET and analytics endpoints
- Confirmed validation and error handling
- Ran unit tests via `npm test`

### Flutter
- Tested on emulator and physical device
- Verified MethodChannel data retrieval
- Verified Dashboard → Log Status → backend persistence
- Verified offline queue persists across restarts
- Verified manual sync behavior
- Ran unit tests via `flutter test`
