--!strict
-- A fingerprint of every file the map reads. The panel reloads when it changes.
-- Contract: tests/watch_test.luau. Design: D20.

local files = require("./files")

local watch = {}

-- Builds one string from, in order:
-- 1. for each open change (files.open_changes): its name, then for each of its files
--    (files.change_files) the relative path and the full text ("" when unreadable);
-- 2. for each spec id (files.spec_ids): the id and the full text of openspec/specs/<id>/spec.md.
-- Same content -> same string. Any edit to a listed file changes it. Other files do not count.
function watch.fingerprint(root: string, fs: files.Fs): string
	error("TODO: implement watch.fingerprint (see tests/watch_test.luau)")
end

return watch
