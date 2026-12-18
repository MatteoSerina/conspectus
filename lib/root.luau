--!strict
-- Finds the OpenSpec root: the nearest folder that contains an `openspec/` folder.
-- Contract: tests/root_test.luau. Design: D3 in openspec/changes/add-openspec-dashboard/design.md.

local root = {}

-- Returns the parent folder of `path`. Ignores trailing slashes.
-- "/a/b" -> "/a", "/a" -> "/", "/" -> nil.
function root.parent(path: string): string?
	error("TODO: implement root.parent (see tests/root_test.luau)")
end

-- Walks from `start` up to "/" and returns the first folder where `exists(folder .. "/openspec")` is true.
-- Returns nil when no folder matches or when `start` is "".
-- `exists` is tern.fs.exists in the plugin and a fake in the tests.
function root.find_root(start: string, exists: (path: string) -> boolean): string?
	error("TODO: implement root.find_root (see tests/root_test.luau)")
end

return root
