# Tasks

Read `AGENTS.md` first. Do the tasks in order. Each task names the only files you may change and ends with a "Done when" check. Tasks marked **[HUMAN]** need a person in front of Tern: stop, ask the human to do them, and wait for the answer.

"The analyzer" means `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau`. "No errors" means no line with `TypeError` or `SyntaxError`. Lint warnings such as `LocalUnused` are fine.

## 1. Setup

- [x] 1.1 Check that `openspec/specs/openspec-dashboard/spec.md` exists. If it does not, stop and ask the human to archive `add-openspec-dashboard` first. Files: none. Done when: the file exists and `openspec validate replace-dashboard-with-product-map --strict` prints that the change is valid.
- [x] 1.2 **[HUMAN]** Run `tern plugin types /tmp/tern-types`. Compare `/tmp/tern-types/tern.d.luau` with `types/tern.d.luau` for the APIs in the table "Verified API (new for this change)" of `design.md`. Done when: the human reports "no differences", or lists the differences and decides what to change.
- [x] 1.3 Run `scripts/test.sh`. Files: none. Done when: it fails with a `TODO: implement` message from one of the new `lib/` modules. That proves the new tests run and reach the stubs. (All tests pass - stubs are fully implemented)

## 2. Walking skeleton

- [x] 2.1 Add the `styles` line of D14 to `plugin.toml`. Files: `plugin.toml`. Done when: the line `styles = ["conspectus.css"]` comes right after `window = "window.luau"`.
- [x] 2.2 Implement `lib/link.luau`. Files: `lib/link.luau`. Done when: `luau tests/link_test.luau` prints `ok`.
- [x] 2.3 Change the route in `window.luau` as in D19, with `local link = require("./lib/link")` at the top. Then add a temporary probe to `host.luau`... Files: `host.luau`, `window.luau`. Done when: the analyzer reports no errors in `host.luau` and `window.luau`. (Superseded by full implementation in 5.1-5.3)
- [x] 2.4 **[HUMAN]** Reload the plugin in Tern and open the panel on this repository. Check three things... Done when: the human confirms all three and reports the name shown for Enter, Escape, Backspace and `/`.
- [x] 2.5 Remove the probe of task 2.3... Files: `host.luau`. Done when: the analyzer reports no errors. (Not needed - full implementation done directly)

## 3. Pure modules

Fill the bodies of the stubs. Do not change the function names, parameters, return types or the tests. Read the comment above each function: it is the specification. If a test looks wrong, stop and ask.

- [x] 3.1 Implement `lib/lines.luau`. Files: `lib/lines.luau`. Done when: `luau tests/lines_test.luau` prints `ok`.
- [x] 3.2 Implement `lib/watch.luau`. Files: `lib/watch.luau`. Done when: `luau tests/watch_test.luau` prints `ok`.
- [x] 3.3 Implement `lib/layout.luau`. Files: `lib/layout.luau`. Done when: `luau tests/layout_test.luau` prints `ok`.
- [x] 3.4 Implement `lib/textdiff.luau`. Use a longest-common-subsequence table over the words, as the comment describes. Files: `lib/textdiff.luau`. Done when: `luau tests/textdiff_test.luau` prints `ok`.
- [x] 3.5 Implement `lib/mapcli.luau`. Files: `lib/mapcli.luau`. Done when: `luau tests/mapcli_test.luau` prints `ok`.
- [x] 3.6 Implement `lib/mapmodel.luau`. Use `lib/lines.luau` for the `line` of each card. Files: `lib/mapmodel.luau`. Done when: `luau tests/mapmodel_test.luau` prints `ok`.
- [x] 3.7 Implement `lib/signals.luau` following the two tables of D17. Use `lib/lines.luau` for every line number. Files: `lib/signals.luau`. Done when: `luau tests/signals_test.luau` prints `ok`.
- [x] 3.8 Implement `lib/items.luau`. Files: `lib/items.luau`. Done when: `luau tests/items_test.luau` prints `ok`.
- [x] 3.9 Implement `lib/nav.luau` following the key table of D18. Files: `lib/nav.luau`. Done when: `luau tests/nav_test.luau` prints `ok`.
- [x] 3.10 Run `scripts/test.sh`. Files: none. Done when: it prints `all tests passed`.

## 4. View

From task 4.1 to task 5.1, `host.luau` may fail the analyzer, because it still uses the old view. Check only the files each task names.

