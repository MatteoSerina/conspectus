--!strict
-- Turns the deltas of one change and the current specs into the sections and cards of the map.
-- Contract: tests/mapmodel_test.luau. Design: D16.

local mapcli = require("./mapcli")
local lines = require("./lines")

-- mark: "same" | "added" | "removed" | "changed"
export type ScenarioView = { name: string, mark: string, text: string }
export type Card = {
    op: string, -- "CURRENT" (today view), "ADDED", "MODIFIED", "REMOVED" or "RENAMED"
    name: string, -- the name after the change; for RENAMED the new name
    from: string?, -- RENAMED only: the old name
    text: string,
    old_text: string?, -- MODIFIED only, and only when the text changed
    missing: boolean, -- MODIFIED, REMOVED or RENAMED whose target is not in the current spec
    scenarios: { ScenarioView },
    line: number?, -- line of the requirement in its file
}
export type Counts = { added: number, modified: number, removed: number, renamed: number }
export type Section = {
    capability: string,
    is_new: boolean, -- the capability has no current spec
    before: number, -- requirements today
    after: number, -- requirements after the change
    counts: Counts,
    cards: { Card },
    unchanged: { string }, -- names of current requirements the change does not touch, in spec order
}

local mapmodel = {}

-- Cards of the today view: one "CURRENT" card per requirement, in order, every scenario "same",
-- `line` = line of "### Requirement: <name>" in `spec_text` (lines.find_exact).
function mapmodel.today_cards(reqs: { mapcli.Requirement }, spec_text: string?): { Card }
    local cards: { Card } = {}
    for _, req in reqs do
        local scenarios: { ScenarioView } = {}
        for _, sc in req.scenarios do
            table.insert(scenarios, { name = sc.name, mark = "same", text = sc.text })
        end
        local line: number? = nil
        if spec_text then
            line = lines.find_exact(spec_text, "### Requirement: " .. req.name)
        end
        table.insert(cards, {
            op = "CURRENT",
            name = req.name,
            from = nil,
            text = req.text,
            old_text = nil,
            missing = false,
            scenarios = scenarios,
            line = line,
        })
    end
    return cards
end

-- Helper: find current requirement by name
local function find_req(current: { mapcli.Requirement }, name: string): mapcli.Requirement?
    for _, req in current do
        if req.name == name then
            return req
        end
    end
    return nil
end

-- Helper: build scenarios for a card
local function build_scenarios(
    new_req: mapcli.Requirement?,
    old_req: mapcli.Requirement?,
    is_removed: boolean
): { ScenarioView }
    local scenarios: { ScenarioView } = {}
    if is_removed then
        if old_req then
            for _, sc in old_req.scenarios do
                table.insert(scenarios, { name = sc.name, mark = "removed", text = sc.text })
            end
        end
        return scenarios
    end

    if not new_req then
        return scenarios
    end

    -- Map old scenarios by name
    local old_by_name: { [string]: mapcli.Scenario } = {}
    if old_req then
        for _, sc in old_req.scenarios do
            old_by_name[sc.name] = sc
        end
    end

    for _, new_sc in new_req.scenarios do
        local old_sc = old_by_name[new_sc.name]
        if old_sc then
            if old_sc.text == new_sc.text then
                table.insert(scenarios, { name = new_sc.name, mark = "same", text = new_sc.text })
            else
                table.insert(scenarios, { name = new_sc.name, mark = "changed", text = new_sc.text })
            end
            old_by_name[new_sc.name] = nil
        else
            table.insert(scenarios, { name = new_sc.name, mark = "added", text = new_sc.text })
        end
    end

    -- Removed scenarios (old ones not in new)
    for name, old_sc in old_by_name do
        table.insert(scenarios, { name = name, mark = "removed", text = old_sc.text })
    end

    return scenarios
end

