# Tasks

Read `AGENTS.md` first. Do the tasks in order. Each task names the only files you may change and ends with a "Done when" check. Tasks marked **[HUMAN]** need a person in front of Tern: stop, ask the human to do them, and wait for the answer.

"The analyzer" means `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau`. "No errors" means no line with `TypeError` or `SyntaxError`.

## 1. Setup

- [x] 1.1 Check the prerequisites. `openspec/specs/openspec-dashboard/spec.md` must contain `### Requirement: Capability index`, and `lib/view.luau` must contain `local function rail(` and `local function no_root(`. If one is missing, stop and ask the human: `replace-dashboard-with-product-map` must be implemented and archived first. Files: none. Done when: all three are present and `openspec validate add-product-identity --strict` prints that the change is valid.
- [x] 1.2 Check the icon files. Files: none. Done when: `ls assets` lists `icon-dark.png`, `icon-dark.svg`, `icon.png`, `icon.svg`, `mark-mono.svg` and `mark.svg`.

## 2. Implementation

- [x] 2.1 Set the palette glyph as in D29. Files: `plugin.toml`. Done when: `grep -c '^icon = ' plugin.toml` prints `1` and that line is `icon = "grid"`, right after the `description` line.
- [x] 2.2 Append the seven CSS rules of D30 at the end of `conspectus.css`. Files: `conspectus.css`. Done when: the last seven lines of `conspectus.css` are exactly the rules of D30, and `grep -cE "#[0-9a-fA-F]{3,6}" conspectus.css` prints `0`.
- [x] 2.3 Add `LOGO` and `brand` of D30 to `lib/view.luau`, right before `local function rail(`. Files: `lib/view.luau`. Done when: the analyzer reports no errors.
- [x] 2.4 Call `brand(ui)` in `rail` and in `no_root` as D30 says. Files: `lib/view.luau`. Done when: the analyzer reports no errors, `grep -c "brand(ui)" lib/view.luau` prints `2`, and `scripts/test.sh` prints `all tests passed`.

## 3. Verification

- [ ] 3.1 **[HUMAN]** Reload the plugin in Tern. Open the panel in a project with `openspec/`, with a light and then a dark theme, and compare the top of the rail with `mockup/identity.png`. Open the command palette, type "OpenSpec" and look at the glyph next to the command. Open Tern in a folder without `openspec/`, such as `/tmp`, and open the panel. Done when: the human confirms that the mark reads as a C with a blue top right cell in both themes, that the palette shows a glyph, and that the empty state shows the mark; or lists what differs.
- [x] 3.2 Run `scripts/test.sh` and the analyzer. Files: none. Done when: all tests pass and the analyzer reports no errors.
- [x] 3.3 Run `openspec validate add-product-identity --strict`. Files: none. Done when: it prints that the change is valid.
