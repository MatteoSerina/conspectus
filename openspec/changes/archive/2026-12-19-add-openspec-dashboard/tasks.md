# Tasks

Read `AGENTS.md` first. Do the tasks in order. Each task names the only files you may change and ends with a "Done when" check. Tasks marked **[HUMAN]** need a person in front of Tern: stop, ask the human to do them, and wait for the answer.

## 1. Setup

- [x] 1.1 Create `plugin.toml` with exactly the content in D4 of `design.md`. Files: `plugin.toml`. Done when: the file matches D4 line by line.
- [x] 1.2 **[HUMAN]** Run `tern plugin link .` and `tern plugin types /tmp/tern-types` in the repository. Compare `/tmp/tern-types/tern.d.luau` with `types/tern.d.luau` for the APIs listed in the "Verified API" tables of `design.md`, and check that `os.time` exists in Tern's Luau sandbox. Done when: the human reports "no differences", or lists the differences and decides what to change.
- [x] 1.3 Repair the invalid declarations in `types/tern.d.luau` so Luau LSP can load the definitions, including the duplicate `PaneEvent` and recursive-type errors, without changing any API in the "Verified API" tables of `design.md`. Files: `types/tern.d.luau`. Done when: `luau-lsp analyze --definitions=@tern=types/tern.d.luau lib/format.luau` reports no errors from the definition file.
- [x] 1.4 Run `scripts/test.sh`. Done when: it fails with a `TODO: implement` message from a `lib/` module. That proves the tests run and the stubs are reached.

## 2. Walking skeleton

- [x] 2.1 Write `host.luau` with a minimal block: `tern.block.define("dashboard", …)` where `init` returns `{ last_key = "", args = args }`, `title` returns `"Conspectus"`, `view` returns `{ main = tern.ui.text({ "Hello from Conspectus. Last key: " .. state.last_key .. ". args[1]: " .. tostring(state.args[1]) }) }`, and `key` stores `key.name` in `state.last_key` and returns `true`. Files: `host.luau`. Done when: `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau` reports no errors.
- [x] 2.2 Implement `lib/format.luau`. The route of task 2.3 needs it. Files: `lib/format.luau`. Done when: `luau tests/format_test.luau` prints `ok`.
- [x] 2.3 Write `window.luau` with the command of D7 and the route of D2. Files: `window.luau`. Done when: `luau-lsp analyze --definitions=@tern=types/tern.d.luau window.luau` reports no errors.
- [x] 2.4 Temporarily add a button to the skeleton view with `actions = { click = "open_file=" .. <absolute path of openspec/changes/add-openspec-dashboard/proposal.md> }`, and handle it in `event` with `cx:open(format.file_url(ev.value))`. Files: `host.luau`. Done when: `luau-lsp analyze` reports no errors.
- [x] 2.5 **[HUMAN]** In Tern: run "Conspectus: OpenSpec Dashboard", press `j`, `k`, `down`, `up`, `enter`, `tab` and `r`, then click the button. Done when the human confirms all of these: the panel opens beside the focused pane; the panel shows `args[1]` as the folder of the focused pane; each key name appears as "Last key"; the file opens beside the panel; no error toast appears. If `tab` does not appear, or a toast says the route was too slow, stop and ask.
- [x] 2.6 Remove the temporary button of 2.4. Files: `host.luau`. Done when: `luau-lsp analyze` reports no errors.

## 3. Pure modules

Fill the bodies of the stubs. Do not change the function names, parameters, return types or the tests. If a test looks wrong, stop and ask.

- [x] 3.1 Implement `lib/root.luau`. Done when: `luau tests/root_test.luau` prints `ok`.
- [x] 3.2 Implement `lib/tasks.luau`. Done when: `luau tests/tasks_test.luau` prints `ok`.
- [x] 3.3 Implement `lib/files.luau`. Done when: `luau tests/files_test.luau` prints `ok`.
- [x] 3.4 Implement `lib/signature.luau`. Done when: `luau tests/signature_test.luau` prints `ok`.
- [x] 3.5 Implement `lib/cli.luau`. Done when: `luau tests/cli_test.luau` prints `ok`.
- [x] 3.6 Implement `lib/bin.luau`. Done when: `luau tests/bin_test.luau` prints `ok`.
- [x] 3.7 Run `scripts/test.sh`. Done when: it prints `all tests passed`.

## 4. Block state and data

- [x] 4.1 In `host.luau`, replace the skeleton state with the `State` type of D5. Write `init` following D3: use `saved.root`, else `args[1]`, else `cx.cwd`, then `root.find_root`. Write `save` and `title` as in D5 and D7. Files: `host.luau`. Done when: `luau-lsp analyze` reports no errors.
- [x] 4.2 Write `find_bin(state, cx, done)` in `host.luau` following D9 step by step, with `pcall` around each `tern.process.run`. Files: `host.luau`. Done when: `luau-lsp analyze` reports no errors.
- [x] 4.3 Write `reload(state, cx)` in `host.luau` following D6: run list and specs, decode with `lib/cli.luau`, sort with `cli.sort_changes`, fill `rows` with `files.change_files` and `tasks.parse`, run `status` only for changed rows, fill `touched` with `files.touched_specs`, set `last_ok` and `flash_until`, then `cx:render()`. On a failure set `state.error` and keep the old rows. Files: `host.luau`. Done when: `luau-lsp analyze` reports no errors.
- [x] 4.4 Write `schedule` and `unmount` exactly as in D6. Files: `host.luau`. Done when: `luau-lsp analyze` reports no errors.

## 5. View and interactions

- [x] 5.1 Create `lib/view.luau` with `build(state, ui, now)` returning `{ main, dock }`. Build the header, tabs and summary as in `mockup/main.png`, with the texts of D10 and the tones of `mockup/mockup.md`. Files: `lib/view.luau`. Done when: `luau-lsp analyze` reports no errors.
- [x] 5.2 Add the change cards and the details of the expanded change to `lib/view.luau`. Place detail nodes as siblings after their card (D8). Give every clickable node a `key` and the action of D8. Files: `lib/view.luau`. Done when: `luau-lsp analyze` reports no errors.
- [x] 5.3 Add the Specs tab, the three states of `mockup/states.png` and the footer to `lib/view.luau`. Files: `lib/view.luau`. Done when: `luau-lsp analyze` reports no errors.
- [x] 5.4 In `host.luau`, make `view` call `view.build(state, tern.ui, os.time())`. Write `event` with the action table of D8 and `key` with the key table of D8. Files: `host.luau`. Done when: `luau-lsp analyze` reports no errors.

## 6. Verification

- [x] 6.1 Run `scripts/test.sh` and `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau`. Done when: all tests pass and the analyzer reports no errors.
- [x] 6.2 **[HUMAN]** Try every scenario of `specs/openspec-dashboard/spec.md` in Tern on this repository, with a dark theme and a light theme, and change the theme with the panel open. Done when: the human confirms each scenario or lists the failing ones.
- [x] 6.3 **[HUMAN]** Compare the panel in Tern with `mockup/main.png`, `mockup/light-theme.png` and `mockup/states.png`, area by area, following `mockup/mockup.md`. Done when: the human confirms or lists the differences.
- [x] 6.4 Run `openspec validate add-openspec-dashboard --strict`. Done when: it prints that the change is valid.