-- One section per capability, in the order the capabilities first appear in `deltas`; cards in delta order.
-- `current[cap]` holds the current requirements of each existing capability; nil means a new capability.
-- `delta_texts[cap]` holds the text of the change's specs/<cap>/spec.md, for the `line` of each card:
-- the line of "### Requirement: <name>", or for RENAMED the first line containing "`### Requirement: <from>`".
-- Cards:
--   ADDED: text = new text, every scenario "same".
--   MODIFIED, target found: text = new text, old_text = old text when it differs; each new scenario is
--     "same" (same name and text), "changed" (same name, other text) or "added"; then each old scenario
--     whose name is gone, as "removed" with its old text.
--   MODIFIED, target missing: missing = true, text = new text, every scenario "same".
--   REMOVED, target found: text = old text, every old scenario "removed".
--   REMOVED, target missing: missing = true, text = the delta's text (the reason), no scenarios.
--   RENAMED, target found: name = new name, from = old name, text = old text, every old scenario "same".
--   RENAMED, target missing: missing = true, text = "", no scenarios.
-- Counts count deltas by op. before = #current[cap] (0 when new).
-- after = before + ADDED - REMOVED whose target was found.
-- unchanged = current names that no delta names (RENAMED names its old name).
function mapmodel.sections(
    deltas: { mapcli.Delta },
    current: { [string]: { mapcli.Requirement } },
    delta_texts: { [string]: string }
): { Section }
    -- Group deltas by capability in order of first appearance
    local cap_order: { string } = {}
    local deltas_by_cap: { [string]: { mapcli.Delta } } = {}
    for _, delta in deltas do
        local cap = delta.capability
        if not deltas_by_cap[cap] then
            deltas_by_cap[cap] = {}
            table.insert(cap_order, cap)
        end
        table.insert(deltas_by_cap[cap], delta)
    end

    local sections: { Section } = {}
    for _, cap in cap_order do
        local cap_deltas = deltas_by_cap[cap]
        local cap_current = current[cap]
        local is_new = cap_current == nil
        local before = cap_current and #cap_current or 0
        local after = before
        local counts: Counts = { added = 0, modified = 0, removed = 0, renamed = 0 }
        local cards: { Card } = {}

        -- Track which current requirement names are touched by deltas
        local touched_names: { [string]: boolean } = {}
        local renamed_from: { [string]: string } = {}

        for _, delta in cap_deltas do
            local op = delta.op
            local delta_req = delta.requirement
            local name = delta.name

            if op == "ADDED" then
                counts.added += 1
                after += 1
                local scenarios: { ScenarioView } = {}
                if delta_req then
                    for _, sc in delta_req.scenarios do
                        table.insert(scenarios, { name = sc.name, mark = "same", text = sc.text })
                    end
                end
                local line: number? = nil
                if delta_texts[cap] and delta_req then
                    line = lines.find_exact(delta_texts[cap], "### Requirement: " .. delta_req.name)
                end
                table.insert(cards, {
                    op = "ADDED",
                    name = name,
                    from = nil,
                    text = delta_req and delta_req.text or "",
                    old_text = nil,
                    missing = false,
                    scenarios = scenarios,
                    line = line,
                })
                touched_names[name] = true
            elseif op == "MODIFIED" then
                counts.modified += 1
                local old_req = find_req(cap_current or {}, name)
                local missing = old_req == nil
                if not missing then
                    touched_names[name] = true
                end
                local scenarios: { ScenarioView } = {}
                local old_text: string? = nil
                if not missing and delta_req and old_req then
                    scenarios = build_scenarios(delta_req, old_req, false)
                    if delta_req.text ~= old_req.text then
                        old_text = old_req.text
                    end
                elseif delta_req then
                    for _, sc in delta_req.scenarios do
                        table.insert(scenarios, { name = sc.name, mark = "same", text = sc.text })
                    end
                end
                local line: number? = nil
                if delta_texts[cap] then
                    line = lines.find_exact(delta_texts[cap], "### Requirement: " .. name)
                end
                table.insert(cards, {
                    op = "MODIFIED",
                    name = name,
                    from = nil,
                    text = delta_req and delta_req.text or "",
                    old_text = old_text,
                    missing = missing,
                    scenarios = scenarios,
                    line = line,
                })
            elseif op == "REMOVED" then
                counts.removed += 1
                local old_req = find_req(cap_current or {}, name)
                local missing = old_req == nil
                if not missing then
                    touched_names[name] = true
                    after -= 1
                end
                local text = ""
                local scenarios: { ScenarioView } = {}
                if not missing and old_req then
                    text = old_req.text
                    scenarios = build_scenarios(nil, old_req, true)
                else
                    text = delta_req and delta_req.text or ""
                end
                local line: number? = nil
                if delta_texts[cap] then
                    line = lines.find_exact(delta_texts[cap], "### Requirement: " .. name)
                end
                table.insert(cards, {
                    op = "REMOVED",
                    name = name,
                    from = nil,
                    text = text,
                    old_text = nil,
                    missing = missing,
                    scenarios = scenarios,
                    line = line,
                })
            elseif op == "RENAMED" then
                counts.renamed += 1
                local from_name = delta.from or ""
                local old_req = find_req(cap_current or {}, from_name)
                local missing = old_req == nil
                if not missing then
                    touched_names[from_name] = true
                end
                renamed_from[from_name] = name
                local text = ""
                local scenarios: { ScenarioView } = {}
                if not missing and old_req then
                    text = old_req.text
                    for _, sc in old_req.scenarios do
                        table.insert(scenarios, { name = sc.name, mark = "same", text = sc.text })
                    end
                end
                local line: number? = nil
                if delta_texts[cap] then
                    line = lines.find_contains(delta_texts[cap], "`### Requirement: " .. from_name .. "`")
                end
                table.insert(cards, {
                    op = "RENAMED",
                    name = name,
                    from = from_name,
                    text = text,
                    old_text = nil,
                    missing = missing,
                    scenarios = scenarios,
                    line = line,
                })
            end
        end

        -- Unchanged requirements
        local unchanged: { string } = {}
        if cap_current then
            for _, req in cap_current do
                if not touched_names[req.name] and not renamed_from[req.name] then
                    table.insert(unchanged, req.name)
                end
            end
        end

        table.insert(sections, {
            capability = cap,
            is_new = is_new,
            before = before,
            after = after,
            counts = counts,
            cards = cards,
            unchanged = unchanged,
        })
    end

    return sections
