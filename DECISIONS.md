# DECISIONS

This document records ambiguities, options considered, and tradeoffs.

## Ambiguity 1: Which platform(s) to implement
**Question**: Android only, iOS only, or both?

**Options**:
- Android only
- iOS only
- Both

**Decision**: Android only.
**Reasoning**: Android provides clear APIs for thermal, battery, and memory
access and is the most reliable path to a complete MethodChannel solution.
**Tradeoff**: No bonus for "both platforms".

---

## Ambiguity 2: Backend stack and persistence
**Question**: What backend and storage ensure a stable, repeatable setup?

**Options**:
- Node.js + Express + SQLite
- Node.js + JSON file
- .NET + SQLite

**Decision**: Node.js + Express + SQLite.
**Reasoning**: Simple local setup, file-based persistence, no external services.
**Tradeoff**: Not scalable, but perfect for this assignment.

---

## Ambiguity 3: Rolling average window size
**Question**: What does "rolling average" mean without a specified window?

**Options**:
- Entire history
- Fixed last N logs
- Time-based window

**Decision**: Fixed last N logs, default N=10.
**Reasoning**: Predictable, fast, and easy to test; supports a `window` query.
**Tradeoff**: Window is count-based, not time-based.

---

## Ambiguity 4: Analytics scope
**Question**: Global or per-device analytics?

**Options**:
- Global across all devices
- Per-device by `device_id`

**Decision**: Per-device analytics.
**Reasoning**: Mixing devices produces misleading results.
**Tradeoff**: Requires `device_id` parameter for analytics calls.

---

## Bonus: Offline queue + sync
**Why chosen**: Highest user value with minimal risk and no backend changes.

**How it works**:
- `submitOrQueueVitals` attempts POST; if offline/fail, it queues locally.
- `syncPendingVitals` uploads up to 50 queued items FIFO and stops on failure.

**Storage**:
- File: `pending_vitals.json`
- Directory: application documents directory via `path_provider`

**FIFO and stop-on-failure**:
- FIFO keeps ordering aligned with time collected.
- Stop on failure prevents losing data and allows a clean retry.

**Tradeoffs**:
- Manual sync only (no background tasks).
- Adds `path_provider` for stable storage path.

---

## Assumptions Made
- Android is the required platform for native sensor support.
- Network availability is approximated via a simple connectivity check.

## Questions I Would Ask
- Should analytics be time-based rather than count-based?
- Is background sync expected or restricted for this assignment?
