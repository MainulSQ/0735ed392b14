# TEST PLAN

## Backend - Validation
- Reject thermal_value < 0
- Reject thermal_value > 3
- Reject battery_level < 0
- Reject battery_level > 100
- Reject memory_usage < 0
- Reject memory_usage > 100
- Reject missing device_id
- Reject missing timestamp
- Reject invalid timestamp format
- Reject future timestamp
- Accept valid payload

## Backend - Rolling Average
- No logs -> not enough data
- < window logs -> average available logs
- == window logs -> correct average
- > window logs -> uses latest window only

## Flutter - Repository/Service
- POST success
- POST failure
- GET history success
- GET analytics success
