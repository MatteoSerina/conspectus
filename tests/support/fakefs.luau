--!strict
-- An in-memory file system with the same shape as the `tern.fs` functions the plugin uses.
-- Build it from a map of absolute file paths to file contents. Directories exist implicitly.
--
--   local fs = fakefs.new({ ["/repo/openspec/changes/a/tasks.md"] = "- [ ] 1.1 Do it" })
--   fs.exists("/repo/openspec")          --> true
--   fs.list("/repo/openspec/changes")    --> { "a" }
--   fs.read("/repo/openspec/changes/a/tasks.md") --> "- [ ] 1.1 Do it"

local fakefs = {}

export type Fs = {
    exists: (path: string) -> boolean,
    list: (path: string) -> { string },
    read: (path: string) -> string?,
    files: { [string]: string },
}

function fakefs.new(files: { [string]: string }): Fs
    local fs = {} :: Fs
    fs.files = files

    function fs.exists(path: string): boolean
        if files[path] ~= nil then
            return true
        end
        local prefix = path .. "/"
        for p in files do
            if string.sub(p, 1, #prefix) == prefix then
                return true
            end
        end
        return false
    end

    -- Sorted names of the direct children of `path`. Raises when `path` does not exist, as tern.fs.list does.
    function fs.list(path: string): { string }
        if not fs.exists(path) then
            error("no such directory: " .. path)
        end
        local prefix = path .. "/"
        local seen: { [string]: boolean } = {}
        local names = {}
        for p in files do
            if string.sub(p, 1, #prefix) == prefix then
                local rest = string.sub(p, #prefix + 1)
                local name = string.match(rest, "^[^/]+") :: string
                if not seen[name] then
                    seen[name] = true
                    table.insert(names, name)
                end
            end
        end
        table.sort(names)
        return names
    end

    -- File contents, or nil when the file does not exist.
    function fs.read(path: string): string?
        return files[path]
    end

    return fs
end

return fakefs
