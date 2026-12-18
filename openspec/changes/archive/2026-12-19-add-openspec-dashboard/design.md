# Design

This design is written for an implementing agent. Every API below was checked on 2026-12-18 against `types/tern.d.luau` (copied from `stencil-hq/tern-sdk`, branch `main`) and the Tern docs at docs.stencil.so/tern. Follow it literally. When reality differs from this document, stop and ask the human (see `AGENTS.md`).

## Context

The plugin is called **Conspectus**. Plugin id `conspectus`, block kind `conspectus.dashboard`. The "Name" section of `proposal.md` explains the name.

A Tern plugin is a folder with `plugin.toml` and two Luau entry files:

- `host.luau` runs in the session daemon. It defines blocks with `tern.block.define`.
- `window.luau` runs in each window. It adds palette commands and link routes.

### Verified API

Host side:

| API | Signature or fact |
|---|---|
| `tern.block.define` | `(id: string, def: BlockDef<S>) -> ()`. `id` is `"dashboard"`, the manifest block id. |
| `BlockDef.init` | `(cx: BlockCx, args: { string }, saved: any) -> S`. `args` is a list of strings. |
| `BlockDef.view` | `(state: S, cx: BlockCx) -> { main: Node?, dock: Node? }` |
| `BlockDef.title` | `(state: S) -> string?` |
| `BlockDef.key` | `(state: S, key: Key, cx: BlockCx) -> boolean?`. Return exactly `false` when nothing changed. `key.name` is `"j"`, `"k"`, `"up"`, `"down"`, `"enter"`, `"tab"`, `"r"`, … |
| `BlockDef.event` | `(state: S, ev: UiEvent, cx: BlockCx) -> ()`. Clicks arrive as `ev.ev == "action"`, `ev.act` (name before the first `=`), `ev.value` (text after the first `=`). |
| `BlockDef.save` | `(state: S) -> any`. Its result comes back as `saved` in `init`. |
| `BlockDef.unmount` | `(state: S, cx: BlockCx) -> ()`. Runs before the pane closes, the block exits or the plugin reloads. |
| `BlockCx` | `pane: number`, `cwd: string?`, `render()`, `save()`, `open(target: string, opts: { window: string? }?)`. `open` takes no placement. |
| `tern.process.run` | `(argv: { string }, opts: { cwd: string?, env: {[string]: string}?, timeout_ms: number? }?, cb: (result) -> ()) -> ()`. `result` has `status: number` (-1 when killed), `stdout`, `stderr`, `timed_out`. Spawn failures raise. |
| `tern.timer` | `(ms: number, fn: () -> ()) -> TimerHandle`. Fires once. |
| `tern.fs` | `read(path, max_bytes?) -> string`, `list(path) -> { string }`, `exists(path) -> boolean`. Relative paths resolve against the plugin folder. `list` and `read` raise on missing paths. |
| `tern.json.decode` | `(text: string) -> any`. `null` members are dropped. |
| `tern.getenv` | `(name: string) -> string?` |
| `tern.ui` | `text(spans)`, `col(children)`, `row(children)`, `card(head, children, props?)`, `badge(text, tone)`, `button(text?, props?)`, `stats(items)`, `progress(value 0..1, label)`. Every node takes the props `key`, `tone`, `actions`. |

Window side:

| API | Signature or fact |
|---|---|
| `tern.command` | `(def: { id, title, keys: { string }?, run: (cx: WindowCx) -> () }) -> ()`. `keys` sets default chords. |
| `tern.route.link` | `(fn: (link: { url: string, pane: number }, cx: WindowCx) -> RouteDecision?) -> ()`. Return `{ handled = true }` to claim, `nil` to pass. Budget 50 ms. |
| `cx:new_block` | `(kind: string, args: { string }?, how: How?, opts?) -> number?` |
| `cx.docs:open` | `(path: string, opts: { how: How?, line: number? }?) -> number` |
| `cx.session` | `focused() -> number?`, `pane(id) -> PaneInfo?`, `panes() -> { PaneInfo }`. `PaneInfo` has `pane`, `cwd`, `title`, `kind` (`"plugin"` for plugin blocks). |
| `cx.layout:focus` | `(pane: number) -> ()` |

UI facts from the Views guide:

- Tones: `neutral`, `accent`, `info`, `success`, `warning`, `error`, `pending`, `muted`, `user`. Do not use `ok` or `warn`.
- Span style tokens include `muted`, `strong`, `mono`, `key` (keycap).
- Tern handles the action names `toggle`, `copy`, `open` and `zoom` itself. They never reach `event`. This plugin never uses them.
- A child node's id is `<parent id>.<key>` when it has `p.key`.

### OpenSpec CLI facts

