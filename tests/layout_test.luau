--!strict
-- Contract tests for lib/layout.luau.
local check = require("./support/check")
local layout = require("../lib/layout")

check.test("tile columns", function()
	check.eq(layout.tile_columns(160), 4)
	check.eq(layout.tile_columns(80), 2)
	check.eq(layout.tile_columns(400), 8)
end)

check.test("strip columns", function()
	check.eq(layout.strip_columns(160), 10)
	check.eq(layout.strip_columns(40), 3)
	check.eq(layout.strip_columns(300), 12)
end)

check.test("card columns", function()
	check.eq(layout.card_columns(160), 3)
	check.eq(layout.card_columns(50), 1)
	check.eq(layout.card_columns(300), 4)
end)

check.done("layout_test")
