--!strict
-- Pure text helpers for the view and the window route. Contract: tests/format_test.luau.

local format = {}

-- floor(done * 100 / total); 0 when total is 0.
function format.percent(done: number, total: number): number
    if total == 0 then
        return 0
    end
    return math.floor(done * 100 / total)
end

local function is_leap_year(year: number): boolean
    return year % 4 == 0 and (year % 100 ~= 0 or year % 400 == 0)
end

local function days_in_month(year: number, month: number): number
    local days = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
    if month == 2 and is_leap_year(year) then
        return 29
    end
    return days[month]
end

local function days_from_civil(year: number, month: number, day: number): number
    local adjusted_year = year
    if month <= 2 then
        adjusted_year -= 1
    end

    local era = math.floor(adjusted_year / 400)
    local year_of_era = adjusted_year - era * 400
    local shifted_month = month + (month > 2 and -3 or 9)
    local day_of_year = math.floor((153 * shifted_month + 2) / 5) + day - 1
    local day_of_era = year_of_era * 365 + math.floor(year_of_era / 4) - math.floor(year_of_era / 100) + day_of_year
    return era * 146097 + day_of_era - 719468
end

-- Seconds since 1970-01-01 UTC for "YYYY-MM-DDTHH:MM:SS(.mmm)Z". nil when the text does not match.
-- Do not use os.time with a date table: it uses the local time zone. Compute days from the civil date.
function format.iso_to_epoch(iso: string): number?
    local year_text, month_text, day_text, hour_text, minute_text, second_text =
        string.match(iso, "^(%d%d%d%d)%-(%d%d)%-(%d%d)T(%d%d):(%d%d):(%d%d)Z$")
    if year_text == nil then
        year_text, month_text, day_text, hour_text, minute_text, second_text =
            string.match(iso, "^(%d%d%d%d)%-(%d%d)%-(%d%d)T(%d%d):(%d%d):(%d%d)%.%d%d%dZ$")
    end
    if year_text == nil then
        return nil
    end

    local year = tonumber(year_text)
    local month = tonumber(month_text)
    local day = tonumber(day_text)
    local hour = tonumber(hour_text)
    local minute = tonumber(minute_text)
    local second = tonumber(second_text)
    if year == nil or month == nil or day == nil or hour == nil or minute == nil or second == nil then
        return nil
    end
    if month < 1 or month > 12 or day < 1 or day > days_in_month(year, month) then
        return nil
    end
    if hour > 23 or minute > 59 or second > 59 then
        return nil
    end

    return days_from_civil(year, month, day) * 86400 + hour * 3600 + minute * 60 + second
end

-- Short English age of `iso` relative to `now` (seconds since epoch, from os.time()):
-- under 60 s or in the future -> "now"; under 1 h -> "N min ago"; under 24 h -> "N h ago";
-- under 48 h -> "yesterday"; else "N days ago". "" when iso does not parse.
function format.age(iso: string, now: number): string
    local timestamp = format.iso_to_epoch(iso)
    if timestamp == nil then
        return ""
    end

    local seconds = now - timestamp
    if seconds < 60 then
        return "now"
    elseif seconds < 3600 then
        return tostring(math.floor(seconds / 60)) .. " min ago"
    elseif seconds < 86400 then
        return tostring(math.floor(seconds / 3600)) .. " h ago"
    elseif seconds < 172800 then
        return "yesterday"
    end
    return tostring(math.floor(seconds / 86400)) .. " days ago"
end

-- Replaces a leading `home` folder with "~". Leaves other paths unchanged.
function format.short_path(path: string, home: string?): string
    if home == nil or home == "" then
        return path
    end

    local prefix = home
    while #prefix > 1 and prefix:sub(-1) == "/" do
        prefix = prefix:sub(1, -2)
    end
    if path == prefix or path == home then
        return "~"
    end
    if prefix == "/" then
        if path:sub(1, 1) == "/" then
            return "~" .. path
        end
    elseif path:sub(1, #prefix) == prefix and path:sub(#prefix + 1, #prefix + 1) == "/" then
        return "~" .. path:sub(#prefix + 1)
    end
    return path
end

local function hex_value(byte: number): number?
    if byte >= 48 and byte <= 57 then
        return byte - 48
    elseif byte >= 65 and byte <= 70 then
        return byte - 55
    elseif byte >= 97 and byte <= 102 then
        return byte - 87
    end
    return nil
end

local function is_unreserved(byte: number): boolean
    return (byte >= 48 and byte <= 57)
        or (byte >= 65 and byte <= 90)
        or (byte >= 97 and byte <= 122)
        or byte == 45
        or byte == 46
        or byte == 95
        or byte == 126
end

local function encode_path(path: string): string
    local encoded = table.create(#path)
    for index = 1, #path do
        local byte = string.byte(path, index)
        if is_unreserved(byte) then
            table.insert(encoded, string.char(byte))
        else
            table.insert(encoded, string.format("%%%02X", byte))
        end
    end
    return table.concat(encoded)
end

local function decode_path(encoded: string): string?
    if encoded == "" then
        return nil
    end

    local decoded = table.create(#encoded)
    local index = 1
    while index <= #encoded do
        local byte = string.byte(encoded, index)
        if byte == 37 then
            if index + 2 > #encoded then
                return nil
            end
            local high = hex_value(string.byte(encoded, index + 1))
            local low = hex_value(string.byte(encoded, index + 2))
            if high == nil or low == nil then
                return nil
            end
            table.insert(decoded, string.char(high * 16 + low))
            index += 3
        else
            if not is_unreserved(byte) then
                return nil
            end
            table.insert(decoded, string.char(byte))
            index += 1
        end
    end

    local path = table.concat(decoded)
    if path == "" then
        return nil
    end
    return path
end

-- "tern-conspectus:open?path=" followed by the percent-encoded path.
-- Keep letters, digits and - . _ ~ as they are; encode every other byte as %XX (upper case).
function format.file_url(path: string): string
    return "tern-conspectus:open?path=" .. encode_path(path)
end

-- "tern-conspectus:open_beside?path=" followed by the percent-encoded path.
-- Signals the window route to open the file in a separate pane.
function format.file_url_beside(path: string): string
    return "tern-conspectus:open_beside?path=" .. encode_path(path)
end

-- The decoded path of a url made by file_url. nil for any other url or an empty path.
function format.parse_file_url(url: string): string?
    local prefix = "tern-conspectus:open?path="
    if url:sub(1, #prefix) ~= prefix then
        return nil
    end
    return decode_path(url:sub(#prefix + 1))
end

-- The decoded path and separate-pane flag for file_url or file_url_beside urls.
function format.parse_open_url(url: string): (string?, boolean)
    local replace_prefix = "tern-conspectus:open?path="
    if url:sub(1, #replace_prefix) == replace_prefix then
        return decode_path(url:sub(#replace_prefix + 1)), false
    end

    local beside_prefix = "tern-conspectus:open_beside?path="
    if url:sub(1, #beside_prefix) == beside_prefix then
        return decode_path(url:sub(#beside_prefix + 1)), true
    end

    return nil, false
end

return format
