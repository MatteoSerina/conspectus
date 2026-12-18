--!strict
-- A cheap fingerprint of the OpenSpec folder. The panel calls the CLI only when it changes.
-- Contract: tests/signature_test.luau. Design: D1.

local files = require("./files")

local signature = {}

-- Builds one string from, in order:
-- 1. for each open change (files.open_changes): its name, its files (files.change_files)
--    and the full text of its tasks.md ("" when missing);
-- 2. the spec ids (files.spec_ids).
-- Same folder content -> same string. Editing proposal.md or design.md must NOT change it.
function signature.compute(root: string, fs: files.Fs): string
	error("TODO: implement signature.compute (see tests/signature_test.luau)")
end

return signature
