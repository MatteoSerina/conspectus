--!strict
-- Keyboard state of the panel: which area has the cursor, the selected rail entry, the cursor in the
-- map, and the filter. Pure: the block's key hook calls nav.key and then runs the returned effect.
-- Contract: tests/nav_test.luau. Design: D18.

export type Nav = {
	area: string, -- "rail" | "map"
	rail: number, -- 1 = "Product today", 2.. = the open changes in rail order
	item: number, -- 1-based index into the map items (lib/items.luau)
	typing: boolean, -- the filter takes the typed text
	filter: string,
}
export type Counts = { rail: number, items: number, signals: number }
export type Key = { name: string, text: string? }
-- effect: nil | "rail" | "activate" | "filter" | "proposal" | "design" | "tasks" | "refresh"
export type Result = { nav: Nav, effect: string?, changed: boolean }

local nav = {}

function nav.new(): Nav
	error("TODO: implement nav.new (see tests/nav_test.luau)")
end

-- A copy with rail in 1..counts.rail and item in 1..max(1, counts.items). area becomes "rail"
-- when counts.items is 0.
function nav.clamp(n: Nav, counts: Counts): Nav
	error("TODO: implement nav.clamp (see tests/nav_test.luau)")
end

-- Applies one key press. Never changes `n`; returns a new Nav. See design D18 for the full table.
function nav.key(n: Nav, key: Key, counts: Counts): Result
	error("TODO: implement nav.key (see tests/nav_test.luau)")
end

return nav
