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
    local parts = {}
    local changes = files.open_changes(root, fs)
    for _, name in changes do
        table.insert(parts, name)
        local change_files = files.change_files(root, name, fs)
        for _, rel in change_files do
            table.insert(parts, rel)
            local full_path = root .. "/openspec/changes/" .. name .. "/" .. rel
            local text = fs.read(full_path)
            table.insert(parts, text or "")
        end
    end
    local spec_ids = files.spec_ids(root, fs)
    for _, id in spec_ids do
        table.insert(parts, id)
        local spec_path = root .. "/openspec/specs/" .. id .. "/spec.md"
        local text = fs.read(spec_path)
        table.insert(parts, text or "")
    end
    return table.concat(parts, "\0")
end

return watch
