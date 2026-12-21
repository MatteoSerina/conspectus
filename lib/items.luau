--!strict
-- The list of selectable things in the map area, top to bottom. The view and the keyboard share it:
-- the view gives the node of item i the action "item=<i>", and the cursor `nav.item` points into it.
-- Contract: tests/items_test.luau. Design: D18.

local mapmodel = require("./mapmodel")
local signals = require("./signals")

-- kind: "tile" | "card" | "signal" | "section"
export type Item = { kind: string, id: string, path: string?, line: number? }

local items = {}

-- Capability ids that contain `filter`, ignoring case, in the given order. "" keeps all.
function items.filter_tiles(ids: { string }, filter: string): { string }
    if filter == "" then
        local result = {}
        for _, id in ids do
            table.insert(result, id)
        end
        return result
    end
    local lower_filter = filter:lower()
    local result: { string } = {}
    for _, id in ids do
        if id:lower():find(lower_filter, 1, true) then
            table.insert(result, id)
        end
    end
    return result
end

-- Sections filtered by `filter`, ignoring case. A section whose capability matches stays whole.
-- Otherwise it keeps only the cards whose name matches, and it is dropped when none match.
-- "" keeps all. Returns new section tables; the input is not changed.
function items.filter_sections(sections: { mapmodel.Section }, filter: string): { mapmodel.Section }
    if filter == "" then
        -- Return a shallow copy
        local result: { mapmodel.Section } = {}
        for _, sec in sections do
            table.insert(result, sec)
        end
        return result
    end
    local lower_filter = filter:lower()
    local result: { mapmodel.Section } = {}
    for _, sec in sections do
        local cap_match = sec.capability:lower():find(lower_filter, 1, true)
        if cap_match then
            -- Capability matches, keep whole section
            table.insert(result, sec)
        else
            -- Filter cards by name
            local filtered_cards: { mapmodel.Card } = {}
            for _, card in sec.cards do
                if card.name:lower():find(lower_filter, 1, true) then
                    table.insert(filtered_cards, card)
                end
            end
            if #filtered_cards > 0 then
                local new_sec: mapmodel.Section = {
                    capability = sec.capability,
                    is_new = sec.is_new,
                    before = sec.before,
                    after = sec.after,
                    counts = sec.counts,
                    cards = filtered_cards,
                    unchanged = {}, -- unchanged filtered out when filtering
                }
                table.insert(result, new_sec)
            end
        end
    end
    return result
end

-- Today view: one "tile" per capability id (id = capability), then, when `capability` is set,
-- one "card" per card (id = capability .. "/" .. name, path = root .. "/openspec/specs/<capability>/spec.md",
-- line = card.line).
function items.today(tiles: { string }, capability: string?, cards: { mapmodel.Card }, root: string): { Item }
    local result: { Item } = {}
    for _, tile in tiles do
        table.insert(result, { kind = "tile", id = tile })
    end
    if capability then
        for _, card in cards do
            table.insert(result, {
                kind = "card",
                id = capability .. "/" .. card.name,
                path = root .. "/openspec/specs/" .. capability .. "/spec.md",
                line = card.line,
            })
        end
    end
    return result
end

-- Change view: one "signal" per signal (id = tostring(index), path = root .. "/" .. file, line), then for each
-- section a "section" item (id = capability) followed, unless folded[capability], by one "card" per card
-- (id = capability .. "/" .. name, path = root .. "/openspec/changes/<change>/specs/<capability>/spec.md", line).
function items.change(
    change: string,
    sigs: { signals.Signal },
    sections: { mapmodel.Section },
    folded: { [string]: boolean },
    root: string
): { Item }
    local result: { Item } = {}

    -- Signals first
    for i, sig in sigs do
        table.insert(result, {
            kind = "signal",
            id = tostring(i),
            path = root .. "/" .. sig.file,
            line = sig.line,
        })
    end

    -- Then sections and their cards
    for _, sec in sections do
        table.insert(result, { kind = "section", id = sec.capability })
        if not folded[sec.capability] then
            for _, card in sec.cards do
                table.insert(result, {
                    kind = "card",
                    id = sec.capability .. "/" .. card.name,
                    path = root .. "/openspec/changes/" .. change .. "/specs/" .. sec.capability .. "/spec.md",
                    line = card.line,
                })
            end
        end
    end

    return result
end

return items
