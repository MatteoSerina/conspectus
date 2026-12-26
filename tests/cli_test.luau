--!strict
-- Contract tests: lib/cli.luau must decode the real output of OpenSpec CLI 2.4.1.
local check = require("./support/check")
local json = require("./support/json")
local cli = require("../lib/cli")

local list = json.decode(require("./fixtures/openspec-2.4.1/list"))
local list_specs = json.decode(require("./fixtures/openspec-2.4.1/list-specs"))
local list_no_root = json.decode(require("./fixtures/openspec-2.4.1/list-no-root"))
local status_new = json.decode(require("./fixtures/openspec-2.4.1/status-refactor-auth-session"))
local status_full = json.decode(require("./fixtures/openspec-2.4.1/status-fix-login-timeout"))

check.test("argv builders", function()
    check.eq(cli.list_argv("openspec"), { "openspec", "list", "--json" })
    check.eq(cli.specs_argv("/opt/bin/openspec"), { "/opt/bin/openspec", "list", "--specs", "--json" })
    check.eq(cli.status_argv("openspec", "add-x"), { "openspec", "status", "--change", "add-x", "--json" })
    check.eq(cli.version_argv("openspec"), { "openspec", "--version" })
end)

check.test("decodes changes", function()
    local changes = cli.decode_changes(list)
    check.eq(#changes, 3)
    check.eq(changes[3], {
        name = "fix-login-timeout",
        completed = 3,
        total = 8,
        status = "in-progress",
        last_modified = "2026-12-18T21:27:54.518Z",
    })
end)

check.test("decodes specs", function()
    check.eq(cli.decode_specs(list_specs), {
        { id = "auth", requirements = 2 },
        { id = "billing", requirements = 1 },
    })
end)

check.test("decodes artifact statuses in schema order", function()
    check.eq(cli.decode_status(status_new), {
        { id = "proposal", status = "done" },
        { id = "specs", status = "ready" },
        { id = "design", status = "ready" },
        { id = "tasks", status = "blocked" },
    })
    check.eq(cli.decode_status(status_full)[4], { id = "tasks", status = "done" })
end)

check.test("error_message is nil when a root exists", function()
    check.eq(cli.error_message(list), nil)
end)

check.test("error_message explains a missing root", function()
    check.eq(cli.error_message(list_no_root), "No OpenSpec root found from the current directory.")
    check.eq(cli.decode_changes(list_no_root), {})
end)

check.test("sort_changes: in progress, then complete, then no tasks", function()
    local sorted = cli.sort_changes(cli.decode_changes(list))
    check.eq(sorted[1].name, "fix-login-timeout")
    check.eq(sorted[2].name, "add-dark-mode")
    check.eq(sorted[3].name, "refactor-auth-session")
end)

check.test("sort_changes: newest first inside a group, then by name", function()
    local sorted = cli.sort_changes({
        { name = "b", completed = 1, total = 2, status = "in-progress", last_modified = "2026-12-01T10:00:00.000Z" },
        { name = "a", completed = 1, total = 2, status = "in-progress", last_modified = "2026-12-01T10:00:00.000Z" },
        { name = "c", completed = 1, total = 2, status = "in-progress", last_modified = "2026-12-02T10:00:00.000Z" },
    })
    check.eq({ sorted[1].name, sorted[2].name, sorted[3].name }, { "c", "a", "b" })
end)

check.test("version_parse: three components", function()
    check.eq(cli.version_parse("openspec 2.4.1"), { major = 2, minor = 4, patch = 1 })
    check.eq(cli.version_parse("2.4.1"), { major = 2, minor = 4, patch = 1 })
end)

check.test("version_parse: two components", function()
    check.eq(cli.version_parse("tern 0.5"), { major = 0, minor = 5, patch = 0 })
    check.eq(cli.version_parse("0.5"), { major = 0, minor = 5, patch = 0 })
end)

check.test("version_parse: no version returns nil", function()
    check.eq(cli.version_parse("no version here"), nil)
    check.eq(cli.version_parse(""), nil)
end)

check.test("version_lt: component-wise comparison", function()
    check.eq(cli.version_lt({ major = 2, minor = 3, patch = 9 }, { major = 2, minor = 4, patch = 0 }), true)
    check.eq(cli.version_lt({ major = 2, minor = 4, patch = 0 }, { major = 2, minor = 4, patch = 1 }), true)
    check.eq(cli.version_lt({ major = 2, minor = 4, patch = 1 }, { major = 2, minor = 4, patch = 1 }), false)
    check.eq(cli.version_lt({ major = 3, minor = 0, patch = 0 }, { major = 2, minor = 4, patch = 1 }), false)
end)

check.test("version_ge: at or above threshold", function()
    check.eq(cli.version_ge({ major = 2, minor = 4, patch = 1 }, { major = 2, minor = 4, patch = 1 }), true)
    check.eq(cli.version_ge({ major = 2, minor = 4, patch = 2 }, { major = 2, minor = 4, patch = 1 }), true)
    check.eq(cli.version_ge({ major = 2, minor = 4, patch = 0 }, { major = 2, minor = 4, patch = 1 }), false)
    check.eq(cli.version_ge({ major = 2, minor = 3, patch = 9 }, { major = 2, minor = 4, patch = 0 }), false)
end)

check.done("cli_test")
