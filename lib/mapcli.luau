--!strict
-- Command lines and JSON decoding for the product map: specs, change deltas and validation issues.
-- The decode functions take the table returned by tern.json.decode, not the raw text.
-- Contract: tests/mapcli_test.luau, with real output in tests/fixtures/shop-api/. Design: D15.

export type Scenario = { name: string, text: string }
export type Requirement = { name: string, text: string, scenarios: { Scenario } }
-- op: "ADDED" | "MODIFIED" | "REMOVED" | "RENAMED"
export type Delta = { capability: string, op: string, name: string, from: string?, requirement: Requirement? }
-- level: "ERROR" | "WARNING" | "INFO"
export type Issue = { level: string, path: string, message: string }

local mapcli = {}

-- { bin, "show", id, "--type", "spec", "--json" }
function mapcli.show_spec_argv(bin: string, id: string): { string }
	error("TODO: implement mapcli.show_spec_argv (see tests/mapcli_test.luau)")
end

-- { bin, "show", name, "--type", "change", "--json", "--deltas-only" }
function mapcli.show_change_argv(bin: string, name: string): { string }
	error("TODO: implement mapcli.show_change_argv (see tests/mapcli_test.luau)")
end

-- { bin, "validate", name, "--type", "change", "--json" }
function mapcli.validate_argv(bin: string, name: string): { string }
	error("TODO: implement mapcli.validate_argv (see tests/mapcli_test.luau)")
end

-- Maps data.requirements[i] {name, text, scenarios[j] {name, rawText}} to Requirement
-- {name, text, scenarios[j] {name, text}}, keeping the order. Missing fields become "" or {}.
function mapcli.decode_spec(data: any): { Requirement }
	error("TODO: implement mapcli.decode_spec (see tests/mapcli_test.luau)")
end

-- Maps data.deltas[i] to Delta, keeping the order:
-- {spec, operation, requirement} -> {capability = spec, op = operation, name = requirement.name, requirement}
-- {spec, operation = "RENAMED", rename = {from, to}} -> {capability, op, name = to, from = from, requirement = nil}
-- Missing data.deltas -> {}.
function mapcli.decode_deltas(data: any): { Delta }
	error("TODO: implement mapcli.decode_deltas (see tests/mapcli_test.luau)")
end

-- Every data.items[i].issues[j] as Issue {level, path, message}, in order. Missing data.items -> {}.
function mapcli.decode_issues(data: any): { Issue }
	error("TODO: implement mapcli.decode_issues (see tests/mapcli_test.luau)")
end

return mapcli
