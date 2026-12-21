--!strict
-- Keyboard state of the panel: which area has the cursor, the selected rail entry, the cursor in the
-- map, and the filter. Pure: the block's key hook calls nav.key and then runs the returned effect.
-- Contract: tests/nav_test.luau. Design: D18.

export type Nav = {
    area: string, -- "rail" | "map"
    rail: number, -- 1 = "Product today", 2.. = the open changes in rail order
    item: number, -- 1-based index into the map items (lib/items.luau)
    typing: boolean, -- the filter takes the typed text
    filter: string,
}
export type Counts = { rail: number, items: number, signals: number, tiles: number?, columns: number? }
export type Key = { name: string, text: string? }
-- effect: nil | "rail" | "activate" | "filter" | "proposal" | "design" | "tasks" | "refresh"
export type Result = { nav: Nav, effect: string?, changed: boolean }

local nav = {}

function nav.new(): Nav
    return { area = "rail", rail = 1, item = 1, typing = false, filter = "" }
end

-- A copy with rail in 1..counts.rail and item in 1..max(1, counts.items). area becomes "rail"
-- when counts.items is 0.
function nav.clamp(n: Nav, counts: Counts): Nav
    local new_nav: Nav = { area = n.area, rail = n.rail, item = n.item, typing = n.typing, filter = n.filter }
    -- Clamp rail
    if new_nav.rail < 1 then
        new_nav.rail = 1
    end
    if new_nav.rail > counts.rail then
        new_nav.rail = counts.rail
    end
    -- Clamp item
    local max_item = math.max(1, counts.items)
    if new_nav.item < 1 then
        new_nav.item = 1
    end
    if new_nav.item > max_item then
        new_nav.item = max_item
    end
    -- If no items, area must be rail
    if counts.items == 0 then
        new_nav.area = "rail"
    end
    return new_nav
end

-- Applies one key press. Never changes `n`; returns a new Nav. See design D18 and A1 for the full table.
function nav.key(n: Nav, key: Key, counts: Counts): Result
    local new_nav: Nav = { area = n.area, rail = n.rail, item = n.item, typing = n.typing, filter = n.filter }

    -- While typing in filter
    if new_nav.typing then
        if key.name == "enter" then
            new_nav.typing = false
            return { nav = new_nav, effect = "filter", changed = true }
        elseif key.name == "escape" or key.name == "esc" then
            new_nav.typing = false
            new_nav.filter = ""
            return { nav = new_nav, effect = "filter", changed = true }
        elseif key.name == "backspace" then
            if #new_nav.filter > 0 then
                new_nav.filter = new_nav.filter:sub(1, -2)
            end
            return { nav = new_nav, effect = "filter", changed = true }
        elseif key.text and key.text ~= "" then
            new_nav.filter = new_nav.filter .. key.text
            return { nav = new_nav, effect = "filter", changed = true }
        else
            return { nav = new_nav, effect = nil, changed = false }
        end
    end

    -- Not typing
    local name = key.name
    local effect: string? = nil
    local changed = false
    local tiles = counts.tiles or 0
    local columns = counts.columns or 1

    -- A1: inside the tile region (items 1..tiles) the arrows move in a matrix with `columns`
    -- columns; outside it the items are one per row.
    local function in_tiles(): boolean
        return new_nav.area == "map" and new_nav.item <= tiles and columns > 1
    end

    if name == "up" or name == "k" then
        if new_nav.area == "rail" then
            if new_nav.rail > 1 then
                new_nav.rail -= 1
                effect = "rail"
                changed = true
            end
        elseif in_tiles() then
            if new_nav.item - columns >= 1 then
                new_nav.item -= columns
                changed = true
            end
        elseif new_nav.area == "map" and new_nav.item > 1 then
            new_nav.item -= 1
            changed = true
        end
    elseif name == "down" or name == "j" then
        if new_nav.area == "rail" then
            if new_nav.rail < counts.rail then
                new_nav.rail += 1
                effect = "rail"
                changed = true
            end
        elseif in_tiles() then
            local below = new_nav.item + columns
            if below <= tiles then
                new_nav.item = below
                changed = true
            elseif counts.items > tiles then
                new_nav.item = tiles + 1
                changed = true
            end
        elseif new_nav.area == "map" and new_nav.item < counts.items then
            new_nav.item += 1
            changed = true
        end
    elseif name == "left" or name == "h" then
        if new_nav.area == "map" then
            if in_tiles() and (new_nav.item - 1) % columns > 0 then
                new_nav.item -= 1
            else
                new_nav.area = "rail"
            end
            changed = true
        end
    elseif name == "right" or name == "l" then
        if new_nav.area == "rail" and counts.items > 0 then
            new_nav.area = "map"
            changed = true
        elseif in_tiles() then
            local col = (new_nav.item - 1) % columns
            if new_nav.item < tiles and col < columns - 1 then
                new_nav.item += 1
                changed = true
            end
        end
    elseif name == "enter" then
        if new_nav.area == "rail" and counts.items > 0 then
            new_nav.area = "map"
            changed = true
        elseif new_nav.area == "map" then
            effect = "activate"
            changed = true
        end
    elseif name == "n" then
        if counts.signals > 0 then
            local was_in_map = n.area == "map"
            new_nav.area = "map"
            if was_in_map and n.item >= 1 and n.item <= counts.signals then
                -- Already on a signal, go to next
                new_nav.item = (n.item % counts.signals) + 1
            else
                -- Not on a signal, go to first
                new_nav.item = 1
            end
            changed = true
        end
    elseif name == "p" or name == "d" or name == "t" then
        if new_nav.rail > 1 then -- only when a change is selected
            if name == "p" then
                effect = "proposal"
            elseif name == "d" then
                effect = "design"
            else
                effect = "tasks"
            end
            -- nav state doesn't change, only effect
        end
    elseif name == "/" then
        new_nav.typing = true
        new_nav.filter = ""
        effect = "filter"
        changed = true
    elseif name == "escape" or name == "esc" then
        if new_nav.filter ~= "" then
            new_nav.filter = ""
            effect = "filter"
            changed = true
        else
            if new_nav.rail > 1 then
                new_nav.rail = 1
                new_nav.area = "rail"
                effect = "rail"
                changed = true
            end
        end
    elseif name == "r" then
        effect = "refresh"
        -- nav state doesn't change, only effect
    else
        return { nav = new_nav, effect = nil, changed = false }
    end

    return { nav = new_nav, effect = effect, changed = changed }
end

return nav
