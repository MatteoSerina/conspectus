--!strict
-- Contract tests for lib/signals.luau, on the shop-api example project and real validate output.
local check = require("./support/check")
local json = require("./support/json")
local mapcli = require("../lib/mapcli")
local signals = require("../lib/signals")
local texts = require("./fixtures/shop-api/texts")

local SPECS: { [string]: string } = {
	auth = require("./fixtures/shop-api/spec-auth"),
	["audit-log"] = require("./fixtures/shop-api/spec-audit-log"),
	checkout = require("./fixtures/shop-api/spec-checkout"),
}
local CHANGES: { [string]: string } = {
	["fix-login-timeout"] = require("./fixtures/shop-api/change-fix-login-timeout"),
	["add-gift-cards"] = require("./fixtures/shop-api/change-add-gift-cards"),
}
local VALIDATE: { [string]: string } = {
	["fix-login-timeout"] = require("./fixtures/shop-api/validate-fix-login-timeout"),
	["add-gift-cards"] = require("./fixtures/shop-api/validate-add-gift-cards"),
	["add-wishlist-sharing"] = require("./fixtures/shop-api/validate-add-wishlist-sharing"),
}
local function spec(id: string): { mapcli.Requirement }
	return mapcli.decode_spec(json.decode(SPECS[id]))
end
local function deltas(change: string): { mapcli.Delta }
	return mapcli.decode_deltas(json.decode(CHANGES[change]))
end
local function issues(change: string): { mapcli.Issue }
	return mapcli.decode_issues(json.decode(VALIDATE[change]))
end

local known = {}
for _, s in json.decode(require("./fixtures/shop-api/list-specs")).specs do
	known[s.id] = true
end
local OPEN = { "add-export-csv", "add-gift-cards", "add-wishlist-sharing", "fix-login-timeout", "refactor-auth-session" }
local function others(change: string): { string }
	local out = {}
	for _, n in OPEN do
		if n ~= change then
			table.insert(out, n)
		end
	end
	return out
end

local fix = signals.compute({
	change = "fix-login-timeout",
	has_specs = true,
	deltas = deltas("fix-login-timeout"),
	current = { auth = spec("auth"), ["audit-log"] = spec("audit-log") },
	known = known,
	issues = issues("fix-login-timeout"),
	texts = texts,
	others = others("fix-login-timeout"),
})

check.test("fix-login-timeout has four checks in order", function()
	check.eq(#fix, 4)
	check.eq(fix[1], {
		level = "check", capability = "auth", requirement = "Session expiry message",
		message = 'scenario "Expired" has no THEN', label = "THEN missing",
		file = "openspec/changes/fix-login-timeout/specs/auth/spec.md", line = 5,
	})
	check.eq(fix[2], {
		level = "check", capability = "auth", requirement = "Login",
		message = "is also changed by refactor-auth-session", label = "also in refactor-auth-session",
		file = "openspec/changes/fix-login-timeout/specs/auth/spec.md", line = 9,
	})
	check.eq(fix[3], {
		level = "check", capability = "auth", requirement = "Session lifetime",
		message = "the text changed, but the scenarios did not", label = "scenarios unchanged",
		file = "openspec/changes/fix-login-timeout/specs/auth/spec.md", line = 27,
	})
	check.eq(fix[4], {
		level = "check", capability = "auth", requirement = "Remember me",
		message = "is removed, but refactor-auth-session still names it", label = "named in refactor-auth-session",
		file = "openspec/changes/refactor-auth-session/design.md", line = 3,
	})
end)

check.test("missing target blocks and names the closest requirement", function()
	local gift = signals.compute({
		change = "add-gift-cards",
		has_specs = true,
		deltas = deltas("add-gift-cards"),
		current = { checkout = spec("checkout"), ["audit-log"] = spec("audit-log"), refunds = {}, notifications = {}, reporting = {} },
		known = known,
		issues = issues("add-gift-cards"),
		texts = texts,
		others = others("add-gift-cards"),
	})
	check.eq(#gift, 1)
	check.eq(gift[1], {
		level = "block", capability = "checkout", requirement = "Apply discount code",
		message = 'does not exist in checkout. Closest: "Discount codes"', label = "not in checkout",
		file = "openspec/changes/add-gift-cards/specs/checkout/spec.md", line = 10,
	})
end)

check.test("a change with only a proposal has no signal", function()
	local wish = signals.compute({
		change = "add-wishlist-sharing", has_specs = false, deltas = {}, current = {}, known = known,
		issues = issues("add-wishlist-sharing"), texts = texts, others = others("add-wishlist-sharing"),
	})
	check.eq(wish, {})
end)

check.test("validate messages are shortened", function()
	local out = signals.compute({
		change = "c", has_specs = true, deltas = {}, current = {}, known = {}, texts = {
			["openspec/changes/c/specs/auth/spec.md"] = "### Requirement: No scenario here\n\n#### Scenario: Only then\n",
		}, others = {},
		issues = {
			{ level = "WARNING", path = "auth/spec.md", message = 'ADDED "No when here": scenario "Only then" is missing a WHEN/GIVEN step. A scenario needs a trigger and an outcome.' },
			{ level = "ERROR", path = "auth/spec.md", message = 'ADDED "No scenario here" must include at least one scenario' },
			{ level = "ERROR", path = "file", message = "Change must have at least one delta. No deltas found." },
			{ level = "INFO", path = "auth/spec.md", message = "Archive would refuse this delta: whatever" },
		},
	})
	check.eq(#out, 3)
	check.eq(out[1].level, "block")
	check.eq(out[1].message, "has no scenario")
	check.eq(out[1].label, "no scenario")
	check.eq(out[1].line, 1)
	check.eq(out[2].message, "Change must have at least one delta.")
	check.eq(out[2].file, "openspec/changes/c/proposal.md")
	check.eq(out[3].level, "check")
	check.eq(out[3].message, 'scenario "Only then" has no WHEN')
	check.eq(out[3].line, 3)
end)

check.test("unknown capability", function()
	local out = signals.compute({
		change = "c", has_specs = true, known = {}, current = {}, issues = {}, texts = {}, others = {},
		deltas = { { capability = "ghost", op = "REMOVED", name = "Thing", requirement = { name = "Thing", text = "", scenarios = {} } } },
	})
	check.eq(out[1].message, "targets a capability that does not exist: ghost")
	check.eq(out[1].label, "no such capability")
end)

check.test("closest and where", function()
	check.eq(signals.closest("Apply discount code", { "Payment", "Discount codes", "Order total" }), "Discount codes")
	check.eq(signals.closest("x", {}), nil)
	check.eq(signals.where(fix[1], "fix-login-timeout"), "auth/spec.md:5")
	check.eq(signals.where(fix[4], "fix-login-timeout"), "refactor-auth-session/design.md:3")
end)

check.done("signals_test")
