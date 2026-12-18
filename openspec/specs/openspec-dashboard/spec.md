# openspec-dashboard Specification

## Purpose

The Conspectus panel in Tern shows the changes and specs of the current project, shows the progress of open changes, and opens markdown files in Tern's native file block.

## Requirements

### Requirement: Opening the panel

The plugin SHALL offer the palette command "Conspectus: OpenSpec Dashboard" with the default shortcut `ctrl+alt+o`. The command SHALL open the block `conspectus.dashboard` beside the focused pane. When a Conspectus panel is already open in the session, the command SHALL focus that panel instead of opening another one.

#### Scenario: First open

- **WHEN** the user runs "Conspectus: OpenSpec Dashboard" and no Conspectus panel is open
- **THEN** Tern opens the block `conspectus.dashboard` beside the focused pane

#### Scenario: Panel already open

- **WHEN** the user runs "Conspectus: OpenSpec Dashboard" and a Conspectus panel is already open
- **THEN** Tern focuses the existing panel and opens no second panel

### Requirement: Finding the project root

The panel SHALL find the OpenSpec root by walking up from the focused pane's working directory to the first folder that contains `openspec/`. The panel SHALL show the root in its header, with the home folder shortened to `~`. The panel SHALL remember the root after a restart of the Tern daemon.

#### Scenario: Project with OpenSpec

- **WHEN** the panel starts from `/repo/src/app` and `/repo/openspec/` exists
- **THEN** the panel uses `/repo` as the root

#### Scenario: Project without OpenSpec

- **WHEN** no parent folder contains `openspec/`
- **THEN** the panel shows "No openspec/ folder", the folder it started from, the command `openspec init` and a "Retry" button, as in state 1 of `mockup/states.png`

### Requirement: Progress of open changes

The "Changes" tab SHALL show a card for each change in `openspec/changes/`, except `archive/`. Each card SHALL show the change name, the time since its last change, the tasks done over the total and a progress bar.

#### Scenario: Change with tasks

- **WHEN** the `tasks.md` of a change has 3 ticked checkboxes out of 8
- **THEN** the card shows `3/8` and a progress bar at 37%

#### Scenario: Change without tasks

- **WHEN** a change has no `tasks.md` yet
- **THEN** the card shows "No tasks yet" instead of the bar

#### Scenario: Complete change

- **WHEN** every checkbox of `tasks.md` is ticked
- **THEN** the card shows a full bar with tone `success` and the badge "ready to archive", and the summary counts the change as ready to archive

#### Scenario: No open changes

- **WHEN** `openspec/changes/` contains only `archive/`
- **THEN** the "Changes" tab shows "No open changes" and the commands to propose one, as in state 3 of `mockup/states.png`

### Requirement: Progress summary

Above the cards, the "Changes" tab SHALL show the number of open changes, the tasks done over all tasks, the number of changes ready to archive, and an overall progress bar with its percentage.

#### Scenario: Summary of three changes

- **WHEN** the open changes have 7/26, 3/8 and 12/12 tasks done
- **THEN** the summary shows 3 open changes, `22/46` tasks done, 1 ready to archive and an overall bar at 47%

### Requirement: Card order

The "Changes" tab SHALL list in-progress changes first, then complete changes, then changes without tasks. Inside each group it SHALL list the most recently changed first, then by name.

#### Scenario: Mixed states

- **WHEN** the project has a complete change, a change without tasks and a change in progress
- **THEN** the cards appear in this order: in progress, complete, without tasks

### Requirement: Artifact states

Each card in the "Changes" tab SHALL show a badge for each artifact of the schema: proposal, specs, design and tasks. Each badge SHALL show the state reported by `openspec status`: `done`, `ready` or `blocked`. Each state SHALL have its own icon, so the user can tell them apart without colors.

#### Scenario: Freshly proposed change

- **WHEN** a change has only `proposal.md`
- **THEN** the proposal badge shows `done`, the specs and design badges show `ready`, and the tasks badge shows `blocked`

### Requirement: Change details

A click on a card SHALL expand the details of that change and collapse the previously expanded one. The details SHALL show the first unticked task under the label "Next", one row per `## N. Title` group of `tasks.md` with a bar and a count, and the markdown files of the change. The file open in the native block SHALL carry the tag "open".

#### Scenario: Expanding a change

- **WHEN** the user clicks the card of `add-openspec-dashboard`
- **THEN** the panel shows the "Next" box, the task group rows and the files `proposal.md`, `design.md`, `tasks.md` and `specs/openspec-dashboard/spec.md`, as in `mockup/main.png`

#### Scenario: Collapsing

- **WHEN** the user clicks the expanded card again
- **THEN** the details close

#### Scenario: All tasks done

- **WHEN** the change has no unticked task
- **THEN** the details do not show the "Next" box

### Requirement: Spec list

The "Specs" tab SHALL show one row per spec in `openspec/specs/`, with the spec id and its requirement count. When one or more open changes contain `specs/<id>/spec.md`, the row SHALL show a badge with the number of those changes.

#### Scenario: Specs present

