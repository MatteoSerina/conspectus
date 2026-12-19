-- Text of every markdown file under openspec/changes of the shop-api example project.
-- Keys are paths relative to the project root. Do not edit by hand.
local texts: { [string]: string } = {
	["openspec/changes/add-export-csv/proposal.md"] = [==[## Why
Export invoices as CSV.

## What Changes
- Export invoices as CSV.
]==],
	["openspec/changes/add-export-csv/specs/billing/spec.md"] = [==[## ADDED Requirements
### Requirement: Export invoices as CSV
The system SHALL export invoices in a date range as CSV.

#### Scenario: Range
- **WHEN** the user picks a date range
- **THEN** the system downloads a CSV

]==],
	["openspec/changes/add-export-csv/tasks.md"] = [==[## 1. Work
- [x] 1.1 Task 1
- [x] 1.2 Task 2
- [x] 1.3 Task 3
- [x] 1.4 Task 4
- [x] 1.5 Task 5
- [x] 1.6 Task 6
- [x] 1.7 Task 7
- [x] 1.8 Task 8
- [x] 1.9 Task 9
- [x] 1.10 Task 10
- [x] 1.11 Task 11
- [x] 1.12 Task 12
]==],
	["openspec/changes/add-gift-cards/proposal.md"] = [==[## Why
Sell and redeem gift cards.

## What Changes
- Sell and redeem gift cards.
]==],
	["openspec/changes/add-gift-cards/specs/audit-log/spec.md"] = [==[## ADDED Requirements
### Requirement: Gift card events
The system SHALL store each gift card redemption.

#### Scenario: Event
- **WHEN** a customer uses a gift card
- **THEN** the system updates the balance

]==],
	["openspec/changes/add-gift-cards/specs/checkout/spec.md"] = [==[## ADDED Requirements
### Requirement: Pay with a gift card
The system SHALL let a user pay part of an order with a gift card.

#### Scenario: Part payment
- **WHEN** a customer uses a gift card
- **THEN** the system updates the balance

## MODIFIED Requirements
### Requirement: Apply discount code
The system SHALL apply at most one discount code per order, and SHALL apply it before the gift card.

#### Scenario: Code and card
- **WHEN** the user has a code and a gift card
- **THEN** the system applies the code first

]==],
	["openspec/changes/add-gift-cards/specs/gift-card-ledger/spec.md"] = [==[## ADDED Requirements
### Requirement: Ledger entries
The system SHALL record each balance change.

#### Scenario: Entry
- **WHEN** a customer uses a gift card
- **THEN** the system updates the balance

### Requirement: Ledger export
The system SHALL export the ledger monthly.

#### Scenario: Export
- **WHEN** a customer uses a gift card
- **THEN** the system updates the balance

]==],
	["openspec/changes/add-gift-cards/specs/gift-cards/spec.md"] = [==[## ADDED Requirements
### Requirement: Buy a gift card
The system SHALL sell gift cards from 10 to 500 euro.

#### Scenario: Bought
- **WHEN** a customer uses a gift card
- **THEN** the system updates the balance

### Requirement: Redeem a gift card
The system SHALL take a gift card as payment.

#### Scenario: Redeemed
- **WHEN** a customer uses a gift card
- **THEN** the system updates the balance

### Requirement: Gift card balance
The system SHALL show the remaining balance.

#### Scenario: Balance
- **WHEN** a customer uses a gift card
- **THEN** the system updates the balance

]==],
	["openspec/changes/add-gift-cards/specs/notifications/spec.md"] = [==[## ADDED Requirements
### Requirement: Gift card email
The system SHALL email the gift card code to the recipient.

#### Scenario: Email
- **WHEN** a customer uses a gift card
- **THEN** the system updates the balance

]==],
	["openspec/changes/add-gift-cards/specs/refunds/spec.md"] = [==[## ADDED Requirements
### Requirement: Refund to gift card
The system SHALL refund gift card payments to the same card.

#### Scenario: Refund
- **WHEN** a customer uses a gift card
- **THEN** the system updates the balance

]==],
	["openspec/changes/add-gift-cards/specs/reporting/spec.md"] = [==[## ADDED Requirements
### Requirement: Gift card sales report
The system SHALL report gift card sales per month.

#### Scenario: Report
- **WHEN** a customer uses a gift card
- **THEN** the system updates the balance

]==],
	["openspec/changes/add-gift-cards/tasks.md"] = [==[## 1. Work
- [ ] 1.1 Task 1
- [ ] 1.2 Task 2
- [ ] 1.3 Task 3
- [ ] 1.4 Task 4
- [ ] 1.5 Task 5
- [ ] 1.6 Task 6
- [ ] 1.7 Task 7
- [ ] 1.8 Task 8
- [ ] 1.9 Task 9
- [ ] 1.10 Task 10
- [ ] 1.11 Task 11
- [ ] 1.12 Task 12
- [ ] 1.13 Task 13
- [ ] 1.14 Task 14
- [ ] 1.15 Task 15
- [ ] 1.16 Task 16
- [ ] 1.17 Task 17
- [ ] 1.18 Task 18
- [ ] 1.19 Task 19
- [ ] 1.20 Task 20
- [ ] 1.21 Task 21
- [ ] 1.22 Task 22
- [ ] 1.23 Task 23
- [ ] 1.24 Task 24
]==],
	["openspec/changes/add-wishlist-sharing/proposal.md"] = [==[## Why
Let users share a wishlist by link.

## What Changes
- Let users share a wishlist by link.
]==],
	["openspec/changes/fix-login-timeout/proposal.md"] = [==[## Why
Users lose their session while the identity provider is slow.

## What Changes
- Users lose their session while the identity provider is slow.
]==],
	["openspec/changes/fix-login-timeout/specs/audit-log/spec.md"] = [==[## ADDED Requirements
### Requirement: Session expiry events
The system SHALL store each session expiry with its reason.

#### Scenario: Session expired
- **WHEN** a session expires
- **THEN** the system stores the account and the reason

]==],
	["openspec/changes/fix-login-timeout/specs/auth/spec.md"] = [==[## ADDED Requirements
### Requirement: Session expiry message
The system SHALL tell the user why the session ended.

#### Scenario: Expired
- **WHEN** the session expires

## MODIFIED Requirements
### Requirement: Login
The system SHALL let a registered user sign in with email and password, and SHALL lock the account after repeated failures.

#### Scenario: Valid credentials
- **WHEN** the user submits a registered email and the right password
- **THEN** the system creates a session
- **AND** redirects the user to the page they came from

#### Scenario: Five wrong passwords
- **GIVEN** an account with four failed attempts in the last 15 minutes
- **WHEN** the user submits a wrong password again
- **THEN** the system locks the account for 15 minutes
- **AND** sends an email to the account owner

#### Scenario: Slow identity provider
- **WHEN** the identity provider answers after 30 seconds
- **THEN** the system refreshes the token before it expires

### Requirement: Session lifetime
The system SHALL end a session after 4 hours without activity.

#### Scenario: Idle session
- **WHEN** 8 hours pass without a request
- **THEN** the system ends the session

#### Scenario: Active session
- **WHEN** the user sends a request within 8 hours
- **THEN** the idle timer restarts

## REMOVED Requirements
### Requirement: Remember me
**Reason**: Long sessions conflict with the new expiry rules.
**Migration**: Users sign in again after 4 hours.

## RENAMED Requirements
- FROM: `### Requirement: Password reset`
- TO: `### Requirement: Password recovery`
]==],
	["openspec/changes/fix-login-timeout/tasks.md"] = [==[## 1. Work
- [x] 1.1 Task 1
- [x] 1.2 Task 2
- [x] 1.3 Task 3
- [ ] 1.4 Task 4
- [ ] 1.5 Task 5
- [ ] 1.6 Task 6
- [ ] 1.7 Task 7
- [ ] 1.8 Task 8
- [ ] 1.9 Task 9
]==],
	["openspec/changes/refactor-auth-session/design.md"] = [==[## Decisions

The new module keeps the Remember me cookie for 30 days.
]==],
	["openspec/changes/refactor-auth-session/proposal.md"] = [==[## Why
Move session handling into one module.

## What Changes
- Move session handling into one module.
]==],
	["openspec/changes/refactor-auth-session/specs/auth/spec.md"] = [==[## MODIFIED Requirements
### Requirement: Login
The system SHALL let a registered user sign in with email and password, and SHALL lock the account after repeated failures.

#### Scenario: Valid credentials
- **WHEN** the user submits a registered email and the right password
- **THEN** the system creates a session
- **AND** redirects the user to the page they came from

#### Scenario: Five wrong passwords
- **GIVEN** an account with four failed attempts in the last 15 minutes
- **WHEN** the user submits a wrong password again
- **THEN** the system locks the account for 15 minutes
- **AND** sends an email to the account owner

]==],
	["openspec/changes/refactor-auth-session/tasks.md"] = [==[## 1. Work
- [ ] 1.1 Task 1
- [ ] 1.2 Task 2
- [ ] 1.3 Task 3
- [ ] 1.4 Task 4
- [ ] 1.5 Task 5
- [ ] 1.6 Task 6
]==],
}

return texts
