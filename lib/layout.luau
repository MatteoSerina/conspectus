--!strict
-- Number of grid columns for a pane width. The stylesheet has one class per column count.
-- Contract: tests/layout_test.luau. Design: D21.

local layout = {}

-- Estimated tile columns of the content-sized tile row (A2), for the keyboard matrix of A1:
-- the average id length stands for the tile width. shortcut: ignores the widest tile and the
-- marks row, so the estimate is wrong when the widths differ a lot; upgrade when the arrows
-- visibly land on the wrong tile.
function layout.flex_columns(ids: { string }, cols: number): number
    local chars = 0
    for _, id in ids do
        chars += #id
    end
    local avg = if #ids > 0 then chars / #ids else 8
    local n = math.floor((cols - 4) / (avg + 8))
    if n < 1 then
        return 1
    end
    return n
end

-- Columns of the index strip in the change view: floor((cols - 30) / 12), between 3 and 12.
function layout.strip_columns(cols: number): number
    local n = math.floor((cols - 30) / 12)
    if n < 3 then
        return 3
    end
    if n > 12 then
        return 12
    end
    return n
end

-- Columns of requirement cards in a section: floor((cols - 30) / 36), between 1 and 4.
function layout.card_columns(cols: number): number
    local n = math.floor((cols - 30) / 36)
    if n < 1 then
        return 1
    end
    if n > 4 then
        return 4
    end
    return n
end

-- Estimated number of tile columns based on pane width.
function layout.tile_columns(cols: number): number
    local n = math.floor((cols - 4) / 16)
    if n < 1 then
        return 1
    end
    return n
end

return layout
