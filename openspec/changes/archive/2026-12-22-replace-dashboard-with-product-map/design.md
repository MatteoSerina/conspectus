# Design

This design is written for an implementing agent. Every API below was checked on 2026-12-19 against `types/tern.d.luau` and the Tern docs at docs.stencil.so/tern. Every OpenSpec fact was checked with OpenSpec 2.4.1. The code blocks in this document were type-checked with `luau-lsp` against `types/tern.d.luau` before they were written here. Copy them exactly. When reality differs from this document, stop and ask the human (see `AGENTS.md`).

The design of `add-openspec-dashboard` is now in `openspec/changes/archive/<date>-add-openspec-dashboard/design.md`. It has decisions D1 to D13. This design continues from D14. Everything D1 to D13 says still holds, except where this design replaces it.

## Context

The panel becomes a **product map**. Read `mockup/mockup.md` and look at the three images in `mockup/` before you start.

- **Rail** (left): "Product today", then the open changes.
- **Today view** (when "Product today" is selected): the capability index and the requirements of one capability.
- **Change view** (when a change is selected): the artifacts, the index strip, the review signals and one section per capability the change touches.

The plugin id (`conspectus`), the block kind (`conspectus.dashboard`), the palette command, the route and the root search stay as they are.

### Verified API (new for this change)

| API | Signature or fact |
|---|---|
| `tern.ui.el` | `(tag: string, props: { [string]: any }?, children: { Node }?) -> Node`. Props used here: `class`, `text`, `key`, `actions`, `title`, `hovercard`. Allowed tags include `div`, `span`, `nav`, `del`, `mark`. `ins`, `a`, `img` are not allowed. The `style` attribute is ignored, so sizes and colors come only from `conspectus.css`. Classes starting with `sf` are dropped. |
| `actions` | `{ click = "<act>=<value>" }` on any node. The block's `event` gets `ev.ev == "action"`, `ev.act` and `ev.value`. |
| `hovercard` | A common prop: a node tree shown in a floating card when the pointer rests on the node. |
| `tern.ui.md` | `(text: string, opts?) -> Node`: rendered markdown. |
| `tern.ui.progress` | `(value: number?, label: Spans) -> Node`. |
| `tern.ui.col` | `(children: { Node }) -> Node`. A region's root node is not drawn: wrap the panel in `col`. |
| `BlockDef.font` | `"sans"` or `"mono"`. Default `"mono"`. This change sets `"sans"`. |
| `BlockCx.cols` | Width of the pane in cells. `view` receives `cx`, so it can pass `cx.cols` on. |
| `BlockDef.key` | `key.name` (`"j"`, `"up"`, `"enter"`, …) and `key.text` (the typed text, when any). Window key bindings take their keys first. |
| `tern.fs.read` | `(path: string, max_bytes: number?) -> string`. Raises on a missing file. |
| `cx.docs:open` | `(path: string, opts: { how: How?, line: number? }?) -> number` (window side). |
| Manifest `styles` | `styles = ["conspectus.css"]`: a list of CSS files, relative to the plugin folder, at most 256 KiB in total. |
| Block regions | Carry `data-surface="plugin.conspectus.dashboard"`. Every rule of `conspectus.css` starts with `[data-surface='plugin.conspectus.dashboard']`. |
| CSS | Supported: `display: grid` with `repeat(<integer>, …)`, `flex-wrap`, `text-overflow: ellipsis`, `line-clamp`, `box-shadow`, `text-decoration-line`. Not supported: `repeat(auto-fill, …)`. So `conspectus.css` has one class per column count. |
| Theme variables | Text `--t1` to `--t4`; surfaces `--card`, `--well`, `--fog`; lines `--l1` to `--l4`; `--accent`, `--accent-ink`; status `--ok`, `--warn`, `--bad`; fonts `--sans`, `--mono`. Tints use `rgb(from var(--ok) r g b / 12%)`. |

### OpenSpec CLI facts

Real outputs are in `tests/fixtures/shop-api/`. They come from an example project with 40 capabilities and 5 open changes. `scripts/make_example.py` creates the same project.

- `openspec show <id> --type spec --json` returns `requirements[]` with `name`, `text` and `scenarios[]` (`name`, `rawText`).
- `openspec show <name> --type change --json --deltas-only` returns `deltas[]` with `spec`, `operation` (`ADDED`, `MODIFIED`, `REMOVED`, `RENAMED`) and `requirement`. A RENAMED delta has `rename = { from, to }` and no `requirement`. A change with only a proposal returns `deltas: []` and exits with 0.
- `openspec validate <name> --type change --json` returns `items[].issues[]` with `level` (`ERROR`, `WARNING`, `INFO`), `path` (`"auth/spec.md"` or `"file"`) and `message`. It exits with 1 when the change is invalid and still prints the JSON.
- On a missing item, `show` exits with 1 and prints `{ "status": [ { "message": "…" } ] }`.
- One `show` call takes about 0.25 s; one `validate` call about 0.3 s.

