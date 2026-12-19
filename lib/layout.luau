--!strict
-- Number of grid columns for a pane width. The stylesheet has one class per column count.
-- Contract: tests/layout_test.luau. Design: D21.

local layout = {}

-- Columns of the capability index in the today view: floor((cols - 72) / 18), between 2 and 8.
function layout.tile_columns(cols: number): number
	error("TODO: implement layout.tile_columns (see tests/layout_test.luau)")
end

-- Columns of the index strip in the change view: floor((cols - 30) / 12), between 3 and 12.
function layout.strip_columns(cols: number): number
	error("TODO: implement layout.strip_columns (see tests/layout_test.luau)")
end

-- Columns of requirement cards in a section: floor((cols - 30) / 36), between 1 and 4.
function layout.card_columns(cols: number): number
	error("TODO: implement layout.card_columns (see tests/layout_test.luau)")
end

return layout
