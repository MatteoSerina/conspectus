# Design

Decisions for `adjust-today-layout`.

## D1. Files

```
lib/state.luau   State gains `rail_collapsed: boolean`
lib/view.luau    brand toggles the rail; rail renders only the mark when collapsed; shorter index header
conspectus.css   styles for the collapsed rail
host.luau        `rail_toggle` event, auto-collapse when a tile opens, reopen on "Product today", save/restore
tests/rail_toggle_test.luau  view test of the collapsed rail
```

## D2. State

`State` gains `rail_collapsed: boolean`, default `false`. `init` reads it from the saved pane state (`false` when missing), and `save` stores it. A reload does not reset it.

## D3. View

- `view.brand(ui)` gets `actions = { click = "rail_toggle" }` and `title = "Show/hide the sidebar"`. The mark is always clickable, open or closed.
- `view.rail(state, ui)` adds class `cs-collapsed` when `state.rail_collapsed`. When collapsed it renders only the brand mark: the "Product today" entry, the rail head and the change list are not rendered.
- The index header of the today view shows `#m.tiles .. " · A to Z"`; the segment " · marks show what open changes touch" is removed.

## D4. Host

- Clicking the brand runs effect `rail_toggle`: `host.luau` toggles `state.rail_collapsed`.
- Opening a requirement document (click on a requirement card, which has `item.path`) in "today" mode sets `state.rail_collapsed = true` before opening the document beside the panel. Clicking a capability tile loads its cards but does not collapse the rail.
- Selecting rail entry 1 ("Product today") sets `state.rail_collapsed = false`; Escape going back to "Product today" reopens the rail through the same `rail` effect.

## D5. Stylesheet

No fixed colors: every rule stays scoped to the Conspectus block and uses theme variables. `.cs-rail.cs-collapsed` is `flex: 0 0 52px` (the width of the mark); entries and rail head are `display: none`; the brand is centered and its name hidden. The rail width is in pixels because Tern's theme exposes no width variables.

## Tiles

Capability tiles keep the product-map behavior (decision A2 of the archived `replace-dashboard-with-product-map` design): the index is a wrapping flex row, each tile is as wide as its id needs, ids are never truncated or ellipsized, and tiles may have different widths. The collapsed rail simply gives that row more width, so long titles stay readable.

## Risks / Trade-offs

- With the rail collapsed the keyboard cursor can rest on a hidden rail entry; a click on the mark reopens the rail and makes every entry reachable again.
- The mark width `52px` is a fixed size in the stylesheet; if the mark grid grows, adjust the value.
