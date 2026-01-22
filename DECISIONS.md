# DECISIONS

## Ambiguity 1: Rolling average window size
TBD

## Ambiguity 2: Per-device analytics vs global analytics
TBD

## Ambiguity 3: Timestamp validation and clock drift
TBD

## Assumptions Made
TBD

## Questions I Would Ask
TBD
# DECISIONS

This document records ambiguities I identified, options considered, and the reasoning behind decisions made during the assignment.

---

## Ambiguity 1: Which platform(s) to implement (Android vs iOS vs both)
**Question**: The assignment requires at least one platform. Should I target Android only, iOS only, or both?

**Options Considered**:
- Option A: Android only
- Option B: iOS only
- Option C: Both Android and iOS

**Decision**: I chose **Android only** for the core submission.
**Reasoning**: Android is my stronger ecosystem and provides clear APIs for thermal status, battery percentage, and memory usage. Focusing on one platform reduces risk and increases the likelihood of a fully working, high-quality MethodChannel implementation (the most important part of the test).

**Trade-offs**: I will not get the “both platforms” bonus, but I maximize correctness and completeness on one platform.

---

## Ambiguity 2: Backend tech stack and persistence mechanism
**Question**: The assignment allows multiple stacks and storage options. What should I choose to make setup reliable and persistence guaranteed?

**Options Considered**:
- Option A: Node.js + Express + SQLite
- Option B: Node.js + Express + JSON file + file locking
- Option C: .NET + SQLite

**Decision**: I chose **Node.js + Express + SQLite**.
**Reasoning**: Node/Express is lightweight for a small REST API and easy to run locally. SQLite is file-based, persistent, and requires no external services, which helps ensure setup works on first try and data survives restarts.

**Trade-offs**: SQLite is not ideal for high-scale distributed systems, but it is a strong fit for a small persistent service in a take-home assignment.

---

## Ambiguity 3: Rolling average window size
**Question**: The assignment asks for rolling average but does not specify a window size.

**Options Considered**:
- Option A: Average over all historical logs
- Option B: Average over the last N logs (fixed N)
- Option C: Time-based window (e.g., last hour/day)

**Decision**: I chose **Option B** with a default of **N = 10** logs per device.
**Reasoning**: A fixed count window is simple, predictable, and easy to test. N=10 provides smoothing without being too “old” and keeps analytics fast. The analytics endpoint can optionally accept a `window` query param for flexibility.

**Trade-offs**: A fixed-count window may not represent a consistent time span if logging frequency changes, but it is sufficient for this project’s goals.

---

## Ambiguity 4: Analytics scope (per-device vs global)
**Question**: Should analytics be computed across all devices or separated per device?

**Options Considered**:
- Option A: Global analytics across all devices
- Option B: Per-device analytics using `device_id`

**Decision**: I chose **per-device analytics**.
**Reasoning**: The payload includes `device_id`, and combining metrics from different devices would produce misleading results. Per-device analytics better matches expected user needs and makes interpretation clear.

**Trade-offs**: The API becomes slightly more complex (requires `device_id` for analytics), but it produces correct insights.

---

#