## Goals / Non-Goals

**Goals:**

- Show what the product does today: capabilities, requirements, scenario names.
- Show what one change does to the product, and nothing else.
- Point at the problems of the change's artifacts and open them at the line.
- Keep the panel fast on projects with 50 capabilities.

**Non-Goals:**

- A view of all open changes together.
- A diagram of components and their relations. The specs do not describe them.
- Parsing markdown in Luau. The CLI gives the structure; Conspectus only searches lines (D23).
- Writing files, running `archive` or any command that writes.
- Removing the modules the map no longer uses (`lib/signature.luau`, `files.touched_specs`, `format.file_url`). They stay unused.

## Decisions

### D14. Files

```
conspectus/
  plugin.toml          adds styles = ["conspectus.css"]
  conspectus.css       written, do not edit (D24)
  host.luau            the block: state, CLI calls, keys and events (D22, D25, D26)
  window.luau          the route opens files at a line (D19)
  lib/
    state.luau         written, do not edit: the State type (D22)
    view.luau          rewritten (D24)
    lines.luau link.luau watch.luau layout.luau textdiff.luau
    mapcli.luau mapmodel.luau signals.luau items.luau nav.luau
                       stubs with signatures; tests in tests/<name>_test.luau
  tests/fixtures/shop-api/   real CLI output of the example project
  scripts/make_example.py    creates the example project for manual tests
```

`plugin.toml` gets one new line after `window = "window.luau"`:

```toml
styles = ["conspectus.css"]
```

### D15. CLI calls of the map (`lib/mapcli.luau`)

Contract: `tests/mapcli_test.luau`. The module builds three command lines and decodes their JSON into `Requirement`, `Delta` and `Issue`. Read the comments of `lib/mapcli.luau`: they give every field.

`host.luau` runs these commands with `run_json` (D26), never directly.

### D16. Map model (`lib/mapmodel.luau`, `lib/textdiff.luau`)

Contracts: `tests/mapmodel_test.luau`, `tests/textdiff_test.luau`.

- `mapmodel.sections(deltas, current, delta_texts)` builds one `Section` per touched capability and one `Card` per delta. The comment above the function gives every rule.
- `mapmodel.order(sections, signal_count)` puts sections with signals first, then new capabilities, then the rest, each group A to Z.
- `mapmodel.starts_folded(count)` is true for more than 3 sections.
- `mapmodel.marks(list_of_sections)` sums the counts per capability for the tiles of the today view.
- `mapmodel.today_cards(reqs, spec_text)` builds the cards of the today view.
- `textdiff.words(old, new)` gives the word diff of a modified requirement text.

### D17. Review signals (`lib/signals.luau`)

Contract: `tests/signals_test.luau`. A signal has a `level`: `"block"` when archive would fail, `"check"` when a person should look.

From `openspec validate` (in issue order):

| Issue | Signal |
|---|---|
| message starts with `Archive would refuse this delta` | skipped: the own rule "not found" covers it |
| contains `must have at least one delta` and the change has no `specs/` folder | skipped: a change with only a proposal is normal |
| `scenario "S" is missing a THEN` | message `scenario "S" has no THEN`, label `THEN missing`, line of `#### Scenario: S` |
| `scenario "S" is missing a WHEN` | message `scenario "S" has no WHEN`, label `WHEN missing`, line of `#### Scenario: S` |
| contains `must include at least one scenario` | message `has no scenario`, label `no scenario`, line of the requirement header |
| anything else | message = the first sentence, label `validate`, line of the requirement header when the message names one |

Level: `ERROR` gives `"block"`, any other level gives `"check"`. The requirement name comes from the start of the message, `ADDED "Name"`. The file is `openspec/changes/<change>/specs/<path>` when `path` ends with `.md`, otherwise `openspec/changes/<change>/proposal.md`.

Own rules (for each delta, in delta order):