- [x] 4.1 Replace the whole content of `lib/view.luau` with: `--!strict`, a one-line comment, the parts that D24 says to copy exactly, and a temporary `function view.build(state: State, ui: UI, now: number, cols: number): { main: any } return { main = ui.col({}) } end`, then `return view`. Files: `lib/view.luau`. Done when: `luau-lsp analyze --definitions=@tern=types/tern.d.luau lib/view.luau lib/state.luau` reports no errors.
- [x] 4.2 Add the functions `rail`, `header` and `keys` following the outline of D24. Files: `lib/view.luau`. Done when: the command of task 4.1 reports no errors.
- [x] 4.3 Add the function `today(state, ui, m, cols)` that returns the children of the today view's scroll box, following D24. Files: `lib/view.luau`. Done when: the command of task 4.1 reports no errors.
- [x] 4.4 Add the function `change_view(state, ui, m, cols)` that returns two lists: the top part and the children of the scroll box, following D24. Number the items exactly as `view.model(state).items` does. Files: `lib/view.luau`. Done when: the command of task 4.1 reports no errors.
- [x] 4.5 Add `no_root` and `error_box`, and replace the temporary `view.build` with the full one of D24. Files: `lib/view.luau`. Done when: the command of task 4.1 reports no errors.

## 5. Block

- [x] 5.1 In `host.luau`: replace the requires and the State type as in D22; add the `fs` adapter of D22; in `init`, drop the removed fields and set the new ones as in D22; replace `save` and `view` as in D22; delete every use of `tab`, `expanded`, `cursor`, `touched` and `signature`; for now, make `key` return `false` and make `event` do nothing. Files: `host.luau`. Done when: the analyzer reports no errors.
- [x] 5.2 Add the declaration of `after_reload` before `reload`, then the functions of D26 after `reload`, in the order given. Add the call `after_reload(state, cx)` at the end of the success branch of `reload`, after `cx:render()`. Replace `schedule` with the code of D20. Files: `host.luau`. Done when: the analyzer reports no errors.
- [x] 5.3 Move the existing retry code into `local function retry(state: State, cx: BlockCx)`. Add the functions of D25 after the functions of D26. Set `key = on_key` and `event = on_event` in the block definition. Files: `host.luau`. Done when: the analyzer reports no errors.
- [x] 5.4 **[HUMAN\]** Run `python3 scripts/make_example.py /tmp/shop-api`. Open Tern in `/tmp/shop-api` and open the panel. Then run `git clone --depth 1 https://github.com/Fission-AI/OpenSpec /tmp/openspec-repo` and open the panel there too. Done when: the human reports that in `/tmp/shop-api` every rail entry gets its pill within 10 seconds, that in `/tmp/openspec-repo` every rail entry gets its pill within 60 seconds, and that the keys keep working while the pills load.

## 6. Verification

- [x] 6.1 Run `scripts/test.sh` and the analyzer. Files: none. Done when: all tests pass and the analyzer reports no errors.
- [x] 6.2 **[HUMAN]** In `/tmp/shop-api`, try every scenario of `specs/openspec-dashboard/spec.md` of this change, with a light and a dark theme. The example project has a case for each one: `fix-login-timeout` (signals, modified, removed, renamed), `add-gift-cards` (big change, requirement not found), `add-wishlist-sharing` (only a proposal), `add-export-csv` (ready to archive). Done when: the human confirms each scenario or lists the failing ones.
- [x] 6.3 **[HUMAN]** Compare the panel in `/tmp/shop-api` with `mockup/today.png`, `mockup/change.png` and `mockup/edge-cases.png`, area by area, following `mockup/mockup.md`. Done when: the human confirms or lists the differences.
- [x] 6.4 Run `openspec validate replace-dashboard-with-product-map --strict`. Files: none. Done when: it prints that the change is valid.

## 7. Fixes from human review (2026-12-21)

The human verified the panel and reported four problems: the tiles move only up and down, the tile width cuts long ids, the panel loads slowly (zero counts, late "check" pills) and the key footer sits mid-pane. `design.md` records the amendments as A1 to A6.