Checked with OpenSpec 2.4.1. Real outputs are in `tests/fixtures/openspec-2.4.1/`.

- `openspec list --json` returns `changes[]` with `name`, `completedTasks`, `totalTasks`, `lastModified`, `status` (`in-progress`, `complete`, `no-tasks`) and `root.path`.
- Outside a project it exits with 1 and returns `root: null` and `status[1].message`.
- `openspec list --specs --json` returns `specs[]` with `id` and `requirementCount`.
- `openspec status --change <name> --json` returns `artifacts[]` with `id` and `status` (`done`, `ready`, `blocked`).

## Goals / Non-Goals

**Goals:**

- Show the open changes of the current project and their progress in a native pane.
- Show the project's specs.
- Open proposal, design, tasks and spec files in Tern's native file block, beside the panel.
- Refresh the panel by itself when files change.

**Non-Goals:**

- Rendering or editing markdown. Tern's native file block does it.
- Running OpenSpec commands that write files, such as `archive` or `new change`.
- Showing archived changes.
- Several OpenSpec roots in one pane.
- Showing progress in the pane's tab with `cx:status`. A `working` block asks for confirmation before its pane closes.
- Translating the panel. All panel text is English.

## Decisions

### D1. The CLI provides the data, the file system detects changes

The plugin reads changes, specs and artifact states from the `openspec` CLI. Starting Node costs about 300 ms, so the plugin does not poll the CLI. Every 3 seconds it computes a signature with `lib/signature.luau` (file names plus the text of every `tasks.md`). It calls the CLI only when the signature changes, when the block opens, and on refresh.

Accepted limit: editing `proposal.md` or `design.md` does not change the signature. Artifact states depend on which files exist, and file names are part of the signature.

### D2. Files open beside or replace the document pane through a plugin route

`BlockCx.open` cannot choose a placement. The window cx can. So:

1. A default click (or Enter) on a file calls `cx:open(format.file_url(abs_path))` in the block. The url looks like `tern-conspectus:open?path=%2Fhome%2F...`.
2. Choosing "Open in separate pane" from a row's right-click menu calls `cx:open(format.file_url_beside(abs_path))`. The url looks like `tern-conspectus:open_beside?path=%2Fhome%2F...`.
3. `window.luau` registers `tern.route.link` and tracks the pane id of the last file block opened from the panel (`doc_pane`). When `format.parse_open_url(link.url)` returns `(path, separate)`:
   - If a file pane in `cx.session:panes()` already shows `path`, focus it (`cx.layout:focus`), update `doc_pane`, and return `{ handled = true }`.
   - If `separate` is `true`, open with `cx.docs:open(path, { how = "beside" })` and store the returned pane id in `doc_pane`.
   - Otherwise, if `doc_pane` still refers to an existing `"file"` pane, focus it and replace it with `cx.docs:open(path, { how = "replace" })`; if not, open with `cx.docs:open(path, { how = "beside" })`. Store the returned pane id in `doc_pane`.
   - For any other url return `nil`.

The route only affects clicks from the panel. The plugin never writes files.

### D3. Project root

The window command passes the focused pane's cwd as `args[1]` (D7). `init` takes `args[1]`, or `cx.cwd` when `args[1]` is missing or `""`. Then `root.find_root(start, tern.fs.exists)` finds the root. `save` stores the root. On restart `init` uses `saved.root` first.

### D4. Code layout

```
conspectus/
  AGENTS.md            rules for implementing agents
  plugin.toml
  host.luau            the conspectus.dashboard block
  window.luau          palette command and tern-conspectus: route
  lib/                 pure modules; stubs with signatures already exist
    root.luau  tasks.luau  files.luau  signature.luau  cli.luau  bin.luau  format.luau
    view.luau          builds tern.ui nodes from the state (no stub, task 5.1)
  tests/               unit tests, already written; run with scripts/test.sh
    support/           check.luau, fakefs.luau, json.luau
    fixtures/openspec-2.4.1/
  scripts/test.sh
  types/tern.d.luau    Tern API definitions, MIT licensed (types/LICENSE-tern-sdk)
```

The modules in `lib/` (except `view.luau`) never touch `tern`. They receive file access through the `Fs` type in `lib/files.luau`. Their tests run with the plain `luau` CLI.

`plugin.toml` content:

```toml
schema = 1
id = "conspectus"
name = "Conspectus"
version = "0.1.0"
description = "An overview of your OpenSpec changes and specs, inside Tern."
host = "host.luau"
window = "window.luau"

[[blocks]]
id = "dashboard"
title = "Conspectus"
```

### D5. Block state

