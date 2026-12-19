--!strict
local check = require("./support/check")
local bin = require("../lib/bin")

check.test("login shell argv uses $SHELL, or /bin/sh when unset", function()
    check.eq(bin.login_shell_argv("/bin/zsh"), { "/bin/zsh", "-lc", "command -v openspec" })
    check.eq(bin.login_shell_argv(nil), { "/bin/sh", "-lc", "command -v openspec" })
    check.eq(bin.login_shell_argv(""), { "/bin/sh", "-lc", "command -v openspec" })
end)

check.test("parse_command_v takes the last absolute path line", function()
    local stdout = "Welcome to zsh!\nnvm: using node v22\n/home/u/.nvm/versions/node/v22/bin/openspec\n\n"
    check.eq(bin.parse_command_v(stdout), "/home/u/.nvm/versions/node/v22/bin/openspec")
end)

check.test("parse_command_v ignores aliases and empty output", function()
    check.eq(bin.parse_command_v("alias openspec='npx openspec'\n"), nil)
    check.eq(bin.parse_command_v(""), nil)
end)

check.test("config_bin reads openspec_bin from decoded conspectus.json", function()
    check.eq(bin.config_bin({ openspec_bin = "/opt/openspec/bin/openspec" }), "/opt/openspec/bin/openspec")
end)

check.test("config_bin returns nil for missing, empty or wrong values", function()
    check.eq(bin.config_bin(nil), nil)
    check.eq(bin.config_bin({}), nil)
    check.eq(bin.config_bin({ openspec_bin = "" }), nil)
    check.eq(bin.config_bin({ openspec_bin = 42 }), nil)
end)

check.done("bin_test")
