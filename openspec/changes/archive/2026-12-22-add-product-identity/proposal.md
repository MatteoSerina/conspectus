# Proposal

## Why

Conspectus has no visual identity. The repository has no icon, the command palette shows Tern's default glyph, and the panel never shows the product name. A public open source project needs a recognizable icon, and the panel should say which tool the user is looking at.

The chosen icon is the **Tile C**: the letter C built from the tiles of the capability index, with the top right tile in the accent color for the change under review.

## What Changes

- New icon files in `assets/`: the icon on a light and on a dark tile, the mark alone in color and in one color, and two PNG files of 512 × 512 pixels.
- `plugin.toml` sets `icon = "grid"`, so the command palette shows a grid glyph next to the Conspectus command.
- The panel shows the mark and the name "Conspectus" at the top of the rail, above "Product today", and above the message of the "No openspec/ folder" state.
- The panel draws the mark with nine cells styled by `conspectus.css`, in the theme's text and accent colors, so it follows the light and dark theme.
- The mockup in `mockup/` shows the expected result.

## Capabilities

### New Capabilities

- `product-identity`: the icon files of the repository and their geometry.

### Modified Capabilities

- `openspec-dashboard`: the panel shows the product mark and name, and the palette command has a glyph.

## Impact

- Requires `replace-dashboard-with-product-map` to be archived first, because the mark goes into its rail.
- Changed code: `plugin.toml`, `conspectus.css` (seven new rules) and `lib/view.luau` (one constant, one function, two calls).
- New files written before implementation: `assets/icon.svg`, `assets/icon-dark.svg`, `assets/mark.svg`, `assets/mark-mono.svg`, `assets/icon.png`, `assets/icon-dark.png`.
- Implement this change before `prepare-public-launch`, which uses the icon files in the README and on GitHub.
- No new CLI calls, no new tests. The plugin still never writes files under `openspec/`.
