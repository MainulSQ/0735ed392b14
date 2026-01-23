# AI Collaboration Log

This file documents how AI tools were used during development.

## Prompt 1
TBD

## Prompt 2
TBD

## AI Failure
TBD

## Debugging Express Route Registration

AI assistance was used to diagnose an issue where GET /api/vitals returned 404
while POST /api/vitals worked correctly.

The AI helped reason through Express routing behavior and suggested:
- Verifying router mounting in app.js
- Confirming that HTTP method handlers are registered independently
- Using a temporary direct route to isolate whether the issue was at the app or router level

This led to identifying that the GET handler was missing earlier and ensured
correct registration under the mounted router.
