## ADDED Requirements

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