```luau
type Tab = "changes" | "specs"

type ChangeRow = {
	change: cli.Change,         -- from openspec list --json, after cli.sort_changes
	artifacts: { cli.Artifact }, -- from openspec status; {} until loaded
	files: { string },          -- files.change_files (relative paths)
	tasks: tasks.TasksInfo,     -- tasks.parse of tasks.md, or an empty TasksInfo
	tasks_text: string,         -- bounded snapshot used to detect changes since the last reload
}

type State = {
	root: string?,              -- nil: no OpenSpec root found
	home: string?,              -- home folder used to shorten paths in the header
	start: string,              -- folder the search started from (for the empty state)
	tab: Tab,
	expanded: string?,          -- name of the expanded change
	cursor: number,             -- 1-based index into the current row list (D8)
	rows: { ChangeRow },
	specs: { cli.Spec },
	touched: { [string]: number },
	open_path: string?,         -- absolute path of the last file opened from the panel
	bin: string?,               -- openspec executable found by D9
	bin_tried: { string },      -- what D9 tried, for the error state
	error: { command: string, status: number, message: string }?,
	last_ok: number?,           -- os.time() of the last successful CLI read
	signature: string,
	flash_until: number,        -- os.time() until which the header shows "updated now"
	stopped: boolean,           -- set by unmount
}
```

`save` returns `{ root = state.root, tab = state.tab, expanded = state.expanded }` and nothing else.

### D6. Refresh loop

When `state.root` is set, `init` calls `schedule(state, cx)` once. `schedule` is:

```luau
local function schedule(state, cx)
	tern.timer(3000, function()
		if state.stopped then return end
		local sig = signature.compute(state.root, tern.fs)
		if sig ~= state.signature then
			state.signature = sig
			reload(state, cx)   -- runs the CLI calls, then cx:render()
		end
		schedule(state, cx)
	end)
end
```

`unmount` sets `state.stopped = true`. `reload` runs `cli.list_argv` and `cli.specs_argv` with `tern.process.run` and `timeout_ms = 10000`. Then it runs `cli.status_argv` once for each change whose file list or tasks text changed since the last reload. On success it sets `last_ok`, clears `error`, sets `flash_until = os.time() + 2` and calls `cx:render()`. On failure (`status ~= 0` or `timed_out`) it sets `error` and keeps the old rows. `r` and the refresh button call `reload` directly.

Read `tasks.md` with `tern.fs.read(path, 262144)` and skip files larger than 256 KB.

### D7. Window command

```luau
tern.command({
	id = "dashboard",
	title = "Conspectus: OpenSpec Dashboard",
	keys = { "ctrl+alt+o" },
	run = function(cx)
		for _, p in cx.session:panes() do
			if p.kind == "plugin" and p.title == "Conspectus" then
				cx.layout:focus(p.pane)
				return
			end
		end
		local focused = cx.session:focused()
		local info = focused and cx.session:pane(focused)
		local cwd = (info and info.cwd) or ""
		cx:new_block("conspectus.dashboard", { cwd }, "beside")
	end,
})
```

`title` in the block def returns exactly `"Conspectus"`, so the command can find the pane.

### D8. View and interactions

`lib/view.luau` exports `build(state, ui, now): { main: Node, dock: Node }`. `host.luau` calls it as `view.build(state, tern.ui, os.time())` and sets `font = "sans"` on `tern.block.define` so prose uses Tern's UI face while `ui.code` nodes stay monospace. The `dock` wraps its footer `ui.text` in `ui.col`. The layout follows `mockup/main.png`; `mockup/mockup.md` maps each area to a node and a tone.

Action names. All of them avoid Tern's reserved names.

| Action string on the node | Effect in `event` |
|---|---|
| `tab=changes`, `tab=specs` | set `state.tab`, `state.cursor = 1` |
| `pick=<change name>` | expand that change, or collapse it when it is already expanded, and move `state.cursor` to that card |
| `open_file=<absolute path>` | `state.open_path = path`, then `cx:open(format.file_url(path))` (replaces the tracked document pane if open) |
| `open_file_beside=<absolute path>` | `state.open_path = path`, then `cx:open(format.file_url_beside(path))` (always opens in a separate pane) |
| `Open in separate pane` (table row right-click menu) | same as `open_file_beside` using `ev.item` |
| `refresh` | `reload(state, cx)` |
| `retry` | rerun the root search (D3) and D9, then `reload` |

Keyboard. The "row list" is the list of clickable rows on the current tab, top to bottom: in the Changes tab, each change card, plus each file row of the expanded change right after its card; in the Specs tab, each spec row. `state.cursor` points into it. The row under the cursor gets `tone = "info"` and a leading `▸ ` indicator; the expanded change card keeps `tone = "info"`. Clicking a card or selecting a file/spec row syncs `state.cursor` to that row.

