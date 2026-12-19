-- Generated from validate-add-gift-cards.json (OpenSpec CLI 2.4.1, `openspec validate add-gift-cards --type change --json`). Do not edit by hand.
return [==[{
  "items": [
    {
      "id": "add-gift-cards",
      "type": "change",
      "valid": true,
      "issues": [
        {
          "level": "INFO",
          "path": "checkout/spec.md",
          "message": "Archive would refuse this delta: checkout MODIFIED failed for header \"### Requirement: Apply discount code\" - not found"
        }
      ],
      "durationMs": 32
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
