-- Generated from change-add-gift-cards.json (OpenSpec CLI 2.4.1, `openspec show add-gift-cards --type change --json --deltas-only`). Do not edit by hand.
return [==[{
  "id": "add-gift-cards",
  "title": "add-gift-cards",
  "deltaCount": 11,
  "deltas": [
    {
      "spec": "audit-log",
      "operation": "ADDED",
      "description": "Add requirement: The system SHALL store each gift card redemption.",
      "requirement": {
        "name": "Gift card events",
        "text": "The system SHALL store each gift card redemption.",
        "scenarios": [
          {
            "name": "Event",
            "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
          }
        ]
      },
      "requirements": [
        {
          "name": "Gift card events",
          "text": "The system SHALL store each gift card redemption.",
          "scenarios": [
            {
              "name": "Event",
              "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
            }
          ]
        }
      ]
    },
    {
      "spec": "checkout",
      "operation": "ADDED",
      "description": "Add requirement: The system SHALL let a user pay part of an order with a gift card.",
      "requirement": {
        "name": "Pay with a gift card",
        "text": "The system SHALL let a user pay part of an order with a gift card.",
        "scenarios": [
          {
            "name": "Part payment",
            "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
          }
        ]
      },
      "requirements": [
        {
          "name": "Pay with a gift card",
          "text": "The system SHALL let a user pay part of an order with a gift card.",
          "scenarios": [
            {
              "name": "Part payment",
              "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
            }
          ]
        }
      ]
    },
    {
      "spec": "checkout",
      "operation": "MODIFIED",
      "description": "Modify requirement: The system SHALL apply at most one discount code per order, and SHALL apply it before the gift card.",
      "requirement": {
        "name": "Apply discount code",
        "text": "The system SHALL apply at most one discount code per order, and SHALL apply it before the gift card.",
        "scenarios": [
          {
            "name": "Code and card",
            "rawText": "- **WHEN** the user has a code and a gift card\n- **THEN** the system applies the code first"
          }
        ]
      },
      "requirements": [
        {
          "name": "Apply discount code",
          "text": "The system SHALL apply at most one discount code per order, and SHALL apply it before the gift card.",
          "scenarios": [
            {
              "name": "Code and card",
              "rawText": "- **WHEN** the user has a code and a gift card\n- **THEN** the system applies the code first"
            }
          ]
        }
      ]
    },
    {
      "spec": "gift-card-ledger",
      "operation": "ADDED",
      "description": "Add requirement: The system SHALL record each balance change.",
      "requirement": {
        "name": "Ledger entries",
        "text": "The system SHALL record each balance change.",
        "scenarios": [
          {
            "name": "Entry",
            "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
          }
        ]
      },
      "requirements": [
        {
          "name": "Ledger entries",
          "text": "The system SHALL record each balance change.",
          "scenarios": [
            {
              "name": "Entry",
              "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
            }
          ]
        }
      ]
    },
    {
      "spec": "gift-card-ledger",
      "operation": "ADDED",
      "description": "Add requirement: The system SHALL export the ledger monthly.",
      "requirement": {
        "name": "Ledger export",
        "text": "The system SHALL export the ledger monthly.",
        "scenarios": [
          {
            "name": "Export",
            "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
          }
        ]
      },
      "requirements": [
        {
          "name": "Ledger export",
          "text": "The system SHALL export the ledger monthly.",
          "scenarios": [
            {
              "name": "Export",
              "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
            }
          ]
        }
      ]
    },
    {
      "spec": "gift-cards",
      "operation": "ADDED",
      "description": "Add requirement: The system SHALL sell gift cards from 10 to 500 euro.",
      "requirement": {
        "name": "Buy a gift card",
        "text": "The system SHALL sell gift cards from 10 to 500 euro.",
        "scenarios": [
          {
            "name": "Bought",
            "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
          }
        ]
      },
      "requirements": [
        {
          "name": "Buy a gift card",
          "text": "The system SHALL sell gift cards from 10 to 500 euro.",
          "scenarios": [
            {
              "name": "Bought",
              "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
            }
          ]
        }
      ]
    },
    {
      "spec": "gift-cards",
      "operation": "ADDED",
      "description": "Add requirement: The system SHALL take a gift card as payment.",
      "requirement": {
        "name": "Redeem a gift card",
        "text": "The system SHALL take a gift card as payment.",
        "scenarios": [
          {
            "name": "Redeemed",
            "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
          }
        ]
      },
      "requirements": [
        {
          "name": "Redeem a gift card",
          "text": "The system SHALL take a gift card as payment.",
          "scenarios": [
            {
              "name": "Redeemed",
              "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
            }
          ]
        }
      ]
    },
    {
      "spec": "gift-cards",
      "operation": "ADDED",
      "description": "Add requirement: The system SHALL show the remaining balance.",
      "requirement": {
        "name": "Gift card balance",
        "text": "The system SHALL show the remaining balance.",
        "scenarios": [
          {
            "name": "Balance",
            "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
          }
        ]
      },
      "requirements": [
        {
          "name": "Gift card balance",
          "text": "The system SHALL show the remaining balance.",
          "scenarios": [
            {
              "name": "Balance",
              "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
            }
          ]
        }
      ]
    },
    {
      "spec": "notifications",
      "operation": "ADDED",
      "description": "Add requirement: The system SHALL email the gift card code to the recipient.",
      "requirement": {
        "name": "Gift card email",
        "text": "The system SHALL email the gift card code to the recipient.",
        "scenarios": [
          {
            "name": "Email",
            "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
          }
        ]
      },
      "requirements": [
        {
          "name": "Gift card email",
          "text": "The system SHALL email the gift card code to the recipient.",
          "scenarios": [
            {
              "name": "Email",
              "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
            }
          ]
        }
      ]
    },
    {
      "spec": "refunds",
      "operation": "ADDED",
      "description": "Add requirement: The system SHALL refund gift card payments to the same card.",
      "requirement": {
        "name": "Refund to gift card",
        "text": "The system SHALL refund gift card payments to the same card.",
        "scenarios": [
          {
            "name": "Refund",
            "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
          }
        ]
      },
      "requirements": [
        {
          "name": "Refund to gift card",
          "text": "The system SHALL refund gift card payments to the same card.",
          "scenarios": [
            {
              "name": "Refund",
              "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
            }
          ]
        }
      ]
    },
    {
      "spec": "reporting",
      "operation": "ADDED",
      "description": "Add requirement: The system SHALL report gift card sales per month.",
      "requirement": {
        "name": "Gift card sales report",
        "text": "The system SHALL report gift card sales per month.",
        "scenarios": [
          {
            "name": "Report",
            "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
          }
        ]
      },
      "requirements": [
        {
          "name": "Gift card sales report",
          "text": "The system SHALL report gift card sales per month.",
          "scenarios": [
            {
              "name": "Report",
              "rawText": "- **WHEN** a customer uses a gift card\n- **THEN** the system updates the balance"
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
