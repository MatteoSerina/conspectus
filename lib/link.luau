--!strict
-- Builds and parses the tern-conspectus: links that open a file at a line beside the panel.
-- Contract: tests/link_test.luau. Design: D19.

local link = {}

local PREFIX = "tern-conspectus:open?path="

-- "tern-conspectus:open?path=" .. percent-encoded path, then "&line=" .. line when line is given.
-- Every byte except A-Z a-z 0-9 - . _ ~ is encoded as %XX with uppercase hex ("/" becomes %2F).
function link.url(path: string, line: number?): string
    local encoded = ""
    for i = 1, #path do
        local c = path:sub(i, i)
        local byte = c:byte()
        if
            (byte >= 48 and byte <= 57) -- 0-9
            or (byte >= 65 and byte <= 90) -- A-Z
            or (byte >= 97 and byte <= 122) -- a-z
            or c == "-"
            or c == "."
            or c == "_"
            or c == "~"
        then
            encoded ..= c
        else
            encoded ..= string.format("%%%02X", byte)
        end
    end
    local url = PREFIX .. encoded
    if line and line > 0 then
        url ..= "&line=" .. line
    end
    return url
end

-- The path and the line of a link made by link.url. Returns nil, nil for any other text,
-- and for a path that does not start with "/". The line is nil when the link has none.
function link.parse(url: string): (string?, number?)
    if not url:match("^tern%-conspectus:open%?path=") then
        return nil, nil
    end
    local query = url:sub(#"tern-conspectus:open?path=" + 1)
    local path_encoded, line_str = query:match("^([^&]+)&line=(%d+)$")
    if not path_encoded then
        path_encoded = query:match("^([^&]+)$")
    end
    if not path_encoded then
        return nil, nil
    end
    -- Percent-decode
    local path = path_encoded:gsub("%%(%x%x)", function(hex)
        return string.char(tonumber(hex, 16) :: number)
    end)
    if not path:match("^/") then
        return nil, nil
    end
    local line = line_str and tonumber(line_str) or nil
    return path, line
end

return link
