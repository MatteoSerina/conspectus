--!strict

local state_types = require("./lib/state")
local cli = require("./lib/cli")
local files = require("./lib/files")
local mapcli = require("./lib/mapcli")
local mapmodel = require("./lib/mapmodel")
local signals = require("./lib/signals")
local nav = require("./lib/nav")
local watch = require("./lib/watch")
local link = require("./lib/link")
local view = require("./lib/view")
local bin = require("./lib/bin")
local concurrency = require("./lib/concurrency")
local root = require("./lib/root")
local format = require("./lib/format")
local tasks = require("./lib/tasks")
local layout = require("./lib/layout")

type State = state_types.State

-- tern.fs wrapped as the Fs type of lib/files.luau: read returns nil instead of raising, and reads at most 256 KB.
local fs: files.Fs = {
    exists = tern.fs.exists,
    list = tern.fs.list,
    read = function(path: string): string?
        local ok, text = pcall(tern.fs.read, path, 262144)
        return if ok then text else nil
    end,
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

    -- Captures the OpenSpec version from `--version` stdout and compares it
    -- against the supported minimum. Stores the result in state for the panel.
    local function record_version(stdout: string)
        state.openspec_version_raw = stdout
        local parsed = cli.version_parse(stdout)
        state.openspec_version = parsed
        if parsed ~= nil then
            state.openspec_too_old = not cli.version_ge(parsed, cli.open_spec_warning_threshold())
        else
            state.openspec_too_old = false
        end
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
                            record_version(result.stdout)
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
                                record_version(version_result.stdout)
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
                record_version(result.stdout)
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

local function build_rows(
    root_path: string,
    changes: { cli.Change },
    old_rows: { [string]: state_types.ChangeRow }
): ({ state_types.ChangeRow }, { number })
    local rows: { state_types.ChangeRow } = {}
    local changed: { number } = {}

    for _, change in changes do
        local change_files = files.change_files(root_path, change.name, fs)
        local task_text, task_info = read_tasks(root_path, change.name)
        local previous = old_rows[change.name]
        local is_changed = previous == nil
            or not same_paths(previous.files, change_files)
            or previous.tasks_text ~= task_text
        local artifacts = if previous ~= nil and not is_changed then previous.artifacts else {}
        local row: state_types.ChangeRow = {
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

    local function run_command(argv: { string }, on_success: (string, string) -> (), on_fail: (() -> ())?)
        local command = table.concat(argv, " ")
        local function failed(status: number, message: string)
            fail(command, status, message)
            if on_fail then
                on_fail()
            end
        end
        local ok, spawn_error = pcall(function()
            tern.process.run(argv, { cwd = root_path, timeout_ms = 10000 }, function(result)
                if result.timed_out or result.status ~= 0 then
                    local message = if result.timed_out then "Command timed out." else result.stderr
                    if message == "" then
                        message = "OpenSpec command failed."
                    end
                    failed(result.status, message)
                    return
                end
                on_success(result.stdout, command)
            end)
        end)
        if not ok then
            failed(-1, tostring(spawn_error))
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

                local old_rows: { [string]: state_types.ChangeRow } = {}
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

                local function run_status()
                    -- A4: every status call runs at once; the panel is ready when all are done.
                    local function ready()
                        state.rows = rows
                        state.specs = specs
                        state.last_ok = os.time()
                        state.error = nil
                        state.flash_until = os.time() + 2
                        cx:render()
                    end
                    local pending = #changed
                    if pending == 0 then
                        ready()
                        return
                    end
                    local failed_call = false
                    local function one(ok: boolean)
                        if not ok then
                            failed_call = true
                        end
                        pending -= 1
                        if pending == 0 and not failed_call then
                            ready()
                        end
                    end
                    for _, row_index in changed do
                        local row = rows[row_index]
                        local status_argv = cli.status_argv(executable, row.change.name)
                        run_command(status_argv, function(status_stdout, status_command)
                            local status_data = decode_response(status_stdout, status_command)
                            if status_data == nil then
                                one(false)
                                return
                            end
                            local status_decoded, artifacts = pcall(cli.decode_status, status_data)
                            if not status_decoded then
                                fail(status_command, 0, tostring(artifacts))
                                one(false)
                                return
                            end
                            row.artifacts = artifacts
                            one(true)
                        end, function()
                            one(false)
                        end)
                    end
                end

                run_status()
            end)
        end)
    end

    load_changes()
end

