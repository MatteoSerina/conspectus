--!strict
-- Contract tests for lib/nav.luau: the keyboard table of design D18.
local check = require("./support/check")
local nav = require("../lib/nav")

local C = { rail = 4, items = 10, signals = 3 }
local function press(n: nav.Nav, name: string, text: string?, counts: nav.Counts?): nav.Result
	return nav.key(n, { name = name, text = text }, counts or C)
end

check.test("new", function()
	check.eq(nav.new(), { area = "rail", rail = 1, item = 1, typing = false, filter = "" })
end)

check.test("rail moves select a change", function()
	local r = press(nav.new(), "down")
	check.eq(r.nav.rail, 2)
	check.eq(r.effect, "rail")
	check.eq(r.changed, true)
	r = press(r.nav, "k")
	check.eq(r.nav.rail, 1)
	r = press(r.nav, "up")
	check.eq(r.changed, false)
	check.eq(r.effect, nil)
	local last = nav.new()
	last.rail = 4
	check.eq(press(last, "j").changed, false)
end)

check.test("areas", function()
	local r = press(nav.new(), "right")
	check.eq(r.nav.area, "map")
	check.eq(press(r.nav, "right").changed, false)
	check.eq(press(r.nav, "h").nav.area, "rail")
	check.eq(press(nav.new(), "enter").nav.area, "map")
	check.eq(press(nav.new(), "right", nil, { rail = 1, items = 0, signals = 0 }).changed, false)
end)

check.test("map cursor and activate", function()
	local n = nav.new()
	n.area = "map"
	local r = press(n, "down")
	check.eq(r.nav.item, 2)
	check.eq(press(r.nav, "up").nav.item, 1)
	check.eq(press(n, "up").changed, false)
	n.item = 10
	check.eq(press(n, "j").changed, false)
	local a = press(n, "enter")
	check.eq(a.effect, "activate")
	check.eq(a.changed, true)
end)

check.test("n walks the signals and wraps", function()
	local r = press(nav.new(), "n")
	check.eq(r.nav.area, "map")
	check.eq(r.nav.item, 1)
	r = press(r.nav, "n")
	check.eq(r.nav.item, 2)
	r = press(press(r.nav, "n").nav, "n")
	check.eq(r.nav.item, 1)
	check.eq(press(nav.new(), "n", nil, { rail = 2, items = 4, signals = 0 }).changed, false)
end)

check.test("artifacts only for a change, refresh always", function()
	check.eq(press(nav.new(), "p").effect, nil)
	local n = nav.new()
	n.rail = 2
	check.eq(press(n, "p").effect, "proposal")
	check.eq(press(n, "d").effect, "design")
	check.eq(press(n, "t").effect, "tasks")
	check.eq(press(n, "t").changed, false)
	check.eq(press(nav.new(), "r").effect, "refresh")
end)

check.test("filter typing", function()
	local r = press(nav.new(), "/", "/")
	check.eq(r.nav.typing, true)
	r = press(r.nav, "a", "a")
	r = press(r.nav, "u", "u")
	check.eq(r.nav.filter, "au")
	check.eq(r.effect, "filter")
	check.eq(press(r.nav, "j", "j").nav.filter, "auj")
	r = press(r.nav, "backspace")
	check.eq(r.nav.filter, "a")
	r = press(r.nav, "enter")
	check.eq(r.nav.typing, false)
	check.eq(r.nav.filter, "a")
	local typing = press(nav.new(), "/", "/").nav
	typing.filter = "x"
	local e = press(typing, "escape")
	check.eq(e.nav.typing, false)
	check.eq(e.nav.filter, "")
	check.eq(e.effect, "filter")
end)

check.test("escape clears the filter, then goes back to today", function()
	local n = nav.new()
	n.rail = 3
	n.area = "map"
	n.filter = "au"
	local r = press(n, "escape")
	check.eq(r.nav.filter, "")
	check.eq(r.effect, "filter")
	r = press(r.nav, "esc")
	check.eq(r.nav.rail, 1)
	check.eq(r.nav.area, "rail")
	check.eq(r.effect, "rail")
	check.eq(press(r.nav, "escape").changed, false)
end)

check.test("matrix in the capability index", function()
	-- A1: 7 tiles in a 3-column grid, then 5 card items, one per row.
	local G = { rail = 4, items = 12, signals = 3, tiles = 7, columns = 3 }
	local n = nav.new()
	n.area = "map"

	-- Sideways: right stops at the end of the row, left stops at the rail.
	n.item = 2
	local r = press(n, "right", nil, G)
	check.eq(r.nav.item, 3)
	check.eq(press(r.nav, "right", nil, G).nav.item, 3)
	check.eq(press(r.nav, "left", nil, G).nav.item, 2)
	r = press(r.nav, "left", nil, G)
	check.eq(r.nav.item, 2)
	r = press(r.nav, "left", nil, G)
	check.eq(r.nav.item, 1)
	check.eq(press(r.nav, "left", nil, G).nav.area, "rail")

	-- Rows: down goes one row, then steps into the cards when the row has no tile there.
	n.item = 1
	r = press(n, "down", nil, G)
	check.eq(r.nav.item, 4)
	r = press(r.nav, "down", nil, G)
	check.eq(r.nav.item, 7)
	r = press(r.nav, "down", nil, G)
	check.eq(r.nav.item, 8)
	r = press(r.nav, "up", nil, G)
	check.eq(r.nav.item, 7)
	r = press(r.nav, "up", nil, G)
	check.eq(r.nav.item, 4)
	r = press(r.nav, "up", nil, G)
	check.eq(r.nav.item, 1)
	check.eq(press(r.nav, "up", nil, G).nav.item, 1)

	-- Outside the tile region the cards are one per row: left goes back to the rail.
	n.item = 8
	check.eq(press(n, "right", nil, G).changed, false)
	check.eq(press(n, "left", nil, G).nav.area, "rail")

	-- Right from the rail still enters the map.
	check.eq(press(nav.new(), "right", nil, G).nav.area, "map")
end)

check.test("clamp", function()
	local n = nav.new()
	n.rail = 9
	n.item = 40
	n.area = "map"
	check.eq(nav.clamp(n, { rail = 3, items = 5, signals = 0 }), { area = "map", rail = 3, item = 5, typing = false, filter = "" })
	check.eq(nav.clamp(n, { rail = 3, items = 0, signals = 0 }).area, "rail")
end)

check.test("other keys change nothing", function()
	local r = press(nav.new(), "x", "x")
	check.eq(r.changed, false)
	check.eq(r.effect, nil)
end)

check.done("nav_test")
