# Design

This design is written for an implementing agent. It continues the design of `replace-dashboard-with-product-map`, which ends at D27, so its decisions start at D28. The Luau code below was type-checked with `luau-lsp` against `types/tern.d.luau`, inside the view of that change. The CSS below was rendered in a browser with light and dark theme values to make `mockup/identity.png`. Copy both exactly. When reality differs from this document, stop and ask the human (see `AGENTS.md`).

## Context

The user chose the **Tile C** icon among five concepts. Look at `mockup/identity.png` and read `mockup/mockup.md` before you start.

### Verified facts

| Fact | Source |
|---|---|
| The manifest key `icon` takes the name of a Tern glyph, not an image file. An unknown or absent name becomes `puzzle`. | Tern docs, Packages page, checked on 2026-12-21 |
| Tern shows the plugin `icon` only in the command palette. | Tried by the human in Tern on 2026-12-21 |
| `grid` is a glyph name of Tern. | `go/tern/ui/icons.go` in the official SDK `stencil-hq/tern-sdk`, main branch of 2026-12-20 |
| The `icon` node draws a named glyph, such as `ui.node("icon", { name = "success", tone = "success" })`. | Tern docs, Elements page |
| The `image` node draws an image from a blob. The docs give no way to switch it between a light and a dark theme. | Tern docs, Elements page; `BlockCx.blob` in `types/tern.d.luau` |
| `el` nodes take a `class`, and `conspectus.css` can style them with `display: grid` and theme variables. | D24 of `replace-dashboard-with-product-map` |

## Goals / Non-Goals

**Goals:**

- One mark, the same in the repository and in the panel.
- The panel mark follows the light and dark theme.
- A glyph next to the command in the palette.

**Non-Goals:**

- A custom image in the palette or in the tab: Tern takes only glyph names there.
- The README, the GitHub avatar and the social preview: `prepare-public-launch` uses the files of `assets/`.
- Changing anything else in the panel.

## Decisions

### D28. Icon geometry and files

The mark lives in a 64 × 64 box. It has seven rounded squares of 14 × 14 with a corner radius of 3. Their left edges and top edges are at 8, 25 and 42. The filled cells are, by row: top left, top middle, top right; middle left; bottom left, bottom middle, bottom right. The top right cell has the accent color. The center and the middle right cells are empty, so the shape reads as a C.

| Color | Light | Dark |
|---|---|---|
| Filled cells | `#1F2328` | `#E6EDF3` |
| Accent cell | `#0969DA` | `#4493F8` |
| Tile | `#FFFFFF` with a `#D0D7DE` border | `#0D1117` |

The tile is an 80 × 80 rounded square with a corner radius of 18. The mark sits in it with a margin of 8.

The files are already in `assets/`. Do not edit them.

| File | Content |
|---|---|
| `icon.svg` | The mark on the light tile, 512 × 512 |
| `icon-dark.svg` | The mark on the dark tile, 512 × 512 |
| `mark.svg` | The mark alone, light colors, 64 × 64 |
| `mark-mono.svg` | The mark alone in `currentColor`, 64 × 64 |
| `icon.png` | `icon.svg` rendered at 512 × 512 with a transparent corner |
| `icon-dark.png` | `icon-dark.svg` rendered at 512 × 512 with a transparent corner |

For reference, `mark.svg` is:

```svg
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><title>Conspectus</title><rect x="8" y="8" width="14" height="14" rx="3" fill="#1F2328"/><rect x="25" y="8" width="14" height="14" rx="3" fill="#1F2328"/><rect x="8" y="25" width="14" height="14" rx="3" fill="#1F2328"/><rect x="8" y="42" width="14" height="14" rx="3" fill="#1F2328"/><rect x="25" y="42" width="14" height="14" rx="3" fill="#1F2328"/><rect x="42" y="42" width="14" height="14" rx="3" fill="#1F2328"/><rect x="42" y="8" width="14" height="14" rx="3" fill="#0969DA"/></svg>
```

### D29. Palette glyph

`plugin.toml` has exactly one `icon` line, right after `description`:

```toml
icon = "grid"
```

If the file already has an `icon` line, change it to this one.

### D30. Mark in the panel

Append these seven rules at the end of `conspectus.css`. They use only theme variables.

```css
[data-surface='plugin.conspectus.dashboard'] .cs-brand { display: flex; flex-direction: row; align-items: center; gap: 9px; padding: 2px 8px 12px; margin-bottom: 4px; border-bottom: 1px solid var(--l1); }
[data-surface='plugin.conspectus.dashboard'] .cs-logo { display: grid; grid-template-columns: repeat(3, 6px); gap: 2px; flex: 0 0 auto; }
[data-surface='plugin.conspectus.dashboard'] .cs-logo-cell { width: 6px; height: 6px; border-radius: 1.5px; }
[data-surface='plugin.conspectus.dashboard'] .cs-logo-ink { background: var(--t1); }
[data-surface='plugin.conspectus.dashboard'] .cs-logo-acc { background: var(--accent); }
[data-surface='plugin.conspectus.dashboard'] .cs-logo-gap { background: transparent; }
[data-surface='plugin.conspectus.dashboard'] .cs-brand-name { font-weight: 700; font-size: 14px; letter-spacing: -0.01em; color: var(--t1); }
```

Add this constant and this function to `lib/view.luau`, right before `local function rail(`:

```luau
-- The Conspectus mark: the Tile C icon drawn as a 3 x 3 grid of cells, row by row, colored by the theme.
local LOGO = { "ink", "ink", "acc", "ink", "gap", "gap", "ink", "ink", "ink" }

local function brand(ui: UI): any
	local cells: { any } = {}
	for _, kind in LOGO do
		table.insert(cells, ui.el("div", { class = "cs-logo-cell cs-logo-" .. kind }))
	end
	return ui.el("div", { class = "cs-brand" }, {
		ui.el("div", { class = "cs-logo", title = "Conspectus" }, cells),
		ui.el("span", { class = "cs-brand-name", text = "Conspectus" }),
	})
end
```

Then call it in two places:

1. In `rail`, make `brand(ui)` the first child of the `nav` node, before the entry "Product today". The mark is not an item: it has no `key` and no action, and the item numbering does not change.
2. In `no_root`, make `brand(ui)` the first child of the `cs-empty` node, before "No openspec/ folder".

### D31. Options not taken

- **The `icon` node with `grid`.** It is a generic glyph. The panel has room for the real mark.
- **An `image` node with `icon.png`.** It needs `cx:blob`, a read of the PNG bytes and a second image for the dark theme, and the docs give no way to switch images with the theme.
- **An `el` node with the tag `svg`.** The docs do not list `svg` among the allowed tags, and an unknown tag draws as a `div`.

## Risks / Trade-offs

- **Small cells.** Tern may round the 6 px cells and the 2 px gaps differently from a browser. Task 3.1 checks the mark by eye in both themes.
- **The glyph drawing.** The SDK gives the name `grid`, not its drawing. If the human dislikes it in the palette, the alternatives are `layers` and `compass`.

## Open Questions

None.
