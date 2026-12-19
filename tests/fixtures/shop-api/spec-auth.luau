-- Generated from spec-auth.json (OpenSpec CLI 2.4.1, `openspec show auth --type spec --json`). Do not edit by hand.
return [==[{
  "id": "auth",
  "title": "auth",
  "overview": "Sign-in, sessions and credentials.",
  "requirementCount": 5,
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
    },
    {
      "name": "Single sign-on",
      "text": "The system SHALL let a user sign in through a configured identity provider.",
      "scenarios": [
        {
          "name": "Provider chosen",
          "rawText": "- **WHEN** the user picks a provider on the sign-in page\n- **THEN** the system redirects to that provider"
        },
        {
          "name": "Provider returns an error",
          "rawText": "- **WHEN** the provider answers with an error\n- **THEN** the system shows the sign-in page with the provider name and the error"
        }
      ]
    },
    {
      "name": "Remember me",
      "text": "The system SHALL keep the session for 30 days when the user ticks \"Remember me\".",
      "scenarios": [
        {
          "name": "Box ticked",
          "rawText": "- **WHEN** the user signs in with the box ticked\n- **THEN** the session lasts 30 days"
        }
      ]
    },
    {
      "name": "Session lifetime",
      "text": "The system SHALL end a session after 8 hours without activity.",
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
    {
      "name": "Password reset",
      "text": "The system SHALL let a user set a new password through a link sent by email.",
      "scenarios": [
        {
          "name": "Reset asked",
          "rawText": "- **WHEN** the user asks for a reset\n- **THEN** the system emails a link valid for 1 hour"
        },
        {
          "name": "Expired link",
          "rawText": "- **WHEN** the user opens a link older than 1 hour\n- **THEN** the system shows the reset form again"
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
