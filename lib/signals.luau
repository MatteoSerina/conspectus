--!strict
-- Review signals of one change: issues from `openspec validate` plus Conspectus's own checks.
-- Contract: tests/signals_test.luau, with real output in tests/fixtures/shop-api/. Design: D17.

local mapcli = require("./mapcli")
local lines = require("./lines")

export type Signal = {
    level: string, -- "block": archive would fail; "check": a person should look
    capability: string?,
    requirement: string?,
    message: string, -- shown after the requirement name
    label: string, -- short text shown on the requirement card
    file: string, -- path relative to the project root
    line: number?,
}

export type Input = {
    change: string,
    has_specs: boolean, -- the change folder has a specs/ folder
    deltas: { mapcli.Delta },
    current: { [string]: { mapcli.Requirement } }, -- current requirements of every touched capability that exists
    known: { [string]: boolean }, -- ids of every current spec
    issues: { mapcli.Issue },
    texts: { [string]: string }, -- path relative to the root -> text, for this change's files and the other open changes' files
    others: { string }, -- names of the other open changes, A to Z
}

local signals = {}

-- Levenshtein distance (lowercase)
local function levenshtein(a: string, b: string): number
    local la, lb = #a, #b
    if la == 0 then
        return lb
    end
    if lb == 0 then
        return la
    end
    local dp = {}
    for i = 0, la do
        dp[i] = {}
        dp[i][0] = i
    end
    for j = 0, lb do
        dp[0][j] = j
    end
    for i = 1, la do
        local ca = a:sub(i, i):lower()
        for j = 1, lb do
            local cb = b:sub(j, j):lower()
            if ca == cb then
                dp[i][j] = dp[i - 1][j - 1]
            else
                dp[i][j] = math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1, dp[i - 1][j - 1] + 1)
            end
        end
    end
    return dp[la][lb]
end

-- The candidate with the smallest edit distance (Levenshtein, on lowercase text) to `name`.
-- Ties go to the earlier candidate. nil when `candidates` is empty.
function signals.closest(name: string, candidates: { string }): string?
    if #candidates == 0 then
        return nil
    end
    local best = candidates[1]
    local best_dist = levenshtein(name, best)
    for i = 2, #candidates do
        local dist = levenshtein(name, candidates[i])
        if dist < best_dist then
            best = candidates[i]
            best_dist = dist
        end
    end
    return best
end

