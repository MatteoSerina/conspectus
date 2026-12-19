--!strict
-- Contract tests for lib/items.luau.
local check = require("./support/check")
local items = require("../lib/items")
local mapmodel = require("../lib/mapmodel")
local signals = require("../lib/signals")

local function card(name: string, line: number?): mapmodel.Card
	return { op = "ADDED", name = name, text = "", missing = false, scenarios = {}, line = line }
end
local function section(cap: string, cards: { mapmodel.Card }): mapmodel.Section
	return {
		capability = cap, is_new = false, before = 0, after = 0,
		counts = { added = 0, modified = 0, removed = 0, renamed = 0 }, cards = cards, unchanged = {},
	}
end

check.test("filter tiles ignores case", function()
	check.eq(items.filter_tiles({ "audit-log", "auth", "billing" }, "AU"), { "audit-log", "auth" })
	check.eq(items.filter_tiles({ "a", "b" }, ""), { "a", "b" })
end)

check.test("filter sections by capability or card name", function()
	local sections = { section("auth", { card("Login"), card("SSO") }), section("billing", { card("Login receipts"), card("Plans") }) }
	local out = items.filter_sections(sections, "login")
	check.eq(#out, 2)
	check.eq(#out[1].cards, 1)
	check.eq(#out[2].cards, 1)
	check.eq(#sections[1].cards, 2)
	check.eq(#items.filter_sections(sections, "auth")[1].cards, 2)
	check.eq(items.filter_sections(sections, "zzz"), {})
end)

check.test("today items", function()
	local list = items.today({ "auth", "billing" }, "auth", { card("Login", 7) }, "/r")
	check.eq(list, {
		{ kind = "tile", id = "auth" },
		{ kind = "tile", id = "billing" },
		{ kind = "card", id = "auth/Login", path = "/r/openspec/specs/auth/spec.md", line = 7 },
	})
	check.eq(#items.today({ "auth" }, nil, {}, "/r"), 1)
end)

check.test("change items: signals, then sections with their cards unless folded", function()
	local sig: signals.Signal = {
		level = "check", message = "m", label = "l", file = "openspec/changes/fix/specs/auth/spec.md", line = 5,
	}
	local list = items.change(
		"fix",
		{ sig },
		{ section("auth", { card("Login", 9) }), section("billing", { card("Plans", 2) }) },
		{ billing = true },
		"/r"
	)
	check.eq(list, {
		{ kind = "signal", id = "1", path = "/r/openspec/changes/fix/specs/auth/spec.md", line = 5 },
		{ kind = "section", id = "auth" },
		{ kind = "card", id = "auth/Login", path = "/r/openspec/changes/fix/specs/auth/spec.md", line = 9 },
		{ kind = "section", id = "billing" },
	})
end)

check.done("items_test")
