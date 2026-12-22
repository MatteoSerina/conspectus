# Rules for coding agents

Read this file before you change anything in this repository.

## What this repository is

Conspectus is a plugin for the Tern terminal, written in Luau. It shows the OpenSpec changes and specs of the current project in a native Tern pane. Work is planned with OpenSpec: every change lives in `openspec/changes/<name>/` with `proposal.md`, `design.md` and `tasks.md` and `specs/`.

## How to work

1. Pick the change you were asked to implement. Read its `proposal.md`, `design.md` and `tasks.md`, in this order. If the change has a `mockup/` folder, read `mockup/mockup.md` and look at its images.
2. Do the tasks in `tasks.md` one at a time, in order.
3. Change only the files the task names.
4. Run the task's "Done when" check. Tick the task (`- [x]`) only when the check passes.
5. Tasks marked **[HUMAN]** need a person in front of Tern. Stop, tell the human exactly what to do and what to report, and wait.

## When to stop and ask

Stop and ask the human instead of guessing when:

- a test looks wrong, or passing it would need a change to the test;
- an API in `design.md` does not exist or has another signature in `types/tern.d.luau`;
- a task's "Done when" check still fails after three honest attempts;
- the design and a spec disagree;
- you want to add a file, a dependency or a feature that no task asks for.

## Before declaring completion

Before marking a change as complete, you **must** run the local CI checks that the CI system will perform, to avoid uploading code that fails these checks. The relevant checks are:

- **Run all unit tests**: `scripts/test.sh` — ensure all tests pass
- **Run one test file**: `luau tests/<name>_test.luau` (from the repository root) — verify the specific test file
- **Type-check**: `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau` — confirm no type errors
- **Validate OpenSpec changes**: `openspec validate --all --strict` — ensure OpenSpec proposals are valid

It is even better to consider the aspects checked by these controls during development, so that the code produced follows the guidelines analyzed by the CI checks from the start.

## Commands

| What | Command |
|---|---|
| Run all unit tests | `scripts/test.sh` |
| Run one test file | `luau tests/<name>_test.luau` (from the repository root) |
| Type-check | `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau` |
| Validate OpenSpec changes | `openspec validate --all --strict` |
| Create the example project for manual checks | `python3 scripts/make_example.py /tmp/shop-api` |

## Rules

- Everything is in English: code, comments, tests, panel text, documentation and OpenSpec artifacts.
- Start every Luau file with `--!strict`.
- Modules in `lib/` never use the `tern` global, except `lib/view.luau`, which receives `tern.ui` as a parameter. They get file access through the `Fs` type of `lib/files.luau`.
- Never edit files under `tests/`, `types/` or `openspec/specs/`, nor `conspectus.css` or `lib/state.luau`, unless a task says so.
- Never write files under a user's `openspec/` folder from the plugin.
- Run external programs only with `tern.process.run` and an argument list. Never build a shell command from project data.
- Use only the tones listed in `design.md` and the classes of `conspectus.css`. Never use fixed colors or sizes in Luau.
- Never use the action names `toggle`, `copy`, `open` or `zoom`: Tern handles them itself.