end

-- A new array: first the sections whose capability has signal_count > 0, then new capabilities,
-- then the rest; capability names A to Z inside each group.
function mapmodel.order(sections: { Section }, signal_count: { [string]: number }): { Section }
    local with_signals: { Section } = {}
    local new_caps: { Section } = {}
    local others: { Section } = {}

    for _, sec in sections do
        local sc = signal_count[sec.capability] or 0
        if sc > 0 then
            table.insert(with_signals, sec)
        elseif sec.is_new then
            table.insert(new_caps, sec)
        else
            table.insert(others, sec)
        end
    end

    table.sort(with_signals, function(a: Section, b: Section)
        return a.capability < b.capability
    end)
    table.sort(new_caps, function(a: Section, b: Section)
        return a.capability < b.capability
    end)
    table.sort(others, function(a: Section, b: Section)
        return a.capability < b.capability
    end)

    local result: { Section } = {}
    for _, sec in with_signals do
        table.insert(result, sec)
    end
    for _, sec in new_caps do
        table.insert(result, sec)
    end
    for _, sec in others do
        table.insert(result, sec)
    end

    return result
end

-- true when a change view should start with every section folded: more than 3 sections.
function mapmodel.starts_folded(count: number): boolean
    return count > 3
end

-- Sum of the counts per capability over the sections of several changes.
function mapmodel.marks(changes: { { Section } }): { [string]: Counts }
    local result: { [string]: Counts } = {}
    for _, sections in changes do
        for _, sec in sections do
            local c = result[sec.capability]
            if not c then
                c = { added = 0, modified = 0, removed = 0, renamed = 0 }
                result[sec.capability] = c
            end
            c.added += sec.counts.added
            c.modified += sec.counts.modified
            c.removed += sec.counts.removed
            c.renamed += sec.counts.renamed
        end
    end
    return result
end

return mapmodel
