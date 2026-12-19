--!strict
-- Contract tests for lib/textdiff.luau.
local check = require("./support/check")
local textdiff = require("../lib/textdiff")

check.test("one word replaced", function()
	check.eq(
		textdiff.words(
			"The system SHALL end a session after 8 hours without activity.",
			"The system SHALL end a session after 4 hours without activity."
		),
		{
			{ kind = "same", text = "The system SHALL end a session after" },
			{ kind = "del", text = "8" },
			{ kind = "ins", text = "4" },
			{ kind = "same", text = "hours without activity." },
		}
	)
end)

check.test("words added at the end", function()
	check.eq(textdiff.words("Read the root.", "Read the root and  the preset."), {
		{ kind = "same", text = "Read the" },
		{ kind = "del", text = "root." },
		{ kind = "ins", text = "root and the preset." },
	})
end)

check.test("identical and empty texts", function()
	check.eq(textdiff.words("a  b", "a b"), { { kind = "same", text = "a b" } })
	check.eq(textdiff.words("", ""), {})
	check.eq(textdiff.words("", "new text"), { { kind = "ins", text = "new text" } })
end)

check.test("very long texts fall back to whole replacement", function()
	local a, b = {}, {}
	for i = 1, 600 do
		table.insert(a, "a" .. i)
		table.insert(b, "b" .. i)
	end
	local parts = textdiff.words(table.concat(a, " "), table.concat(b, " "))
	check.eq(#parts, 2)
	check.eq(parts[1].kind, "del")
	check.eq(parts[2].kind, "ins")
end)

check.done("textdiff_test")
