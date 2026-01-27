jest.mock("../src/db", () => {
  const Database = require("better-sqlite3");
  const db = new Database(":memory:");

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

    CREATE INDEX IF NOT EXISTS idx_vitals_device_time
      ON vitals (device_id, timestamp DESC);

    CREATE INDEX IF NOT EXISTS idx_vitals_time
      ON vitals (timestamp DESC);
  `);

  return { db, dbPath: ":memory:" };
});

const request = require("supertest");
const { db } = require("../src/db");
const app = require("../src/app");
const { MAX_FUTURE_SKEW_MS } = require("../src/validators/vitalsValidator");

const basePayload = (overrides = {}) => ({
  device_id: "dev-1",
  timestamp: "2025-01-01T00:00:00.000Z",
  thermal_value: 1,
  battery_level: 50,
  memory_usage: 40,
  ...overrides,
});

beforeEach(() => {
  db.exec("DELETE FROM vitals;");
});

afterAll(() => {
  db.close();
});

describe("vitals routes", () => {
  test("POST /api/vitals succeeds with valid data", async () => {
    const res = await request(app).post("/api/vitals").send(basePayload());

    expect(res.status).toBe(201);
    expect(res.body).toMatchObject({ ok: true });
  });

  test("POST /api/vitals rejects invalid thermal_value", async () => {
    const res = await request(app)
      .post("/api/vitals")
      .send(basePayload({ thermal_value: 9 }));

    expect(res.status).toBe(400);
    expect(res.body.ok).toBe(false);
  });

  test("POST /api/vitals rejects invalid battery_level", async () => {
    const res = await request(app)
      .post("/api/vitals")
      .send(basePayload({ battery_level: 200 }));

    expect(res.status).toBe(400);
    expect(res.body.ok).toBe(false);
  });

  test("POST /api/vitals rejects future timestamp", async () => {
    const future = new Date(Date.now() + MAX_FUTURE_SKEW_MS + 1000).toISOString();
    const res = await request(app)
      .post("/api/vitals")
      .send(basePayload({ timestamp: future }));

    expect(res.status).toBe(400);
    expect(res.body.ok).toBe(false);
  });

  test("GET /api/vitals returns an array of items", async () => {
    await request(app)
      .post("/api/vitals")
      .send(basePayload({ timestamp: "2025-01-01T00:00:02.000Z" }));
    await request(app)
      .post("/api/vitals")
      .send(
        basePayload({
          timestamp: "2025-01-01T00:00:01.000Z",
          thermal_value: 2,
        })
      );

    const res = await request(app).get("/api/vitals");

    expect(res.status).toBe(200);
    expect(res.body.ok).toBe(true);
    expect(Array.isArray(res.body.items)).toBe(true);
    expect(res.body.items.length).toBe(2);
  });

  test("GET /api/vitals/analytics returns rolling analytics for a device", async () => {
    const deviceId = "dev-42";

    await request(app).post("/api/vitals").send(
      basePayload({
        device_id: deviceId,
        timestamp: "2025-01-01T00:00:03.000Z",
        thermal_value: 3,
        battery_level: 70,
        memory_usage: 30,
      })
    );
    await request(app).post("/api/vitals").send(
      basePayload({
        device_id: deviceId,
        timestamp: "2025-01-01T00:00:02.000Z",
        thermal_value: 2,
        battery_level: 60,
        memory_usage: 20,
      })
    );
    await request(app).post("/api/vitals").send(
      basePayload({
        device_id: deviceId,
        timestamp: "2025-01-01T00:00:01.000Z",
        thermal_value: 1,
        battery_level: 50,
        memory_usage: 10,
      })
    );

    const res = await request(app).get(
      `/api/vitals/analytics?device_id=${deviceId}&window=10`
    );

    expect(res.status).toBe(200);
    expect(res.body.ok).toBe(true);
    expect(res.body.device_id).toBe(deviceId);
    expect(res.body.count_used).toBe(3);
    expect(res.body.rolling_avg).toMatchObject({
      thermal_value: 2,
      battery_level: 60,
      memory_usage: 20,
    });
    expect(res.body.latest).toMatchObject({
      thermal_value: 3,
      battery_level: 70,
      memory_usage: 30,
      timestamp: "2025-01-01T00:00:03.000Z",
    });
    expect(res.body.min).toMatchObject({
      thermal_value: 1,
      battery_level: 50,
      memory_usage: 10,
    });
    expect(res.body.max).toMatchObject({
      thermal_value: 3,
      battery_level: 70,
      memory_usage: 30,
    });
  });
});
