--!strict
-- Finds line numbers in markdown text.
-- Contract: tests/lines_test.luau. Design: D23.

local lines = {}

-- 1-based number of the first line that equals `wanted` after removing trailing spaces, tabs, and CR.
-- nil when `text` is nil or no line matches.
function lines.find_exact(text: string?, wanted: string): number?
    if not text then
        return nil
    end
    local line_num = 1
    for line in text:gmatch("([^\n]*)\n?") do
        local trimmed = line:gsub("[ \t\r]+$", "")
        if trimmed == wanted then
            return line_num
        end
        line_num += 1
    end
    return nil
end

-- 1-based number of the first line that contains `part` as plain text. nil when none.
function lines.find_contains(text: string?, part: string): number?
    if not text or part == "" then
        return nil
    end
    local line_num = 1
    for line in text:gmatch("([^\n]*)\n?") do
        if line:find(part, 1, true) then
            return line_num
        end
        line_num += 1
    end
    return nil
end

-- 1-based number of the first line that contains `word` as plain text, case-sensitive, where the
-- characters right before and after the match are not letters, digits or "_". nil when none.
function lines.find_word(text: string?, word: string): number?
    if not text or word == "" then
        return nil
    end
    local line_num = 1
    for line in text:gmatch("([^\n]*)\n?") do
        local pos = 1
        while true do
            local start_pos, end_pos = line:find(word, pos, true)
            if not start_pos then
                break
            end
            -- start_pos and end_pos are number? but we know they're numbers here
            local s = start_pos :: number
            local e = end_pos :: number
            local before = s > 1 and line:sub(s - 1, s - 1) or ""
            local after = e < #line and line:sub(e + 1, e + 1) or ""
            local before_ok = before == "" or not before:match("[%w_]")
            local after_ok = after == "" or not after:match("[%w_]")
            if before_ok and after_ok then
                return line_num
            end
            pos = e + 1
        end
        line_num += 1
    end
    return nil
end

return lines
