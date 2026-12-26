--!strict
-- Builds the Conspectus panel from dashboard state and the Tern UI builders.
-- Rewritten for the product map. Design: D24.

local state_types = require("./state")
local format = require("./format")
local mapmodel = require("./mapmodel")
local signals = require("./signals")
local textdiff = require("./textdiff")
local items = require("./items")
local layout = require("./layout")
local cli = require("./cli")

type State = state_types.State

-- The part of tern.ui this module uses. host.luau passes tern.ui itself.
export type UI = {
    el: (tag: string, props: { [string]: any }?, children: { any }?) -> any,
    md: (text: string) -> any,
    progress: (value: number?, label: string) -> any,
    col: (children: { any }) -> any,
}

export type Model = {
    mode: string, -- "today" | "change"
    change: string?, -- selected change name in "change" mode
    tiles: { string }, -- today: filtered capability ids
    cards: { mapmodel.Card }, -- today: cards of state.capability
    sections: { mapmodel.Section }, -- change: filtered sections
    signals: { signals.Signal }, -- change: all signals
    items: { items.Item },
}

local view = {}

local function plural(n: number, one: string, many: string): string
    return tostring(n) .. " " .. (if n == 1 then one else many)
end

-- Derived data for the current selection. host.luau uses `items` for the keyboard and for clicks.
function view.model(state: State): Model
    local filter = state.nav.filter
    local root = state.root or ""
    if state.nav.rail > 1 and state.rows[state.nav.rail - 1] then
        local name = state.rows[state.nav.rail - 1].change.name
        local a = state.analysis[name]
        local sections = if a then items.filter_sections(a.sections, filter) else {}
        local sigs = if a then a.signals else {}
        return {
            mode = "change",
            change = name,
            tiles = {},
            cards = {},
            sections = sections,
            signals = sigs,
            items = items.change(name, sigs, sections, state.folded[name] or {}, root),
        }
    end
    local ids: { string } = {}
    for _, s in state.specs do
        table.insert(ids, s.id)
    end
    local tiles = items.filter_tiles(ids, filter)
    local cards: { any } = {}
    local cap = state.capability
    if cap and state.spec_cache[cap] then
        cards = mapmodel.today_cards(state.spec_cache[cap], state.spec_text_cache[cap])
    end
    return {
        mode = "today",
        change = nil,
        tiles = tiles,
        cards = cards,
        sections = {},
        signals = {},
        items = items.today(tiles, cap, cards, root),
    }
end

local OP_TEXT: { [string]: string } = { ADDED = "+", MODIFIED = "~", REMOVED = "−", RENAMED = "↷" }
local OP_CLASS: { [string]: string } = { ADDED = "add", MODIFIED = "mod", REMOVED = "rem", RENAMED = "ren" }

local function op(ui: UI, kind: string, n: number?): any
    local text = OP_TEXT[kind] .. (if n then tostring(n) else "")
    return ui.el("span", { class = "cs-op cs-op-" .. OP_CLASS[kind], text = text })
end

local function counts_ops(ui: UI, c: mapmodel.Counts): { any }
    local parts: { any } = {}
    if c.added > 0 then
        table.insert(parts, op(ui, "ADDED", c.added))
    end
    if c.modified > 0 then
        table.insert(parts, op(ui, "MODIFIED", c.modified))
    end
    if c.removed > 0 then
        table.insert(parts, op(ui, "REMOVED", c.removed))
    end
    if c.renamed > 0 then
        table.insert(parts, op(ui, "RENAMED", c.renamed))
    end
    return parts
end

local function pill(ui: UI, kind: string, text: string): any
    return ui.el("span", { class = "cs-pill cs-pill-" .. kind, text = text })
end

local function kbd(ui: UI, k: string): any
    return ui.el("span", { class = "cs-kbd", text = k })
end

local function signal_pills(ui: UI, sigs: { signals.Signal }): { any }
    local result: { any } = {}
    for _, s in sigs do
        table.insert(result, pill(ui, s.level, s.level))
    end
    return result
end

local function hover(ui: UI, card: mapmodel.Card): any
    local parts = { "**" .. card.name .. "**", "", card.text, "" }
    for _, s in card.scenarios do
        table.insert(parts, "**Scenario: " .. s.name .. "**")
        table.insert(parts, s.text)
        table.insert(parts, "")
    end
    return ui.md(table.concat(parts, "\n"))