-- The location shown in the signal list: `file` without "openspec/changes/<change>/" and then without
-- a leading "specs/"; a file of another change keeps "<other>/". Then ":" .. line when line is set.
-- "openspec/changes/fix/specs/auth/spec.md", 5 -> "auth/spec.md:5"
-- "openspec/changes/other/design.md", 3 -> "other/design.md:3"
function signals.where(sig: Signal, change: string): string
    local file = sig.file
    local base_prefix = "openspec/changes/"

    if file:sub(1, #base_prefix) == base_prefix then
        file = file:sub(#base_prefix + 1)
        -- file is now like "change-name/..." or "other-change/..."
        -- If it's the current change, strip the change name and specs/ prefix
        local change_prefix = change .. "/"
        if file:sub(1, #change_prefix) == change_prefix then
            file = file:sub(#change_prefix + 1)
            if file:sub(1, 6) == "specs/" then
                file = file:sub(7)
            end
        end
        -- For other changes, keep the "other-change/..." format
    end
    if sig.line then
        return file .. ":" .. sig.line
    end
    return file
end

-- Helper: find requirement header line
local function find_req_line(text: string, name: string): number?
    return lines.find_exact(text, "### Requirement: " .. name)
end

-- Helper: find scenario header line
local function find_scenario_line(text: string, name: string): number?
    return lines.find_exact(text, "#### Scenario: " .. name)
end

-- Helper: find rename from line
local function find_rename_from_line(text: string, from_name: string): number?
    return lines.find_contains(text, "`### Requirement: " .. from_name .. "`")
end

-- All signals of the change, "block" signals first, then "check" signals. Inside a level, in this order:
-- 1. validate issues, in their order (see design D17 for the mapping and the skipped issues);
-- 2. for each delta, in delta order, the own rules in this order: not found, text only, mention, overlap.
-- Exact duplicates are dropped.
function signals.compute(input: Input): { Signal }
    local block_validate: { Signal } = {}
    local check_validate: { Signal } = {}
    local own_rules: { Signal } = {}
    local seen: { [string]: boolean } = {}

    local function add_signal(list: { Signal }, sig: Signal)
        local key = sig.level .. "|" .. (sig.capability or "") .. "|" .. (sig.requirement or "") .. "|" .. sig.message
        if not seen[key] then
            seen[key] = true
            table.insert(list, sig)
        end
    end

    -- 1. Validate issues
    for _, issue in input.issues do
        local level: string
        if issue.level == "ERROR" then
            level = "block"
        else
            level = "check"
        end

        -- Skip: Archive would refuse this delta
        if issue.message:find("Archive would refuse this delta", 1, true) then
            continue
        end

        -- Skip: must have at least one delta and change has no specs/ folder
        if issue.message:find("must have at least one delta", 1, true) and not input.has_specs then
            continue
        end

        -- Extract requirement name from message (starts with ADDED "Name" or MODIFIED "Name" etc)
        local req_name = issue.message:match('^ADDED%s+"([^"]+)"')
            or issue.message:match('^MODIFIED%s+"([^"]+)"')
            or issue.message:match('^REMOVED%s+"([^"]+)"')
            or issue.message:match('^RENAMED%s+"([^"]+)"')

        local capability: string? = nil
        local file = "openspec/changes/" .. input.change .. "/"
        if issue.path:match("%.md$") then
            -- issue.path from validate is like "auth/spec.md" but actual file is "specs/auth/spec.md"
            if issue.path:match("/") and not issue.path:match("^specs/") then
                file = file .. "specs/" .. issue.path
            else
                file = file .. issue.path
            end
        else
            file = file .. "proposal.md"
        end

        -- Determine capability from the delta
        if req_name then
            for _, delta in input.deltas do
                if delta.name == req_name or (delta.op == "RENAMED" and delta.from == req_name) then
                    capability = delta.capability
                    break
                end
            end
        end
        -- Fallback: extract capability from issue.path (e.g., "auth/spec.md" -> "auth")
        if not capability and issue.path:match("%.md$") then
            capability = issue.path:match("^([^/]+)/")
        end

        -- Specific mappings from D17
        local message = ""
        local label = ""
        local line: number? = nil
        local text = input.texts[file] or ""

        if issue.message:find('scenario "([^"]+)" is missing a THEN', 1, false) then
            local sc_name = issue.message:match('scenario "([^"]+)" is missing a THEN') :: string
            message = 'scenario "' .. sc_name .. '" has no THEN'
            label = "THEN missing"
            if capability and text ~= "" then
                line = find_scenario_line(text, sc_name)
            end
        elseif issue.message:find('scenario "([^"]+)" is missing a WHEN', 1, false) then
            local sc_name = issue.message:match('scenario "([^"]+)" is missing a WHEN') :: string
            message = 'scenario "' .. sc_name .. '" has no WHEN'
            label = "WHEN missing"
            if capability and text ~= "" then
                line = find_scenario_line(text, sc_name)
            end
        elseif issue.message:find("must include at least one scenario", 1, true) then
            message = "has no scenario"
            label = "no scenario"
            if capability and text ~= "" and req_name then
                line = find_req_line(text, req_name)
            end
        else
            -- First sentence (up to and including first period)
            message = issue.message:match("^([^.]+%.)") or issue.message
            label = "validate"
            if capability and text ~= "" and req_name then
                line = find_req_line(text, req_name)
            end
        end

        if level == "block" then
            add_signal(block_validate, {
                level = level,
                capability = capability,
                requirement = req_name,
                message = message,
                label = label,
                file = file,
                line = line,
            })
        else
            add_signal(check_validate, {
                level = level,
                capability = capability,
                requirement = req_name,
                message = message,
                label = label,
                file = file,
                line = line,
            })
        end
    end

    -- 2. Own rules for each delta
    for _, delta in input.deltas do
        local capability = delta.capability
        local cap_current = input.current[capability]
        local cap_known = input.known[capability]
        local cap_text = input.texts["openspec/changes/" .. input.change .. "/specs/" .. capability .. "/spec.md"] or ""

        -- Helper: find current requirement
        local function find_cur(name: string): mapcli.Requirement?
            if cap_current then
                for _, req in cap_current do
                    if req.name == name then
                        return req
                    end
                end
            end
            return nil
        end

        -- Helper: collect all current requirement names in this capability
        local function cur_names(): { string }
            local names = {}
            if cap_current then
                for _, req in cap_current do
                    table.insert(names, req.name)
                end
            end
            return names
        end

        -- Rule: not found (MODIFIED, REMOVED, RENAMED whose target is not in current spec)
        if delta.op == "MODIFIED" or delta.op == "REMOVED" or delta.op == "RENAMED" then
            local target_name = delta.op == "RENAMED" and (delta.from or "") or delta.name
            local cur_req = find_cur(target_name)
            if not cur_req then
                local level = "block"
                local message = ""
                local label = ""
                local line: number? = nil

                if not cap_known then
                    message = "targets a capability that does not exist: " .. capability
                    label = "no such capability"
                else
                    local candidates = cur_names()
                    local closest = signals.closest(target_name, candidates)
                    if closest then
                        message = "does not exist in " .. capability .. '. Closest: "' .. closest .. '"'
                    else
                        message = "does not exist in " .. capability
                    end
                    label = "not in " .. capability
                    if cap_text ~= "" then
                        line = find_req_line(cap_text, target_name)
                    end
                end

                add_signal(own_rules, {
                    level = level,
                    capability = capability,
                    requirement = delta.name,
                    message = message,
                    label = label,
                    file = "openspec/changes/" .. input.change .. "/specs/" .. capability .. "/spec.md",
                    line = line,
                })
            end
        end

        -- Rule: text only (MODIFIED, text changed, scenarios same and in same order)
        if delta.op == "MODIFIED" and delta.requirement then
            local cur_req = find_cur(delta.name)
            if cur_req and delta.requirement.text ~= cur_req.text then
                local scenarios_same = true
                if #delta.requirement.scenarios == #cur_req.scenarios then
                    for i, sc in delta.requirement.scenarios do
                        if sc.name ~= cur_req.scenarios[i].name or sc.text ~= cur_req.scenarios[i].text then
                            scenarios_same = false
                            break
                        end
                    end
                else
                    scenarios_same = false
                end
                if scenarios_same then
                    add_signal(own_rules, {
                        level = "check",
                        capability = capability,
                        requirement = delta.name,
                        message = "the text changed, but the scenarios did not",
                        label = "scenarios unchanged",
                        file = "openspec/changes/" .. input.change .. "/specs/" .. capability .. "/spec.md",
                        line = find_req_line(cap_text, delta.name),
                    })
                end
            end
        end

        -- Rule: mention (REMOVED, name has 2+ words, another open change contains it as whole word)
        if delta.op == "REMOVED" then
            local words = {}
            for w in delta.name:gmatch("%S+") do
                table.insert(words, w)
            end
            if #words >= 2 then
                for _, other in input.others do
                    -- Check proposal.md, design.md, tasks.md of other change
                    local found = false
                    for _, rel in { "proposal.md", "design.md", "tasks.md" } do
                        local path = "openspec/changes/" .. other .. "/" .. rel
                        local text = input.texts[path] or ""
                        if text ~= "" then
                            -- Find whole word match
                            local pos = 1
                            while true do
                                local start_pos = text:find(delta.name, pos, true)
                                if not start_pos then
                                    break
                                end
                                local before = start_pos > 1 and text:sub(start_pos - 1, start_pos - 1) or ""
                                local after = (start_pos + #delta.name <= #text)
                                        and text:sub(start_pos + #delta.name, start_pos + #delta.name)
                                    or ""
                                local before_ok = before == "" or not before:match("[%w_]")
                                local after_ok = after == "" or not after:match("[%w_]")
                                if before_ok and after_ok then
                                    local line = lines.find_contains(text, delta.name)
                                    add_signal(own_rules, {
                                        level = "check",
                                        capability = capability,
                                        requirement = delta.name,
                                        message = "is removed, but " .. other .. " still names it",
                                        label = "named in " .. other,
                                        file = path,
                                        line = line,
                                    })
                                    found = true
                                    break
                                end
                                pos = start_pos + 1
                            end
                        end
                        if found then
                            break
                        end
                    end
                    if found then
                        break
                    end
                end
            end
        end

        -- Rule: overlap (another open change has the same requirement header or a RENAMED line with it)
        if
            delta.op == "ADDED"
            or delta.op == "MODIFIED"
            or delta.op == "REMOVED"
            or (delta.op == "RENAMED" and delta.from)
        then
            local check_name = delta.op == "RENAMED" and (delta.from or "") or delta.name
            for _, other in input.others do
                local spec_path = "openspec/changes/" .. other .. "/specs/" .. capability .. "/spec.md"
                local text = input.texts[spec_path] or ""
                if text ~= "" then
                    -- Check for requirement header
                    local header = "### Requirement: " .. check_name
                    if text:find(header, 1, true) then
                        local line = lines.find_exact(text, header)
                        -- For overlap signal, point to the current change's file
                        local current_spec_path = "openspec/changes/"
                            .. input.change
                            .. "/specs/"
                            .. capability
                            .. "/spec.md"
                        local current_text = input.texts[current_spec_path] or ""
                        local current_line = lines.find_exact(current_text, header)
                        add_signal(own_rules, {
                            level = "check",
                            capability = capability,
                            requirement = delta.name,
                            message = "is also changed by " .. other,
                            label = "also in " .. other,
                            file = current_spec_path,
                            line = current_line,
                        })
                        break
                    end
                    -- Check for RENAMED from line
                    local from_header = "- FROM: `" .. header .. "`"
                    if text:find(from_header, 1, true) then
                        local line = lines.find_contains(text, from_header)
                        local current_spec_path = "openspec/changes/"
                            .. input.change
                            .. "/specs/"
                            .. capability
                            .. "/spec.md"
                        local current_text = input.texts[current_spec_path] or ""
                        local current_line = lines.find_contains(current_text, from_header)
                        add_signal(own_rules, {
                            level = "check",
                            capability = capability,
                            requirement = delta.name,
                            message = "is also changed by " .. other,
                            label = "also in " .. other,
                            file = current_spec_path,
                            line = current_line,
                        })
                        break
                    end
                end
            end
        end
    end

    -- Concatenate in order: block validate, check validate, own rules
    local result: { Signal } = {}
    for _, sig in block_validate do
        table.insert(result, sig)
    end
    for _, sig in check_validate do
        table.insert(result, sig)
    end
    for _, sig in own_rules do
        table.insert(result, sig)
    end

    return result
end

return signals
