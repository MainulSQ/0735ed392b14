// backend/src/db/index.js
const path = require("path");
const fs = require("fs");
const Database = require("better-sqlite3");

const dataDir = path.join(__dirname, "..", "..", "data");
const dbPath = path.join(dataDir, "vitals.db");

function ensureDataDir() {
  // Ensure the SQLite data directory exists before opening the file.
  if (!fs.existsSync(dataDir)) {
    fs.mkdirSync(dataDir, { recursive: true });
  }
}

function initSchema(db) {
  db.pragma("journal_mode = WAL");

  db.exec(`
    CREATE TABLE IF NOT EXISTS vitals (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      device_id TEXT NOT NULL,
      timestamp TEXT NOT NULL,
      thermal_value INTEGER NOT NULL,
      battery_level INTEGER NOT NULL,
      memory_usage REAL NOT NULL,
      created_at TEXT NOT NULL
    );

    -- Indexes support fast latest-per-device and latest-global queries.
    CREATE INDEX IF NOT EXISTS idx_vitals_device_time
      ON vitals (device_id, timestamp DESC);

    CREATE INDEX IF NOT EXISTS idx_vitals_time
      ON vitals (timestamp DESC);
  `);
}

function createDb() {
  ensureDataDir();
  const db = new Database(dbPath);
  initSchema(db);
  return db;
}

// Initialize the database and schema at process startup.
const db = createDb();

module.exports = { db, dbPath };


