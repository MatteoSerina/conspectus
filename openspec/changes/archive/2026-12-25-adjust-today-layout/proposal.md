# Proposal

## Why

When the user opens a capability tile in "Product today", the panel shows the capability index on the left and the list of requirements on the right. Two problems:

- The left rail (the "Product today" entry and the open changes with their progress) is always 232 px wide, even while the user reads a capability's requirements. That width is missing from the index and from the requirements, so long capability ids get cramped next to the fixed-width requirements panel.
- The index header ends with "marks show what open changes touch": a long sentence that explains an interaction which should be intuitive on its own. It crowds the header and adds no information.

## What Changes

- Capability tiles keep their content width and wrap, so every id shows in full (no truncation, no ellipsis). When the rail is closed, the index and the requirements get the freed space, so titles stay readable on any pane width.
- The left rail collapses to just the Conspectus mark when a capability's requirements are open. Clicking the mark reopens the rail; selecting "Product today" reopens it too.
- The index header drops " · marks show what open changes touch"; it now shows only "<n> · A to Z".

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `openspec-dashboard`: today view layout — collapsible rail and shorter index header.

## Impact

- `lib/view.luau`: rail collapse, brand as toggle button, header text.
- `conspectus.css`: styles for the collapsed rail.
- `host.luau`: `rail_toggle` event, collapse when a tile opens, reopen on "Product today", save/restore of the collapsed state.
- `lib/state.luau`: new `rail_collapsed` field.
- `tests/rail_toggle_test.luau`: view-level test of the collapsed rail.