| Key name | Effect |
|---|---|
| `j`, `down` | cursor + 1, stop at the last row |
| `k`, `up` | cursor - 1, stop at 1 |
| `enter` | run the row's action (`pick=…` or `open_file=…`) |
| `tab` | switch tab |
| `r` | `refresh` |
| anything else | return `false` |

Detail nodes of the expanded change are siblings placed right after its card, not children of the card. A click inside a card can then never also toggle the card.

### D9. Finding the openspec executable

`host.luau` tries, in order, and stops at the first success:

1. Run `cli.version_argv("openspec")`. Success when `status == 0`. Then `bin = "openspec"`.
2. Run `bin.login_shell_argv(tern.getenv("SHELL"))` with `timeout_ms = 5000`. Take `bin.parse_command_v(stdout)`. When it returns a path, run `cli.version_argv(path)`; success when `status == 0`.
3. When `tern.fs.exists("conspectus.json")`, decode it with `tern.json.decode(tern.fs.read("conspectus.json"))` and take `bin.config_bin(data)`. Run `cli.version_argv(path)`; success when `status == 0`.

If `tern.process.run` raises (for example "not found"), wrap the call in `pcall` and treat it as a failure. Record every attempt in `state.bin_tried`. When all three fail, set `state.error` with the message from D10.

### D10. Panel text

All panel text is English. Use these strings exactly:

| Where | Text |
|---|---|
| Header title | `OpenSpec` |
| Live indicator | `live`, or `updated now` while `os.time() < flash_until` |
| Tabs | `Changes <n>`, `Specs <n>` |
| Summary tiles | `open changes`, `tasks done`, `ready to archive` |
| Change without tasks | `No tasks yet` |
| Complete change badge | `ready to archive` |
| Detail label | `Next` |
| Open file tag | `open` |
| Spec row | `1 requirement` or `<n> requirements`; touched badge `1 open change` or `<n> open changes` |
| Specs tab hint | `Current specs in openspec/specs/. A badge marks specs that open changes touch.` |
| Footer | `j k move · ⏎ open · tab tab · r refresh` with the keys as `key` spans |
| No root | title `No openspec/ folder`; text `Searched from <start> up to the filesystem root. To start, run this command in the project root.`; code `openspec init`; button `Retry` |
| CLI not found | title `Can't find openspec`; line `<command> · exit <status>`; text `Searched the daemon PATH, your login shell and conspectus.json. Create conspectus.json in the plugin folder with {"openspec_bin": "/path/to/openspec"}.` |
| Stale data label | `Last good data · <HH:MM>` |
| No open changes | title `No open changes`; text `All changes are archived. The <n> current specs are in the Specs tab. To propose a new change, run one of these commands.`; codes `/opsx:propose`, `openspec new change <name>` |

The panel shows file content as is. It does not translate task titles or file names.

### D11. Theme

No theme switch. Nodes use only the tones listed in the Context and no fixed colors. Tern's active theme supplies the colors, so the panel follows Tern's light or dark theme.

### D12. Publishing

The plugin will live in a public repository. The README is written later, in change `prepare-public-launch`. Its "The name" section uses this text:

> **Conspectus** (/kənˈspɛktəs/, "kon-SPEK-tus") is a Latin word that English has used since the 19th century. It means a general view, or a summary of a subject. It comes from the Latin verb *conspicere*, "to observe", made of *con-* and *specere*, "to look". The word *specification* shares that root: it comes from *species*, which also derives from *specere*. Conspectus gives you an overview of the specs and changes of an OpenSpec project, right inside Tern.

### D13. Language

Everything in the repository is in English: code, comments, tests, panel text, documentation and OpenSpec artifacts. This rule also applies to future changes.

## Risks / Trade-offs

- **The installed Tern differs from `types/tern.d.luau`.** Task 1.2 regenerates the file from the installed Tern and compares it. Differences in the APIs listed above stop the work until the human decides.
- **The checked-in definitions file does not load.** The file generated by the installed Tern CLI matched it byte for byte, but `luau-lsp` reports a duplicate `PaneEvent` declaration and a recursive-type error. Task 1.3 repairs these declarations without changing any API in the Verified API tables; its analyzer check confirms the definitions load before the host and window checks.
- **The route takes longer than 50 ms.** Tern then shows an error toast and opens the file the default way. Task 2.5 checks it by hand.
- **`tab` does not reach the block.** A window binding may take it. Task 2.5 checks it by hand.
- **`os.time` is missing in Tern's Luau sandbox.** `format.age` and the live indicator need it. Task 1.2 checks it.
- **Slow login shell.** D9 uses a 5 second timeout and reads only the last line.

## Open Questions

- Does a theme change apply while the panel is open? Task 6.2 answers it by hand.
- Which license? The author decides before change `add-community-health-files`.
