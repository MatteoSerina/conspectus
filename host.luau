--!strict

local root = require("./lib/root")
local cli = require("./lib/cli")
local tasks = require("./lib/tasks")
local bin = require("./lib/bin")
local files = require("./lib/files")
local signature = require("./lib/signature")
local format = require("./lib/format")
local dashboard_view = require("./lib/view")

local fs: files.Fs = {
    exists = function(path: string): boolean
        return tern.fs.exists(path)
    end,
    list = function(path: string): { string }
        return tern.fs.list(path)
    end,
    read = function(path: string): string?
        return tern.fs.read(path)
    end,
}

type Tab = "changes" | "specs"

type ChangeRow = {
    change: cli.Change,
    artifacts: { cli.Artifact },
    files: { string },
    tasks: tasks.TasksInfo,
    tasks_text: string,
}

type State = {
    root: string?,
    home: string?,
    start: string,
    tab: Tab,
    expanded: string?,
    cursor: number,
    rows: { ChangeRow },
    specs: { cli.Spec },
    touched: { [string]: number },
    open_path: string?,
    bin: string?,
    bin_tried: { string },
    error: { command: string, status: number, message: string }?,
    last_ok: number?,
    signature: string,
    flash_until: number,
    stopped: boolean,
}

local function find_bin(state: State, _cx: BlockCx, done: () -> ())
    local message =
        'Searched the daemon PATH, your login shell and conspectus.json. Create conspectus.json in the plugin folder with {"openspec_bin": "/path/to/openspec"}.'
    local last_command = "openspec --version"
    local last_status = -1

    local function finish()
        state.error = { command = last_command, status = last_status, message = message }
        done()
    end

    local function attempt_config()
        if tern.fs.exists("conspectus.json") then
            local data = tern.json.decode(tern.fs.read("conspectus.json"))
            local path = bin.config_bin(data)
            if path ~= nil then
                local argv = cli.version_argv(path)
                local command = table.concat(argv, " ")
                table.insert(state.bin_tried, command)
                local ok = pcall(function()
                    tern.process.run(argv, function(result)
                        last_command = command
                        last_status = result.status
                        if result.status == 0 then
                            state.bin = path
                            state.error = nil
                            done()
                        else
                            finish()
                        end
                    end)
                end)
                if not ok then
                    last_command = command
                    last_status = -1
                    finish()
                end
                return
            end
        end
        finish()
    end

    local function attempt_login_shell()
        local argv = bin.login_shell_argv(tern.getenv("SHELL"))
        local command = table.concat(argv, " ")
        table.insert(state.bin_tried, command)
        local ok = pcall(function()
            tern.process.run(argv, { timeout_ms = 5000 }, function(result)
                last_command = command
                last_status = result.status
                local path = bin.parse_command_v(result.stdout)
                if result.status == 0 and path ~= nil then
                    local version_argv = cli.version_argv(path)
                    local version_command = table.concat(version_argv, " ")
                    table.insert(state.bin_tried, version_command)
                    local version_ok = pcall(function()
                        tern.process.run(version_argv, function(version_result)
                            last_command = version_command
                            last_status = version_result.status
                            if version_result.status == 0 then
                                state.bin = path
                                state.error = nil
                                done()
                            else
                                attempt_config()
                            end
                        end)
                    end)
                    if not version_ok then
                        last_command = version_command
                        last_status = -1
                        attempt_config()
                    end
                else
                    attempt_config()
                end
            end)
        end)
        if not ok then
            last_command = command
            last_status = -1
            attempt_config()
        end
    end

    local argv = cli.version_argv("openspec")
    local command = table.concat(argv, " ")
    table.insert(state.bin_tried, command)
    local ok = pcall(function()
        tern.process.run(argv, function(result)
            last_command = command
            last_status = result.status
            if result.status == 0 then
                state.bin = "openspec"
                state.error = nil
                done()
            else
                attempt_login_shell()
            end
        end)
    end)
    if not ok then
        last_command = command
        last_status = -1
        attempt_login_shell()
    end
