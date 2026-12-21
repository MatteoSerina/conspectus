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
    return { bin, "show", id, "--type", "spec", "--json" }
end

-- { bin, "show", name, "--type", "change", "--json", "--deltas-only" }
function mapcli.show_change_argv(bin: string, name: string): { string }
    return { bin, "show", name, "--type", "change", "--json", "--deltas-only" }
end

-- { bin, "validate", name, "--type", "change", "--json" }
function mapcli.validate_argv(bin: string, name: string): { string }
    return { bin, "validate", name, "--type", "change", "--json" }
end

-- Maps data.requirements[i] {name, text, scenarios[j] {name, rawText}} to Requirement
-- {name, text, scenarios[j] {name, text}}, keeping the order. Missing fields become "" or {}.
function mapcli.decode_spec(data: any): { Requirement }
    if not data or type(data) ~= "table" or not data.requirements then
        return {}
    end
    local result: { Requirement } = {}
    for _, req in data.requirements do
        local scenarios: { Scenario } = {}
        if req.scenarios then
            for _, sc in req.scenarios do
                table.insert(scenarios, { name = sc.name or "", text = sc.rawText or "" })
            end
        end
        table.insert(result, {
            name = req.name or "",
            text = req.text or "",
            scenarios = scenarios,
        })
    end
    return result
end

-- Maps data.deltas[i] to Delta, keeping the order:
-- {spec, operation, requirement} -> {capability = spec, op = operation, name = requirement.name, requirement}
-- {spec, operation = "RENAMED", rename = {from, to}} -> {capability, op, name = to, from = from, requirement = nil}
-- Missing data.deltas -> {}.
function mapcli.decode_deltas(data: any): { Delta }
    if not data or type(data) ~= "table" or not data.deltas then
        return {}
    end
    local result: { Delta } = {}
    for _, delta in data.deltas do
        local op = delta.operation
        local capability = delta.spec
        if op == "RENAMED" then
            local rename = delta.rename
            table.insert(result, {
                capability = capability,
                op = op,
                name = rename and rename.to or "",
                from = rename and rename.from or nil,
                requirement = nil,
            })
        else
            local req = delta.requirement
            local scenarios: { Scenario } = {}
            if req and req.scenarios then
                for _, sc in req.scenarios do
                    table.insert(scenarios, { name = sc.name or "", text = sc.rawText or "" })
                end
            end
            table.insert(result, {
                capability = capability,
                op = op,
                name = req and req.name or "",
                requirement = {
                    name = req and req.name or "",
                    text = req and req.text or "",
                    scenarios = scenarios,
                },
            })
        end
    end
    return result
end

-- Every data.items[i].issues[j] as Issue {level, path, message}, in order. Missing data.items -> {}.
function mapcli.decode_issues(data: any): { Issue }
    if not data or type(data) ~= "table" or not data.items then
        return {}
    end
    local result: { Issue } = {}
    for _, item in data.items do
        if item.issues then
            for _, issue in item.issues do
                table.insert(result, {
                    level = issue.level or "INFO",
                    path = issue.path or "file",
                    message = issue.message or "",
                })
            end
        end
    end
    return result
end

return mapcli
