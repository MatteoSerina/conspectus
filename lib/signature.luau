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
    local parts = {}
    local function append(value: string)
        table.insert(parts, tostring(#value) .. ":" .. value)
    end

    for _, name in files.open_changes(root, fs) do
        append("change")
        append(name)
        for _, path in files.change_files(root, name, fs) do
            append("file")
            append(path)
        end

        local tasks_path = root .. "/openspec/changes/" .. name .. "/tasks.md"
        append("tasks")
        append(if fs.exists(tasks_path) then fs.read(tasks_path) or "" else "")
        append("end-change")
    end

    append("specs")
    for _, id in files.spec_ids(root, fs) do
        append("spec")
        append(id)
    end
    append("end-specs")

    return table.concat(parts)
end

return signature