end

local task_text_limit = 262144

local function read_tasks(root_path: string, name: string): (string, tasks.TasksInfo)
    local path = root_path .. "/openspec/changes/" .. name .. "/tasks.md"
    if not tern.fs.exists(path) then
        return "", { groups = {}, done = 0, total = 0 }
    end

    local text = tern.fs.read(path, task_text_limit + 1)
    if #text > task_text_limit then
        return text, { groups = {}, done = 0, total = 0 }
    end
    return text, tasks.parse(text)
end

local function same_paths(a: { string }, b: { string }): boolean
    if #a ~= #b then
        return false
    end
    for index, path in a do
        if path ~= b[index] then
            return false
        end
    end
    return true
end

local function clamp_cursor(state: State)
    local count = 0
    if state.root ~= nil then
        if state.tab == "changes" then
            for _, row in state.rows do
                count += 1
                if state.expanded == row.change.name then
                    count += #row.files
                end
            end
        else
            count = #state.specs
        end
    end
    state.cursor = if count == 0 then 1 else math.clamp(state.cursor, 1, count)
end

local function build_rows(
    root_path: string,
    changes: { cli.Change },
    old_rows: { [string]: ChangeRow }
): ({ ChangeRow }, { number })
    local rows: { ChangeRow } = {}
    local changed: { number } = {}

    for _, change in changes do
        local change_files = files.change_files(root_path, change.name, fs)
        local task_text, task_info = read_tasks(root_path, change.name)
        local previous = old_rows[change.name]
        local is_changed = previous == nil
            or not same_paths(previous.files, change_files)
            or previous.tasks_text ~= task_text
        local artifacts = if previous ~= nil and not is_changed then previous.artifacts else {}
        local row: ChangeRow = {
            change = change,
            artifacts = artifacts,
            files = change_files,
            tasks = task_info,
            tasks_text = task_text,
        }
        table.insert(rows, row)
        if is_changed then
            table.insert(changed, #rows)
        end
    end

    return rows, changed
end

local function reload(state: State, cx: BlockCx)
    local root_path = state.root
    local executable = state.bin
    if root_path == nil or executable == nil then
        return
    end

    local function fail(command: string, status: number, message: string)
        state.error = { command = command, status = status, message = message }
        cx:render()
    end

    local function run_command(argv: { string }, on_success: (string, string) -> ())
        local command = table.concat(argv, " ")
        local ok, spawn_error = pcall(function()
            tern.process.run(argv, { cwd = root_path, timeout_ms = 10000 }, function(result)
                if result.timed_out or result.status ~= 0 then
                    local message = if result.timed_out then "Command timed out." else result.stderr
                    if message == "" then
                        message = "OpenSpec command failed."
                    end
                    fail(command, result.status, message)
                    return
                end
                on_success(result.stdout, command)
            end)
        end)
        if not ok then
            fail(command, -1, tostring(spawn_error))
        end
    end

    local function decode_response(stdout: string, command: string): any?
        local decoded, data = pcall(tern.json.decode, stdout)
        if not decoded then
            fail(command, 0, tostring(data))
            return nil
        end
        if type(data) ~= "table" then
            fail(command, 0, "OpenSpec returned invalid JSON.")
            return nil
        end

        local message_ok, message = pcall(cli.error_message, data)
        if not message_ok then
            fail(command, 0, tostring(message))
            return nil
        end
        if message ~= nil then
            fail(command, 0, message)
            return nil
        end
        return data
    end

    local function load_changes()
        run_command(cli.list_argv(executable), function(stdout, command)
            local data = decode_response(stdout, command)
            if data == nil then
                return
            end
            local decoded, changes = pcall(function()
                return cli.sort_changes(cli.decode_changes(data))
            end)
            if not decoded then
                fail(command, 0, tostring(changes))
                return
            end
            -- Guard: if we previously had changes but the CLI now returns none,
            -- treat it as a transient error and keep the old data.
            if #changes == 0 and #state.rows > 0 and state.last_ok ~= nil then
                fail(command, 0, "OpenSpec returned no changes but project has open changes")
                return
            end

            run_command(cli.specs_argv(executable), function(specs_stdout, specs_command)
                local specs_data = decode_response(specs_stdout, specs_command)
                if specs_data == nil then
                    return
                end
                local specs_decoded, specs = pcall(cli.decode_specs, specs_data)
                if not specs_decoded then
                    fail(specs_command, 0, tostring(specs))
                    return
                end
                -- Guard: same for specs.
                if #specs == 0 and #state.specs > 0 and state.last_ok ~= nil then
                    fail(specs_command, 0, "OpenSpec returned no specs but project has specs")
                    return
                end

                local old_rows: { [string]: ChangeRow } = {}
                for _, old_row in state.rows do
                    old_rows[old_row.change.name] = old_row
                end
                local built, rows, changed = pcall(build_rows, root_path, changes, old_rows)
                if not built then
                    fail("read OpenSpec files", -1, tostring(rows))
                    return
                end

                local names = {}
                for _, row in rows do
                    table.insert(names, row.change.name)
                end

                local function run_status(position: number)
                    local row_index = changed[position]
                    if row_index == nil then
                        local touched_ok, touched = pcall(files.touched_specs, root_path, names, fs)
                        if not touched_ok then
                            fail("read OpenSpec specs", -1, tostring(touched))
                            return
                        end

                        state.rows = rows
                        state.specs = specs
                        state.touched = touched
                        state.last_ok = os.time()
                        state.error = nil
                        state.flash_until = os.time() + 2
                        clamp_cursor(state)
                        cx:render()
                        return
                    end

                    local row = rows[row_index]
                    local status_argv = cli.status_argv(executable, row.change.name)
                    run_command(status_argv, function(status_stdout, status_command)
                        local status_data = decode_response(status_stdout, status_command)
                        if status_data == nil then
                            return
                        end
                        local status_decoded, artifacts = pcall(cli.decode_status, status_data)
                        if not status_decoded then
                            fail(status_command, 0, tostring(artifacts))
                            return
                        end
                        row.artifacts = artifacts
                        run_status(position + 1)
                    end)
                end

                run_status(1)
            end)
        end)
    end

    load_changes()
end

local function schedule(state: State, cx: BlockCx)
    local root_path = state.root
    if root_path == nil then
        return
    end

    tern.timer(3000, function()
        if state.stopped then
            return
        end
        local current_signature = signature.compute(root_path, fs)
        if current_signature ~= state.signature then
            state.signature = current_signature
            reload(state, cx)
        end
        schedule(state, cx)
    end)
end

local function unmount(state: State, _cx: BlockCx)
    state.stopped = true
end

local function row_actions(state: State): { string }
    local actions: { string } = {}
    if state.root == nil then
        return actions
    end

    if state.tab == "changes" then
        for _, row in state.rows do
            table.insert(actions, "pick=" .. row.change.name)
            if state.expanded == row.change.name then
                for _, file in row.files do
                    table.insert(
                        actions,
                        "open_file=" .. state.root .. "/openspec/changes/" .. row.change.name .. "/" .. file
                    )
                end
            end
        end
    else
        for _, spec in state.specs do
            table.insert(actions, "open_file=" .. state.root .. "/openspec/specs/" .. spec.id .. "/spec.md")
        end
    end
    return actions
end

local function sync_cursor(state: State, target_action: string)
    for index, action in row_actions(state) do
        if action == target_action then
            state.cursor = index
            break
        end
    end
end

local function run_action(state: State, act: string, value: string?, cx: BlockCx)
    if act == "tab" then
        if value == "changes" or value == "specs" then
            state.tab = value
            state.cursor = 1
            cx:render()
        end
    elseif act == "pick" and value ~= nil then
        state.expanded = if state.expanded == value then nil else value
        sync_cursor(state, "pick=" .. value)
        clamp_cursor(state)
        cx:render()
    elseif act == "open_file" and value ~= nil then
        state.open_path = value
        sync_cursor(state, "open_file=" .. value)
        cx:open(format.file_url(value))
        cx:render()
    elseif act == "open_file_beside" and value ~= nil then
        state.open_path = value
        sync_cursor(state, "open_file=" .. value)
        cx:open(format.file_url_beside(value))
        cx:render()
    elseif act == "refresh" then
        if state.root == nil or state.bin == nil then
            run_action(state, "retry", nil, cx)
        else
            reload(state, cx)
        end
    elseif act == "retry" then
        local previous_root = state.root
        state.root = root.find_root(state.start, tern.fs.exists)
        state.error = nil
        state.bin = nil
        state.bin_tried = {}
        if state.root == nil then
            state.cursor = 1
            cx:render()
            return
        end
        if previous_root == nil then
            state.signature = signature.compute(state.root, fs)
            schedule(state, cx)
        end
        find_bin(state, cx, function()
            if state.bin ~= nil then
                reload(state, cx)
            else
                cx:render()
            end
        end)
    end
end

tern.block.define("dashboard", {
    font = "sans",
    init = function(cx, args, saved): State
        local start = args[1]
        if start == nil or start == "" then
            start = cx.cwd or ""
        end

        local saved_root: string? = nil
        local saved_tab: Tab = "changes"
        local expanded: string? = nil
        if type(saved) == "table" then
            if type(saved.root) == "string" and saved.root ~= "" then
                saved_root = saved.root
            end
            if saved.tab == "specs" then
                saved_tab = "specs"
            end
            if type(saved.expanded) == "string" then
                expanded = saved.expanded
            end
        end

        local state: State = {
            root = saved_root or root.find_root(start, tern.fs.exists),
            home = tern.getenv("HOME"),
            start = start,
            tab = saved_tab,
            expanded = expanded,
            cursor = 1,
            rows = {},
            specs = {},
            touched = {},
            bin_tried = {},
            signature = "",
            flash_until = 0,
            stopped = false,
        }
        if state.root ~= nil then
            schedule(state, cx)
            find_bin(state, cx, function()
                if state.bin ~= nil then
                    reload(state, cx)
                else
                    cx:render()
                end
            end)
        end
        return state
    end,
    save = function(state: State)
        return { root = state.root, tab = state.tab, expanded = state.expanded }
    end,
    title = function(_state: State): string
        return "Conspectus"
    end,
    view = function(state: State, _cx): BlockView
        local rendered = dashboard_view.build(state, tern.ui, os.time())
        return { main = rendered.main, dock = rendered.dock }
    end,
    event = function(state: State, ev, cx)
        if ev.ev == "action" and ev.act ~= nil then
            if ev.act == dashboard_view.open_separate_label and type(ev.item) == "string" then
                run_action(state, "open_file_beside", ev.item, cx)
            else
                run_action(state, ev.act, ev.value, cx)
            end
        elseif ev.ev == "select" and type(ev.item) == "string" then
            run_action(state, "open_file", ev.item, cx)
        end
    end,
    key = function(state: State, key, cx): boolean
        local name = key.name
        if name == "tab" then
            state.tab = if state.tab == "changes" then "specs" else "changes"
            state.cursor = 1
            cx:render()
            return true
        elseif name == "r" then
            run_action(state, "refresh", nil, cx)
            return true
        elseif name == "j" or name == "down" then
            local actions = row_actions(state)
            if state.cursor < #actions then
                state.cursor += 1
                cx:render()
                return true
            end
            return false
        elseif name == "k" or name == "up" then
            if state.cursor > 1 then
                state.cursor -= 1
                cx:render()
                return true
            end
            return false
        elseif name == "enter" then
            local actions = row_actions(state)
            local action = actions[state.cursor]
            if action == nil then
                return false
            end
            local act, value = string.match(action, "^([^=]+)=(.*)$")
            if act == nil then
                return false
            end
            run_action(state, act, value, cx)
            return true
        end
        return false
    end,
    unmount = unmount,
})
