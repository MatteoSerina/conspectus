--!strict
-- Word-level difference between the old and the new text of a modified requirement.
-- Contract: tests/textdiff_test.luau. Design: D16.

export type Part = { kind: string, text: string } -- kind: "same" | "del" | "ins"

local textdiff = {}

local function split_words(text: string): { string }
    local words = {}
    for word in text:gmatch("%S+") do
        table.insert(words, word)
    end
    return words
end

local function join_words(words: { string }): string
    return table.concat(words, " ")
end

-- LCS-based word diff
local function lcs_diff(old: { string }, new: { string }): { { kind: string, words: { string } } }
    local m = #old
    local n = #new

    -- DP table for LCS length
    local dp = {}
    for i = 0, m do
        dp[i] = {}
        for j = 0, n do
            dp[i][j] = 0
        end
    end

    for i = m - 1, 0, -1 do
        for j = n - 1, 0, -1 do
            if old[i + 1] == new[j + 1] then
                dp[i][j] = 1 + dp[i + 1][j + 1]
            else
                dp[i][j] = math.max(dp[i + 1][j], dp[i][j + 1])
            end
        end
    end

    -- Backtrack to build the diff
    local result = {}
    local i, j = 0, 0
    while i < m or j < n do
        if i < m and j < n and old[i + 1] == new[j + 1] then
            -- Same word
            local same_words = {}
            while i < m and j < n and old[i + 1] == new[j + 1] do
                table.insert(same_words, old[i + 1])
                i += 1
                j += 1
            end
            table.insert(result, { kind = "same", words = same_words })
        elseif i < m and (j == n or dp[i + 1][j] >= dp[i][j + 1]) then
            -- Deletion (preferred when equal, so "del" comes before "ins")
            local del_words = {}
            while i < m and (j == n or dp[i + 1][j] >= dp[i][j + 1]) do
                table.insert(del_words, old[i + 1])
                i += 1
            end
            table.insert(result, { kind = "del", words = del_words })
        else
            -- Insertion
            local ins_words = {}
            while j < n and (i == m or dp[i][j + 1] > dp[i + 1][j]) do
                table.insert(ins_words, new[j + 1])
                j += 1
            end
            table.insert(result, { kind = "ins", words = ins_words })
        end
    end

    return result
end

-- Splits both texts into words (runs of non-space characters) and returns the parts in reading order.
-- Adjacent words of the same kind are joined with one space. Inside a replaced stretch, "del" comes
-- before "ins". Identical texts give one "same" part; two empty texts give {}.
-- When (#old words) * (#new words) > 250000, returns { del = whole old text, ins = whole new text },
-- each part present only when its text is not empty, with words joined by one space.
function textdiff.words(old: string, new: string): { Part }
    local old_words = split_words(old)
    local new_words = split_words(new)

    -- Fallback for very long texts
    if #old_words * #new_words > 250000 then
        local result: { Part } = {}
        if #old_words > 0 then
            table.insert(result, { kind = "del", text = join_words(old_words) })
        end
        if #new_words > 0 then
            table.insert(result, { kind = "ins", text = join_words(new_words) })
        end
        return result
    end

    local diff = lcs_diff(old_words, new_words)

    -- Merge adjacent parts of the same kind
    local merged: { { kind: string, words: { string } } } = {}
    for _, part in diff do
        if #merged > 0 and merged[#merged].kind == part.kind then
            for _, w in part.words do
                table.insert(merged[#merged].words, w)
            end
        else
            table.insert(merged, { kind = part.kind, words = part.words })
        end
    end

    -- Convert to Part format
    local result: { Part } = {}
    for _, part in merged do
        if #part.words > 0 then
            table.insert(result, { kind = part.kind, text = join_words(part.words) })
        end
    end

    return result
end

return textdiff
