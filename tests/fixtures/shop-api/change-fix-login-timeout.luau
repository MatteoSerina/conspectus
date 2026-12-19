-- Generated from change-fix-login-timeout.json (OpenSpec CLI 2.4.1, `openspec show fix-login-timeout --type change --json --deltas-only`). Do not edit by hand.
return [==[{
  "id": "fix-login-timeout",
  "title": "fix-login-timeout",
  "deltaCount": 6,
  "deltas": [
    {
      "spec": "audit-log",
      "operation": "ADDED",
      "description": "Add requirement: The system SHALL store each session expiry with its reason.",
      "requirement": {
        "name": "Session expiry events",
        "text": "The system SHALL store each session expiry with its reason.",
        "scenarios": [
          {
            "name": "Session expired",
            "rawText": "- **WHEN** a session expires\n- **THEN** the system stores the account and the reason"
          }
        ]
      },
      "requirements": [
        {
          "name": "Session expiry events",
          "text": "The system SHALL store each session expiry with its reason.",
          "scenarios": [
            {
              "name": "Session expired",
              "rawText": "- **WHEN** a session expires\n- **THEN** the system stores the account and the reason"
            }
          ]
        }
      ]
    },
    {
      "spec": "auth",
      "operation": "ADDED",
      "description": "Add requirement: The system SHALL tell the user why the session ended.",
      "requirement": {
        "name": "Session expiry message",
        "text": "The system SHALL tell the user why the session ended.",
        "scenarios": [
          {
            "name": "Expired",
            "rawText": "- **WHEN** the session expires"
          }
        ]
      },
      "requirements": [
        {
          "name": "Session expiry message",
          "text": "The system SHALL tell the user why the session ended.",
          "scenarios": [
            {
              "name": "Expired",
              "rawText": "- **WHEN** the session expires"
            }
          ]
        }
      ]
    },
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
          },
          {
            "name": "Slow identity provider",
            "rawText": "- **WHEN** the identity provider answers after 30 seconds\n- **THEN** the system refreshes the token before it expires"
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
            },
            {
              "name": "Slow identity provider",
              "rawText": "- **WHEN** the identity provider answers after 30 seconds\n- **THEN** the system refreshes the token before it expires"
            }
          ]
        }
      ]
    },
    {
      "spec": "auth",
      "operation": "MODIFIED",
      "description": "Modify requirement: The system SHALL end a session after 4 hours without activity.",
      "requirement": {
        "name": "Session lifetime",
        "text": "The system SHALL end a session after 4 hours without activity.",
        "scenarios": [
          {
            "name": "Idle session",
            "rawText": "- **WHEN** 8 hours pass without a request\n- **THEN** the system ends the session"
          },
          {
            "name": "Active session",
            "rawText": "- **WHEN** the user sends a request within 8 hours\n- **THEN** the idle timer restarts"
          }
        ]
      },
      "requirements": [
        {
          "name": "Session lifetime",
          "text": "The system SHALL end a session after 4 hours without activity.",
          "scenarios": [
            {
              "name": "Idle session",
              "rawText": "- **WHEN** 8 hours pass without a request\n- **THEN** the system ends the session"
            },
            {
              "name": "Active session",
              "rawText": "- **WHEN** the user sends a request within 8 hours\n- **THEN** the idle timer restarts"
            }
          ]
        }
      ]
    },
    {
      "spec": "auth",
      "operation": "REMOVED",
      "description": "Remove requirement: **Reason**: Long sessions conflict with the new expiry rules.\n**Migration**: Users sign in again after 4 hours.",
      "requirement": {
        "name": "Remember me",
        "text": "**Reason**: Long sessions conflict with the new expiry rules.\n**Migration**: Users sign in again after 4 hours.",
        "scenarios": []
      },
      "requirements": [
        {
          "name": "Remember me",
          "text": "**Reason**: Long sessions conflict with the new expiry rules.\n**Migration**: Users sign in again after 4 hours.",
          "scenarios": []
        }
      ]
    },
    {
      "spec": "auth",
      "operation": "RENAMED",
      "description": "Rename requirement from \"Password reset\" to \"Password recovery\"",
      "rename": {
        "from": "Password reset",
        "to": "Password recovery"
      }
    }
  ],
  "root": {
    "path": "/home/u/dev/shop-api",
    "source": "nearest"
  }
}
]==]
