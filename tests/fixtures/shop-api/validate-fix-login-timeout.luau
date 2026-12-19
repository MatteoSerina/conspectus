-- Generated from validate-fix-login-timeout.json (OpenSpec CLI 2.4.1, `openspec validate fix-login-timeout --type change --json`). Do not edit by hand.
return [==[{
  "items": [
    {
      "id": "fix-login-timeout",
      "type": "change",
      "valid": true,
      "issues": [
        {
          "level": "WARNING",
          "path": "auth/spec.md",
          "message": "ADDED \"Session expiry message\": scenario \"Expired\" is missing a THEN step. A scenario needs a trigger and an outcome, e.g. \"- **WHEN** an invoice is voided\" and \"- **THEN** a credit note is issued\"."
        }
      ],
      "durationMs": 25
    }
  ],
  "summary": {
    "totals": {
      "items": 1,
      "passed": 1,
      "failed": 0
    },
    "byType": {
      "change": {
        "items": 1,
        "passed": 1,
        "failed": 0
      }
    }
  },
  "version": "1.0",
  "root": {
    "path": "/home/u/dev/shop-api",
    "source": "nearest"
  }
}
]==]
