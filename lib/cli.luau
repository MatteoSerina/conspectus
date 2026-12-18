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
	error("TODO: implement cli.list_argv")
end

-- { bin, "list", "--specs", "--json" }
function cli.specs_argv(bin: string): { string }
	error("TODO: implement cli.specs_argv")
end

-- { bin, "status", "--change", name, "--json" }
function cli.status_argv(bin: string, name: string): { string }
	error("TODO: implement cli.status_argv")
end

-- { bin, "--version" }
function cli.version_argv(bin: string): { string }
	error("TODO: implement cli.version_argv")
end

-- Maps data.changes[i] {name, completedTasks, totalTasks, status, lastModified}
-- to Change {name, completed, total, status, last_modified}. Missing data.changes -> {}.
function cli.decode_changes(data: any): { Change }
	error("TODO: implement cli.decode_changes")
end

-- Maps data.specs[i] {id, requirementCount} to Spec {id, requirements}.
function cli.decode_specs(data: any): { Spec }
	error("TODO: implement cli.decode_specs")
end

-- Maps data.artifacts[i] {id, status, ...} to Artifact {id, status}, keeping the order.
function cli.decode_status(data: any): { Artifact }
	error("TODO: implement cli.decode_status")
end

-- nil when data.root is present. When data.root is missing, returns data.status[1].message.
function cli.error_message(data: any): string?
	error("TODO: implement cli.error_message")
end

-- Returns a new sorted array: status "in-progress" first, then "complete", then "no-tasks", then others;
-- inside a status, newest last_modified first; then name A to Z.
function cli.sort_changes(changes: { Change }): { Change }
	error("TODO: implement cli.sort_changes")
end

return cli
