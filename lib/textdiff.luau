--!strict
-- Word-level difference between the old and the new text of a modified requirement.
-- Contract: tests/textdiff_test.luau. Design: D16.

export type Part = { kind: string, text: string } -- kind: "same" | "del" | "ins"

local textdiff = {}

-- Splits both texts into words (runs of non-space characters) and returns the parts in reading order.
-- Adjacent words of the same kind are joined with one space. Inside a replaced stretch, "del" comes
-- before "ins". Identical texts give one "same" part; two empty texts give {}.
-- When (#old words) * (#new words) > 250000, returns { del = whole old text, ins = whole new text },
-- each part present only when its text is not empty, with words joined by one space.
function textdiff.words(old: string, new: string): { Part }
	error("TODO: implement textdiff.words (see tests/textdiff_test.luau)")
end

return textdiff
