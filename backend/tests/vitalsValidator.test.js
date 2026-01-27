const { validateVital, MAX_FUTURE_SKEW_MS } = require("../src/validators/vitalsValidator");

const basePayload = (overrides = {}) => ({
  device_id: "dev-7",
  timestamp: new Date().toISOString(),
  thermal_value: 1,
  battery_level: 59,
  memory_usage: 40,
  ...overrides,
});

describe("validateVital", () => {
  test("accepts a valid payload", () => {
    const res = validateVital(basePayload());

    expect(res.ok).toBe(true);
  });

  test.each(["device_id", "timestamp", "thermal_value", "battery_level", "memory_usage"])(
    "rejects missing required field: %s",
    (field) => {
      const payload = basePayload();
      delete payload[field];

      const res = validateVital(payload);

      expect(res.ok).toBe(false);
    }
  );

  test.each([-1, 4])("rejects thermal_value out of range: %s", (value) => {
    const res = validateVital(basePayload({ thermal_value: value }));

    expect(res.ok).toBe(false);
    expect(res.error).toMatch(/thermal_value/i);
  });

  test.each([-1, 101])("rejects battery_level out of range: %s", (value) => {
    const res = validateVital(basePayload({ battery_level: value }));

    expect(res.ok).toBe(false);
    expect(res.error).toMatch(/battery_level/i);
  });

  test.each([-1, 101])("rejects memory_usage out of range: %s", (value) => {
    const res = validateVital(basePayload({ memory_usage: value }));

    expect(res.ok).toBe(false);
    expect(res.error).toMatch(/memory_usage/i);
  });

  describe("timestamp skew handling", () => {
    const fixedNowMs = Date.parse("2025-01-01T00:00:00.000Z");
    let nowSpy;

    beforeEach(() => {
      nowSpy = jest.spyOn(Date, "now").mockReturnValue(fixedNowMs);
    });

    afterEach(() => {
      nowSpy.mockRestore();
    });

    test("rejects timestamps beyond the allowed future skew", () => {
      const future = new Date(fixedNowMs + MAX_FUTURE_SKEW_MS + 1000).toISOString();

      const res = validateVital(basePayload({ timestamp: future }));

      expect(res.ok).toBe(false);
      expect(res.error).toMatch(/future/i);
    });

    test("accepts timestamps within the allowed future skew", () => {
      const future = new Date(fixedNowMs + MAX_FUTURE_SKEW_MS - 1000).toISOString();

      const res = validateVital(basePayload({ timestamp: future }));

      expect(res.ok).toBe(true);
    });

    test("accepts timestamp exactly at the skew boundary", () => {
      const boundary = new Date(fixedNowMs + MAX_FUTURE_SKEW_MS).toISOString();

      const res = validateVital(basePayload({ timestamp: boundary }));

      expect(res.ok).toBe(true);
    });
  });
});
