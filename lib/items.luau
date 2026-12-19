--!strict
-- The list of selectable things in the map area, top to bottom. The view and the keyboard share it:
-- the view gives the node of item i the action "item=<i>", and the cursor `nav.item` points into it.
-- Contract: tests/items_test.luau. Design: D18.

local mapmodel = require("./mapmodel")
local signals = require("./signals")

-- kind: "tile" | "card" | "signal" | "section"
export type Item = { kind: string, id: string, path: string?, line: number? }

local items = {}

-- Capability ids that contain `filter`, ignoring case, in the given order. "" keeps all.
function items.filter_tiles(ids: { string }, filter: string): { string }
	error("TODO: implement items.filter_tiles (see tests/items_test.luau)")
end

-- Sections filtered by `filter`, ignoring case. A section whose capability matches stays whole.
-- Otherwise it keeps only the cards whose name matches, and it is dropped when none match.
-- "" keeps all. Returns new section tables; the input is not changed.
function items.filter_sections(sections: { mapmodel.Section }, filter: string): { mapmodel.Section }
	error("TODO: implement items.filter_sections (see tests/items_test.luau)")
end

-- Today view: one "tile" per capability id (id = capability), then, when `capability` is set,
-- one "card" per card (id = capability .. "/" .. name, path = root .. "/openspec/specs/<capability>/spec.md",
-- line = card.line).
function items.today(tiles: { string }, capability: string?, cards: { mapmodel.Card }, root: string): { Item }
	error("TODO: implement items.today (see tests/items_test.luau)")
end

-- Change view: one "signal" per signal (id = tostring(index), path = root .. "/" .. file, line), then for each
-- section a "section" item (id = capability) followed, unless folded[capability], by one "card" per card
-- (id = capability .. "/" .. name, path = root .. "/openspec/changes/<change>/specs/<capability>/spec.md", line).
function items.change(
	change: string,
	sigs: { signals.Signal },
	sections: { mapmodel.Section },
	folded: { [string]: boolean },
	root: string
): { Item }
	error("TODO: implement items.change (see tests/items_test.luau)")
end

return items
