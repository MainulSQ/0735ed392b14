# Design Decisions

This document records key ambiguities identified during development, the options considered, the final decisions made and the associated trade-offs.

---

## Ambiguity 1: Which platform(s) to implement for native vitals

### Question
Should native vitals be implemented on Android only, iOS only or both?

### Options considered
- Android only
- iOS only
- Both Android and iOS

### Decision
**Implement both Android and iOS.**

### Reasoning
Android provides direct access to thermal, battery, and memory APIs and was implemented first to ensure correctness. After stabilizing the MethodChannel contract, the same contract was implemented on iOS to demonstrate cross-platform parity and robustness.

### Trade-offs
- Cross-platform demonstration
- Additional implementation and testing time
- Some platform differences (e.g., thermal APIs) require normalization

---

## Ambiguity 2: Backend stack and persistence

### Question
Which backend stack and persistence mechanism best fit a take-home assignment?

### Options considered
- Node.js + Express + SQLite
- Node.js + JSON file storage
- .NET + SQLite

### Decision
**Use Node.js + Express + SQLite.**

### Reasoning
SQLite provides file-based persistence without external dependencies, making the project easy to run locally while still supporting structured queries needed for analytics.

### Trade-offs
- Easy local setup
- No external dependencies
- Not horizontally scalable
- Acceptable for a local, evaluation-focused assignment

---

## Ambiguity 3: Rolling average definition

### Question
What does "rolling average" mean when no window definition is provided?

### Options considered
- Entire dataset
- Fixed last N readings
- Time-based window (e.g., last X minutes)

### Decision
**Use a fixed count-based window, defaulting to the last 10 readings.**

### Reasoning
Count-based windows are deterministic, simple to test and align well with API query parameters.

### Trade-offs
- Deterministic and testable
- Less expressive than time-based analytics
- Simpler and clearer for this scope

---

## Ambiguity 4: Analytics scope

### Question
Should analytics be computed globally or per device?

### Options considered
- Aggregate analytics across all devices
- Analytics scoped by `device_id`

### Decision
**Compute analytics per device.**

### Reasoning
Combining metrics from different devices would produce misleading results. Scoping analytics by device preserves correctness.

### Trade-offs
- Maintains data integrity
- Requires explicit `device_id` parameter in analytics requests

---

## Ambiguity 5: MethodChannel contract design

### Question
How granular should the MethodChannel API be?

### Options considered
- One method per metric (battery, thermal, memory)
- Single method returning a full vitals payload

### Decision
**Use a single `getVitals` MethodChannel call returning a unified payload.**

### Reasoning
A single call simplifies the Flutter side, ensures consistency across metrics and reduces platform-channel overhead.

### Trade-offs
- Simpler, more maintainable contract
- Reduced platform-channel overhead
- Less flexibility for partial updates

---

## Ambiguity 6: Handling unsupported or unreliable thermal readings

### Question
How should devices that cannot provide reliable thermal data be handled?

### Options considered
- Throw an error
- Return `null` / unknown
- Return a safe fallback value

### Decision
**Return a safe fallback value (0).**

### Reasoning
Failing hard would break the entire vitals flow. A fallback allows the app to remain functional while clearly documenting the limitation.

### Trade-offs
- App remains stable
- A value of `0` may represent "unknown" rather than truly "none"
- Prefer stability over precision

---

## Ambiguity 7: Offline handling for failed submissions (Bonus)

### Question
How should vitals be handled when the device is offline or submission fails?

### Options considered
- Drop the data
- Retry immediately only
- Persist locally and sync later

### Decision
**Implement offline queue + manual sync.**

### Reasoning
Persisting failed submissions ensures no data loss while avoiding background execution complexity.

### Implementation
- Failed submissions are stored in `pending_vitals.json`
- Stored in the application documents directory via `path_provider`
- FIFO order is preserved
- Manual "Sync now" uploads pending items

### Trade-offs
- No data loss
- Simple, predictable behavior
- Manual sync only (no background workers)
- Adds a small dependency (`path_provider`) for safe storage

---

## Ambiguity 8: Local persistence format for offline queue

### Question
What format should be used for offline persistence?

### Options considered
- SQLite (`sqflite`)
- JSON file
- SharedPreferences

### Decision
**Use a JSON file.**

### Reasoning
A JSON file is simple, transparent and sufficient for small queues while keeping the data layer testable.

### Trade-offs
- Simple and transparent
- Easy to test
- Less robust than a database for large queues
- Acceptable for assignment scale

---

## Ambiguity 9: API base URL configuration

### Question
How should the backend base URL be configured for different environments?

### Options considered
- Hardcode a LAN IP
- Hardcode `localhost`
- Make it configurable via build-time configuration

### Decision
**Use a configurable base URL via `--dart-define`, with a safe default.**

### Reasoning
Hardcoding a LAN IP breaks first-run experience for reviewers. A configurable base URL ensures the app runs without code changes.

### Trade-offs
- Works out-of-box for reviewers
- Flexible for different environments
- Slightly more setup complexity
- Much safer for evaluation

---

## Assumptions Made

- Device clocks are reasonably accurate (±2 minutes)
- Vitals are device-specific and should not be aggregated
- Background execution is not required for this assignment
- Manual sync is acceptable for offline handling

---

## Open Questions for Product / Reviewer

- Should analytics be time-based instead of count-based?
- Should offline sync be automatic on app resume?
- Is "unknown" preferable to numeric fallback for thermal state?