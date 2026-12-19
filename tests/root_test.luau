--!strict
local check = require("./support/check")
local fakefs = require("./support/fakefs")
local root = require("../lib/root")

local fs = fakefs.new({
    ["/home/u/repo/openspec/project.md"] = "",
    ["/home/u/repo/src/app/main.luau"] = "",
    ["/home/u/other/readme.md"] = "",
})

check.test("parent of a nested path", function()
    check.eq(root.parent("/home/u/repo"), "/home/u")
end)

check.test("parent ignores a trailing slash", function()
    check.eq(root.parent("/home/u/repo/"), "/home/u")
end)

check.test("parent of a top-level folder is the filesystem root", function()
    check.eq(root.parent("/home"), "/")
end)

check.test("the filesystem root has no parent", function()
    check.eq(root.parent("/"), nil)
end)

check.test("finds the root from the root folder itself", function()
    check.eq(root.find_root("/home/u/repo", fs.exists), "/home/u/repo")
end)

check.test("finds the root from a nested folder", function()
    check.eq(root.find_root("/home/u/repo/src/app", fs.exists), "/home/u/repo")
end)

check.test("returns nil when no folder up to / contains openspec/", function()
    check.eq(root.find_root("/home/u/other", fs.exists), nil)
end)

check.test("returns nil for an empty start path", function()
    check.eq(root.find_root("", fs.exists), nil)
end)

check.done("root_test")
