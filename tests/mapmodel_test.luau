--!strict
-- Contract tests for lib/mapmodel.luau, on the shop-api example project.
local check = require("./support/check")
local json = require("./support/json")
local mapcli = require("../lib/mapcli")
local mapmodel = require("../lib/mapmodel")
local texts = require("./fixtures/shop-api/texts")

local auth = mapcli.decode_spec(json.decode(require("./fixtures/shop-api/spec-auth")))
local audit = mapcli.decode_spec(json.decode(require("./fixtures/shop-api/spec-audit-log")))
local checkout = mapcli.decode_spec(json.decode(require("./fixtures/shop-api/spec-checkout")))
local fix = mapcli.decode_deltas(json.decode(require("./fixtures/shop-api/change-fix-login-timeout")))
local gift = mapcli.decode_deltas(json.decode(require("./fixtures/shop-api/change-add-gift-cards")))
-- Current requirements of the existing capabilities that add-gift-cards touches. Only checkout and audit-log matter here.
local gift_current = { checkout = checkout, ["audit-log"] = audit, refunds = {}, notifications = {}, reporting = {} }

local function delta_texts(change: string, caps: { string }): { [string]: string }
	local out = {}
	for _, cap in caps do
		out[cap] = texts["openspec/changes/" .. change .. "/specs/" .. cap .. "/spec.md"]
	end
	return out
end

local fix_sections =
	mapmodel.sections(fix, { auth = auth, ["audit-log"] = audit }, delta_texts("fix-login-timeout", { "auth", "audit-log" }))

check.test("one section per capability, in delta order", function()
	check.eq(#fix_sections, 2)
	check.eq(fix_sections[1].capability, "audit-log")
	check.eq(fix_sections[2].capability, "auth")
end)

check.test("section counts and sizes", function()
	local a = fix_sections[2]
	check.eq(a.is_new, false)
	check.eq(a.before, 5)
	check.eq(a.after, 5)
	check.eq(a.counts, { added = 1, modified = 2, removed = 1, renamed = 1 })
	check.eq(a.unchanged, { "Single sign-on" })
	local log = fix_sections[1]
	check.eq(log.before, 4)
	check.eq(log.after, 5)
	check.eq(log.unchanged, { "Login events", "Admin actions", "Retention", "Export" })
end)

check.test("added card", function()
	local c = fix_sections[2].cards[1]
	check.eq(c.op, "ADDED")
	check.eq(c.name, "Session expiry message")
	check.eq(c.line, 2)
	check.eq(c.missing, false)
	check.eq(c.scenarios, { { name = "Expired", mark = "same", text = "- **WHEN** the session expires" } })
end)

check.test("modified card with a new scenario", function()
	local c = fix_sections[2].cards[2]
	check.eq(c.op, "MODIFIED")
	check.eq(c.name, "Login")
	check.eq(c.line, 9)
	check.eq(c.old_text, nil)
	check.eq(c.scenarios[1].mark, "same")
	check.eq(c.scenarios[2].mark, "same")
	check.eq(c.scenarios[3].name, "Slow identity provider")
	check.eq(c.scenarios[3].mark, "added")
end)

check.test("modified card with a new text", function()
	local c = fix_sections[2].cards[3]
	check.eq(c.name, "Session lifetime")
	check.eq(c.line, 27)
	check.eq(c.text, "The system SHALL end a session after 4 hours without activity.")
	check.eq(c.old_text, "The system SHALL end a session after 8 hours without activity.")
end)

check.test("removed and renamed cards", function()
	local removed = fix_sections[2].cards[4]
	check.eq(removed.op, "REMOVED")
	check.eq(removed.line, 39)
	check.eq(removed.text, 'The system SHALL keep the session for 30 days when the user ticks "Remember me".')
	check.eq(removed.scenarios[1].mark, "removed")
	local renamed = fix_sections[2].cards[5]
	check.eq(renamed.op, "RENAMED")
	check.eq(renamed.name, "Password recovery")
	check.eq(renamed.from, "Password reset")
	check.eq(renamed.line, 44)
	check.eq(#renamed.scenarios, 2)
end)

check.test("missing target and new capabilities", function()
	local sections = mapmodel.sections(gift, gift_current, delta_texts("add-gift-cards", { "checkout" }))
	check.eq(#sections, 7)
	local by: { [string]: mapmodel.Section } = {}
	for _, s in sections do
		by[s.capability] = s
	end
	check.eq(by["gift-cards"].is_new, true)
	check.eq(by["gift-cards"].before, 0)
	check.eq(by["gift-cards"].after, 3)
	local missing = by.checkout.cards[2]
	check.eq(missing.name, "Apply discount code")
	check.eq(missing.missing, true)
	check.eq(missing.line, 10)
	check.eq(by.checkout.after, 7)
end)

check.test("order: signals, then new, then the rest", function()
	local sections = mapmodel.sections(gift, gift_current, {})
	local names = {}
	for _, s in mapmodel.order(sections, { checkout = 1 }) do
		table.insert(names, s.capability)
	end
	check.eq(names, { "checkout", "gift-card-ledger", "gift-cards", "audit-log", "notifications", "refunds", "reporting" })
end)

check.test("folding and marks", function()
	check.eq(mapmodel.starts_folded(3), false)
	check.eq(mapmodel.starts_folded(4), true)
	local marks = mapmodel.marks({ fix_sections, fix_sections })
	check.eq(marks.auth, { added = 2, modified = 4, removed = 2, renamed = 2 })
end)

check.test("today cards", function()
	local cards = mapmodel.today_cards(auth, "# auth\n\n### Requirement: Login\n")
	check.eq(#cards, 5)
	check.eq(cards[1].op, "CURRENT")
	check.eq(cards[1].line, 3)
	check.eq(cards[2].line, nil)
end)

check.done("mapmodel_test")
