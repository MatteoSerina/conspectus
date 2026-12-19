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

return cli
