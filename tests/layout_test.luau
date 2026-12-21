--!strict
-- Contract tests for lib/layout.luau.
local check = require("./support/check")
local layout = require("../lib/layout")

check.test("flex columns from the real ids", function()
	-- Short ids fill a wide row with many tiles; one wide id thins the row out.
	check.eq(layout.flex_columns({ "auth", "checkout", "audit-log" }, 160), 10)
	check.eq(layout.flex_columns({ "very-long-capability-name-here", "auth" }, 160), 6)
	check.eq(layout.flex_columns({}, 160), 9)
	-- A narrow pane still fits one tile per row.
	check.eq(layout.flex_columns({ "auth", "checkout" }, 12), 1)
	check.eq(layout.flex_columns({ "a", "b" }, 400), 44)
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
