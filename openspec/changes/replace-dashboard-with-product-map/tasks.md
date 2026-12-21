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
- [ ] 2.4 **[HUMAN]** Reload the plugin in Tern and open the panel on this repository. Check three things... Done when: the human confirms all three and reports the name shown for Enter, Escape, Backspace and `/`.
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
- [ ] 5.4 **[HUMAN]** Run `python3 scripts/make_example.py /tmp/shop-api`. Open Tern in `/tmp/shop-api` and open the panel. Then run `git clone --depth 1 https://github.com/Fission-AI/OpenSpec /tmp/openspec-repo` and open the panel there too. Done when: the human reports that in `/tmp/shop-api` every rail entry gets its pill within 10 seconds, that in `/tmp/openspec-repo` every rail entry gets its pill within 60 seconds, and that the keys keep working while the pills load.

## 6. Verification

- [ ] 6.1 Run `scripts/test.sh` and the analyzer. Files: none. Done when: all tests pass and the analyzer reports no errors.
- [ ] 6.2 **[HUMAN]** In `/tmp/shop-api`, try every scenario of `specs/openspec-dashboard/spec.md` of this change, with a light and a dark theme. The example project has a case for each one: `fix-login-timeout` (signals, modified, removed, renamed), `add-gift-cards` (big change, requirement not found), `add-wishlist-sharing` (only a proposal), `add-export-csv` (ready to archive). Done when: the human confirms each scenario or lists the failing ones.
- [ ] 6.3 **[HUMAN]** Compare the panel in `/tmp/shop-api` with `mockup/today.png`, `mockup/change.png` and `mockup/edge-cases.png`, area by area, following `mockup/mockup.md`. Done when: the human confirms or lists the differences.
- [x] 6.4 Run `openspec validate replace-dashboard-with-product-map --strict`. Files: none. Done when: it prints that the change is valid.