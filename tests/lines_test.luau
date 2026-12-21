--!strict
-- Contract tests for lib/lines.luau.
local check = require("./support/check")
local lines = require("../lib/lines")

local text = "## ADDED Requirements\n### Requirement: Login  \r\nThe system SHALL do it.\n\n- FROM: `### Requirement: Password reset`\nRemember me cookie\nRemember meals\n"

check.test("find_exact ignores trailing spaces and CR", function()
	check.eq(lines.find_exact(text, "### Requirement: Login"), 2)
	check.eq(lines.find_exact(text, "## ADDED Requirements"), 1)
	check.eq(lines.find_exact(text, "### Requirement: Log"), nil)
	check.eq(lines.find_exact(nil, "x"), nil)
end)

check.test("find_contains", function()
	check.eq(lines.find_contains(text, "`### Requirement: Password reset`"), 5)
	check.eq(lines.find_contains(text, "nothing"), nil)
	check.eq(lines.find_contains(nil, "x"), nil)
	check.eq(lines.find_contains(text, ""), nil)
end)

check.test("find_word needs word boundaries", function()
	check.eq(lines.find_word(text, "Remember me"), 6)
	check.eq(lines.find_word("Remember meals", "Remember me"), nil)
	check.eq(lines.find_word("x\nkeeps the Remember me.", "Remember me"), 2)
	check.eq(lines.find_word("remember me", "Remember me"), nil)
	check.eq(lines.find_word(nil, "a"), nil)
end)

check.done("lines_test")
