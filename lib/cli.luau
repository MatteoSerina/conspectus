--!strict
-- Builds OpenSpec CLI command lines and decodes their JSON output.
-- The decode functions take the table returned by tern.json.decode, not the raw text.
-- Contract: tests/cli_test.luau, with real output of OpenSpec 2.4.1 in tests/fixtures/. Design: D1.

export type Change = { name: string, completed: number, total: number, status: string, last_modified: string }
export type Spec = { id: string, requirements: number }
export type Artifact = { id: string, status: string }

local cli = {}

-- { bin, "list", "--json" }
function cli.list_argv(bin: string): { string }
    return { bin, "list", "--json" }
end

-- { bin, "list", "--specs", "--json" }
function cli.specs_argv(bin: string): { string }
    return { bin, "list", "--specs", "--json" }
end

-- { bin, "status", "--change", name, "--json" }
function cli.status_argv(bin: string, name: string): { string }
    return { bin, "status", "--change", name, "--json" }
end

-- { bin, "--version" }
function cli.version_argv(bin: string): { string }
    return { bin, "--version" }
end

-- Maps data.changes[i] {name, completedTasks, totalTasks, status, lastModified}
-- to Change {name, completed, total, status, last_modified}. Missing data.changes -> {}.
function cli.decode_changes(data: any): { Change }
    local changes: { Change } = {}
    for _, change in data.changes or {} do
        table.insert(changes, {
            name = change.name,
            completed = change.completedTasks,
            total = change.totalTasks,
            status = change.status,
            last_modified = change.lastModified,
        })
    end
    return changes
end

-- Maps data.specs[i] {id, requirementCount} to Spec {id, requirements}.
function cli.decode_specs(data: any): { Spec }
    local specs: { Spec } = {}
    for _, spec in data.specs do
        table.insert(specs, { id = spec.id, requirements = spec.requirementCount })
    end
    return specs
end

-- Maps data.artifacts[i] {id, status, ...} to Artifact {id, status}, keeping the order.
function cli.decode_status(data: any): { Artifact }
    local artifacts: { Artifact } = {}
    for _, artifact in data.artifacts do
        table.insert(artifacts, { id = artifact.id, status = artifact.status })
    end
    return artifacts
end

-- nil when data.root is present. When data.root is missing, returns data.status[1].message.
function cli.error_message(data: any): string?
    if data.root ~= nil then
        return nil
    end
    return data.status[1].message
end

-- Returns a new sorted array: status "in-progress" first, then "complete", then "no-tasks", then others;
-- inside a status, newest last_modified first; then name A to Z.
function cli.sort_changes(changes: { Change }): { Change }
    local sorted: { Change } = {}
    for _, change in changes do
        table.insert(sorted, change)
    end

    local rank: { [string]: number } = { ["in-progress"] = 1, complete = 2, ["no-tasks"] = 3 }
    table.sort(sorted, function(a: Change, b: Change): boolean
        local a_rank = rank[a.status] or 4
        local b_rank = rank[b.status] or 4
        if a_rank ~= b_rank then
            return a_rank < b_rank
        end
        if a.last_modified ~= b.last_modified then
            return a.last_modified > b.last_modified
        end
        return a.name < b.name
    end)
    return sorted
end

-- Minimum supported versions. Conspectus is tested against these combinations.
local MIN_OPEN_SPEC = { major = 2, minor = 4, patch = 1 }
local MIN_TERN = { major = 0, minor = 5, patch = 0 }

-- Parses a semver-like version from text (e.g. "openspec 2.4.1" or "2.4").
-- Accepts two or three numeric components. Returns {major=, minor=, patch=}
-- or nil when no version-like pattern is found.
function cli.version_parse(text: string): { [string]: number }?
    local major, minor, patch = string.match(text, "(%d+)%.(%d+)%.(%d+)")
    if major == nil then
        major, minor = string.match(text, "(%d+)%.(%d+)")
        if major == nil then
            return nil
        end
        patch = 0
    end
    return { major = tonumber(major), minor = tonumber(minor), patch = tonumber(patch) }
end

-- Returns true when `a` is strictly less than `b` (component-wise comparison).
function cli.version_lt(a: { [string]: number }, b: { [string]: number }): boolean
    if a.major ~= b.major then
        return a.major < b.major
    end
    if a.minor ~= b.minor then
        return a.minor < b.minor
    end
    return a.patch < b.patch
end

-- Returns true when `a` is at or above `b` (component-wise comparison).
function cli.version_ge(a: { [string]: number }, b: { [string]: number }): boolean
    return not cli.version_lt(a, b)
end

-- The warning threshold: one minor version below the minimum supported version.
-- Below this, the panel shows a warning.
local function minor_below(v: { [string]: number }): { [string]: number }
    return { major = v.major, minor = v.minor - 1, patch = 0 }
end

-- Minimum OpenSpec version that Conspectus supports.
function cli.min_open_spec(): { [string]: number }
    return MIN_OPEN_SPEC
end

-- OpenSpec versions at or above this are safe; below this triggers a panel warning.
function cli.open_spec_warning_threshold(): { [string]: number }
    return minor_below(MIN_OPEN_SPEC)
end

-- Minimum Tern version that Conspectus supports.
function cli.min_tern(): { [string]: number }
    return MIN_TERN
end

return cli