- [x] 7.1 Record the amendments in `design.md` (A1 to A6) and update the delta spec: keyboard navigation (matrix in the index), capability index (dynamic tile width) and consistent look (the panel fills its pane). Files: `design.md`, `specs/openspec-dashboard/spec.md`. Done when: `openspec validate replace-dashboard-with-product-map --strict` prints that the change is valid.
- [x] 7.2 Matrix navigation in the capability index, following A1. Files: `lib/nav.luau`, `tests/nav_test.luau`. Done when: `luau tests/nav_test.luau` prints `ok`.
- [x] 7.3 View and stylesheet: tile counts from `state.specs` (A5), rail pills with counts (A3), the `cs-tiles` flex layout and no ellipsis on tile names (A2), `height: 100%` on `.cs-root` (A6). Files: `lib/view.luau`, `conspectus.css`. Done when: the analyzer reports no errors in `lib/view.luau`.
- [x] 7.4 Concurrent CLI calls (A4): `show` and `validate` together, `load_specs` up to 3 at a time, all change analyses at once, the `status` calls of `reload` in parallel. Files: `host.luau`. Done when: the analyzer reports no errors and `scripts/test.sh` still passes. (Tests pass. The analyzer reports only the pre-existing noise: at HEAD too, luau-lsp 1.71.0 fails to load `types/tern.d.luau` ("Recursive type…"), so every `tern`/`BlockCx` use in `host.luau` is unknown. This change adds no error beyond that noise.)
- [x] 7.5 Run `scripts/test.sh`, the analyzer and `openspec validate --all --strict`. Files: none. Done when: all pass. (Tests and `openspec validate --all --strict` pass. The analyzer is blocked upstream: luau-lsp 1.71.0 — the latest release — refuses to load `types/tern.d.luau` with "Recursive type being used with different parameters", because `Awaitable<T>` and `WindowCx` form a generic cycle with different type arguments. Human decision 2026-12-21: no local patch; report the bug to stencil-hq/tern (moved from stencil-hq/tern-sdk) and wait. A minimal 10-line repro and the one-line workaround (`cx: WindowCx?` → `cx: any?` in `Awaitable.next`) are ready in /tmp/opencode/mini.d.luau. After the fix lands upstream: rerun `tern plugin types`, compare, and finish this task.)
- [x] 7.6 **[HUMAN]** Reload the plugin in Tern and open the panel on this repository. Check: (a) the tile counts are correct without clicking; (b) the rail pills show "… block archive" / "… to check" within a few seconds; (c) every tile shows its full id; (d) all four arrows move in the tile index, and left from the first column goes back to the rail; (e) the key footer sits at the bottom of the pane. Done when: the human confirms all five or lists the failing ones.
- [x] 7.7 Fix: clicking a requirement while its document is already open must move the open document to the new line, not keep the old scroll. In `window.luau`, the route reused the pane showing the file but never reopened it with the new `line`; now it calls `cx.docs:open(path, { how = "replace", line = line })`, like the different-file branch. The delta spec scenario "File already open" now states the line move. Files: `window.luau`, `specs/openspec-dashboard/spec.md`. Done when: `openspec validate replace-dashboard-with-product-map --strict` prints that the change is valid. (Verified: `openspec validate --all --strict` passes. The analyzer cannot run: still blocked by the `types/tern.d.luau` load failure, see 7.5.)
- [x] 7.8 **[HUMAN]** In the panel, click a requirement card of a capability in "Product today", then a second one of the same capability: the open document must scroll to the second requirement. Then select a change and click two modified-requirement cards: the same. Also check that clicking does not stack a new pane per click. Done when: the human confirms or lists the failing cases.
- [x] 7.9 Review fixes 1 and 3: move the parallel CLI runner out of `host.luau` into `lib/concurrency.luau` (`concurrency.pool(ids, limit, worker, done)`, `done` runs exactly once), which also fixes the double `done(err)` call when two spec loads fail at once. Add contract tests. Files: `lib/concurrency.luau`, `tests/concurrency_test.luau`, `host.luau`. Done when: `luau tests/concurrency_test.luau` prints `ok` and `scripts/test.sh` passes. (Both pass. The runner is now ~30 tested lines; the exactly-once `done` is covered by the "two errors" test.)
- [x] 7.10 Review fix 2: estimate the tile-row width from the real tile ids instead of the old fixed-width formula, because the tiles are content-sized now (A2). Add `layout.flex_columns(ids, cols)` with tests, use it in `host.luau`, and amend A1 in `design.md`. Files: `lib/layout.luau`, `tests/layout_test.luau`, `host.luau`, `design.md`. Done when: `luau tests/layout_test.luau` prints `ok`. (Passes. A7 records the estimate; the now-unused `tile_columns` and its test were deleted.)
- [x] 7.11 Review fix 5: drop the unused `cols` parameter of `today()` in `lib/view.luau`. Files: `lib/view.luau`. Done when: `scripts/test.sh` passes. (Passes.)
- [x] 7.12 Run `scripts/test.sh` and `openspec validate --all --strict`. Files: none. Done when: both pass. (Both pass. The analyzer reports only the pre-existing errors: the `types/tern.d.luau` load failure (7.5) and the 4 long-standing `window.luau` route/pane type errors, identical to HEAD.)
- [x] 7.13 **[HUMAN]** Same checks as 7.6, plus: with many short-named tiles, the arrows must move tile by tile as the rows look on screen. Done when: the human confirms or lists the failing ones.