| Rule | When | Level | Message after the requirement name | Label |
|---|---|---|---|---|
| not found | MODIFIED, REMOVED or RENAMED, and the target name is not in the current spec | block | `does not exist in <cap>. Closest: "<name>"` | `not in <cap>` |
| no capability | as above, and the capability has no current spec | block | `targets a capability that does not exist: <cap>` | `no such capability` |
| text only | MODIFIED, the text changed, the scenario texts are the same and in the same order | check | `the text changed, but the scenarios did not` | `scenarios unchanged` |
| mention | REMOVED, the name has 2 or more words, and a file of another open change contains it as a whole word | check | `is removed, but <other> still names it` | `named in <other>` |
| overlap | another open change has the same requirement header (or a RENAMED line with it) in its `specs/<cap>/spec.md` | check | `is also changed by <other>` | `also in <other>` |

The panel shows a signal as `<requirement>: <message>`, followed by `signals.where(sig, change)`.

### D18. Keyboard and items (`lib/nav.luau`, `lib/items.luau`)

Contracts: `tests/nav_test.luau`, `tests/items_test.luau`.

The **items** are the clickable things of the map area, top to bottom:

- today view: the tiles (after the filter), then the cards of the open capability;
- change view: the signals, then for each section its header and, unless the section is folded, its cards.

`view.model(state).items` (D24) builds the list. The view gives the node of item `i` the key `"i" .. i` and the action `item=<i>`. `state.nav.item` is the keyboard cursor in that list.

`nav.key(nav, key, counts)` returns `{ nav, effect, changed }`. The key table:

| Key (`key.name`, or `key.text` for `/`) | Not typing |
|---|---|
| `up`, `k` | rail: previous entry, effect `rail`. Map: previous item. |
| `down`, `j` | rail: next entry, effect `rail`. Map: next item. |
| `left`, `h` | go to the rail |
| `right`, `l` | go to the map, when it has items |
| `enter` | rail: go to the map. Map: effect `activate`. |
| `n` | go to the map, next signal, back to the first after the last |
| `p`, `d`, `t` | effect `proposal`, `design`, `tasks`, only when a change is selected |
| `/` | start typing the filter |
| `escape` or `esc` | clear the filter; when it is empty, go back to "Product today" (effect `rail`) |
| `r` | effect `refresh` |

While typing: printable text goes into the filter (effect `filter`), `backspace` deletes the last character, `enter` stops typing, `escape` stops typing and clears the filter.

### D19. Opening files at a line (`lib/link.luau`)

Contract: `tests/link_test.luau`. `link.url(path, line)` adds `&line=<n>` to the url of D2. The block opens a link with `cx:open(link.url(path, line))`.

`window.luau` changes its route to:

```luau
tern.route.link(function(l, cx)
	local path, line = link.parse(l.url)
	if path == nil then
		return nil
	end
	cx.docs:open(path, { how = "beside", line = line })
	return { handled = true }
end)
```

`link.parse` also reads the links of D2, which have no line.

### D20. Refresh (`lib/watch.luau`)

Contract: `tests/watch_test.luau`. `watch.fingerprint(root, fs)` replaces `signature.compute` in `schedule` (D6). It includes the text of every markdown file of every open change and of every current spec. Editing `design.md` now triggers a reload, because the signals read it.

`schedule` becomes:

```luau
local function schedule(state: State, cx: BlockCx)
	tern.timer(3000, function()
		if state.stopped then
			return
		end
		local fp = watch.fingerprint(state.root :: string, fs)
		if fp ~= state.fingerprint then
			state.fingerprint = fp
			reload(state, cx)
		end
		schedule(state, cx)
	end)
end
```

At the end of the success branch of the existing `reload`, after `cx:render()`, add the call `after_reload(state, cx)` (D26). `reload` itself does not change otherwise.

### D21. Grid columns (`lib/layout.luau`)

Contract: `tests/layout_test.luau`. `conspectus.css` has the classes `cs-tiles-2` to `cs-tiles-8`, `cs-strip-3` to `cs-strip-12` and `cs-cards-1` to `cs-cards-4`. The view picks one with `layout.tile_columns(cols)`, `layout.strip_columns(cols)` and `layout.card_columns(cols)`, where `cols` is `cx.cols`.

### D22. Block state (`lib/state.luau`)

`lib/state.luau` is already written. It exports `State`, `ChangeRow` and `Analysis`. `host.luau` drops its own `State` type and its old `ChangeRow` type. Its requires become, in this order, followed by any other requires it already has:

```luau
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

type State = state_types.State
```

Changes against D5:

- removed fields: `tab`, `expanded`, `cursor`, `touched`, `signature`;
- new fields: `nav`, `fingerprint`, `capability`, `spec_cache`, `analysis`, `folded`, `busy`, `generation`, `restore`.

`init` sets the new fields to: `nav = nav.new()`, `fingerprint = ""`, `capability = saved and saved.capability`, `spec_cache = {}`, `analysis = {}`, `folded = {}`, `busy = false`, `generation = 0`, `restore = saved and saved.change`. Everything else in `init` stays as in D3.

