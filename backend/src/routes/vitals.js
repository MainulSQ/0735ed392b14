// backend/src/routes/vitals.js
const express = require("express");
const { db } = require("../db");
const { validateVital } = require("../validators/vitalsValidator");

const router = express.Router();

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

// ✅ Uses your validator
// ✅ Inserts to SQLite
// ✅ Handles DB failure with 500
// ✅ Returns consistent JSON responses