--!strict
-- Finds the OpenSpec root: the nearest folder that contains an `openspec/` folder.
-- Contract: tests/root_test.luau. Design: D3 in openspec/changes/add-openspec-dashboard/design.md.

local root = {}

-- Returns the parent folder of `path`. Ignores trailing slashes.
-- "/a/b" -> "/a", "/a" -> "/", "/" -> nil.
function root.parent(path: string): string?
    local normalized = string.gsub(path, "/+$", "")
    if normalized == "" then
        return nil
    end

    local slash = string.match(normalized, "^.*()/")
    if slash == nil then
        return nil
    end
    if slash == 1 then
        return "/"
    end
    return string.sub(normalized, 1, slash - 1)
end

-- Walks from `start` up to "/" and returns the first folder where `exists(folder .. "/openspec")` is true.
-- Returns nil when no folder matches or when `start` is "".
-- `exists` is tern.fs.exists in the plugin and a fake in the tests.
function root.find_root(start: string, exists: (path: string) -> boolean): string?
    if start == "" then
        return nil
    end

    local current = string.gsub(start, "/+$", "")
    if current == "" then
        current = "/"
    end

    while current ~= nil do
        local openspec_path = if current == "/" then "/openspec" else current .. "/openspec"
        if exists(openspec_path) then
            return current
        end
        current = root.parent(current)
    end

    return nil
end

return root