`save` returns exactly:

```luau
save = function(state: State)
	local row = state.rows[state.nav.rail - 1]
	return { root = state.root, change = if row then row.change.name else nil, capability = state.capability }
end,
```

The block definition gets `font = "sans"` and this `view`:

```luau
view = function(state: State, cx: BlockCx)
	return view.build(state, tern.ui, os.time(), cx.cols)
end,
```

`host.luau` passes `tern.fs` to the pure modules through this adapter. Add it after the requires and use `fs` wherever a module takes an `Fs`:

```luau
-- tern.fs wrapped as the Fs type of lib/files.luau: read returns nil instead of raising, and reads at most 256 KB.
local fs: files.Fs = {
	exists = tern.fs.exists,
	list = tern.fs.list,
	read = function(path: string): string?
		local ok, text = pcall(tern.fs.read, path, 262144)
		return if ok then text else nil
	end,
}
```

### D23. Line numbers (`lib/lines.luau`)

Contract: `tests/lines_test.luau`. The CLI gives no line numbers. Conspectus finds them by searching the file for the header line: `### Requirement: <name>` for a requirement, `#### Scenario: <name>` for a scenario, and ``- FROM: `### Requirement: <name>` `` for a rename. When the header is not found, the line is nil and the file opens at its top.

### D24. View (`lib/view.luau`) and stylesheet (`conspectus.css`)

Rewrite `lib/view.luau`. It exports `view.model(state)` and `view.build(state, ui, now, cols)`. Use only the classes of `conspectus.css`. Never set colors or sizes in Luau.

Copy these parts exactly: the requires, the `UI` and `Model` types, `plural`, `view.model`, `op`, `counts_ops`, `pill`, `kbd`, `signal_pills`, `hover` and `card_node`.

```luau
local state_types = require("./state")
local format = require("./format")
local mapmodel = require("./mapmodel")
local signals = require("./signals")
local textdiff = require("./textdiff")
local items = require("./items")
local layout = require("./layout")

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
```

```luau
local function plural(n: number, one: string, many: string): string
	return tostring(n) .. " " .. (if n == 1 then one else many)
end
```

```luau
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
			mode = "change", change = name, tiles = {}, cards = {}, sections = sections, signals = sigs,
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
		cards = mapmodel.today_cards(state.spec_cache[cap], nil)
	end
	return {
		mode = "today", change = nil, tiles = tiles, cards = cards, sections = {}, signals = {},
		items = items.today(tiles, cap, cards, root),
	}
end
```

```luau
local OP_TEXT: { [string]: string } = { ADDED = "+", MODIFIED = "~", REMOVED = "−", RENAMED = "↷" }
local OP_CLASS: { [string]: string } = { ADDED = "add", MODIFIED = "mod", REMOVED = "rem", RENAMED = "ren" }

local function op(ui: UI, kind: string, n: number?): any
	local text = OP_TEXT[kind] .. (if n then tostring(n) else "")
	return ui.el("span", { class = "cs-op cs-op-" .. OP_CLASS[kind], text = text })
end

local function counts_ops(ui: UI, c: mapmodel.Counts): { any }
```

```luau
local function pill(ui: UI, kind: string, text: string): any
	return ui.el("span", { class = "cs-pill cs-pill-" .. kind, text = text })
end
```

```luau
local function kbd(ui: UI, k: string): any
	return ui.el("span", { class = "cs-kbd", text = k })
end
```

```luau
local function signal_pills(ui: UI, sigs: { signals.Signal }): { any }
```

```luau
local function hover(ui: UI, card: mapmodel.Card): any
	local parts = { "**" .. card.name .. "**", "", card.text, "" }
	for _, s in card.scenarios do
		table.insert(parts, "**Scenario: " .. s.name .. "**")
		table.insert(parts, s.text)
		table.insert(parts, "")
	end
	return ui.md(table.concat(parts, "\n"))
end
```

