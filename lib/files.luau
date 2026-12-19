--!strict
-- Lists changes, change files and specs on disk.
-- Contract: tests/files_test.luau. Design: D5b.

-- The subset of tern.fs the plugin uses. In the plugin pass tern.fs; in the tests pass tests/support/fakefs.
export type Fs = {
    exists: (path: string) -> boolean,
    list: (path: string) -> { string },
    read: (path: string) -> string?,
}

local files = {}

local function sorted_names(path: string, fs: Fs): { string }
    if not fs.exists(path) then
        return {}
    end
    local names = fs.list(path)
    table.sort(names)
    return names
end

-- Names of the folders in `<root>/openspec/changes`, sorted.
-- Skips "archive" and any name that contains a dot (plain files such as README.md).
-- Returns {} when the folder does not exist. Never call fs.list on a missing folder: it raises.
function files.open_changes(root: string, fs: Fs): { string }
    local changes_path = root .. "/openspec/changes"
    local changes = {}
    for _, name in sorted_names(changes_path, fs) do
        if name ~= "archive" and not string.find(name, ".", 1, true) then
            table.insert(changes, name)
        end
    end
    return changes
end

-- Markdown files of one change, as paths relative to the change folder, in this order:
-- "proposal.md", "design.md", "tasks.md" (only the ones that exist),
-- then "specs/<capability>/spec.md" for each capability folder that has a spec.md, sorted by capability.
function files.change_files(root: string, name: string, fs: Fs): { string }
    local change_path = root .. "/openspec/changes/" .. name
    local result = {}

    for _, filename in { "proposal.md", "design.md", "tasks.md" } do
        if fs.exists(change_path .. "/" .. filename) then
            table.insert(result, filename)
        end
    end

    local specs_path = change_path .. "/specs"
    for _, capability in sorted_names(specs_path, fs) do
        local spec_file = "specs/" .. capability .. "/spec.md"
        if fs.exists(change_path .. "/" .. spec_file) then
            table.insert(result, spec_file)
        end
    end

    return result
end

-- Ids of the folders in `<root>/openspec/specs` that contain a spec.md, sorted.
function files.spec_ids(root: string, fs: Fs): { string }
    local specs_path = root .. "/openspec/specs"
    local ids = {}
    for _, name in sorted_names(specs_path, fs) do
        if fs.exists(specs_path .. "/" .. name .. "/spec.md") then
            table.insert(ids, name)
        end
    end
    return ids
end

-- For each spec id, how many of the given changes contain `specs/<id>/spec.md`.
-- Ids that no change touches are absent from the result.
function files.touched_specs(root: string, names: { string }, fs: Fs): { [string]: number }
    local touched: { [string]: number } = {}
    for _, name in names do
        local specs_path = root .. "/openspec/changes/" .. name .. "/specs"
        for _, id in sorted_names(specs_path, fs) do
            if fs.exists(specs_path .. "/" .. id .. "/spec.md") then
                touched[id] = (touched[id] or 0) + 1
            end
        end
    end
    return touched
end

return files
