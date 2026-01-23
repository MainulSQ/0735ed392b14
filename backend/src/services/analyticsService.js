// backend/src/services/analyticsService.js
// Pure business logic; no DB or HTTP dependencies.

function round1(n) {
  return Math.round(n * 10) / 10;
}

function avg(nums) {
  if (nums.length === 0) return null;
  const sum = nums.reduce((a, b) => a + b, 0);
  return sum / nums.length;
}

/**
 * logs: array of { thermal_value, battery_level, memory_usage, timestamp, ... }
 * Assumes logs are already ordered newest-first (DESC).
 */
function computeAnalytics(logs, window = 10) {
  const w = Number(window);
  const safeWindow =
    Number.isFinite(w) && w > 0 ? Math.min(100, Math.floor(w)) : 10;

  const used = logs.slice(0, safeWindow);
  const countUsed = used.length;

  if (countUsed === 0) {
    return {
      window: safeWindow,
      count_used: 0,
      rolling_avg: null,
      latest: null,
      min: null,
      max: null,
    };
  }

  const thermal = used.map((x) => x.thermal_value);
  const battery = used.map((x) => x.battery_level);
  const memory = used.map((x) => x.memory_usage);

  const rolling_avg = {
    thermal_value: round1(avg(thermal)),
    battery_level: round1(avg(battery)),
    memory_usage: round1(avg(memory)),
  };

  const min = {
    thermal_value: Math.min(...thermal),
    battery_level: Math.min(...battery),
    memory_usage: round1(Math.min(...memory)),
  };

  const max = {
    thermal_value: Math.max(...thermal),
    battery_level: Math.max(...battery),
    memory_usage: round1(Math.max(...memory)),
  };

  const latest = {
    thermal_value: used[0].thermal_value,
    battery_level: used[0].battery_level,
    memory_usage: used[0].memory_usage,
    timestamp: used[0].timestamp,
  };

  return {
    window: safeWindow,
    count_used: countUsed,
    rolling_avg,
    latest,
    min,
    max,
  };
}

module.exports = { computeAnalytics };
