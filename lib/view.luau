--!strict
-- Builds the Conspectus panel from dashboard state and the Tern UI builders.

local cli = require("./cli")
local format = require("./format")
local tasks = require("./tasks")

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
    error: { command: string, status: number, message: string }?,
    last_ok: number?,
    flash_until: number,
}

type Ui = {
    span: (text: string, style: string?) -> Span,
    text: (spans: Spans) -> Node,
    row: (children: { Node }) -> Node,
    col: (children: { Node }) -> Node,
    badge: (text: string, tone: string) -> Node,
    button: (text: string?, props: ButtonProps?) -> Node,
    stats: (items: { StatItem }) -> Node,
    progress: (value: number?, label: Spans) -> Node,
    card: (head: Spans, children: { Node }, props: CardProps?) -> Node,
    rule: (label: Spans) -> Node,
    code: (text: string, lang: string?, start: number?) -> Node,
    table: (cols: { Col }, rows: { { Cell } | TableRow }, opts: TableOpts?) -> Node,
}

local view = {}
view.open_separate_label = "Open in separate pane"

local function with_key(node: Node, key: string): Node
    local props: { [string]: any } = if node.p ~= nil then table.clone(node.p) else {}
    props.key = key
    return { k = node.k, p = props, c = node.c }
end

local function toned_progress(ui: Ui, value: number?, label: Spans, tone: string): Node
    local node = ui.progress(value, label)
    local props: { [string]: any } = if node.p ~= nil then table.clone(node.p) else {}
    props.tone = tone
    return { k = node.k, p = props, c = node.c }
end

local function artifact_badge(ui: Ui, artifact: string, status: string, dimmed: boolean): Node
    local tone = if dimmed
        then "muted"
        elseif status == "done" then "success"
        elseif status == "ready" then "neutral"
        else "muted"
    local icon = if status == "done" then "✓" elseif status == "ready" then "○" else "🔒"
    return ui.badge(icon .. " " .. artifact .. " " .. status, tone)
end

local function change_card(state: State, ui: Ui, row: ChangeRow, now: number, cursor: number): Node
    local statuses: { [string]: string } = {}
    for _, artifact in row.artifacts do
        statuses[artifact.id] = artifact.status
    end

    local all_done = row.tasks.total > 0 and row.tasks.done == row.tasks.total
    local dimmed = state.error ~= nil
    local progress: Node
    if row.tasks.total == 0 then
        progress = ui.text(ui.span("No tasks yet", "muted"))
    else
        local progress_tone = if dimmed then "muted" elseif all_done then "success" else "info"
        progress = toned_progress(
            ui,
            row.tasks.done / row.tasks.total,
            ui.span(tostring(row.tasks.done) .. "/" .. tostring(row.tasks.total), if dimmed then "muted" else nil),
            progress_tone
        )
    end

    local badges = {}
    for _, artifact in { "proposal", "specs", "design", "tasks" } do
        table.insert(badges, artifact_badge(ui, artifact, statuses[artifact] or "blocked", dimmed))
    end
    if all_done then
        table.insert(badges, ui.badge("ready to archive", if dimmed then "muted" else "success"))
    end

    local is_cursor = cursor == state.cursor
    local title: Spans = if is_cursor
        then { ui.span("▸ ", "info"), ui.span(row.change.name, "strong") } :: { Span | string }
        else { ui.span(row.change.name, "strong") } :: { Span | string }
    local meta: Spans = ui.span(format.age(row.change.last_modified, now), "muted")
    local props: CardProps = {
        meta = meta,
        key = "change-" .. row.change.name,
        actions = { click = "pick=" .. row.change.name },
        tone = if is_cursor or state.expanded == row.change.name
            then "info"
            elseif state.error ~= nil then "muted"
            elseif all_done then "success"
            else nil,
    }

    return ui.card(title, {
        progress,
        ui.row(badges),
    }, props)
end

