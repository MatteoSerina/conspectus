# Mockup of the Conspectus panel

This mockup guides the implementation of the block `conspectus.dashboard`.
The interactive canvas is at https://claude.ai/artifact/69ZtWdWBn3SBefWE6eW7zb.
The images in this folder are screenshots of that canvas.

## How to read the mockup

1. The mockup fixes structure, content, order of elements and behavior.
2. The mockup does not fix colors, fonts or pixel sizes. The block uses `tern.ui` nodes and the tones of the Tern theme (see "Tones").
3. The data are examples. The block reads real data from the `openspec` CLI and from `tasks.md`.
4. In `main.png` the right pane is Tern's native file block. The plugin opens it through the route of D2 in `design.md` and does not implement it. The mockup shows it only to show where a file click lands.
5. The "Mockup demo" box at the top right exists only in the canvas. The plugin does not contain it.
6. The plugin does not draw the window frame, Tern's tabs or a status bar.
7. Labels in capitals above the panes, such as "TO IMPLEMENT", are notes for you. They are not part of the panel.

## Files

| File | What it shows |
|---|---|
| `main.png` | The panel on the "Changes" tab with the change `add-openspec-dashboard` expanded, beside the native file block showing `tasks.md` |
| `light-theme.png` | The same panel with a light Tern theme. For brevity it shows only three task groups and three changes |
| `states.png` | Three panel states: project without OpenSpec, CLI failing, no open changes |

## Panel structure, top to bottom

Each item names the requirement of `specs/openspec-dashboard/spec.md` that describes it, and the suggested `tern.ui` builder.

1. **Header.** Title "OpenSpec", project root shortened with `~`, "live" indicator, refresh button. Builders: `ui.row` with `ui.text`, `ui.badge`, `ui.button` (icon only, `actions = { click = "refresh" }`). Requirements: Finding the project root, Automatic refresh.
2. **Tabs.** "Changes" and "Specs", each with its count. Builders: two `ui.button`s with `on = true` on the active tab and `actions = { click = "tab=changes" }` or `"tab=specs"`. Requirements: Progress of open changes, Spec list.
3. **Summary.** Three tiles: open changes, tasks done, ready to archive. Below them the overall bar with its percentage. Builders: `ui.stats`, then `ui.progress`. Requirement: Progress of open changes.
4. **Change cards.** One card per change. The card shows:
   1. the change name and the time since its last change (`format.age` of `lastModified`), as the card head and `meta`;
   2. the task bar with the text `done/total`, or "No tasks yet" when `tasks.md` is missing;
   3. four badges for proposal, specs, design and tasks;
   4. the badge "ready to archive" when all tasks are ticked.
   Builders: `ui.card` with `actions = { click = "pick=<name>" }`, `ui.progress`, `ui.row` of `ui.badge`. Requirements: Progress of open changes, Artifact states.
5. **Details of the expanded change.** Placed right after its card, as siblings (D8). They show:
   1. the "Next" box with the first unticked task;
   2. one row per `## N. Title` group of `tasks.md`, with a bar and a count;
   3. the markdown files of the change. The file open in the native block carries the tag "open".
   Builders: `ui.text`, `ui.row` with `ui.progress`, `ui.table` with selectable rows (`select` opens/replaces the document pane) and right-click menu `"Open in separate pane"`. Requirements: Change details, Opening files in the native block.
6. **Specs tab.** One row per spec with id and requirement count. A badge marks specs touched by open changes, for example "2 open changes" on `auth`. Builders: `ui.table` with selectable rows, right-click menu `"Open in separate pane"`, and badge cells for touched specs. Requirement: Spec list.
7. **Footer.** Key hints: `j k` move, `⏎` open, `tab` tab, `r` refresh. Builder: `ui.col` wrapping `ui.text` with `key` spans, in the view's `dock`. Requirement: Keyboard navigation.

## Tones

The block uses no fixed colors. It uses only the `tern.ui` tones below, and the active Tern theme supplies the colors. So the panel works with light and dark themes without a theme switch.

| Element in the mockup | Tone |
|---|---|
| Bar of a change/group/summary in progress, row under the keyboard cursor, expanded change card, `Next` box, tag "open" | `info` |
| Bar of a complete change, artifact badge `done`, badge "ready to archive", "live" dot, "ready to archive" tile | `success` |
| Artifact badge `ready` | `neutral` |
| Artifact badge `blocked`, secondary text, stale data | `muted` |
| Badge "N open changes" in the Specs tab, CLI error box | `warning` |

Artifact badges also differ by icon: a check for `done`, an empty circle for `ready`, a lock for `blocked`. So the state stays readable without telling colors apart.

## Interactions to reproduce

1. A click on a collapsed card expands it and collapses the one expanded before. A click on the expanded card collapses it.
2. A click on a file opens it beside the panel through the `tern-conspectus:` route (D2), replacing the document pane previously opened from the panel by default. Right-clicking a file or spec row offers "Open in separate pane" to open it in an additional pane. The panel stays open and tags the file "open".
3. When an agent ticks a task in `tasks.md`, the change bar, the "Next" box, the group bar and the summary update within 5 seconds.
4. After a refresh with new data, the "live" indicator shows "updated now" for about 2 seconds.

## States, in `states.png`

1. **Project without OpenSpec.** The panel shows the folder it searched from, the command `openspec init` and the "Retry" button.
2. **CLI failing.** A box with tone `warning` shows the command tried, its exit code and an example of `conspectus.json` with `openspec_bin`. Below it the panel shows the last good data, dimmed, with the time it was read.
3. **No open changes.** The "Changes" tab shows "No open changes" and the commands `/opsx:propose` and `openspec new change <name>`.
