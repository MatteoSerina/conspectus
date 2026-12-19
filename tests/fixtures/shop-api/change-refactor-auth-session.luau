-- Generated from change-refactor-auth-session.json (OpenSpec CLI 2.4.1, `openspec show refactor-auth-session --type change --json --deltas-only`). Do not edit by hand.
return [==[{
  "id": "refactor-auth-session",
  "title": "refactor-auth-session",
  "deltaCount": 1,
  "deltas": [
    {
      "spec": "auth",
      "operation": "MODIFIED",
      "description": "Modify requirement: The system SHALL let a registered user sign in with email and password, and SHALL lock the account after repeated failures.",
      "requirement": {
        "name": "Login",
        "text": "The system SHALL let a registered user sign in with email and password, and SHALL lock the account after repeated failures.",
        "scenarios": [
          {
            "name": "Valid credentials",
            "rawText": "- **WHEN** the user submits a registered email and the right password\n- **THEN** the system creates a session\n- **AND** redirects the user to the page they came from"
          },
          {
            "name": "Five wrong passwords",
            "rawText": "- **GIVEN** an account with four failed attempts in the last 15 minutes\n- **WHEN** the user submits a wrong password again\n- **THEN** the system locks the account for 15 minutes\n- **AND** sends an email to the account owner"
          }
        ]
      },
      "requirements": [
        {
          "name": "Login",
          "text": "The system SHALL let a registered user sign in with email and password, and SHALL lock the account after repeated failures.",
          "scenarios": [
            {
              "name": "Valid credentials",
              "rawText": "- **WHEN** the user submits a registered email and the right password\n- **THEN** the system creates a session\n- **AND** redirects the user to the page they came from"
            },
            {
              "name": "Five wrong passwords",
              "rawText": "- **GIVEN** an account with four failed attempts in the last 15 minutes\n- **WHEN** the user submits a wrong password again\n- **THEN** the system locks the account for 15 minutes\n- **AND** sends an email to the account owner"
            }
          ]
        }
      ]
    }
  ],
  "root": {
    "path": "/home/u/dev/shop-api",
    "source": "nearest"
  }
}
]==]
