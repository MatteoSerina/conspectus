#!/usr/bin/env python3
# Creates the shop-api example project used by the tests and the manual checks of Conspectus.
# Usage: python3 scripts/make_example.py /tmp/shop-api
# The tests in tests/fixtures/shop-api/ are real OpenSpec 2.4.1 output of this project.
import os,random,sys
if len(sys.argv) != 2:
    sys.exit('usage: make_example.py <empty folder>')
target = os.path.abspath(sys.argv[1])
if os.path.exists(target) and os.listdir(target):
    sys.exit(f'{target} is not empty')
random.seed(7)
R=os.path.join(target,'openspec')
os.makedirs(R+'/specs',exist_ok=True); os.makedirs(R+'/changes',exist_ok=True)
open(R+'/config.yaml','w').write('schema: spec-driven\n')
def req(name,text,scen):
    out=f'### Requirement: {name}\n{text}\n'
    for sn,lines in scen:
        out+=f'\n#### Scenario: {sn}\n'+'\n'.join(f'- **{k}** {v}' for k,v in lines)+'\n'
    return out+'\n'
def spec(cap,purpose,reqs):
    os.makedirs(f'{R}/specs/{cap}',exist_ok=True)
    open(f'{R}/specs/{cap}/spec.md','w').write(f'# {cap} Specification\n\n## Purpose\n{purpose}\n\n## Requirements\n'+''.join(req(*r) for r in reqs))
AUTH=[
 ('Login','The system SHALL let a registered user sign in with email and password, and SHALL lock the account after repeated failures.',
  [('Valid credentials',[('WHEN','the user submits a registered email and the right password'),('THEN','the system creates a session'),('AND','redirects the user to the page they came from')]),
   ('Five wrong passwords',[('GIVEN','an account with four failed attempts in the last 15 minutes'),('WHEN','the user submits a wrong password again'),('THEN','the system locks the account for 15 minutes'),('AND','sends an email to the account owner')])]),
 ('Single sign-on','The system SHALL let a user sign in through a configured identity provider.',
  [('Provider chosen',[('WHEN','the user picks a provider on the sign-in page'),('THEN','the system redirects to that provider')]),
   ('Provider returns an error',[('WHEN','the provider answers with an error'),('THEN','the system shows the sign-in page with the provider name and the error')])]),
 ('Remember me','The system SHALL keep the session for 30 days when the user ticks "Remember me".',
  [('Box ticked',[('WHEN','the user signs in with the box ticked'),('THEN','the session lasts 30 days')])]),
 ('Session lifetime','The system SHALL end a session after 8 hours without activity.',
  [('Idle session',[('WHEN','8 hours pass without a request'),('THEN','the system ends the session')]),
   ('Active session',[('WHEN','the user sends a request within 8 hours'),('THEN','the idle timer restarts')])]),
 ('Password reset','The system SHALL let a user set a new password through a link sent by email.',
  [('Reset asked',[('WHEN','the user asks for a reset'),('THEN','the system emails a link valid for 1 hour')]),
   ('Expired link',[('WHEN','the user opens a link older than 1 hour'),('THEN','the system shows the reset form again')])]),
]
spec('auth','Sign-in, sessions and credentials.',AUTH)
spec('audit-log','Records of security-relevant events.',[
 ('Login events','The system SHALL store each sign-in attempt for 90 days.',[('Sign-in',[('WHEN','a user signs in'),('THEN','the system stores the time, the account and the IP address')])]),
 ('Admin actions','The system SHALL store each change an admin makes to roles.',[('Role changed',[('WHEN','an admin changes a role'),('THEN','the system stores the actor, the target and the old and new role')])]),
 ('Retention','The system SHALL delete events older than 90 days.',[('Old event',[('WHEN','an event turns 90 days old'),('THEN','the nightly job deletes it')])]),
 ('Export','The system SHALL export events in a date range as CSV.',[('Range asked',[('WHEN','an auditor asks for a date range'),('THEN','the system returns a CSV with the events in it')])])])
spec('checkout','Turning a cart into an order.',[
 ('Discount codes','The system SHALL apply at most one discount code per order.',[('Valid code',[('WHEN','the user enters a valid code'),('THEN','the total drops by the code amount')]),('Second code',[('WHEN','the user enters a second code'),('THEN','the system replaces the first code')])]),
 ('Payment','The system SHALL take card payments through the payment provider.',[('Card accepted',[('WHEN','the provider accepts the card'),('THEN','the system creates the order')]),('Card declined',[('WHEN','the provider declines the card'),('THEN','the system keeps the cart and shows the reason')])]),
 ('Order total','The system SHALL compute the total from items, shipping, tax and discounts.',[('Total shown',[('WHEN','the user opens the checkout'),('THEN','the system shows each part of the total')])]),
 ('Guest checkout','The system SHALL let a user buy without an account.',[('Guest',[('WHEN','the user picks "Continue as guest"'),('THEN','the system asks only for email and address')])]),
 ('Order confirmation','The system SHALL email a confirmation after each order.',[('Order placed',[('WHEN','the system creates an order'),('THEN','the system emails the order number and items')])]),
 ('Address validation','The system SHALL check the shipping address before payment.',[('Unknown postcode',[('WHEN','the postcode does not exist'),('THEN','the system asks the user to fix it')])])])
