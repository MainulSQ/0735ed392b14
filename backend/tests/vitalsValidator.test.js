const { validateVital } = require("../src/validators/vitalsValidator");

describe("validateVital", () => {
  test("rejects future timestamps", () => {
    const future = new Date(Date.now() + 60 * 60 * 1000).toISOString();

    const res = validateVital({
      device_id: "dev-7",
      timestamp: future,
      thermal_value: 1,
      battery_level: 50,
      memory_usage: 40,
    });

    expect(res.ok).toBe(false);
    expect(res.error).toMatch(/future/i);
  });
});
