// backend/src/validators/vitalsValidator.js
const { z } = require("zod");

const MAX_FUTURE_SKEW_MS = 2 * 60 * 1000; // 2 minutes

// Request validation: types and bounds for incoming vitals.
const vitalSchema = z.object({
    device_id: z.string().min(1, "device_id is required"),
    timestamp: z.string().min(1, "timestamp is required"),
    thermal_value: z
        .coerce.number({ invalid_type_error: "thermal_value must be a number" })
        .int("thermal_value must be an integer")
        .min(0, "thermal_value must be between 0 and 3")
        .max(3, "thermal_value must be between 0 and 3"),
    battery_level: z
        .number({ invalid_type_error: "battery_level must be a number" })
        .int("battery_level must be an integer")
        .min(0, "battery_level must be between 0 and 100")
        .max(100, "battery_level must be between 0 and 100"),
    memory_usage: z
        .number({ invalid_type_error: "memory_usage must be a number" })
        .min(0, "memory_usage must be between 0 and 100")
        .max(100, "memory_usage must be between 0 and 100"),
});

function isValidIsoDateString(value) {
    // Date.parse handles ISO8601; returns NaN if invalid
    const t = Date.parse(value);
    return Number.isFinite(t);
}

function validateVital(payload) {
    const parsed = vitalSchema.safeParse(payload);
    if (!parsed.success) {
        // Return the first error for simplicity and clarity
        const msg = parsed.error.issues[0]?.message || "Invalid payload";
        return { ok: false, error: msg };
    }

    const { timestamp } = parsed.data;

    if (!isValidIsoDateString(timestamp)) {
        return { ok: false, error: "timestamp must be a valid ISO8601 datetime" };
    }

    const tsMs = Date.parse(timestamp);
    const nowMs = Date.now();

    // Reject timestamps too far in the future (clock drift protection).
    if (tsMs > nowMs + MAX_FUTURE_SKEW_MS) {
        return { ok: false, error: "timestamp must not be in the future" };
    }

    // Normalize (optional): store timestamp as ISO string in UTC
    const normalized = {
        ...parsed.data,
        timestamp: new Date(tsMs).toISOString(),
    };

    return { ok: true, value: normalized };
}

module.exports = { validateVital, MAX_FUTURE_SKEW_MS };
