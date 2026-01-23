const { computeAnalytics } = require("../src/services/analyticsService");

describe("computeAnalytics", () => {
  test("returns nulls for empty logs", () => {
    const res = computeAnalytics([], 10);
    expect(res.count_used).toBe(0);
    expect(res.rolling_avg).toBeNull();
    expect(res.latest).toBeNull();
  });

  test("uses available logs when fewer than window", () => {
    const logs = [
      { thermal_value: 1, battery_level: 80, memory_usage: 50, timestamp: "t2" },
      { thermal_value: 3, battery_level: 60, memory_usage: 70, timestamp: "t1" },
    ];

    const res = computeAnalytics(logs, 10);
    expect(res.count_used).toBe(2);
    expect(res.rolling_avg.thermal_value).toBe(2);
    expect(res.min.thermal_value).toBe(1);
    expect(res.max.thermal_value).toBe(3);
  });
});