end

local function card_node(ui: UI, card: mapmodel.Card, index: number, selected: boolean, sigs: { signals.Signal }): any
    local cls = "cs-card"
    if OP_CLASS[card.op] then
        cls ..= " cs-card-" .. OP_CLASS[card.op]
    end
    if card.missing then
        cls ..= " cs-card-missing"
    end
    if selected then
        cls ..= " cs-cur"
    end
    local head: { any } = {}
    if OP_TEXT[card.op] then
        table.insert(head, op(ui, card.op, nil))
    end
    table.insert(
        head,
        ui.el("span", {
            class = "cs-card-name" .. (if card.op == "REMOVED" then " cs-struck" else ""),
            text = card.name,
        })
    )
    local children: { any } = { ui.el("div", { class = "cs-row" }, head) }
    local labels: { any } = {}
    for _, s in sigs do
        table.insert(labels, pill(ui, s.level, s.label))
    end
    if #labels > 0 then
        table.insert(children, ui.el("div", { class = "cs-labels" }, labels))
    end
    if card.op == "RENAMED" and card.from then
        table.insert(children, ui.el("span", { class = "cs-muted", text = "renamed from " .. card.from }))
    end
    if card.old_text then
        local spans: { any } = {}
        for i, p in textdiff.words(card.old_text, card.text) do
            local c = if p.kind == "del" then "cs-del" elseif p.kind == "ins" then "cs-ins" else nil
            table.insert(spans, ui.el("span", { class = c, text = (if i > 1 then " " else "") .. p.text }))
        end
        table.insert(children, ui.el("div", { class = "cs-card-text" }, spans))
    else
        table.insert(children, ui.el("div", { class = "cs-card-text", text = card.text }))
    end
    local scs: { any } = {}
    for i, s in card.scenarios do
        if i > 4 then
            table.insert(
                scs,
                ui.el(
                    "div",
                    { class = "cs-sc cs-muted", text = plural(#card.scenarios - 4, "more scenario", "more scenarios") }
                )
            )
            break
        end
        local mark = if s.mark == "same" then "" else " cs-sc-" .. s.mark
        table.insert(scs, ui.el("div", { class = "cs-sc" .. mark, text = "• " .. s.name }))
    end
    if #scs > 0 then
        table.insert(children, ui.el("div", { class = "cs-scs" }, scs))
    end
    return ui.el("div", {
        class = cls,
        key = "i" .. index,
        actions = { click = "item=" .. index },
        hovercard = hover(ui, card),
    }, children)
end

-- The Conspectus mark: the Tile C icon drawn as a 3 x 3 grid of cells, row by row, colored by the theme.
local LOGO = { "ink", "ink", "acc", "ink", "gap", "gap", "ink", "ink", "ink" }

local function brand(ui: UI, toggle: boolean?): any
    local cells: { any } = {}
    for _, kind in LOGO do
        table.insert(cells, ui.el("div", { class = "cs-logo-cell cs-logo-" .. kind }))
    end
    local props: { [string]: any } = { class = "cs-brand" }
    if toggle ~= false then
        props.actions = { click = "rail_toggle" }
        props.title = "Show/hide the sidebar"
    end
    return ui.el("div", props, {
        ui.el("div", { class = "cs-logo", title = "Conspectus" }, cells),
        ui.el("span", { class = "cs-brand-name", text = "Conspectus" }),
    })
end

local function rail(state: State, ui: UI): any
    local root = state.root or ""
    local nav = state.nav
    local area_active = nav.area == "rail"
    local collapsed = state.rail_collapsed
    local children: { any } = {}

    -- Brand mark at the top of the rail: clicking it opens or closes the rail
    table.insert(children, brand(ui))

    if collapsed then
        -- The rail shows only the Conspectus mark; click it to reopen.
        return ui.el("nav", { class = "cs-rail cs-collapsed" .. (if area_active then " cs-active" else "") }, children)
    end

    -- Entry 1: "Product today"
    local total_reqs = 0
    for _, s in state.specs do
        total_reqs += s.requirements
    end
    local spec_caption: string
    if #state.specs > 0 then
        spec_caption = plural(#state.specs, "capability", "capabilities")
            .. " · "
            .. plural(total_reqs, "requirement", "requirements")
    else
        spec_caption = "No capabilities loaded"
    end
    table.insert(
        children,
        ui.el("div", {
            class = "cs-ri" .. (if nav.rail == 1 then " cs-sel" else "") .. (if area_active and nav.rail == 1
                then " cs-cur"
                else ""),
            key = "r1",
            actions = { click = "rail=1" },
        }, {
            ui.el("span", { class = "cs-ri-title", text = "Product today" }),
            ui.el("span", {
                class = "cs-muted",
                text = spec_caption,
            }),
        })
    )

    -- Rail head
    table.insert(
        children,
        ui.el("div", { class = "cs-rail-head" }, { ui.el("span", { text = "Open changes · " .. #state.rows }) })
    )

    if #state.rows == 0 then
        table.insert(
            children,
            ui.el("div", { class = "cs-muted" }, {
                ui.el(
                    "span",
                    { text = "No open changes. Propose one with /opsx:propose or openspec new change <name>." }
                ),
            })
        )
    else
        for i, row in state.rows do
            local entry_idx = i + 1
            local completed = row.tasks.done
            local total = row.tasks.total
            local a = state.analysis[row.change.name]
            local has_signals = a and #a.signals > 0
            local progress_val = if total > 0 then completed / total else nil
            local progress_tone = if total > 0 and completed == total then "success" else nil

            local entry_children: { any } = {
                ui.el("span", { class = "cs-ri-name", text = row.change.name }),
            }

            if total > 0 then
                table.insert(entry_children, ui.progress(progress_val, ""))
                -- We'll set tone via the view props, but progress in tern.ui doesn't support tone directly
                -- We'll add a class to the progress bar container if needed
            end

            -- Status row
            local status_children: { any } = {}
            local task_text = if total > 0 then completed .. "/" .. total .. " tasks" else "no tasks yet"
            table.insert(status_children, ui.el("span", { class = "cs-muted", text = task_text }))

            -- Status pills
            local pill_children: { any } = {}
            if has_signals then
                for _, s in a.signals do
                    table.insert(pill_children, pill(ui, s.level, s.level))
                end
            elseif total > 0 and completed == total then
                table.insert(pill_children, pill(ui, "ok", "ready to archive"))
            elseif a and not a.has_specs then
                table.insert(pill_children, pill(ui, "mute", "no spec deltas yet"))
            end

            if #pill_children > 0 then
                table.insert(entry_children, ui.el("div", { class = "cs-row cs-spread" }, status_children))
                table.insert(entry_children, ui.el("div", { class = "cs-row cs-spread" }, pill_children))
            else
                table.insert(entry_children, ui.el("div", { class = "cs-row cs-spread" }, status_children))
            end

            table.insert(
                children,
                ui.el("div", {
                    class = "cs-ri"
                        .. (if nav.rail == entry_idx then " cs-sel" else "")
                        .. (if area_active and nav.rail == entry_idx then " cs-cur" else ""),
                    key = "r" .. entry_idx,
                    actions = { click = "rail=" .. entry_idx },
                }, entry_children)
            )
        end
    end

    return ui.el("nav", {
        class = "cs-rail" .. (if area_active then " cs-active" else ""),
    }, children)
end

local function header(state: State, ui: UI, m: Model, cols: number): any
    local nav = state.nav
    local root = state.root or ""
    local is_change = m.mode == "change"

    local children: { any } = {}

    -- Title
    if is_change then
        table.insert(children, ui.el("span", { class = "cs-title cs-mono", text = m.change or "" }))
    else
        table.insert(children, ui.el("span", { class = "cs-title", text = "Product today" }))
    end

    -- Project path
    table.insert(children, ui.el("span", { class = "cs-muted cs-mono", text = format.short_path(root, state.start) }))

    -- Spacer
    table.insert(children, ui.el("span", { class = "cs-grow" }))

    -- Change view: tasks count
    if is_change and state.nav.rail > 1 and state.rows[state.nav.rail - 1] then
        local row = state.rows[state.nav.rail - 1]
        if row.tasks.total > 0 then
            table.insert(
                children,
                ui.el("span", { class = "cs-muted", text = row.tasks.done .. "/" .. row.tasks.total .. " tasks" })
            )
        else
            table.insert(children, ui.el("span", { class = "cs-muted", text = "no tasks yet" }))
        end
    end

    -- Filter box
    local filter_cls = "cs-filter"
    if nav.typing then
        filter_cls ..= " cs-typing"
    end
    if nav.filter ~= "" then
        filter_cls ..= " cs-on"
    end
    local filter_text = nav.filter
    if filter_text == "" and not nav.typing then
        filter_text = "Filter capabilities"
    end
    table.insert(
        children,
        ui.el("div", {
            class = filter_cls,
            key = "filter",
            actions = { click = "filter_start" },
        }, { ui.el("span", { text = filter_text }) })
    )

    return ui.el("div", { class = "cs-head" }, children)
end

local function keys(ui: UI): any
    local entries = {
        { keys = { "↑", "↓" }, text = "move" },
        { keys = { "←", "→" }, text = "switch area" },
        { keys = { "↵" }, text = "open at the line" },
        { keys = { "n" }, text = "next signal" },
        { keys = { "p", "d", "t" }, text = "proposal, design, tasks" },
        { keys = { "/" }, text = "filter" },
        { keys = { "esc" }, text = "back to today" },
        { keys = { "r" }, text = "refresh" },
    }
    local children: { any } = {}
    for _, entry in entries do
        local spans: { any } = {}
        for i, k in entry.keys do
            table.insert(spans, kbd(ui, k))
            if i < #entry.keys then
                table.insert(spans, ui.el("span", { text = " " }))
            end
        end
        table.insert(spans, ui.el("span", { class = "cs-muted", text = " " .. entry.text }))
        table.insert(children, ui.el("span", {}, spans))
    end
    return ui.el("div", { class = "cs-keys" }, children)
end

local function no_root(state: State, ui: UI): any
    local start = state.start or ""
    return ui.col({
        ui.el("div", { class = "cs-empty" }, {
            brand(ui, false),
            ui.el("span", { class = "cs-strong", text = "No openspec/ folder" }),
            ui.el("span", {
                class = "cs-muted",
                text = "Searched from "
                    .. format.short_path(start, state.start)
                    .. " up to the filesystem root. To start, run this command in the project root.",
            }),
            ui.el("span", { class = "cs-mono", text = "openspec init" }),
            ui.el("span", { class = "cs-art", key = "retry", actions = { click = "retry" }, text = "Retry" }),
        }),
    })
end

local function error_box(state: State, ui: UI): any
    local error = state.error
    local heading = if state.bin == nil then "Can't find openspec" else "OpenSpec failed"
    local children: { any } = {
        ui.el("span", { class = "cs-strong", text = heading }),
        ui.el("span", {
            class = "cs-mono cs-muted",
            text = (error and error.command or "") .. " · exit " .. tostring(error and error.status or 0),
        }),
    }
    if state.bin == nil then
        table.insert(
            children,
            ui.el("span", {
                class = "cs-muted",
                text = 'Searched the daemon PATH, your login shell and conspectus.json. Create conspectus.json in the plugin folder with {"openspec_bin": "/path/to/openspec"}.',
            })
        )
    elseif error and error.message ~= "" then
        table.insert(children, ui.el("span", { class = "cs-muted", text = error.message }))
    end
    if state.last_ok then
        table.insert(children, ui.el("span", { class = "cs-muted", text = "Showing the last good data." }))
    end
    table.insert(
        children,
        ui.el("span", { class = "cs-art", key = "retry", actions = { click = "retry" }, text = "Retry" })
    )
    return ui.el("div", { class = "cs-error" }, children)
end

-- Warning banner shown when the installed OpenSpec is below the supported minimum.
local function version_warning(state: State, ui: UI): any?
    if not state.openspec_too_old then
        return nil
    end
    local min = cli.min_open_spec()
    local min_text = string.format("%d.%d.%d", min.major, min.minor, min.patch)
    local raw = state.openspec_version_raw or "unknown"
    local children: { any } = {
        ui.el("span", { class = "cs-strong", text = "OpenSpec version is too old" }),
        ui.el("span", {
            class = "cs-muted",
            text = "Installed: " .. raw .. " · minimum supported: " .. min_text .. ". Upgrade OpenSpec.",
        }),
    }
    return ui.el("div", { class = "cs-warn" }, children)
end

-- Warning banner shown when the installed Tern is below the supported minimum.
local function tern_warning(state: State, ui: UI): any?
    local parsed = state.tern_version
    if parsed == nil then
        return nil
    end
    local min = cli.min_tern()
    if cli.version_ge(parsed, min) then
        return nil
    end
    local min_text = string.format("%d.%d.%d", min.major, min.minor, min.patch)
    local raw = state.tern_version_raw or "unknown"
    local children: { any } = {
        ui.el("span", { class = "cs-strong", text = "Tern version is too old" }),
        ui.el("span", {
            class = "cs-muted",
            text = "Installed: " .. raw .. " · minimum supported: " .. min_text .. ". Upgrade Tern.",
        }),
    }
    return ui.el("div", { class = "cs-warn" }, children)
end

local function today(state: State, ui: UI, m: Model, cols: number): { any }
    local children: { any } = {}

    -- Index header
    local index_header = ui.el("div", { class = "cs-row" }, {
        ui.el("span", { class = "cs-strong", text = "Capabilities" }),
        ui.el("span", { class = "cs-muted", text = #m.tiles .. " · A to Z" }),
    })

    local index_content: { any } = {}
    if #state.specs == 0 then
        table.insert(
            index_content,
            ui.el(
                "span",
                { class = "cs-muted", text = "No specs yet. Specs appear here after the first change is archived." }
            )
        )
    elseif #m.tiles == 0 then
        table.insert(
            index_content,
            ui.el("span", { class = "cs-muted", text = 'No capability matches "' .. state.nav.filter .. '".' })
        )
    else
        -- Tiles grid (flex-wrap, content-sized)
        local tile_children: { any } = {}
        for i, id in m.tiles do
            local marks = mapmodel.marks({})
            if state.analysis then
                local all_sections: { { mapmodel.Section } } = {}
                for _, row in state.rows do
                    local a = state.analysis[row.change.name]
                    if a then
                        table.insert(all_sections, a.sections)
                    end
                end
                marks = mapmodel.marks(all_sections)
            end
            local counts = marks[id] or { added = 0, modified = 0, removed = 0, renamed = 0 }
            local is_selected = state.capability == id
            local is_cur = state.nav.area == "map" and state.nav.item == i
            local tile: { any } = {
                ui.el("span", { class = "cs-tile-name", text = id, title = id }),
                ui.el("span", {
                    class = "cs-muted",
                    text = plural(state.spec_cache[id] and #state.spec_cache[id] or 0, "requirement", "requirements"),
                }),
            }
            -- Marks
            local marks_children: { any } = {}
            for _, p in counts_ops(ui, counts) do
                table.insert(marks_children, p)
            end
            table.insert(tile, ui.el("div", { class = "cs-marks" }, marks_children))
            table.insert(
                tile_children,
                ui.el("div", {
                    class = "cs-tile" .. (if is_selected then " cs-sel" else "") .. (if is_cur then " cs-cur" else ""),
                    key = "i" .. i,
                    actions = { click = "item=" .. i },
                }, tile)
            )
        end
        table.insert(index_content, ui.el("div", { class = "cs-tiles" }, tile_children))
    end

    -- Index panel (left side)
    local index_panel = ui.el("div", { class = "cs-index" }, {
        index_header,
        ui.el("div", { class = "cs-scroll" }, index_content),
    })

    -- Detail panel (right side)
    local detail_content: { any } = {}
    if state.capability and state.spec_cache[state.capability] then
        -- Show requirement cards for selected capability (single column list)
        local cards = mapmodel.today_cards(state.spec_cache[state.capability], state.spec_text_cache[state.capability])
        local cards_cls = "cs-cards-1"
        local card_children: { any } = {}
        for j, card in cards do
            -- j è l'indice locale tra le card; m.items mette prima le tile poi le card,
            -- quindi l'indice globale in m.items è #m.tiles + j.
            table.insert(card_children, card_node(ui, card, #m.tiles + j, true, {}))
        end
        table.insert(detail_content, ui.el("div", { class = cards_cls }, card_children))
    else
        table.insert(
            detail_content,
            ui.el("span", { class = "cs-muted", text = "Pick a capability to see its requirements." })
        )
    end
    local detail_panel = ui.el("div", { class = "cs-detail" }, detail_content)

    -- Today view: two-column layout (index + detail)
    table.insert(
        children,
        ui.el("div", { class = "cs-today" }, {
            index_panel,
            detail_panel,
        })
    )

    return children
end

-- Extracted to reduce nesting depth for Luau parser
local function build_scroll_body(
    scroll_children: { any },
    a: state_types.Analysis,
    m: Model,
    state: State,
    ui: UI,
    cols: number
)
    -- Signals
    if #a.signals == 0 then
        table.insert(scroll_children, ui.el("span", { class = "cs-muted", text = "No review signals." }))
    else
        local block_count = 0
        for _, s in a.signals do
            if s.level == "block" then
                block_count += 1
            end
        end
        local check_count = #a.signals - block_count
        local sig_children: { any } = {
            ui.el("div", { class = "cs-row" }, {
                ui.el("span", { class = "cs-strong", text = "Review signals" }),
                pill(ui, "block", block_count .. " block archive"),
                pill(ui, "check", check_count .. " to check"),
                ui.el("span", { class = "cs-grow" }),
                ui.el("span", { class = "cs-muted" }, { kbd(ui, "n"), ui.el("span", { text = " next" }) }),
            }),
        }
        for _, sig in a.signals do
            local req_prefix = sig.requirement and (sig.requirement .. ": ") or ""
            table.insert(
                sig_children,
                ui.el("div", { class = "cs-sig" }, {
                    pill(ui, sig.level, sig.level),
                    ui.el("span", {}, {
                        ui.el("span", { class = "cs-strong", text = req_prefix }),
                        ui.el("span", { text = sig.message }),
                    }),
                    ui.el("span", { class = "cs-sig-where", text = signals.where(sig, m.change :: string) }),
                })
            )
        end
        table.insert(
            scroll_children,
            ui.el("div", { class = "cs-signals" .. (if block_count > 0 then " cs-has-block" else "") }, sig_children)
        )
    end

    -- Sections
    for _, sec in m.sections do
        local sec_children: { any } = {}
        local change_name = m.change :: string
        local is_folded = state.folded[change_name] and state.folded[change_name][sec.capability]
        local sec_head_children: { any } = {
            ui.el("span", { class = "cs-muted", text = is_folded and "▸" or "▾" }),
            ui.el("span", { class = "cs-mono cs-strong", text = sec.capability }),
        }
        if sec.is_new then
            table.insert(sec_head_children, pill(ui, "info", "new capability"))
        end
        table.insert(
            sec_head_children,
            ui.el("span", { class = "cs-muted", text = sec.before .. " → " .. sec.after .. " requirements" })
        )
        for _, p in counts_ops(ui, sec.counts) do
            table.insert(sec_head_children, p)
        end
        table.insert(sec_head_children, ui.el("span", { class = "cs-grow" }))
        for _, p in
            signal_pills(
                ui,
                (function()
                    local res: { signals.Signal } = {}
                    for _, sig in a.signals do
                        if sig.capability == sec.capability then
                            table.insert(res, sig)
                        end
                    end
                    return res
                end)()
            )
        do
            table.insert(sec_head_children, p)
        end

        table.insert(
            sec_children,
            ui.el("div", {
                class = "cs-sec-head" .. (if sec.is_new then " cs-sec-new" else ""),
                key = "i" .. #scroll_children + #sec_children + 1,
                actions = { click = "item=" .. (#scroll_children + #sec_children + 1) },
            }, sec_head_children)
        )

        if not is_folded then
            local cards_cls = "cs-cards-" .. layout.card_columns(cols)
            local card_children: { any } = {}
            for j, card in sec.cards do
                local card_sigs: { signals.Signal } = {}
                for _, sig in a.signals do
                    if sig.requirement == card.name then
                        table.insert(card_sigs, sig)
                    end
                end
                table.insert(
                    card_children,
                    card_node(ui, card, #scroll_children + #sec_children + 1 + j, false, card_sigs)
                )
            end
            table.insert(sec_children, ui.el("div", { class = cards_cls }, card_children))

            if #sec.unchanged > 0 then
                local names = table.concat(sec.unchanged, ", ")
                table.insert(
                    sec_children,
                    ui.el("div", { class = "cs-fold" }, {
                        ui.el("span", {
                            text = plural(#sec.unchanged, "unchanged requirement", "unchanged requirements")
                                .. ": "
                                .. names,
                        }),
                    })
                )
            end
        end

        local sec_class = "cs-sec" .. (if sec.is_new then " cs-sec-new" else "")
        table.insert(scroll_children, ui.el("div", { class = sec_class }, sec_children))
    end
end

-- Handles the entire scroll body logic including if/elseif/else chain
local function build_scroll_body_full(
    scroll_children: { any },
    a: state_types.Analysis?,
    m: Model,
    state: State,
    ui: UI,
    cols: number
)
    if not a then
        table.insert(scroll_children, ui.el("span", { class = "cs-muted", text = "Reading the change…" }))
        return
    end
    if a.error then
        table.insert(
            scroll_children,
            ui.el("div", { class = "cs-error" }, {
                ui.el("span", { class = "cs-strong", text = "Can't read this change" }),
                ui.el("span", { class = "cs-mono cs-muted", text = a.error }),
            })
        )
        return
    end
    if #a.sections == 0 then
        table.insert(
            scroll_children,
            ui.el("div", { class = "cs-empty" }, {
                ui.el("span", { class = "cs-strong", text = "This change does not change any spec yet" }),
                ui.el("span", { class = "cs-muted", text = "proposal done · specs not written · …" }),
                ui.el("span", {
                    class = "cs-art",
                    key = "art-proposal",
                    actions = { click = "art=proposal" },
                }, { kbd(ui, "p"), ui.el("span", { text = " Open proposal" }) }),
            })
        )
        return
    end
    build_scroll_body(scroll_children, a, m, state, ui, cols)
end

local function change_view(state: State, ui: UI, m: Model, cols: number)
    local root = state.root or ""
    local nav = state.nav
    local is_change = m.mode == "change"

    if not is_change then
        return {} :: { any }, {} :: { any }
    end

    -- Top part: artifacts and index strip
    local top_part: { any } = {}
    local scroll_children: { any } = {}

    -- Artifacts row
    if state.nav.rail > 1 and state.rows[state.nav.rail - 1] then
        local row = state.rows[state.nav.rail - 1]
        local a = state.analysis[row.change.name]
        local art_children: { any } = {}
        for _, art in
            {
                { id = "proposal", label = "Proposal", kbd = "p" },
                { id = "design", label = "Design", kbd = "d" },
                { id = "tasks", label = "Tasks", kbd = "t" },
            }
        do
            local status = "blocked"
            for _, artifact in row.artifacts do
                if artifact.id == art.id then
                    status = artifact.status
                    break
                end
            end
            local pill_kind: string
            local pill_text: string
            if status == "done" then
                pill_kind = "ok"
                pill_text = "done"
            elseif status == "ready" then
                pill_kind = "mute"
                pill_text = "not written"
            else
                pill_kind = "mute"
                pill_text = "blocked"
            end
            table.insert(
                art_children,
                ui.el("span", {
                    class = "cs-art",
                    key = "art-" .. art.id,
                    actions = { click = "art=" .. art.id },
                }, {
                    kbd(ui, art.kbd),
                    ui.el("span", { text = " " .. art.label }),
                    pill(ui, pill_kind, pill_text),
                })
            )
        end

        if a and not a.error then
            table.insert(art_children, ui.el("span", { class = "cs-grow" }))
            table.insert(
                art_children,
                ui.el("span", { class = "cs-muted", text = plural(#a.sections, "capability", "capabilities") })
            )
            for _, p in counts_ops(ui, { added = 0, modified = 0, removed = 0, renamed = 0 }) do
                -- Sum counts
            end
            local total_counts = { added = 0, modified = 0, removed = 0, renamed = 0 }
            for _, sec in a.sections do
                total_counts.added += sec.counts.added
                total_counts.modified += sec.counts.modified
                total_counts.removed += sec.counts.removed
                total_counts.renamed += sec.counts.renamed
            end
            for _, p in counts_ops(ui, total_counts) do
                table.insert(art_children, p)
            end
        end

        table.insert(top_part, ui.el("div", { class = "cs-arts" }, art_children))

        -- Index strip
        if a and #a.sections > 0 then
            -- Total capabilities: all spec ids plus new capabilities of the change.
            local all_caps: { string } = {}
            for _, s in state.specs do
                table.insert(all_caps, s.id)
            end
            for _, sec in a.sections do
                if sec.is_new then
                    table.insert(all_caps, sec.capability)
                end
            end
            table.sort(all_caps)
            local total_count = 0
            local total_seen: { [string]: boolean } = {}
            for _, cap in all_caps do
                if not total_seen[cap] then
                    total_seen[cap] = true
                    total_count += 1
                end
            end

            -- Only show capabilities touched by this change (from sections), not all specs
            local section_caps: { string } = {}
            for _, sec in a.sections do
                table.insert(section_caps, sec.capability)
            end
            table.sort(section_caps)
            local unique_caps: { string } = {}
            local seen: { [string]: boolean } = {}
            for _, cap in section_caps do
                if not seen[cap] then
                    seen[cap] = true
                    table.insert(unique_caps, cap)
                end
            end

            local strip_children: { any } = {}
            for _, cap in unique_caps do
                local chip_children: { any } = { ui.el("span", { class = "cs-chip-name", text = cap, title = cap }) }
                -- Add counts for this capability
                for _, sec in a.sections do
                    if sec.capability == cap then
                        for _, p in counts_ops(ui, sec.counts) do
                            table.insert(chip_children, p)
                        end
                        break
                    end
                end
                table.insert(
                    strip_children,
                    ui.el("div", {
                        class = "cs-chip cs-hit",
                        title = cap,
                    }, chip_children)
                )
            end

            table.insert(
                scroll_children,
                ui.el("div", { class = "cs-scroll" }, {
                    ui.el("span", {
                        class = "cs-muted",
                        text = "Index · " .. total_count .. " capabilities · " .. #unique_caps .. " touched",
                    }),
                    ui.el("div", { class = "cs-strip-" .. layout.strip_columns(cols) }, strip_children),
                })
            )
        end

        -- Scroll body (inside the same outer if block)
        local row = state.rows[state.nav.rail - 1]
        local a = state.analysis[row.change.name]
        build_scroll_body_full(scroll_children, a, m, state, ui, cols)
    end

    return top_part, scroll_children
end

function view.build(state: State, ui: UI, now: number, cols: number): { main: any }
    local m = view.model(state)
    local root = state.root

    if root == nil then
        return { main = ui.col({ no_root(state, ui) }) }
    end

    local nav = state.nav
    local body_children: { any } = {}

    -- Error box
    if state.error then
        table.insert(body_children, error_box(state, ui))
    end

    -- OpenSpec version warning
    local warning = version_warning(state, ui)
    if warning ~= nil then
        table.insert(body_children, warning)
    end

    -- Tern version warning
    local twarning = tern_warning(state, ui)
    if twarning ~= nil then
        table.insert(body_children, twarning)
    end

    -- Header
    table.insert(body_children, header(state, ui, m, cols))

    if m.mode == "today" then
        -- Today view: wrap in cs-scroll for proper flex layout (keys at bottom)
        local today_children = today(state, ui, m, cols)
        table.insert(body_children, ui.el("div", { class = "cs-scroll" }, today_children))
    else
        -- Change view top part
        local top_part, scroll_children = change_view(state, ui, m, cols)
        for _, node in top_part do
            table.insert(body_children, node)
        end

        -- Scroll body
        table.insert(body_children, ui.el("div", { class = "cs-scroll" }, scroll_children))
    end

    -- Key footer
    table.insert(body_children, keys(ui))

    -- Build root with rail and body
    local root_node = ui.el("div", {
        class = "cs-root" .. (if nav.area == "map" then " cs-active" else ""),
    }, {
        rail(state, ui),
        ui.el("div", { class = "cs-body" }, body_children),
    })

    return { main = ui.col({ root_node }) }
end

return view
