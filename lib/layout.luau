--!strict
-- Number of grid columns for a pane width. The stylesheet has one class per column count.
-- Contract: tests/layout_test.luau. Design: D21.

local layout = {}

-- Columns of the capability index in the today view: floor((cols - 72) / 18), between 2 and 8.
function layout.tile_columns(cols: number): number
	local n = math.floor((cols - 72) / 18)
	if n < 2 then return 2 end
	if n > 8 then return 8 end
	return n
end

-- Columns of the index strip in the change view: floor((cols - 30) / 12), between 3 and 12.
function layout.strip_columns(cols: number): number
	local n = math.floor((cols - 30) / 12)
	if n < 3 then return 3 end
	if n > 12 then return 12 end
	return n
end

-- Columns of requirement cards in a section: floor((cols - 30) / 36), between 1 and 4.
function layout.card_columns(cols: number): number
	local n = math.floor((cols - 30) / 36)
	if n < 1 then return 1 end
	if n > 4 then return 4 end
	return n
end

return layout