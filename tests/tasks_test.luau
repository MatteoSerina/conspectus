--!strict
local check = require("./support/check")
local tasks = require("../lib/tasks")

local sample = table.concat({
    "# Tasks",
    "",
    "## 1. Setup",
    "",
    "- [x] 1.1 Create `plugin.toml`",
    "- [X] 1.2 Link the plugin",
    "",
    "## 2. Pure modules",
    "",
    "- [x] 2.1 Write lib/root.luau",
    "- [ ] 2.2 Write `lib/files.luau`: list the files",
    "  - [ ] 2.3 Indented task",
    "* [ ] 2.4 Star bullet",
    "",
    "Some prose that is not a task.",
    "- a plain bullet, not a task",
}, "\n")

check.test("counts done and total tasks", function()
    local info = tasks.parse(sample)
    check.eq(info.done, 3)
    check.eq(info.total, 6)
end)

check.test("groups tasks by level-2 heading", function()
    local info = tasks.parse(sample)
    check.eq(info.groups, {
        { title = "1. Setup", done = 2, total = 2 },
        { title = "2. Pure modules", done = 1, total = 4 },
    })
end)

check.test("next is the first unchecked task, without backticks", function()
    local info = tasks.parse(sample)
    check.eq(info.next, "2.2 Write lib/files.luau: list the files")
end)

check.test("next is nil when every task is done", function()
    local info = tasks.parse("## 1. A\n- [x] 1.1 Done")
    check.eq(info.next, nil)
    check.eq(info.done, 1)
    check.eq(info.total, 1)
end)

check.test("tasks before the first heading count but belong to no group", function()
    local info = tasks.parse("- [ ] 0.1 Loose task\n## 1. A\n- [x] 1.1 Done")
    check.eq(info.total, 2)
    check.eq(info.groups, { { title = "1. A", done = 1, total = 1 } })
    check.eq(info.next, "0.1 Loose task")
end)

check.test("an empty file has no tasks and no groups", function()
    local info = tasks.parse("")
    check.eq(info, { groups = {}, done = 0, total = 0 })
end)

check.test("windows line endings work", function()
    local info = tasks.parse("## 1. A\r\n- [ ] 1.1 Do it\r\n")
    check.eq(info.next, "1.1 Do it")
    check.eq(info.groups, { { title = "1. A", done = 0, total = 1 } })
end)

check.done("tasks_test")
