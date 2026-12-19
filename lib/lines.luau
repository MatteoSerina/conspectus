--!strict
-- Finds line numbers in markdown text.
-- Contract: tests/lines_test.luau. Design: D23.

local lines = {}

-- 1-based number of the first line that equals `wanted` after removing trailing spaces and tabs.
-- nil when `text` is nil or no line matches.
function lines.find_exact(text: string?, wanted: string): number?
	error("TODO: implement lines.find_exact (see tests/lines_test.luau)")
end

-- 1-based number of the first line that contains `part` as plain text. nil when none.
function lines.find_contains(text: string?, part: string): number?
	error("TODO: implement lines.find_contains (see tests/lines_test.luau)")
end

-- 1-based number of the first line that contains `word` as plain text, case-sensitive, where the
-- characters right before and after the match are not letters, digits or "_". nil when none.
function lines.find_word(text: string?, word: string): number?
	error("TODO: implement lines.find_word (see tests/lines_test.luau)")
end

return lines
