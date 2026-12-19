-- Generated from spec-checkout.json (OpenSpec CLI 2.4.1, `openspec show checkout --type spec --json`). Do not edit by hand.
return [==[{
  "id": "checkout",
  "title": "checkout",
  "overview": "Turning a cart into an order.",
  "requirementCount": 6,
  "requirements": [
    {
      "name": "Discount codes",
      "text": "The system SHALL apply at most one discount code per order.",
      "scenarios": [
        {
          "name": "Valid code",
          "rawText": "- **WHEN** the user enters a valid code\n- **THEN** the total drops by the code amount"
        },
        {
          "name": "Second code",
          "rawText": "- **WHEN** the user enters a second code\n- **THEN** the system replaces the first code"
        }
      ]
    },
    {
      "name": "Payment",
      "text": "The system SHALL take card payments through the payment provider.",
      "scenarios": [
        {
          "name": "Card accepted",
          "rawText": "- **WHEN** the provider accepts the card\n- **THEN** the system creates the order"
        },
        {
          "name": "Card declined",
          "rawText": "- **WHEN** the provider declines the card\n- **THEN** the system keeps the cart and shows the reason"
        }
      ]
    },
    {
      "name": "Order total",
      "text": "The system SHALL compute the total from items, shipping, tax and discounts.",
      "scenarios": [
        {
          "name": "Total shown",
          "rawText": "- **WHEN** the user opens the checkout\n- **THEN** the system shows each part of the total"
        }
      ]
    },
    {
      "name": "Guest checkout",
      "text": "The system SHALL let a user buy without an account.",
      "scenarios": [
        {
          "name": "Guest",
          "rawText": "- **WHEN** the user picks \"Continue as guest\"\n- **THEN** the system asks only for email and address"
        }
      ]
    },
    {
      "name": "Order confirmation",
      "text": "The system SHALL email a confirmation after each order.",
      "scenarios": [
        {
          "name": "Order placed",
          "rawText": "- **WHEN** the system creates an order\n- **THEN** the system emails the order number and items"
        }
      ]
    },
    {
      "name": "Address validation",
      "text": "The system SHALL check the shipping address before payment.",
      "scenarios": [
        {
          "name": "Unknown postcode",
          "rawText": "- **WHEN** the postcode does not exist\n- **THEN** the system asks the user to fix it"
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
