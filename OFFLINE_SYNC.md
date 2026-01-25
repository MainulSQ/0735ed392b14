# Offline Queue + Sync

This app queues failed vitals submissions locally and syncs them to the backend
later via a manual action.

## What It Is
When the backend is unreachable or the device is offline, the current vital
reading is saved locally. When the user taps **Sync now**, the app attempts to
send queued items to the backend in FIFO order.

## Storage Location
- Directory: Application Documents directory (via `path_provider`)
- File name: `pending_vitals.json`

## JSON Schema
```json
{
  "pending": [
    {
      "device_id": "abc123",
      "timestamp": "2026-01-25T10:52:04.451Z",
      "thermal_value": 2,
      "battery_level": 72,
      "memory_usage": 61,
      "created_at": "2026-01-25T10:52:06.000Z"
    }
  ]
}
```

## When Queue Is Written
- If the device is offline at submit time.
- If the POST to `/api/vitals` fails.

## When Sync Happens
- Manual only, via the **Sync now** button on the Dashboard.
- No background timers or lifecycle hooks are used.

## Partial Failure Behavior
- Sync submits up to 50 items per run.
- If a submission fails, syncing stops and the remaining items stay queued.

## Clearing Pending Logs
There is no UI button to clear the queue. The queue clears automatically as
items are successfully synced.

## Tradeoffs / Rationale
- `path_provider` is used to get a stable, OS-approved storage path.
- No background sync is included to keep behavior predictable and safe.

## How to Test Manually
1) Disable internet.
2) Press **Log Status** -> should show "queued".
3) Close and reopen the app -> pending logs should still exist.
4) Enable internet.
5) Press **Sync now** -> logs should post and queue clears.
