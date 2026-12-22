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

The panel SHALL show a rail on its left side. The rail SHALL list the entry "Product today" first, then one entry for each change in `openspec/changes/`, except `archive/`. Each change entry SHALL show the change name, the tasks done over the total and a progress bar.

#### Scenario: Change with tasks

- **WHEN** the `tasks.md` of a change has 3 ticked checkboxes out of 9
- **THEN** the rail entry of the change shows `3/9 tasks` and a progress bar at 33%

#### Scenario: Change without tasks

- **WHEN** a change has no `tasks.md` yet
- **THEN** the rail entry shows "no tasks yet" and no bar

#### Scenario: Complete change

- **WHEN** every checkbox of `tasks.md` is ticked and the change has no review signal
- **THEN** the rail entry shows a full bar with tone `success` and the pill "ready to archive"

#### Scenario: No open changes

- **WHEN** `openspec/changes/` contains only `archive/`
- **THEN** the rail shows "Open changes · 0" and the text "No open changes. Propose one with /opsx:propose or openspec new change <name>."

### Requirement: Card order

The rail SHALL list in-progress changes first, then complete changes, then changes without tasks. Inside each group it SHALL list the most recently changed first, then by name.

#### Scenario: Mixed states

- **WHEN** the project has a complete change, a change without tasks and a change in progress
- **THEN** the rail lists them in this order: in progress, complete, without tasks

### Requirement: Artifact states

When a change is selected, the panel SHALL show a button for its proposal, design and tasks. Each button SHALL show the state reported by `openspec status` as text: "done" for `done`, "not written" for `ready` and "blocked" for `blocked`.

#### Scenario: Freshly proposed change

- **WHEN** the selected change has only `proposal.md`
- **THEN** the Proposal button shows "done", the Design button shows "not written" and the Tasks button shows "blocked"

### Requirement: Opening files in the native block

The panel SHALL open every markdown file with Tern's native file block, beside the panel. A requirement card or a review signal SHALL open its file at its line. The plugin SHALL NOT write files under `openspec/`.

#### Scenario: Opening an artifact

- **WHEN** a change is selected and the user presses `d`, or clicks the Design button
- **THEN** Tern opens `openspec/changes/<change>/design.md` in the native file block, beside the panel

#### Scenario: Opening a requirement at its line

- **WHEN** the user clicks the card "Session lifetime" in the change view of `fix-login-timeout`
- **THEN** Tern opens `openspec/changes/fix-login-timeout/specs/auth/spec.md` at the line of `### Requirement: Session lifetime`

#### Scenario: Opening a spec

- **WHEN** the today view shows the requirements of `auth` and the user clicks the card "Login"
- **THEN** Tern opens `openspec/specs/auth/spec.md` at the line of `### Requirement: Login`

#### Scenario: File already open

- **WHEN** a file block already shows the clicked file
- **THEN** Tern reuses that block instead of opening another one and moves it to the clicked line

#### Scenario: Opening in a separate pane from the context menu

- **WHEN** the user right-clicks a file row or spec row and chooses "Open in separate pane"
- **THEN** Tern opens that file in a new native file block beside the panel, leaving the existing document pane open

#### Scenario: Replacing the previously opened document

- **WHEN** a document opened from the panel is already open and the user clicks a different file (or selects it and presses Enter)
- **THEN** Tern replaces that document pane with the newly selected file instead of opening an additional pane

### Requirement: Keyboard navigation

The panel SHALL respond to these keys: up and down or `k` and `j` move the cursor; left and right or `h` and `l` switch between the rail and the map; Enter opens the item under the cursor; `n` moves to the next review signal; `p`, `d` and `t` open the proposal, design and tasks; `/` starts the filter; Escape clears the filter or goes back to "Product today"; `r` refreshes. The footer SHALL remind these keys.

#### Scenario: Moving through the rail

- **WHEN** the cursor is on "Product today" in the rail and the user presses `j`
- **THEN** the panel selects the first change of the rail and shows its change view

#### Scenario: Opening with the keyboard

- **WHEN** the panel has focus, the user moves the cursor to a requirement card with `j` and presses Enter
- **THEN** Tern opens the file of that requirement at its line

#### Scenario: Opening a signal with the keyboard

- **WHEN** a change with review signals is selected, the user presses `n` and then Enter
- **THEN** Tern opens the file of the first signal at its line

### Requirement: Automatic refresh

The panel SHALL reload within 5 seconds when any markdown file of an open change or any current spec changes, appears or disappears. It SHALL also reload on the `r` key. After a reload it SHALL keep the selected change and capability. The panel SHALL stop watching files when the user closes its pane.

#### Scenario: The user fixes an artifact