```luau
local function card_node(ui: UI, card: mapmodel.Card, index: number, selected: boolean, sigs: { signals.Signal }): any
	local cls = "cs-card"
	if OP_CLASS[card.op] then cls ..= " cs-card-" .. OP_CLASS[card.op] end
	if card.missing then cls ..= " cs-card-missing" end
	if selected then cls ..= " cs-cur" end
	local head: { any } = {}
	if OP_TEXT[card.op] then table.insert(head, op(ui, card.op, nil)) end
	table.insert(head, ui.el("span", {
		class = "cs-card-name" .. (if card.op == "REMOVED" then " cs-struck" else ""), text = card.name,
	}))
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
			table.insert(scs, ui.el("div", { class = "cs-sc cs-muted", text = plural(#card.scenarios - 4, "more scenario", "more scenarios") }))
			break
		end
		local mark = if s.mark == "same" then "" else " cs-sc-" .. s.mark
		table.insert(scs, ui.el("div", { class = "cs-sc" .. mark, text = "• " .. s.name }))
	end
	if #scs > 0 then
		table.insert(children, ui.el("div", { class = "cs-scs" }, scs))
	end
	return ui.el("div", {
		class = cls, key = "i" .. index, actions = { click = "item=" .. index }, hovercard = hover(ui, card),
	}, children)
end
```

Build the rest from this outline. `el(tag, class)` means `ui.el(tag, { class = … })`. Texts in quotes are exact. "Item i" means `key = "i" .. i`, `actions = { click = "item=" .. i }`, and the class `cs-cur` when `state.nav.area == "map"` and `state.nav.item == i`.

**`view.build(state, ui, now, cols)`** returns `{ main = ui.col({ root }) }`:

1. When `state.root == nil`: `root` is `no_root` (below).
2. Otherwise `root` is `el("div", "cs-root")` with two children: `rail(state, ui)` and `el("div", "cs-body")`, plus ` cs-active` on the body when `state.nav.area == "map"`.
3. The body holds, in order: the header, the change view's top part (change view only), `el("div", "cs-scroll")` with the view body, and the key footer.
4. When `state.error` is set, the first child of the `cs-scroll` box is the error box.

**`rail(state, ui)`**: `el("nav", "cs-rail")`, plus ` cs-active` when `state.nav.area == "rail"`. Children:

1. Entry 1, `key = "r1"`, `actions = { click = "rail=1" }`, class `cs-ri`, plus ` cs-sel` when `state.nav.rail == 1`, plus ` cs-cur` when it is selected and the area is `"rail"`. Children: `el("span", "cs-ri-title")` "Product today"; `el("span", "cs-muted")` `plural(#specs, "capability", "capabilities") .. " · " .. plural(total, "requirement", "requirements")`.
2. `el("div", "cs-rail-head")` "Open changes · <#rows>".
3. When there are no rows: `el("div", "cs-muted")` "No open changes. Propose one with /opsx:propose or openspec new change <name>."
4. For each row `i`: entry `i + 1` with the same rules. Children: `el("span", "cs-ri-name")` the change name; when `total > 0`, `ui.progress(completed / total, "")` with `p.tone = "success"` when complete; `el("div", "cs-row cs-spread")` with `el("span", "cs-muted")` "<completed>/<total> tasks" (or "no tasks yet") and the status pills.
5. Status pills, the first that applies: `signal_pills` when the change's analysis has signals; `pill("ok", "ready to archive")` when the status is `complete`; `pill("mute", "no spec deltas yet")` when the analysis has `has_specs == false`; none.

**Header**: `el("div", "cs-head")` with: the title (today: `el("span", "cs-title")` "Product today"; change: `el("span", "cs-title cs-mono")` the change name); `el("span", "cs-muted cs-mono")` `format.short_path(root, nil)`; `el("span", "cs-grow")`; in the change view `el("span", "cs-muted")` "<completed>/<total> tasks" or "no tasks yet"; the filter box. The filter box is `el("div", "cs-filter")`, `key = "filter"`, `actions = { click = "filter_start" }`, plus ` cs-typing` while typing or ` cs-on` when the filter is not empty. Its text is the filter, or "Filter capabilities" when the filter is empty and not typing.

**Key footer**: `el("div", "cs-keys")` with one `span` per entry. Each entry has `kbd` spans and a text span: `↑ ↓` "move", `← →` "switch area", `↵` "open at the line", `n` "next signal", `p d t` "proposal, design, tasks", `/` "filter", `esc` "back to today", `r` "refresh".

**Today view body**: `el("div", "cs-today")` with two children.

1. `el("div", "cs-index")`: a `cs-row` with `cs-strong` "Capabilities" and `cs-muted` "<#tiles> · A to Z · marks show what open changes touch". Then one of: "No specs yet. Specs appear here after the first change is archived." (no specs, `cs-muted`); `No capability matches "<filter>".` (no tile, `cs-muted`); `el("div", "cs-tiles-" .. layout.tile_columns(cols))` with the tiles.
2. A tile is item `i`, class `cs-tile`, plus ` cs-sel` when it is `state.capability`. Children: `el("span", "cs-tile-name")` the id with `title = id`; `cs-muted` `plural(count, "requirement", "requirements")`; `el("div", "cs-marks")` with `counts_ops` of `mapmodel.marks` over every analysis.
3. `el("div", "cs-detail")`: "Pick a capability to see its requirements." when no capability; "Reading <id>…" while it loads; otherwise a `cs-row` with `cs-mono cs-strong` id and `cs-muted` count, then `card_node` for each card (item index `#tiles + j`, no signals), then `cs-muted` "Hover a card for the full text and every scenario."

