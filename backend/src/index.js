// backend/src/index.js
const app = require("./app");
const { db, dbPath } = require("./db");

const PORT = process.env.PORT || 3000;
process.on("uncaughtException", (err) => {
  console.error("UNCAUGHT EXCEPTION:", err);
  process.exit(1);
});

process.on("unhandledRejection", (reason) => {
  console.error("UNHANDLED REJECTION:", reason);
  process.exit(1);
});

try {
  db.prepare("SELECT 1").get();
  console.log(`SQLite initialized at: ${dbPath}`);
} catch (err) {
  console.error("SQLite initialization failed:", err);
  process.exit(1);
}

app.listen(PORT, () => {
  console.log(`Backend running on http://localhost:${PORT}`);
});
