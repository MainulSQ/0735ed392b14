// backend/src/routes/vitals.js
const express = require("express");
const { db } = require("../db");
const { validateVital } = require("../validators/vitalsValidator");

const router = express.Router();
const { computeAnalytics } = require("../services/analyticsService");

const selectLatestGlobalStmt = db.prepare(`
  SELECT device_id, timestamp, thermal_value, battery_level, memory_usage
  FROM vitals
  ORDER BY timestamp DESC
  LIMIT ?
`);

const selectLatestByDeviceStmt = db.prepare(`
  SELECT device_id, timestamp, thermal_value, battery_level, memory_usage
  FROM vitals
  WHERE device_id = ?
  ORDER BY timestamp DESC
  LIMIT ?
`);

const selectWindowByDeviceStmt = db.prepare(`
  SELECT device_id, timestamp, thermal_value, battery_level, memory_usage
  FROM vitals
  WHERE device_id = ?
  ORDER BY timestamp DESC
  LIMIT ?
`);

// Prepared statement (fast + safe)
const insertVitalStmt = db.prepare(`
  INSERT INTO vitals (
    device_id,
    timestamp,
    thermal_value,
    battery_level,
    memory_usage,
    created_at
  ) VALUES (?, ?, ?, ?, ?, ?)
`);

// GET /vitals: return latest records (optionally filtered by device_id).
router.get("/vitals", (req, res) => {
  const deviceId = req.query.device_id;
  const limitRaw = req.query.limit;

  let limit = 100;
  if (limitRaw !== undefined) {
    const n = Number(limitRaw);
    if (!Number.isFinite(n) || n <= 0) {
      return res.status(400).json({ ok: false, error: "limit must be a positive number" });
    }
    limit = Math.min(100, Math.floor(n));
  }

  try {
    const rows = deviceId
      ? selectLatestByDeviceStmt.all(String(deviceId), limit)
      : selectLatestGlobalStmt.all(limit);

    return res.json({ ok: true, items: rows });
  } catch (err) {
    console.error("DB select failed:", err);
    return res.status(500).json({ ok: false, error: "Internal server error" });
  }
});


// GET /vitals/analytics: compute rolling stats for a single device.
router.get("/vitals/analytics", (req, res) => {
  const deviceId = req.query.device_id;
  const windowRaw = req.query.window;

  if (!deviceId || String(deviceId).trim().length === 0) {
    return res.status(400).json({ ok: false, error: "device_id is required" });
  }

  let windowSize = 10;
  if (windowRaw !== undefined) {
    const n = Number(windowRaw);
    if (!Number.isFinite(n) || n <= 0) {
      return res.status(400).json({ ok: false, error: "window must be a positive number" });
    }
    windowSize = Math.min(100, Math.floor(n));
  }

  try {
    const logs = selectWindowByDeviceStmt.all(String(deviceId), windowSize);
    const analytics = computeAnalytics(logs, windowSize);

    return res.json({
      ok: true,
      device_id: String(deviceId),
      ...analytics,
    });
  } catch (err) {
    console.error("DB analytics select failed:", err);
    return res.status(500).json({ ok: false, error: "Internal server error" });
  }
});

// POST /vitals: validate input and persist a single reading.
router.post("/vitals", (req, res) => {
  const result = validateVital(req.body);

  if (!result.ok) {
    return res.status(400).json({ ok: false, error: result.error });
  }

  const v = result.value;

  try {
    insertVitalStmt.run(
      v.device_id,
      v.timestamp,
      v.thermal_value,
      v.battery_level,
      v.memory_usage,
      new Date().toISOString()
    );

    return res.status(201).json({ ok: true });
  } catch (err) {
    console.error("DB insert failed:", err);
    return res.status(500).json({ ok: false, error: "Internal server error" });
  }
});

module.exports = router;

