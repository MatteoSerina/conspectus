--!strict
-- A minimal JSON decoder for tests only. It mirrors tern.json.decode for the cases the fixtures use:
-- objects become tables, arrays become 1-based tables, and `null` members are dropped.
-- The plugin itself uses tern.json.decode.

local json = {}

local function skip(s: string, i: number): number
    local _, e = string.find(s, "^[ \n\r\t]*", i)
    return (e :: number) + 1
end

local decode_value: (s: string, i: number) -> (any, number)

local function decode_string(s: string, i: number): (string, number)
    -- s[i] is the opening quote
    local out = {}
    local j = i + 1
    while true do
        local c = string.sub(s, j, j)
        if c == "" then
            error("unterminated string")
        elseif c == '"' then
            return table.concat(out), j + 1
        elseif c == "\\" then
            local n = string.sub(s, j + 1, j + 1)
            local map = { ['"'] = '"', ["\\"] = "\\", ["/"] = "/", b = "\b", f = "\f", n = "\n", r = "\r", t = "\t" }
            if map[n] then
                table.insert(out, map[n])
                j += 2
            elseif n == "u" then
                local hex = string.sub(s, j + 2, j + 5)
                table.insert(out, utf8.char(tonumber(hex, 16) :: number))
                j += 6
            else
                error("bad escape at " .. j)
            end
        else
            table.insert(out, c)
            j += 1
        end
    end
end

decode_value = function(s: string, i: number): (any, number)
    i = skip(s, i)
    local c = string.sub(s, i, i)
    if c == "{" then
        local obj = {}
        i = skip(s, i + 1)
        if string.sub(s, i, i) == "}" then
            return obj, i + 1
        end
        while true do
            local key
            key, i = decode_string(s, skip(s, i))
            i = skip(s, i)
            assert(string.sub(s, i, i) == ":", "expected ':' at " .. i)
            local value
            value, i = decode_value(s, i + 1)
            if value ~= nil then
                obj[key] = value
            end
            i = skip(s, i)
            local d = string.sub(s, i, i)
            if d == "}" then
                return obj, i + 1
            end
            assert(d == ",", "expected ',' at " .. i)
            i += 1
        end
    elseif c == "[" then
        local arr = {}
        i = skip(s, i + 1)
        if string.sub(s, i, i) == "]" then
            return arr, i + 1
        end
        while true do
            local value
            value, i = decode_value(s, i)
            table.insert(arr, value)
            i = skip(s, i)
            local d = string.sub(s, i, i)
            if d == "]" then
                return arr, i + 1
            end
            assert(d == ",", "expected ',' at " .. i)
            i += 1
        end
    elseif c == '"' then
        return decode_string(s, i)
    elseif string.sub(s, i, i + 3) == "true" then
        return true, i + 4
    elseif string.sub(s, i, i + 4) == "false" then
        return false, i + 5
    elseif string.sub(s, i, i + 3) == "null" then
        return nil, i + 4
    else
        local num = string.match(s, "^-?%d+%.?%d*[eE]?[-+]?%d*", i) :: string
        assert(num and #num > 0, "unexpected character at " .. i)
        return tonumber(num), i + #num
    end
end

function json.decode(text: string): any
    local value = decode_value(text, 1)
    return value
end

return json
