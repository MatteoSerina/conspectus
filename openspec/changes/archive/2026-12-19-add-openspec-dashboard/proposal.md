# Proposal

## Why

I work with OpenSpec inside Tern. To see the open changes and their progress I have to run `openspec list` or `openspec view` in a terminal. I want a native Tern panel that shows the changes and specs of the current project, keeps progress always visible, and opens any file with one click.

## Name

The plugin is called **Conspectus**. English pronunciation: /kənˈspɛktəs/, "kon-SPEK-tus".

1. Conspectus is a Latin word that English has used since the 19th century. In Latin it means "view, sight". In English it means a general view or a summary of a subject.
2. It comes from the Latin verb *conspicere*, "to observe", made of *con-* and *specere*, "to look".
3. "Spec" comes from *specere* too: *specification* derives from *species*, and *species* derives from *specere*.
4. So the name says what the plugin does: it gives an overview of the specs and changes of an OpenSpec project.

## What Changes

- New Tern plugin in Luau called Conspectus, with id `conspectus`.
- New block `conspectus.dashboard`. The block is a native pane that shows:
  - a summary of open changes, with tasks done over total and a progress bar per change;
  - the artifact states of each change (proposal, specs, design, tasks);
  - the project's specs, with their requirement count;
  - the details of the expanded change: next task, progress per task group, markdown files.
- The first markdown file opens in Tern's native file block beside the panel. Later file selections replace that document pane; a row's context menu can open a document in a separate pane. Tern already renders and edits markdown, so the plugin reimplements neither.
- The panel refreshes by itself when files under `openspec/` change.
- New palette command "Conspectus: OpenSpec Dashboard" with the shortcut `ctrl+alt+o`.
- The panel follows Tern's light or dark theme, without a theme switch.
- All panel text is in English.
- A mockup in `mockup/` shows the expected result and guides the work.

## Capabilities

### New Capabilities

- `openspec-dashboard`: the Tern panel that lists the changes and specs of the current project, shows the progress of open changes and opens markdown files in the native file block.

### Modified Capabilities

None.

## Impact

- New code: `plugin.toml`, `host.luau`, `window.luau` and `lib/view.luau`, plus the bodies of the stub modules in `lib/`. `window.luau` also registers a route for `tern-conspectus:` urls.
- Already in the repository, written before implementation: stubs in `lib/`, unit tests and fixtures in `tests/`, `scripts/test.sh`, `types/tern.d.luau`, `AGENTS.md`. The implementation includes a targeted repair to invalid declarations in `types/tern.d.luau` without changing its verified Tern APIs.
- Runtime dependency: the `openspec` CLI. The plugin looks for it on the Tern daemon's PATH, then in the login shell, then in the optional `conspectus.json`.
- The repository will be public and open source. Everything in it is in English.
- Development dependencies: the `luau` CLI for tests and `luau-lsp` for type checking against `types/tern.d.luau`.
- The plugin never writes files under `openspec/`. Edits go through Tern's native file block only.