- **WHEN** the user adds the missing `THEN` step to the scenario "Expired" and saves the file
- **THEN** within 5 seconds the review signal of that scenario disappears and the change stays selected

#### Scenario: An agent ticks a task

- **WHEN** an agent changes `- [ ] 2.1` into `- [x] 2.1` in the `tasks.md` of a change
- **THEN** within 5 seconds the rail entry of the change shows the new progress

#### Scenario: New change

- **WHEN** the user creates a change with `openspec new change add-foo`
- **THEN** within 5 seconds the rail shows the entry `add-foo`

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

The panel SHALL use `tern.ui` nodes and `el` nodes styled by `conspectus.css`. The stylesheet SHALL scope every rule to the Conspectus block and SHALL use only Tern theme variables, never fixed colors. So the panel follows the light or dark theme active in Tern and offers no theme switch. The panel SHALL fill its pane in both directions: the key footer SHALL sit at the bottom of the pane at all times.

#### Scenario: Light theme

- **WHEN** Tern uses a light theme
- **THEN** the panel shows light colors and every text stays readable, as in `mockup/today.png` and `mockup/change.png`

#### Scenario: Few tiles

- **WHEN** the today view shows fewer tiles than fit the pane
- **THEN** the panel still fills the pane and the key footer sits at its bottom

#### Scenario: Theme change

- **WHEN** the user changes the theme in Tern while the panel is open
- **THEN** the panel takes the new theme without being reopened

### Requirement: Capability index

When "Product today" is selected, the panel SHALL show one tile per current spec, sorted by id. Each tile SHALL show the capability id, its requirement count and, for each kind of change that open changes make to it, a mark with the count: `+` added, `~` modified, `−` removed, `↷` renamed. A tile SHALL be as wide as its id needs, so tiles MAY have different widths.

#### Scenario: Index of a project

- **WHEN** the project has 40 specs and `fix-login-timeout` adds one requirement to `audit-log`
- **THEN** the today view shows 40 tiles and the tile `audit-log` shows the mark `+1`

#### Scenario: Long capability id

- **WHEN** a capability id is longer than the ids around it
- **THEN** its tile is wide enough to show the id in full, while the narrower tiles stay narrower

#### Scenario: Project without specs

- **WHEN** `openspec/specs/` is empty
- **THEN** the today view shows "No specs yet. Specs appear here after the first change is archived."

### Requirement: Capability requirements

When the user picks a tile, the panel SHALL show the requirements of that capability next to the index, one card per requirement, in spec order. Each card SHALL show the requirement name, the first two lines of its text and the names of its first four scenarios.

#### Scenario: Picking a capability

- **WHEN** the user clicks the tile `auth`
- **THEN** the panel shows five cards, from "Login" to "Password reset", as in `mockup/today.png`

#### Scenario: Many scenarios

- **WHEN** a requirement has 24 scenarios
- **THEN** its card lists the first four scenario names and the line "20 more scenarios"

### Requirement: Change sections

When a change is selected, the panel SHALL show one section for each capability the change touches, and no section for the others. Each section SHALL show the capability id, the requirement count before and after the change, and the count of each kind of delta. The requirements the change does not touch SHALL appear as one line of names.

#### Scenario: Small change

- **WHEN** the user selects `fix-login-timeout`, which touches `auth` and `audit-log`
- **THEN** the panel shows the sections `auth` with "5 → 5 requirements" and `audit-log` with "4 → 5 requirements", as in `mockup/change.png`

#### Scenario: Big change

- **WHEN** the user selects a change that touches more than 3 capabilities
- **THEN** every section starts folded, and the sections with review signals come first, then new capabilities, then the others from A to Z

#### Scenario: New capability

- **WHEN** a change adds requirements to a capability that has no current spec
- **THEN** its section shows the pill "new capability" and a dashed border

### Requirement: Requirement cards

In a change section, the panel SHALL show one card per delta, in delta order, marked `+` added, `~` modified, `−` removed or `↷` renamed. A modified card SHALL mark added, changed and removed scenarios, and SHALL show a word diff when the text changed. Hovering a card SHALL show its full text and every scenario.

#### Scenario: Modified text

- **WHEN** a change modifies "Session lifetime" from 8 hours to 4 hours
- **THEN** the card shows "8" struck through and "4" highlighted

#### Scenario: Renamed requirement

- **WHEN** a change renames "Password reset" to "Password recovery"
- **THEN** the card shows "Password recovery" with the mark `↷` and the line "renamed from Password reset"

### Requirement: Review signals from openspec validate

For the selected change, the panel SHALL run `openspec validate` and show each issue as a review signal: an `ERROR` blocks the archive, any other level asks for a check. A change without a `specs/` folder SHALL show no signal for having no deltas.

