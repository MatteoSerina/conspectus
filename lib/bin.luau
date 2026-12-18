--!strict
-- Pure helpers for finding the openspec executable. Design: D9. Contract: tests/bin_test.luau.
-- The search order itself (PATH, then login shell, then conspectus.json) lives in host.luau,
-- because it runs processes.

local bin = {}

-- { shell, "-lc", "command -v openspec" }, with "/bin/sh" when shell is nil or "".
function bin.login_shell_argv(shell: string?): { string }
	error("TODO: implement bin.login_shell_argv")
end

-- The last non-empty line of stdout, trimmed, when it starts with "/". Otherwise nil.
-- Login shells may print greetings first, and `command -v` prints alias definitions for aliases.
function bin.parse_command_v(stdout: string): string?
	error("TODO: implement bin.parse_command_v")
end

-- data is the decoded conspectus.json (or nil). Returns data.openspec_bin when it is a non-empty string.
function bin.config_bin(data: any): string?
	error("TODO: implement bin.config_bin")
end

return bin