**Change view top part**, two blocks above the scroll box:

1. `el("div", "cs-arts")`: for Proposal (`p`), Design (`d`) and Tasks (`t`), an `el("span", "cs-art")` with `key = "art-<id>"`, `actions = { click = "art=<id>" }` and children `kbd(<letter>)`, the name, and `pill("ok", "done")` or `pill("mute", "not written")` or `pill("mute", "blocked")` from `openspec status`. When the analysis is ready and has no error: `cs-grow`, `cs-muted` `plural(#sections, "capability", "capabilities")`, then `counts_ops` of the summed counts.
2. Only when the analysis has sections: `el("div", "cs-scroll")` with `cs-muted` "Index · <n> capabilities · <k> touched" and `el("div", "cs-strip-" .. layout.strip_columns(cols))`. The strip has one `el("div", "cs-chip")` per capability id (current specs plus new capabilities of the change, A to Z) with `title = id`, a `cs-chip-name` span and, for a touched capability, the class ` cs-hit` and its `counts_ops`.

**Change view body**, inside the scroll box:

1. No analysis yet: `cs-muted` "Reading the change…".
2. Analysis with error: `el("div", "cs-error")` with `cs-strong` "Can't read this change" and `cs-mono cs-muted` the error.
3. No sections: `el("div", "cs-empty")` with `cs-strong` "This change does not change any spec yet", `cs-muted` the artifacts as "proposal done · specs not written · …", and a `cs-art` button `kbd("p")` "Open proposal" with `actions = { click = "art=proposal" }`.
4. Otherwise, the signals: `cs-muted` "No review signals." when there are none. Else `el("div", "cs-signals")`, plus ` cs-has-block` when the first signal blocks. Its first child is a `cs-row` with `cs-strong` "Review signals", `pill("block", "<n> block archive")`, `pill("check", "<n> to check")`, `cs-grow` and `cs-muted` (`kbd("n")` "next"). Then one item per signal, class `cs-sig`, with `pill(level, level)`, a span with `cs-strong` "<requirement>: " (when set) and the message, and `el("span", "cs-sig-where")` `signals.where(sig, change)`.
5. Then one `el("div", "cs-sec")` per section, plus ` cs-sec-new` for a new capability. Its header is an item with class `cs-sec-head`: `cs-muted` "▸" when folded or "▾", `cs-mono cs-strong` the id, `pill("info", "new capability")` when new, `cs-muted` "<before> → <after> requirements", `counts_ops`, `cs-grow`, `signal_pills` of the section's signals. When not folded: `el("div", "cs-cards-" .. layout.card_columns(cols))` with `card_node` for each card (its own signals are the section's signals whose `requirement` is the card name), then, when there are unchanged requirements, `el("div", "cs-fold")` `plural(n, "unchanged requirement", "unchanged requirements") .. ": " .. names joined by ", "`.

Item indexes must follow `view.model(state).items` exactly: count the signals first, then each section header, then its cards.

**No root**: `ui.col` with `el("div", "cs-empty")`: `cs-strong` "No openspec/ folder"; `cs-muted` "Searched from <start> up to the filesystem root. To start, run this command in the project root."; `cs-mono` "openspec init"; `el("span", "cs-art")` "Retry" with `key = "retry"` and `actions = { click = "retry" }`.

**Error box**: `el("div", "cs-error")`: `cs-strong` "Can't find openspec" when `state.bin == nil`, else "OpenSpec failed"; `cs-mono cs-muted` "<command> · exit <status>"; when `state.bin == nil`, `cs-muted` `Searched the daemon PATH, your login shell and conspectus.json. Create conspectus.json in the plugin folder with {"openspec_bin": "/path/to/openspec"}.`, else the message when not empty; when `state.last_ok` is set, `cs-muted` "Showing the last good data."; the Retry button as above.

### D25. Keys and events (`host.luau`)

Add these functions to `host.luau`, after D26's functions, and use `on_key` and `on_event` as the block's `key` and `event`. They replace the key and action tables of D8.

```luau
local function open_at(state: State, cx: BlockCx, path: string, line: number?)
	state.open_path = path
	cx:open(link.url(path, line))
end
```

