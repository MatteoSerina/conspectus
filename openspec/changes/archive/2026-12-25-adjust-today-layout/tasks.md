# Tasks

Read `AGENTS.md` first. Do the tasks in order. Each task names the only files you may change and ends with a "Done when" check.

"The analyzer" means `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau`. "No errors" means no line with `TypeError` or `SyntaxError`.

## 1. OpenSpec change skeleton

- [x] 1.1 Create `openspec/changes/adjust-today-layout/` with `.openspec.yaml`, `proposal.md`, `design.md` and `tasks.md`. Files: `openspec/changes/adjust-today-layout/*`. Done when: `openspec validate adjust-today-layout --strict` prints that the change is valid.

## 2. State

- [x] 2.1 Add `rail_collapsed: boolean` to `State` in `lib/state.luau`; `init` reads it from the saved state (default `false`), `save` stores it. Files: `lib/state.luau`, `host.luau`. Done when: the analyzer reports no errors in `host.luau`.

## 3. View

- [x] 3.1 `view.brand` gets `actions = { click = "rail_toggle" }` and `title = "Show/hide the sidebar"`. Files: `lib/view.luau`. Done when: the analyzer reports no errors in `lib/view.luau`.
- [x] 3.2 `view.rail` adds class `cs-collapsed` when `state.rail_collapsed` and renders only the brand when collapsed. Files: `lib/view.luau`. Done when: same as 3.1.
- [x] 3.3 The today-view index header shows `<n> · A to Z`; remove " · marks show what open changes touch". Files: `lib/view.luau`. Done when: same as 3.1.

## 4. Stylesheet

- [x] 4.1 Add styles for `.cs-rail.cs-collapsed`: width of the mark, entries and rail head hidden, brand centered with its name hidden. Files: `conspectus.css`. Done when: the analyzer reports no errors and the stylesheet still scopes every rule to the Conspectus block with theme variables only.

## 5. Block

- [x] 5.1 `host.luau`: handle `rail_toggle` (toggle `state.rail_collapsed`); opening a requirement card (which opens its markdown document beside the panel) collapses the rail in today mode; selecting rail entry 1 reopens it. Files: `host.luau`. Done when: the analyzer reports no errors in `host.luau`.

## 6. Test

- [x] 6.1 Add `tests/rail_toggle_test.luau` asserting the rail renders only the brand with class `cs-collapsed` when collapsed, and the full rail otherwise. Files: `tests/rail_toggle_test.luau`. Done when: `luau tests/rail_toggle_test.luau` prints `ok`.

## 7. Verification

- [x] 7.1 Run `scripts/test.sh`. Files: none. Done when: all tests pass, the format check is clean or skipped, and `openspec validate --all --strict` prints that every change is valid.
- [x] 7.2 Run the analyzer. Files: none. Done when: it reports no new errors beyond the pre-existing `types/tern.d.luau` load failure.
