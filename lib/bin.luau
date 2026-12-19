--!strict
-- Pure helpers for finding the openspec executable. Design: D9. Contract: tests/bin_test.luau.
-- The search order itself (PATH, then login shell, then conspectus.json) lives in host.luau,
-- because it runs processes.

local bin = {}

-- { shell, "-lc", "command -v openspec" }, with "/bin/sh" when shell is nil or "".
function bin.login_shell_argv(shell: string?): { string }
    local executable = if shell == nil or shell == "" then "/bin/sh" else shell
    return { executable, "-lc", "command -v openspec" }
end

-- The last non-empty line of stdout, trimmed, when it starts with "/". Otherwise nil.
-- Login shells may print greetings first, and `command -v` prints alias definitions for aliases.
function bin.parse_command_v(stdout: string): string?
    local last_line: string? = nil
    for line in string.gmatch(stdout .. "\n", "(.-)\n") do
        local trimmed = string.match(line, "^%s*(.-)%s*$") :: string
        if trimmed ~= "" then
            last_line = trimmed
        end
    end

    if last_line ~= nil and string.sub(last_line, 1, 1) == "/" then
        return last_line
    end
    return nil
end

-- data is the decoded conspectus.json (or nil). Returns data.openspec_bin when it is a non-empty string.
function bin.config_bin(data: any): string?
    if data == nil then
        return nil
    end
    local executable = data.openspec_bin
    if type(executable) == "string" and executable ~= "" then
        return executable
    end
    return nil
end

return bin
