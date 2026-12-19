-- Generated from spec-audit-log.json (OpenSpec CLI 2.4.1, `openspec show audit-log --type spec --json`). Do not edit by hand.
return [==[{
  "id": "audit-log",
  "title": "audit-log",
  "overview": "Records of security-relevant events.",
  "requirementCount": 4,
  "requirements": [
    {
      "name": "Login events",
      "text": "The system SHALL store each sign-in attempt for 90 days.",
      "scenarios": [
        {
          "name": "Sign-in",
          "rawText": "- **WHEN** a user signs in\n- **THEN** the system stores the time, the account and the IP address"
        }
      ]
    },
    {
      "name": "Admin actions",
      "text": "The system SHALL store each change an admin makes to roles.",
      "scenarios": [
        {
          "name": "Role changed",
          "rawText": "- **WHEN** an admin changes a role\n- **THEN** the system stores the actor, the target and the old and new role"
        }
      ]
    },
    {
      "name": "Retention",
      "text": "The system SHALL delete events older than 90 days.",
      "scenarios": [
        {
          "name": "Old event",
          "rawText": "- **WHEN** an event turns 90 days old\n- **THEN** the nightly job deletes it"
        }
      ]
    },
    {
      "name": "Export",
      "text": "The system SHALL export events in a date range as CSV.",
      "scenarios": [
        {
          "name": "Range asked",
          "rawText": "- **WHEN** an auditor asks for a date range\n- **THEN** the system returns a CSV with the events in it"
        }
      ]
    }
  ],
  "metadata": {
    "version": "1.0.0",
    "format": "openspec"
  },
  "root": {
    "path": "/home/u/dev/shop-api",
    "source": "nearest"
  }
}
]==]