local function change_details(state: State, ui: Ui, row: ChangeRow, cursor: number): { Node }
    local nodes: { Node } = {}
    if row.tasks.next ~= nil then
        table.insert(
            nodes,
            ui.card(ui.span("Next", "strong"), {
                ui.text(ui.span(row.tasks.next, "muted")),
            }, { tone = "info" })
        )
    end

    local dimmed = state.error ~= nil
    for _, group in row.tasks.groups do
        local ratio = if group.total == 0 then 0 else group.done / group.total
        local group_done = group.total > 0 and group.done == group.total
        local group_tone = if dimmed then "muted" elseif group_done then "success" else "info"
        table.insert(
            nodes,
            ui.row({
                ui.text(ui.span(group.title)),
                toned_progress(ui, ratio, tostring(group.done) .. "/" .. tostring(group.total), group_tone),
            })
        )
    end

    table.insert(nodes, ui.rule(ui.span("Files", "muted")))
    local root = state.root or state.start
    local file_cols: { Col } = {
        { id = "file", head = "File", grow = 1, truncate = "middle" },
        { id = "state", head = "", align = "end" },
    }
    local file_rows: { { Cell } | TableRow } = {}
    local selected_path: string? = nil
    for index, file in row.files do
        local path = root .. "/openspec/changes/" .. row.change.name .. "/" .. file
        local action_index = cursor + index
        local opened = state.open_path == path
        local is_file_cursor = action_index == state.cursor
        if is_file_cursor then
            selected_path = path
        elseif selected_path == nil and opened then
            selected_path = path
        end
        local file_cell: Cell = if is_file_cursor then { ui.span("▸ ", "info"), file } else file
        local state_cell: Cell = if opened then { badge = { text = "open", tone = "info" } } else ""
        local cells: { Cell } = { file_cell, state_cell }
        local row_entry: TableRow = {
            id = path,
            cells = cells,
            menu = { view.open_separate_label },
        }
        table.insert(file_rows, row_entry)
    end
    if #file_rows > 0 then
        table.insert(
            nodes,
            with_key(
                ui.table(file_cols, file_rows, { selectable = true, selected = selected_path }),
                "files-" .. row.change.name
            )
        )
    end
    return nodes
end

local function no_root_state(state: State, ui: Ui): Node
    return ui.card(ui.span("No openspec/ folder", "strong"), {
        ui.text(
            ui.span(
                "Searched from "
                    .. format.short_path(state.start, state.home)
                    .. " up to the filesystem root. To start, run this command in the project root.",
                "muted"
            )
        ),
        ui.code("openspec init", "sh"),
        ui.button("Retry", {
            key = "retry",
            actions = { click = "retry" },
        }),
    }, { tone = "muted" })
end

local function error_card(state: State, ui: Ui): Node?
    local error = state.error
    if error == nil then
        return nil
    end

    local heading = if state.bin == nil then "Can't find openspec" else "OpenSpec command failed"
    local children: { Node } = {
        ui.text(ui.span(error.command .. " · exit " .. tostring(error.status), "muted")),
        ui.text(ui.span(error.message, "muted")),
    }
    if state.last_ok ~= nil then
        table.insert(children, ui.text(ui.span("Last good data · " .. os.date("%H:%M", state.last_ok), "muted")))
    end
    return ui.card(ui.span(heading, "warning"), children, { tone = "warning" })
end

local function no_changes(ui: Ui, spec_count: number): Node
    return ui.card(ui.span("No open changes", "strong"), {
        ui.text(
            ui.span(
                "All changes are archived. The " .. tostring(spec_count) .. " current specs are in the Specs tab.",
                "muted"
            )
        ),
        ui.text(ui.span("To propose a new change, run one of these commands:", "muted")),
        ui.row({
            ui.code("/opsx:propose", "sh"),
            ui.code("openspec new change <name>", "sh"),
        }),
    }, { tone = "success" })
end

local function spec_rows(state: State, ui: Ui): { Node }
    local cols: { Col } = {
        { id = "spec", head = "Spec", grow = 1 },
        { id = "requirements", head = "Requirements" },
        { id = "changes", head = "", align = "end" },
    }
    local rows: { { Cell } | TableRow } = {}
    local selected_path: string? = nil
    local root = state.root or state.start
    for index, spec in state.specs do
        local path = root .. "/openspec/specs/" .. spec.id .. "/spec.md"
        local is_spec_cursor = index == state.cursor
        local opened = state.open_path == path
        if is_spec_cursor then
            selected_path = path
        elseif selected_path == nil and opened then
            selected_path = path
        end
        local spec_cell: Cell = if is_spec_cursor
            then { ui.span("▸ ", "info"), spec.id }
            elseif state.error ~= nil then ui.span(spec.id, "muted")
            else spec.id
        local req_text = tostring(spec.requirements)
            .. (if spec.requirements == 1 then " requirement" else " requirements")
        local touched = state.touched[spec.id] or 0
        local touched_cell: Cell = if touched > 0
            then {
                badge = {
                    text = tostring(touched) .. (if touched == 1 then " open change" else " open changes"),
                    tone = "warning",
                },
            }
            else ""
        local cells: { Cell } = { spec_cell, req_text, touched_cell }
        local row_entry: TableRow = {
            id = path,
            cells = cells,
            menu = { view.open_separate_label },
        }
        table.insert(rows, row_entry)
    end
    if #rows == 0 then
        return {}
    end
    return { with_key(ui.table(cols, rows, { selectable = true, selected = selected_path }), "specs-list") }
