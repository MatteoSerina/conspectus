--!strict
-- Turns the deltas of one change and the current specs into the sections and cards of the map.
-- Contract: tests/mapmodel_test.luau. Design: D16.

local mapcli = require("./mapcli")
local lines = require("./lines")

-- mark: "same" | "added" | "removed" | "changed"
export type ScenarioView = { name: string, mark: string, text: string }
export type Card = {
	op: string, -- "CURRENT" (today view), "ADDED", "MODIFIED", "REMOVED" or "RENAMED"
	name: string, -- the name after the change; for RENAMED the new name
	from: string?, -- RENAMED only: the old name
	text: string,
	old_text: string?, -- MODIFIED only, and only when the text changed
	missing: boolean, -- MODIFIED, REMOVED or RENAMED whose target is not in the current spec
	scenarios: { ScenarioView },
	line: number?, -- line of the requirement in its file
}
export type Counts = { added: number, modified: number, removed: number, renamed: number }
export type Section = {
	capability: string,
	is_new: boolean, -- the capability has no current spec
	before: number, -- requirements today
	after: number, -- requirements after the change
	counts: Counts,
	cards: { Card },
	unchanged: { string }, -- names of current requirements the change does not touch, in spec order
}

local mapmodel = {}

-- Cards of the today view: one "CURRENT" card per requirement, in order, every scenario "same",
-- `line` = line of "### Requirement: <name>" in `spec_text` (lines.find_exact).
function mapmodel.today_cards(reqs: { mapcli.Requirement }, spec_text: string?): { Card }
	error("TODO: implement mapmodel.today_cards (see tests/mapmodel_test.luau)")
end

-- One section per capability, in the order the capabilities first appear in `deltas`; cards in delta order.
-- `current[cap]` holds the current requirements of each existing capability; nil means a new capability.
-- `delta_texts[cap]` holds the text of the change's specs/<cap>/spec.md, for the `line` of each card:
-- the line of "### Requirement: <name>", or for RENAMED the first line containing "`### Requirement: <from>`".
-- Cards:
--   ADDED: text = new text, every scenario "same".
--   MODIFIED, target found: text = new text, old_text = old text when it differs; each new scenario is
--     "same" (same name and text), "changed" (same name, other text) or "added"; then each old scenario
--     whose name is gone, as "removed" with its old text.
--   MODIFIED, target missing: missing = true, text = new text, every scenario "same".
--   REMOVED, target found: text = old text, every old scenario "removed".
--   REMOVED, target missing: missing = true, text = the delta's text (the reason), no scenarios.
--   RENAMED, target found: name = new name, from = old name, text = old text, every old scenario "same".
--   RENAMED, target missing: missing = true, text = "", no scenarios.
-- Counts count deltas by op. before = #current[cap] (0 when new).
-- after = before + ADDED - REMOVED whose target was found.
-- unchanged = current names that no delta names (RENAMED names its old name).
function mapmodel.sections(
	deltas: { mapcli.Delta },
	current: { [string]: { mapcli.Requirement } },
	delta_texts: { [string]: string }
): { Section }
	error("TODO: implement mapmodel.sections (see tests/mapmodel_test.luau)")
end

-- A new array: first the sections whose capability has signal_count > 0, then new capabilities,
-- then the rest; capability names A to Z inside each group.
function mapmodel.order(sections: { Section }, signal_count: { [string]: number }): { Section }
	error("TODO: implement mapmodel.order (see tests/mapmodel_test.luau)")
end

-- true when a change view should start with every section folded: more than 3 sections.
function mapmodel.starts_folded(count: number): boolean
	error("TODO: implement mapmodel.starts_folded (see tests/mapmodel_test.luau)")
end

-- Sum of the counts per capability over the sections of several changes.
function mapmodel.marks(changes: { { Section } }): { [string]: Counts }
	error("TODO: implement mapmodel.marks (see tests/mapmodel_test.luau)")
end

return mapmodel
