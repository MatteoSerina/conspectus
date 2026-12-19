--!strict
local check = require("./support/check")
local fakefs = require("./support/fakefs")
local files = require("../lib/files")

local R = "/repo"
local fs = fakefs.new({
    [R .. "/openspec/changes/archive/2026-01-01-old/proposal.md"] = "",
    [R .. "/openspec/changes/README.md"] = "",
    [R .. "/openspec/changes/add-x/proposal.md"] = "",
    [R .. "/openspec/changes/add-x/design.md"] = "",
    [R .. "/openspec/changes/add-x/tasks.md"] = "- [ ] 1.1 A",
    [R .. "/openspec/changes/add-x/specs/billing/spec.md"] = "",
    [R .. "/openspec/changes/add-x/specs/auth/spec.md"] = "",
    [R .. "/openspec/changes/add-x/specs/empty/notes.txt"] = "",
    [R .. "/openspec/changes/fix-y/proposal.md"] = "",
    [R .. "/openspec/changes/fix-y/specs/auth/spec.md"] = "",
    [R .. "/openspec/changes/new-z/.openspec.yaml"] = "",
    [R .. "/openspec/specs/auth/spec.md"] = "",
    [R .. "/openspec/specs/billing/spec.md"] = "",
    [R .. "/openspec/specs/search/spec.md"] = "",
})

check.test("open changes skip archive/ and plain files, sorted by name", function()
    check.eq(files.open_changes(R, fs), { "add-x", "fix-y", "new-z" })
end)

check.test("open changes is empty when openspec/changes/ is missing", function()
    check.eq(files.open_changes("/nowhere", fs), {})
end)

check.test("change files come in a fixed order, specs sorted by capability", function()
    check.eq(files.change_files(R, "add-x", fs), {
        "proposal.md",
        "design.md",
        "tasks.md",
        "specs/auth/spec.md",
        "specs/billing/spec.md",
    })
end)

check.test("change files list only files that exist", function()
    check.eq(files.change_files(R, "fix-y", fs), { "proposal.md", "specs/auth/spec.md" })
    check.eq(files.change_files(R, "new-z", fs), {})
end)

check.test("spec ids come from openspec/specs/, sorted", function()
    check.eq(files.spec_ids(R, fs), { "auth", "billing", "search" })
end)

check.test("touched specs count the open changes that contain each spec", function()
    check.eq(files.touched_specs(R, { "add-x", "fix-y", "new-z" }, fs), { auth = 2, billing = 1 })
end)

check.done("files_test")