```luau
local function open_artifact(state: State, cx: BlockCx, id: string)
	local row = state.rows[state.nav.rail - 1]
	if row == nil then
		return
	end
	open_at(state, cx, (state.root :: string) .. "/openspec/changes/" .. row.change.name .. "/" .. id .. ".md", nil)
end
```

```luau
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
		open_at(state, cx, item.path, item.line)
	end
end
```

```luau
local function counts(state: State): nav.Counts
	local m = view.model(state)
	return { rail = #state.rows + 1, items = #m.items, signals = #m.signals }
end
```

```luau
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
```

```luau
local function on_key(state: State, key: Key, cx: BlockCx): boolean?
	local r = nav.key(state.nav, { name = key.name, text = key.text }, counts(state))
	state.nav = r.nav
	run_effect(state, cx, r.effect)
	if r.effect == "filter" or r.effect == "rail" then
		state.nav = nav.clamp(state.nav, counts(state))
	end
	return r.changed or r.effect == "activate"
end
```

```luau
local function on_event(state: State, ev: UiEvent, cx: BlockCx)
	if ev.ev ~= "action" then
		return
	end
	local value = tostring(ev.value or "")
	if ev.act == "retry" then
		retry(state, cx)
	elseif ev.act == "rail" then
		state.nav.rail = tonumber(value) or 1
		state.nav.item = 1
		state.nav.area = "rail"
		state.nav = nav.clamp(state.nav, counts(state))
		run_effect(state, cx, "rail")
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
```

`retry` is the existing retry action of D8, moved into a function: root search, D9, then `reload`.

### D26. Analysis of the changes (`host.luau`)

After each reload, Conspectus analyzes every open change, one at a time: the selected change first, then the rail order. An analysis runs `show` and `validate`, loads the touched specs into `state.spec_cache`, reads the changes' markdown files and computes sections and signals. Results stay in `state.analysis` until the next reload. `state.generation` grows at each reload, so a late callback from an older reload does nothing.

Declare `after_reload` before the existing `reload`, because `reload` calls it:

```luau
local after_reload: (state: State, cx: BlockCx) -> ()
```

Then add these functions, in this order, after `reload`:

```luau
-- Runs `argv` in the project root and decodes stdout as JSON.
-- Success: stdout is JSON and (exit status 0, or the JSON has `items`: `validate` exits with 1 on an
-- invalid change and still prints its report). Then done(data, nil).
-- Failure: done(nil, message), where message is cli.error_message(data) when the JSON has one,
-- else "<args after the executable> · exit <status>".
local function run_json(state: State, argv: { string }, done: (data: any, err: string?) -> ())
	local ok, err = pcall(function()
		tern.process.run(argv, { cwd = state.root, timeout_ms = 10000 }, function(result: ProcessResult)
			local decoded, data = pcall(tern.json.decode, result.stdout)
			if decoded and type(data) == "table" and not result.timed_out and (result.status == 0 or data.items ~= nil) then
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
```

```luau
-- Loads the current requirements of `ids` into state.spec_cache, one CLI call at a time,
-- skipping ids already cached. done(err) with the first error, or done(nil).
local function load_specs(state: State, ids: { string }, done: (err: string?) -> ())
	local i = 0
	local function step()
		i += 1
		local id = ids[i]
		if id == nil then
			done(nil)
			return
		end
		if state.spec_cache[id] then
			step()
			return
		end
		run_json(state, mapcli.show_spec_argv(state.bin :: string, id), function(data, err)
			if err then
				done(err)
				return
			end
			state.spec_cache[id] = mapcli.decode_spec(data)
			step()
		end)
	end
	step()
end
```

```luau
-- Reads a file under the root; "" when it is missing or larger than 256 KB.
local function read_rel(state: State, rel: string): string
	return fs.read((state.root :: string) .. "/" .. rel) or ""
end
```

```luau
-- Builds state.analysis[name] for one change, then calls done().
local function analyze(state: State, cx: BlockCx, name: string, done: () -> ())
	local generation = state.generation
	local root = state.root :: string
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
	run_json(state, mapcli.show_change_argv(state.bin :: string, name), function(data, err)
		if err then return fail(err) end
		local deltas = mapcli.decode_deltas(data)
		run_json(state, mapcli.validate_argv(state.bin :: string, name), function(vdata, verr)
			if verr then return fail(verr) end
			local issues = mapcli.decode_issues(vdata)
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
				if lerr then return fail(lerr) end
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
					change = name, has_specs = has_specs, deltas = deltas, current = current, known = known,
					issues = issues, texts = texts, others = others,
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
		end)
	end)
end
```