end

function view.build(state: State, ui: Ui, now: number): { main: Node, dock: Node? }
    local open_changes = #state.rows
    local completed_tasks = 0
    local total_tasks = 0
    local ready_to_archive = 0
    for _, row in state.rows do
        completed_tasks += row.tasks.done
        total_tasks += row.tasks.total
        if row.tasks.total > 0 and row.tasks.done == row.tasks.total then
            ready_to_archive += 1
        end
    end

    local live_text = if now < state.flash_until then "updated now" else "live"
    local root_path = state.root or state.start
    local header = ui.row({
        ui.text({
            ui.span("OpenSpec", "strong"),
            " ",
            ui.span(format.short_path(root_path, state.home), "muted"),
        }),
        ui.badge(live_text, "success"),
        ui.button("", {
            icon = "refresh",
            title = "Refresh",
            key = "refresh",
            actions = { click = "refresh" },
        }),
    })

    local tabs = ui.row({
        ui.button("Changes " .. tostring(open_changes), {
            key = "tab-changes",
            on = state.tab == "changes",
            actions = { click = "tab=changes" },
        }),
        ui.button("Specs " .. tostring(#state.specs), {
            key = "tab-specs",
            on = state.tab == "specs",
            actions = { click = "tab=specs" },
        }),
    })

    local percentage = format.percent(completed_tasks, total_tasks)
    local ratio = if total_tasks == 0 then 0 else completed_tasks / total_tasks
    local summary = ui.stats({
        { label = "open changes", value = tostring(open_changes), tone = if state.error ~= nil then "muted" else nil },
        {
            label = "tasks done",
            value = tostring(completed_tasks) .. "/" .. tostring(total_tasks),
            tone = if state.error ~= nil then "muted" else nil,
        },
        {
            label = "ready to archive",
            value = tostring(ready_to_archive),
            tone = if state.error ~= nil then "muted" else "success",
        },
    })

    local content: { Node } = {}
    local error_node = error_card(state, ui)
    if error_node ~= nil then
        table.insert(content, error_node)
    end

    local sections: { Node } = {}
    if state.root == nil then
        table.insert(sections, no_root_state(state, ui))
    else
        if state.tab == "changes" then
            table.insert(sections, tabs)
            table.insert(sections, summary)
            local summary_tone = if state.error ~= nil
                then "muted"
                elseif total_tasks > 0 and completed_tasks == total_tasks then "success"
                else "info"
            table.insert(sections, toned_progress(ui, ratio, tostring(percentage) .. "%", summary_tone))
            if open_changes == 0 then
                table.insert(sections, no_changes(ui, #state.specs))
            else
                local cursor = 0
                for _, row in state.rows do
                    cursor += 1
                    table.insert(sections, change_card(state, ui, row, now, cursor))
                    if state.expanded == row.change.name then
                        local detail_nodes = change_details(state, ui, row, cursor)
                        for _, node in detail_nodes do
                            table.insert(sections, node)
                        end
                        cursor += #row.files
                    end
                end
            end
        else
            table.insert(sections, tabs)
            table.insert(
                sections,
                ui.text(
                    ui.span("Current specs in openspec/specs/. A badge marks specs that open changes touch.", "muted")
                )
            )
            for _, node in spec_rows(state, ui) do
                table.insert(sections, node)
            end
        end
    end

    local footer_spans: { Span | string } = {
        ui.span("j k", "key"),
        " move · ",
        ui.span("⏎", "key"),
        " open · ",
        ui.span("tab", "key"),
        " tab · ",
        ui.span("r", "key"),
        " refresh",
    }
    return {
        main = ui.col({ header, ui.col(content), ui.col(sections) }),
        dock = ui.col({ ui.text(footer_spans) }),
    }
end

return view