local function schedule(state: State, cx: BlockCx)
    tern.timer(3000, function()
        if state.stopped then
            return
        end
        local fp = watch.fingerprint(state.root :: string, fs)
        -- After specs are loaded (asynchronously, e.g. from CLI), trigger a reload
        -- to update the UI. We detect this by tracking the schedule tick count:
        -- on the first tick after init, if specs are loaded, trigger reload.
        -- Subsequent ticks use fingerprint check.
        local needs_reload = fp ~= state.fingerprint
        if not needs_reload then
            if state._schedule_tick == nil then
                -- First tick after panel init: trigger reload if specs are loaded
                needs_reload = #state.specs > 0
            end
        end
        if needs_reload then
            reload(state, cx)
        end
        -- Track the schedule tick index
        state._schedule_tick = (state._schedule_tick or 0) + 1
        schedule(state, cx)
    end)
end

local function unmount(state: State, _cx: BlockCx)
    state.stopped = true
end

-- Declaration of after_reload (defined below)
local after_reload: (state: State, cx: BlockCx) -> ()

-- Runs `argv` in the project root and decodes stdout as JSON.
-- Success: stdout is JSON and (exit status 0, or the JSON has `items`: `validate` exits with 1 on an
-- invalid change and still prints its report). Then done(data, nil).
-- Failure: done(nil, message), where message is cli.error_message(data) when the JSON has one,
-- else "<args after the executable> · exit <status>".
local function run_json(state: State, argv: { string }, done: (data: any, err: string?) -> ())
    local ok, err = pcall(function()
        tern.process.run(argv, { cwd = state.root, timeout_ms = 10000 }, function(result: any)
            local decoded, data = pcall(tern.json.decode, result.stdout)
            if
                decoded
                and type(data) == "table"
                and not result.timed_out
                and (result.status == 0 or data.items ~= nil)
            then
                done(data, nil)
                return
            end
            local message = if decoded and type(data) == "table" then cli.error_message(data) else nil
            done(nil, message or (table.concat(argv, " ", 2) .. " · exit " .. tostring(result.status)))
        end)
    end)
    if not ok then
        done(nil, tostring(err))
    end
end

-- Loads the current requirements of `ids` into state.spec_cache, up to 3 CLI calls at a time (A4),
-- skipping ids already cached. Also reads the raw spec text for line numbers. done(err) with the
-- first error, or done(nil), exactly once.
local function load_specs(state: State, ids: { string }, done: (err: string?) -> ())
    local uncached: { string } = {}
    for _, id in ids do
        if not state.spec_cache[id] then
            table.insert(uncached, id)
        end
    end
    local generation = state.generation
    concurrency.pool(uncached, 3, function(id: string, wdone: (err: string?) -> ())
        run_json(state, mapcli.show_spec_argv(state.bin :: string, id), function(data, err)
            -- A stale result is dropped, but the pool must still finish: report success without writing.
            if state.stopped or generation ~= state.generation then
                wdone(nil)
                return
            end
            if err then
                wdone(err)
                return
            end
            state.spec_cache[id] = mapcli.decode_spec(data)
            -- Also read the raw spec text for line numbers
            local spec_path = (state.root :: string) .. "/openspec/specs/" .. id .. "/spec.md"
            state.spec_text_cache[id] = fs.read(spec_path) or ""
            wdone(nil)
        end)
    end, done)
end

-- Reads a file under the root; "" when it is missing or larger than 256 KB.
local function read_rel(state: State, rel: string): string
    return fs.read((state.root :: string) .. "/" .. rel) or ""
end