```luau
-- Analyzes every open change, one after the other: the selected change first, then the rail order.
local function analyze_all(state: State, cx: BlockCx)
	if state.busy then
		return
	end
	state.busy = true
	local generation = state.generation
	local order: { string } = {}
	local selected = state.rows[state.nav.rail - 1]
	if selected then
		table.insert(order, selected.change.name)
	end
	for _, row in state.rows do
		if table.find(order, row.change.name) == nil then
			table.insert(order, row.change.name)
		end
	end
	local i = 0
	local function step()
		i += 1
		if state.stopped or generation ~= state.generation or order[i] == nil then
			state.busy = false
			return
		end
		analyze(state, cx, order[i], step)
	end
	step()
end
```

```luau
-- Loads the capability shown in the today view.
local function load_capability(state: State, cx: BlockCx, id: string)
	state.capability = id
	load_specs(state, { id }, function(_err)
		cx:render()
	end)
end
```

```luau
-- Called at the end of every successful reload (D20): drops the caches and analyzes again.
after_reload = function(state: State, cx: BlockCx)
	state.generation += 1
	state.busy = false
	state.spec_cache = {}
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
```

### D27. Panel text

All texts are in English and appear in D24. Plural forms use `plural(n, one, many)`. The panel shows file content and names as they are.

## Amendments (2026-12-21, human review)

These amendments came out of the first human verification. Where they contradict the decisions above, they win.

**A1. Matrix navigation in the capability index (changes D18).** The tiles of the today view are a grid, and all four arrows move inside it. `nav.Counts` gains `tiles: number` (the number of tile items at the head of the item list; 0 in the change view) and `columns: number` (`layout.flex_columns(m.tiles, cx.cols)`; A7). While the cursor is on a tile: left and `h` move one tile to the left, and go back to the rail when the cursor is already in the first column; right and `l` move one tile to the right and stay at the end of a row; up and down (or `k`, `j`) move one row (`±columns`), and down steps into the cards when the row below has no tile in that column. Outside the tile region the items keep the flat behavior, and left goes back to the rail. With A2 the real rows come from flex-wrap, so `columns` is an estimate of the row width: see A7.

**A7. Row-width estimate for the matrix (changes D21 and A1).** The tile row has no fixed column count (A2), so the keyboard estimate comes from the real tile ids: `layout.flex_columns(ids, cols)` divides the pane width by the average id length plus padding. D21's `layout.tile_columns` and its `cs-tiles-<n>` classes are gone: nothing uses them.

**A2. Dynamic tile width (changes D21 and D24).** The capability index no longer uses the `cs-tiles-<n>` grid classes. It uses one new class `cs-tiles`, a wrapping flex row; each tile is as wide as its title needs, and tiles may have different widths. `layout.tile_columns` stays for `nav.Counts.columns` (A1) but the view no longer uses it for layout. The tile name keeps `white-space: nowrap` but drops the ellipsis, so the full id shows.

**A3. Rail pills show counts (changes D24; matches the delta spec).** The rail entry of a change shows at most one pill per level with a count: `<n> block archive` and `<n> to check`, in this order, only when the count is above 0. Not one pill per signal.

**A4. Concurrent CLI calls (changes D26).** The CLI calls of the analysis run concurrently: for one change, `show` and `validate` run together; `load_specs` starts up to 3 `show` calls at a time; `analyze_all` runs every change's analysis at once, so the rail entries fill up together. The `openspec status` calls of `reload` also run concurrently. The generation guard stays: a result from an older reload is dropped.

**A5. Tile requirement counts come from the specs list (changes D24).** The tile count comes from `state.specs` (`requirementCount` of `openspec list`), not from `state.spec_cache`. The counts are correct as soon as the rail loads, without any click.

**A6. The panel fills its pane (changes D24).** `.cs-root` uses `height: 100%` instead of `min-height: 100%`, so the scroll area takes the leftover space and the key footer sits at the bottom of the pane at all times.

## Risks / Trade-offs

- **Window bindings take a letter key.** Then that key never reaches the block. Task 2.4 checks every key by hand.
- **The stylesheet does not apply.** Task 2.4 checks that a pill shows its color in both themes.
- **`grid-column: span 2` is not supported.** Then a touched chip of the strip takes one cell and its name is cut. The panel still works.
- **Big projects.** The first analysis of 6 changes on 48 specs runs about 60 CLI calls, one after the other, in about 15 seconds. The panel stays usable meanwhile, and each rail entry gets its pills when its analysis ends. Task 5.4 measures it.
- **Unreadable signals.** A false signal costs trust. The own rules are narrow on purpose: the mention rule needs a name of two words or more, and the overlap rule needs the exact header.

## Open Questions

None.