#### Scenario: Scenario without THEN

- **WHEN** the scenario "Expired" of "Session expiry message" has no `THEN` step
- **THEN** the panel shows the signal `Session expiry message: scenario "Expired" has no THEN` with the location `auth/spec.md:5`

#### Scenario: Change with only a proposal

- **WHEN** the user selects `add-wishlist-sharing`, which has only `proposal.md`
- **THEN** the panel shows "This change does not change any spec yet", the artifact states and an "Open proposal" button, and no review signal

### Requirement: Review signals of Conspectus

The panel SHALL add its own signals: a MODIFIED, REMOVED or RENAMED delta whose requirement does not exist blocks the archive and names the closest existing requirement; a MODIFIED text with unchanged scenarios, a removed requirement that another open change names, and a requirement that another open change also changes ask for a check.

#### Scenario: Requirement not found

- **WHEN** `add-gift-cards` modifies "Apply discount code" and `checkout` has "Discount codes" instead
- **THEN** the panel shows the blocking signal `Apply discount code: does not exist in checkout. Closest: "Discount codes"`

#### Scenario: Text changed, scenarios unchanged

- **WHEN** a change modifies the text of "Session lifetime" and keeps its scenarios as they are
- **THEN** the panel shows the signal `Session lifetime: the text changed, but the scenarios did not`

#### Scenario: Removed but still named

- **WHEN** a change removes "Remember me" and the `design.md` of another open change contains "Remember me"
- **THEN** the panel shows a signal with the location of that line in the other change

### Requirement: Review signal list

The change view SHALL list its review signals above the sections: blocking signals first, then the others. Each signal SHALL show its level, the requirement name, the problem and the location. The rail entry of each change SHALL show the count of its signals.

#### Scenario: Signals in the rail

- **WHEN** `fix-login-timeout` has 4 signals that ask for a check
- **THEN** its rail entry shows the pill "4 to check"

### Requirement: Filter

The `/` key SHALL start a filter. The typed text SHALL keep only the tiles whose capability id contains it, and in the change view only the sections whose id contains it or the cards whose name contains it, ignoring case. Escape SHALL clear the filter.

#### Scenario: Filtering the index

- **WHEN** the user types `/` and then `aud`
- **THEN** the index shows only the tile `audit-log`

#### Scenario: No match

- **WHEN** the filter matches no capability
- **THEN** the index shows `No capability matches "<filter>".`

### Requirement: Keyboard in the capability index

In the capability index, all four arrow keys SHALL move the cursor as in a matrix. Up and down or `k` and `j` SHALL move the cursor one row. Left and right or `h` and `l` SHALL move the cursor one tile sideways; left SHALL go back to the rail when the cursor is already in the first column, and right SHALL stay at the end of a row.

#### Scenario: Moving sideways in the index

- **WHEN** the index has about 3 tiles per row and the cursor is on the second tile of the first row
- **THEN** the left arrow selects the first tile of the row and the right arrow selects the third tile

#### Scenario: Moving one row in the index

- **WHEN** the index has about 3 tiles per row and the cursor is on the first tile of the first row
- **THEN** the down arrow selects the first tile of the second row and the up arrow stays

#### Scenario: Leaving the index to the rail

- **WHEN** the cursor is on the first tile of a row in the index
- **THEN** the left arrow switches back to the rail

### Requirement: Remembered selection

The panel SHALL remember the selected change and the capability open in the today view after a restart of the Tern daemon.

#### Scenario: Restart

- **WHEN** `fix-login-timeout` is selected and the Tern daemon restarts
- **THEN** the panel opens again with `fix-login-timeout` selected

### Requirement: Product name and icon

The panel SHALL show the Conspectus mark and the name "Conspectus" at the top of the rail, above "Product today". The panel SHALL draw the mark with its own styles in the theme colors: the filled cells in the text color, the top right cell in the accent color.

#### Scenario: Panel open

- **WHEN** the user opens the panel in a project with an `openspec/` folder
- **THEN** the top of the rail shows the mark and "Conspectus", above "Product today", as in `mockup/identity.png`

#### Scenario: Dark theme

- **WHEN** Tern uses a dark theme
- **THEN** the filled cells of the mark use the light text color of the theme and the top right cell keeps the accent color

#### Scenario: No openspec folder

- **WHEN** the panel finds no `openspec/` folder
- **THEN** the empty state shows the mark and "Conspectus" above its message

### Requirement: Palette glyph

The plugin manifest SHALL set the Tern glyph `grid` as the plugin icon, so the command palette shows it next to the Conspectus command.

#### Scenario: Command palette

- **WHEN** the user opens the command palette and types "OpenSpec"
- **THEN** the command "OpenSpec: Dashboard" shows the `grid` glyph