filler=['accessibility','analytics','api-keys','billing','cart','catalog','discounts','export','feature-flags','file-storage','health-checks','import','inventory','invitations','localization','media-upload','notifications','onboarding','orders','permissions','pricing','rate-limiting','recommendations','refunds','reporting','returns','reviews','scheduling','search','settings','shipping','support-tickets','teams','theming','user-profile','webhooks','wishlist']
verbs=['shows','stores','sends','updates','checks','lists','removes','creates']
for cap in filler:
    n=random.choice([2,3,4,5,6,6,7,8,9,11,13])
    reqs=[]
    for i in range(n):
        nm=f'{cap.replace("-"," ").capitalize()} rule {i+1}'
        sc=[(f'Case {k+1}',[('WHEN',f'the user does step {k+1} in {cap}'),('THEN',f'the system {random.choice(verbs)} the {cap} record')]+([('AND','records the change')] if random.random()<.6 else [])) for k in range(random.choice([1,2,3,3,4]))]
        reqs.append((nm,f'The system SHALL handle {cap} case {i+1}.',sc))
    spec(cap,f'{cap} behaviour.',reqs)

def change(name,proposal,deltas=None,tasks=(0,0),design=None):
    d=f'{R}/changes/{name}'; os.makedirs(d,exist_ok=True)
    open(d+'/proposal.md','w').write(f'## Why\n{proposal}\n\n## What Changes\n- {proposal}\n')
    if design: open(d+'/design.md','w').write(design)
    if tasks[1]:
        open(d+'/tasks.md','w').write('## 1. Work\n'+''.join(f'- [{"x" if i<tasks[0] else " "}] 1.{i+1} Task {i+1}\n' for i in range(tasks[1])))
    for cap,body in (deltas or {}).items():
        os.makedirs(f'{d}/specs/{cap}',exist_ok=True); open(f'{d}/specs/{cap}/spec.md','w').write(body)

login_mod=req('Login',AUTH[0][1],AUTH[0][2]+[('Slow identity provider',[('WHEN','the identity provider answers after 30 seconds'),('THEN','the system refreshes the token before it expires')])])
change('fix-login-timeout','Users lose their session while the identity provider is slow.',{
 'auth':'## ADDED Requirements\n'+'### Requirement: Session expiry message\nThe system SHALL tell the user why the session ended.\n\n#### Scenario: Expired\n- **WHEN** the session expires\n\n'
   +'## MODIFIED Requirements\n'+login_mod
   +req('Session lifetime','The system SHALL end a session after 4 hours without activity.',AUTH[3][2])
   +'## REMOVED Requirements\n### Requirement: Remember me\n**Reason**: Long sessions conflict with the new expiry rules.\n**Migration**: Users sign in again after 4 hours.\n\n'
   +'## RENAMED Requirements\n- FROM: `### Requirement: Password reset`\n- TO: `### Requirement: Password recovery`\n',
 'audit-log':'## ADDED Requirements\n'+req('Session expiry events','The system SHALL store each session expiry with its reason.',[('Session expired',[('WHEN','a session expires'),('THEN','the system stores the account and the reason')])])},
 tasks=(3,9))
change('refactor-auth-session','Move session handling into one module.',{
 'auth':'## MODIFIED Requirements\n'+req('Login',AUTH[0][1],AUTH[0][2])},
 tasks=(0,6),design='## Decisions\n\nThe new module keeps the Remember me cookie for 30 days.\n')
GC=lambda n,t,s: req(n,t,[(s,[('WHEN','a customer uses a gift card'),('THEN','the system updates the balance')])])
change('add-gift-cards','Sell and redeem gift cards.',{
 'gift-cards':'## ADDED Requirements\n'+GC('Buy a gift card','The system SHALL sell gift cards from 10 to 500 euro.','Bought')+GC('Redeem a gift card','The system SHALL take a gift card as payment.','Redeemed')+GC('Gift card balance','The system SHALL show the remaining balance.','Balance'),
 'gift-card-ledger':'## ADDED Requirements\n'+GC('Ledger entries','The system SHALL record each balance change.','Entry')+GC('Ledger export','The system SHALL export the ledger monthly.','Export'),
 'checkout':'## ADDED Requirements\n'+GC('Pay with a gift card','The system SHALL let a user pay part of an order with a gift card.','Part payment')
   +'## MODIFIED Requirements\n'+req('Apply discount code','The system SHALL apply at most one discount code per order, and SHALL apply it before the gift card.',[('Code and card',[('WHEN','the user has a code and a gift card'),('THEN','the system applies the code first')])]),
 'refunds':'## ADDED Requirements\n'+GC('Refund to gift card','The system SHALL refund gift card payments to the same card.','Refund'),
 'notifications':'## ADDED Requirements\n'+GC('Gift card email','The system SHALL email the gift card code to the recipient.','Email'),
 'reporting':'## ADDED Requirements\n'+GC('Gift card sales report','The system SHALL report gift card sales per month.','Report'),
 'audit-log':'## ADDED Requirements\n'+GC('Gift card events','The system SHALL store each gift card redemption.','Event')},
 tasks=(0,24))
change('add-wishlist-sharing','Let users share a wishlist by link.',None,tasks=(0,0))
change('add-export-csv','Export invoices as CSV.',{'billing':'## ADDED Requirements\n'+req('Export invoices as CSV','The system SHALL export invoices in a date range as CSV.',[('Range',[('WHEN','the user picks a date range'),('THEN','the system downloads a CSV')])])},tasks=(12,12))
print(f'Created {target}. Open Tern there and run "OpenSpec: Dashboard".')
