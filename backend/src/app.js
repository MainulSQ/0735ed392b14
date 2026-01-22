// backend/src/app.js
const express = require("express");
const cors = require("cors");
const vitalsRoutes = require("./routes/vitals");
const app = express();

app.use(cors());
app.use(express.json());

app.get("/health", (req, res) => {
  res.json({ ok: true });
});
// Mount at /api
app.use("/api", vitalsRoutes);
module.exports = app;