-- Builds state.analysis[name] for one change, then calls done(). A4: `show` and `validate` run together.
local function analyze(state: State, cx: BlockCx, name: string, done: () -> ())
    local generation = state.generation
    local function finish(a: state_types.Analysis)
        if state.stopped or generation ~= state.generation then
            return
        end
        state.analysis[name] = a
        cx:render()
        done()
    end
    local function fail(err: string)
        finish({ error = err, has_specs = false, sections = {}, signals = {} })
    end
    local deltas: any = {}
    local issues: any = {}
    local first_err: string? = nil
    local pending = 2
    local function got(data: any, err: string?, which: string)
        if state.stopped or generation ~= state.generation then
            return
        end
        if err then
            first_err = first_err or err
        elseif which == "deltas" then
            deltas = mapcli.decode_deltas(data)
        else
            issues = mapcli.decode_issues(data)
        end
        pending -= 1
        if pending > 0 then
            return
        end
        if first_err then
            return fail(first_err)
        end
        local known: { [string]: boolean } = {}
        for _, s in state.specs do
            known[s.id] = true
        end
        local wanted: { string } = {}
        for _, d in deltas do
            if known[d.capability] and table.find(wanted, d.capability) == nil then
                table.insert(wanted, d.capability)
            end
        end
        load_specs(state, wanted, function(lerr)
            if lerr then
                return fail(lerr)
            end
            local current: { [string]: { mapcli.Requirement } } = {}
            for _, id in wanted do
                current[id] = state.spec_cache[id]
            end
            local texts: { [string]: string } = {}
            local delta_texts: { [string]: string } = {}
            local others: { string } = {}
            local has_specs = false
            for _, row in state.rows do
                local cname = row.change.name
                if cname ~= name then
                    table.insert(others, cname)
                end
                for _, rel in row.files do
                    local path = "openspec/changes/" .. cname .. "/" .. rel
                    texts[path] = read_rel(state, path)
                    if cname == name and string.sub(rel, 1, 6) == "specs/" then
                        has_specs = true
                        local cap = string.match(rel, "^specs/([^/]+)/spec%.md$")
                        if cap then
                            delta_texts[cap] = texts[path]
                        end
                    end
                end
            end
            table.sort(others)
            local sigs = signals.compute({
                change = name,
                has_specs = has_specs,
                deltas = deltas,
                current = current,
                known = known,
                issues = issues,
                texts = texts,
                others = others,
            })
            local per_cap: { [string]: number } = {}
            for _, s in sigs do
                if s.capability then
                    per_cap[s.capability] = (per_cap[s.capability] or 0) + 1
                end
            end
            local sections = mapmodel.order(mapmodel.sections(deltas, current, delta_texts), per_cap)
            if state.folded[name] == nil then
                local folded: { [string]: boolean } = {}
                if mapmodel.starts_folded(#sections) then
                    for _, s in sections do
                        folded[s.capability] = true
                    end
                end
                state.folded[name] = folded
            end
            finish({ error = nil, has_specs = has_specs, sections = sections, signals = sigs })
        end)
    end
    run_json(state, mapcli.show_change_argv(state.bin :: string, name), function(data, err)
        got(data, err, "deltas")
    end)
    run_json(state, mapcli.validate_argv(state.bin :: string, name), function(data, err)
        got(data, err, "issues")
    end)
end

-- Analyzes every open change at once (A4), so the rail entries fill up together.
local function analyze_all(state: State, cx: BlockCx)
    if state.busy then
        return
    end
    state.busy = true
    local generation = state.generation
    local remaining = #state.rows
    if remaining == 0 then
        state.busy = false
        return
    end
    for _, row in state.rows do
        analyze(state, cx, row.change.name, function()
            if state.stopped or generation ~= state.generation then
                return
            end
            remaining -= 1
            if remaining == 0 then
                state.busy = false
            end
        end)
    end
end

-- Loads the capability shown in the today view.
local function load_capability(state: State, cx: BlockCx, id: string)
    state.capability = id
    load_specs(state, { id }, function(_err)
        cx:render()
    end)
end

-- Called at the end of every successful reload (D20): drops the caches and analyzes again.
after_reload = function(state: State, cx: BlockCx)
    state.generation += 1
    state.busy = false
    state.spec_cache = {}
    state.spec_text_cache = {}
    state.analysis = {}
    if state.restore then
        for i, row in state.rows do
            if row.change.name == state.restore then
                state.nav.rail = i + 1
            end
        end
        state.restore = nil
    end
    state.nav = nav.clamp(state.nav, { rail = #state.rows + 1, items = #view.model(state).items, signals = 0 })
    if state.capability then
        load_capability(state, cx, state.capability)
    end
    analyze_all(state, cx)
end

local function open_at(state: State, cx: BlockCx, path: string, line: number?)
    state.open_path = path
    cx:open(link.url(path, line))
end

local function open_artifact(state: State, cx: BlockCx, id: string)
    local row = state.rows[state.nav.rail - 1]
    if row == nil then
        return
    end
    open_at(state, cx, (state.root :: string) .. "/openspec/changes/" .. row.change.name .. "/" .. id .. ".md", nil)
end

-- Runs the item under the cursor: a tile opens its capability, a section folds or unfolds,
-- a card or a signal opens its file at its line.
local function activate(state: State, cx: BlockCx)
    local m = view.model(state)
    local item = m.items[state.nav.item]
    if item == nil then
        return
    end
    if item.kind == "tile" then
        load_capability(state, cx, item.id)
    elseif item.kind == "section" then
        local folded = state.folded[m.change :: string]
        folded[item.id] = not folded[item.id]
    elseif item.path then
        if m.mode == "today" then
            state.rail_collapsed = true
        end
        open_at(state, cx, item.path, item.line)
    end
end

local function counts(state: State, cx: BlockCx): nav.Counts
    local m = view.model(state)
    -- A1: the tile region is the head of the item list; the row width comes from the real ids,
    -- because the tiles are content-sized (A2).
    local tiles = if m.mode == "today" then #m.tiles else 0
    return {
        rail = #state.rows + 1,
        items = #m.items,
        signals = #m.signals,
        tiles = tiles,
        columns = layout.flex_columns(m.tiles, cx.cols),
    }
end

local function run_effect(state: State, cx: BlockCx, effect: string?)
    if effect == "rail" then
        local row = state.rows[state.nav.rail - 1]
        if row and state.analysis[row.change.name] == nil then
            analyze_all(state, cx)
        end
    elseif effect == "activate" then
        activate(state, cx)
    elseif effect == "proposal" or effect == "design" or effect == "tasks" then
        open_artifact(state, cx, effect)
    elseif effect == "refresh" then
        reload(state, cx)
    end
end

local function on_key(state: State, key: any, cx: BlockCx): boolean?
    local r = nav.key(state.nav, { name = key.name, text = key.text }, counts(state, cx))
    state.nav = r.nav
    run_effect(state, cx, r.effect)
    if r.effect == "filter" or r.effect == "rail" then
        state.nav = nav.clamp(state.nav, counts(state, cx))
    end
    return r.changed or r.effect == "activate"
end

local function retry(state: State, cx: BlockCx)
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
        state.fingerprint = watch.fingerprint(state.root, fs)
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

local function on_event(state: State, ev: any, cx: BlockCx)
    if ev.ev ~= "action" then
        return
    end
    local value = tostring(ev.value or "")
    if ev.act == "retry" then
        retry(state, cx)
    elseif ev.act == "rail" then
        if tonumber(value) == 1 then
            state.rail_collapsed = false
        end
        state.nav.rail = tonumber(value) or 1
        state.nav.item = 1
        state.nav.area = "rail"
        state.nav = nav.clamp(state.nav, counts(state, cx))
        run_effect(state, cx, "rail")
    elseif ev.act == "rail_toggle" then
        state.rail_collapsed = not state.rail_collapsed
    elseif ev.act == "item" then
        state.nav.area = "map"
        state.nav.item = tonumber(value) or 1
        activate(state, cx)
    elseif ev.act == "art" then
        open_artifact(state, cx, value)
    elseif ev.act == "filter_start" then
        state.nav.typing = true
    elseif ev.act == "refresh" then
        run_effect(state, cx, "refresh")
    end
    cx:render()
end

tern.block.define("dashboard", {
    font = "sans",
    init = function(cx: BlockCx, args: { string }, saved: any): State
        local start = args[1]
        if start == nil or start == "" then
            start = cx.cwd or ""
        end

        local saved_root: string? = nil
        local saved_capability: string? = nil
        local saved_change: string? = nil
        local saved_rail_collapsed: boolean = false
        if type(saved) == "table" then
            if type(saved.root) == "string" and saved.root ~= "" then
                saved_root = saved.root
            end
            if type(saved.capability) == "string" then
                saved_capability = saved.capability
            end
            if type(saved.change) == "string" then
                saved_change = saved.change
            end
            if type(saved.rail_collapsed) == "boolean" then
                saved_rail_collapsed = saved.rail_collapsed
            end
        end

        local state: State = {
            root = saved_root or root.find_root(start, tern.fs.exists),
            start = start,
            rows = {},
            specs = {},
            open_path = nil,
            bin_tried = {},
            error = nil,
            last_ok = nil,
            flash_until = 0,
            stopped = false,
            nav = nav.new(),
            fingerprint = "",
            capability = saved_capability,
            rail_collapsed = saved_rail_collapsed,
            spec_cache = {},
            spec_text_cache = {},
            analysis = {},
            folded = {},
            busy = false,
            generation = 0,
            _schedule_tick = nil,
            restore = saved_change,
            openspec_version = nil,
            openspec_version_raw = nil,
            openspec_too_old = false,
            tern_version = nil,
            tern_version_raw = nil,
        }
        -- Best-effort Tern version detection: run `tern --version` asynchronously.
        -- The callback updates state; the next render picks it up.
        local ok = pcall(function()
            tern.process.run({ "tern", "--version" }, function(result)
                if result.status == 0 then
                    state.tern_version_raw = result.stdout
                    local parsed = cli.version_parse(result.stdout)
                    state.tern_version = parsed
                end
            end)
        end)
        if not ok then
            state.tern_version = nil
            state.tern_version_raw = nil
        end
        if state.root ~= nil then
            state.fingerprint = watch.fingerprint(state.root, fs)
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
        local row = state.rows[state.nav.rail - 1]
        return {
            root = state.root,
            change = if row then row.change.name else nil,
            capability = state.capability,
            rail_collapsed = state.rail_collapsed,
        }
    end,
    title = function(_state: State): string
        return "Conspectus"
    end,
    view = function(state: State, cx: BlockCx)
        return { main = view.build(state, tern.ui, os.time(), cx.cols).main }
    end,
    event = on_event,
    key = on_key,
    unmount = unmount,
})

return { activate = activate }
