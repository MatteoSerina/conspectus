# Contributing to Conspectus

Thank you for your interest in contributing to Conspectus!

## OpenSpec Workflow

Every change to Conspectus starts in `openspec/changes/`. Before writing code:

1. **Propose**: Create a new change with `openspec new change <name>` or by adding a `proposal.md` in `openspec/changes/<name>/`
2. **Spec**: Write specifications in `specs/<capability>/spec.md` describing the required behavior
3. **Design**: Document technical decisions in `design.md`
4. **Plan**: Break down implementation into tasks in `tasks.md`
5. **Implement**: Work through tasks, marking them complete as you go
6. **Verify**: Run tests and validation before archiving the change

## Language Rule

Everything in this project is in **English**: code, comments, tests, panel text, documentation, and OpenSpec artifacts.

## Local Verification

Before submitting a pull request, run these checks locally:

### Tests
```bash
scripts/test.sh
```

### Type Checking
```bash
luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau
```

### OpenSpec Validation
```bash
openspec validate --all --strict
```

## Commit and Pull Request Style

- Use Conventional Commits format: `type(scope): description` (e.g., `feat(dashboard): add panel`, `fix(cli): handle missing root`)
- Reference the OpenSpec change in the commit message or PR description (e.g., "Implements add-community-health-files")
- Keep commits focused on a single logical change

## Coding Agent Rules

See `AGENTS.md` for the rules that coding agents must follow when working on this repository.

## Branch Protection

The `main` branch should be protected on GitHub with the following settings:

- **Require a pull request before merging** — All changes must go through PR review
- **Require status checks to pass before merging** — The "CI" workflow must pass
- **Require branches to be up to date before merging** — Prevents stale merges
- **Do not allow bypassing the above settings** — Enforce for all contributors including admins

These settings ensure that every merge to `main` has passed all quality gates (type-check, tests, spec validation, formatting, markdown lint).
