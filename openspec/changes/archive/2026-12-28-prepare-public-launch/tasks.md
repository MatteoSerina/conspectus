# Tasks

Run the tasks in order. Tick a task only when its "Done when" check passes. Tasks marked **[HUMAN]** need a person in front of GitHub/Tern: tell them exactly what to do, then wait.

## Task 1: Verify external programs run through an argument list

**Files:** `host.luau`, `lib/bin.luau`, `lib/cli.luau`

**Done when:** `tern.process.run` is the only way an external program is started in those three files, every call passes a `{ string }` argument list (never a shell string built from project data), and `table.concat(argv, " ")` appears only in display/error text.

- [x] Step 1: grep `host.luau`, `lib/bin.luau`, `lib/cli.luau` for `tern.process.run`, `io.popen`, `os.execute` and any string built from project data passed to a shell.
- [x] Step 2: confirm each `tern.process.run` call receives an argument list, e.g. `bin.login_shell_argv(shell)` → `{ executable, "-lc", "command -v openspec" }`, `cli.list_argv(bin)` → `{ bin, "list", "--json" }`.

## Task 2: README – exact install command near the top

**Files:** `README.md`

**Done when:** `README.md` shows the exact install command `tern plugin install github.com/MatteoSerina/conspectus` near the top, right after the title/intro line.

- [x] Step 1: confirm the install command is present and uses owner `MatteoSerina`; add it near the top if missing.

## Task 3: README – requirements section

**Files:** `README.md`

**Done when:** `README.md` has a requirements section naming Tern `0.5.0+`, the `openspec` CLI `2.4.1+`, and where the plugin looks for it (PATH, then `$SHELL -lc 'command -v openspec'` once, then `conspectus.json`).

- [x] Step 1: write the requirements section in `README.md`.

## Task 4: README – "What Conspectus runs, reads and writes" section

**Files:** `README.md`

**Done when:** `README.md` has a section "What Conspectus runs, reads and writes" stating:
- programs: `openspec` with fixed arguments, and `$SHELL -lc 'command -v openspec'` once, to find it;
- files read: the content of `openspec/` and the optional `conspectus.json`;
- files written: none;
- network: no server contacted, no telemetry.

- [x] Step 1: write the section in `README.md`, using the wording above verbatim.

## Task 5: README – "The name" section

**Files:** `README.md`

**Done when:** `README.md` has a section "The name" with the text of decision D12 from change `add-openspec-dashboard`, verbatim ("Conspectus (/kənˈspɛktəs/, ...").

- [x] Step 1: copy the D12 text from `openspec/changes/archive/2026-12-19-add-openspec-dashboard/design.md` into the "The name" section of `README.md`.

## Task 6: README – panel GIF or short video near the top

**Files:** `README.md`, create `docs/` asset

**Done when:** `README.md` embeds a panel GIF or short video near the top, and the asset file exists in `docs/`.

- [x] Step 1: place the panel GIF/video asset in `docs/` and reference it from `README.md` near the top.
- [x] Step 2: [HUMAN] record or provide the panel GIF/video if none exists yet. Asset provided: `docs/conspectus-panel.mp4`.

## Task 7: [HUMAN] Repository settings

**Files:** none (GitHub repository settings)

**Done when:** the repository description, the topics `tern-plugin`, `openspec` and `spec-driven-development`, and the social preview image are set on GitHub.

- [ ] Step 1: set description, topics and social preview image on the GitHub repository.
- [ ] Step 2: report back that the settings are applied.

## Task 8: [HUMAN] Awesome Tern catalog listing

**Files:** none (external repository, `list.yml`)

**Done when:** a pull request is opened to the Awesome Tern catalog adding a Conspectus entry to its `list.yml`, as its `CONTRIBUTING.md` asks.

- [ ] Step 1: read the Awesome Tern catalog `CONTRIBUTING.md`.
- [ ] Step 2: open a pull request adding the Conspectus entry to `list.yml`.
- [ ] Step 3: report back the PR link and whether it was merged.
