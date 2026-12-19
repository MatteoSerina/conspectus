--!strict
-- Review signals of one change: issues from `openspec validate` plus Conspectus's own checks.
-- Contract: tests/signals_test.luau, with real output in tests/fixtures/shop-api/. Design: D17.

local mapcli = require("./mapcli")
local lines = require("./lines")

export type Signal = {
	level: string, -- "block": archive would fail; "check": a person should look
	capability: string?,
	requirement: string?,
	message: string, -- shown after the requirement name
	label: string, -- short text shown on the requirement card
	file: string, -- path relative to the project root
	line: number?,
}

export type Input = {
	change: string,
	has_specs: boolean, -- the change folder has a specs/ folder
	deltas: { mapcli.Delta },
	current: { [string]: { mapcli.Requirement } }, -- current requirements of every touched capability that exists
	known: { [string]: boolean }, -- ids of every current spec
	issues: { mapcli.Issue },
	texts: { [string]: string }, -- path relative to the root -> text, for this change's files and the other open changes' files
	others: { string }, -- names of the other open changes, A to Z
}

local signals = {}

-- The candidate with the smallest edit distance (Levenshtein, on lowercase text) to `name`.
-- Ties go to the earlier candidate. nil when `candidates` is empty.
function signals.closest(name: string, candidates: { string }): string?
	error("TODO: implement signals.closest (see tests/signals_test.luau)")
end

-- The location shown in the signal list: `file` without "openspec/changes/<change>/" and then without
-- a leading "specs/"; a file of another change keeps "<other>/". Then ":" .. line when line is set.
-- "openspec/changes/fix/specs/auth/spec.md", 5 -> "auth/spec.md:5"
-- "openspec/changes/other/design.md", 3 -> "other/design.md:3"
function signals.where(sig: Signal, change: string): string
	error("TODO: implement signals.where (see tests/signals_test.luau)")
end

-- All signals of the change, "block" signals first, then "check" signals. Inside a level, in this order:
-- 1. validate issues, in their order (see design D17 for the mapping and the skipped issues);
-- 2. for each delta, in delta order, the own rules in this order: not found, text only, mention, overlap.
-- Exact duplicates are dropped.
function signals.compute(input: Input): { Signal }
	error("TODO: implement signals.compute (see tests/signals_test.luau)")
end

return signals
