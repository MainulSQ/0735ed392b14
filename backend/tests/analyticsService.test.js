const { computeAnalytics } = require("../src/services/analyticsService");

const makeLog = (overrides = {}) => ({
  thermal_value: 1,
  battery_level: 50,
  memory_usage: 20,
  timestamp: "2025-01-01T00:00:00.000Z",
  ...overrides,
});

const buildLogs = ({ thermal, battery, memory }) =>
  thermal.map((value, index) =>
    makeLog({
      thermal_value: value,
      battery_level: battery[index],
      memory_usage: memory[index],
      timestamp: `2025-01-01T00:00:${String(10 - index).padStart(2, "0")}.000Z`,
    })
  );

describe("computeAnalytics", () => {
  test("returns an empty result when no logs are provided", () => {
    const res = computeAnalytics([], 10);

    expect(res).toMatchObject({
      count_used: 0,
      rolling_avg: null,
      latest: null,
      min: null,
      max: null,
    });
  });

  test("computes rolling averages, min/max, and latest for 10 items", () => {
    const logs = buildLogs({
      thermal: [1, 2, 3, 0, 1, 2, 3, 0, 1, 2],
      battery: [50, 51, 52, 53, 54, 55, 56, 57, 58, 59],
      memory: [10, 11, 12, 13, 14, 15, 16, 17, 18, 19],
    });

    const res = computeAnalytics(logs, 10);

    expect(res.count_used).toBe(10);
    expect(res.rolling_avg).toMatchObject({
      thermal_value: 1.5,
      battery_level: 54.5,
      memory_usage: 14.5,
    });
    expect(res.min).toMatchObject({
      thermal_value: 0,
      battery_level: 50,
      memory_usage: 10,
    });
    expect(res.max).toMatchObject({
      thermal_value: 3,
      battery_level: 59,
      memory_usage: 19,
    });
    expect(res.latest).toMatchObject({
      thermal_value: 1,
      battery_level: 50,
      memory_usage: 10,
      timestamp: logs[0].timestamp,
    });
  });

  test("uses available logs when window exceeds dataset size", () => {
    const logs = buildLogs({
      thermal: [1, 2, 3],
      battery: [60, 65, 70],
      memory: [30, 40, 50],
    });

    const res = computeAnalytics(logs, 10);

    expect(res.count_used).toBe(3);
    expect(res.rolling_avg.thermal_value).toBe(2);
  });

  test("handles a single item dataset", () => {
    const log = makeLog({
      thermal_value: 2,
      battery_level: 80,
      memory_usage: 33,
      timestamp: "2025-01-01T00:00:01.000Z",
    });

    const res = computeAnalytics([log], 10);

    expect(res.count_used).toBe(1);
    expect(res.rolling_avg).toMatchObject({
      thermal_value: 2,
      battery_level: 80,
      memory_usage: 33,
    });
    expect(res.min).toMatchObject({
      thermal_value: 2,
      battery_level: 80,
      memory_usage: 33,
    });
    expect(res.max).toMatchObject({
      thermal_value: 2,
      battery_level: 80,
      memory_usage: 33,
    });
    expect(res.latest).toMatchObject({
      thermal_value: 2,
      battery_level: 80,
      memory_usage: 33,
    });
  });

  test("handles all values being the same", () => {
    const logs = buildLogs({
      thermal: [1, 1, 1, 1],
      battery: [42, 42, 42, 42],
      memory: [77, 77, 77, 77],
    });

    const res = computeAnalytics(logs, 4);

    expect(res.rolling_avg).toMatchObject({
      thermal_value: 1,
      battery_level: 42,
      memory_usage: 77,
    });
    expect(res.min).toMatchObject({
      thermal_value: 1,
      battery_level: 42,
      memory_usage: 77,
    });
    expect(res.max).toMatchObject({
      thermal_value: 1,
      battery_level: 42,
      memory_usage: 77,
    });
  });
});