- **WHEN** `openspec/specs/auth/spec.md` has 2 requirements
- **THEN** the "Specs" tab shows the row `auth` with the text "2 requirements"

#### Scenario: Spec touched by open changes

- **WHEN** two open changes contain `specs/auth/spec.md`
- **THEN** the row `auth` shows the badge "2 open changes"

### Requirement: Opening files in the native block

The panel SHALL open markdown files in Tern's native file block, beside the panel when none opened from the panel is active. Opening another file SHALL replace the previously opened document pane by default, while a right-click action "Open in separate pane" SHALL open it in an additional pane. The plugin SHALL NOT write files under `openspec/`.

#### Scenario: Opening an artifact

- **WHEN** the user clicks `design.md` under a change, or selects it and presses Enter, and no document opened from the panel is open
- **THEN** Tern opens `openspec/changes/<change>/design.md` in the native file block, beside the panel

#### Scenario: Replacing the previously opened document

- **WHEN** a document opened from the panel is already open and the user clicks a different file (or selects it and presses Enter)
- **THEN** Tern replaces that document pane with the newly selected file instead of opening an additional pane

#### Scenario: Opening in a separate pane from the context menu

- **WHEN** the user right-clicks a file row or spec row and chooses "Open in separate pane"
- **THEN** Tern opens that file in a new native file block beside the panel, leaving the existing document pane open

#### Scenario: Opening a spec

- **WHEN** the user clicks the row `auth` in the "Specs" tab
- **THEN** Tern opens `openspec/specs/auth/spec.md` in the native file block

#### Scenario: File already open

- **WHEN** a file block already shows the clicked file
- **THEN** Tern reuses that block instead of opening another one

### Requirement: Keyboard navigation

The panel SHALL respond to `j`, `k` and the arrow keys by moving the selection, to Enter by opening the selected row, to Tab by switching tab and to `r` by refreshing. The panel footer SHALL remind these keys.

#### Scenario: Opening with the keyboard

- **WHEN** the panel has focus, the user selects `tasks.md` with `j` and presses Enter
- **THEN** Tern opens `tasks.md` in the native file block

### Requirement: Automatic refresh

The panel SHALL refresh within 5 seconds when a change appears, disappears or changes its `tasks.md`, and when a spec appears or disappears. The panel SHALL also refresh on the `r` key and on the refresh button in its header. After a refresh with new data, the header indicator SHALL show "updated now" for about 2 seconds, then "live" again. The panel SHALL stop watching files when the user closes its pane.

#### Scenario: An agent ticks a task

- **WHEN** an agent changes `- [ ] 2.1` into `- [x] 2.1` in the `tasks.md` of a change
- **THEN** within 5 seconds the change card, the "Next" box, the group row and the summary show the new progress

#### Scenario: New change

- **WHEN** the user creates a change with `openspec new change add-foo`
- **THEN** within 5 seconds the "Changes" tab shows the card `add-foo`

#### Scenario: Pane closed

- **WHEN** the user closes the panel's pane
- **THEN** the plugin runs no more checks and no more CLI calls for that panel

### Requirement: CLI errors

The plugin SHALL look for the `openspec` executable in this order: on the Tern daemon's PATH, in the user's login shell, in the `openspec_bin` key of the optional file `conspectus.json` in the plugin folder. When no option works or the CLI fails, the panel SHALL show the command it tried, its exit code and a hint. The panel SHALL keep showing, dimmed, the last good data and the time it was read.

#### Scenario: CLI missing

- **WHEN** the Tern daemon finds no `openspec` on its PATH, the login shell does not find it either, and `conspectus.json` does not exist
- **THEN** the panel shows "Can't find openspec", the command it tried, the exit code and an example of `conspectus.json` with `openspec_bin`, as in state 2 of `mockup/states.png`

#### Scenario: CLI found through the login shell

- **WHEN** the daemon's PATH has no `openspec`, but `$SHELL -lc 'command -v openspec'` prints `/home/u/.nvm/versions/node/v22/bin/openspec`
- **THEN** the panel uses that path and shows the data without errors

### Requirement: Panel language

All panel text SHALL be in English: labels, tabs, empty states, error messages and key hints. The panel SHALL NOT translate the content of project files, such as task group titles.

#### Scenario: Project written in another language

- **WHEN** `tasks.md` contains the group `## 1. Setup e verifica delle API`
- **THEN** the panel shows the label "Next" and the group title as it is, `1. Setup e verifica delle API`

### Requirement: Consistent look with the Tern theme

The panel SHALL use only `tern.ui` nodes and their tones (`info`, `accent`, `success`, `warning`, `muted`, `neutral`, `error`), or no tone. The panel SHALL NOT use fixed colors. So the panel follows the light or dark theme active in Tern and offers no theme switch.

#### Scenario: Light theme

- **WHEN** Tern uses a light theme
- **THEN** the panel shows the light theme colors and every text stays readable, as in `mockup/light-theme.png`

#### Scenario: Theme change

- **WHEN** the user changes the theme in Tern while the panel is open
- **THEN** the panel takes the new theme without being reopened
