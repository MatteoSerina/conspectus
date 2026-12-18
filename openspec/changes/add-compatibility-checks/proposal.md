# Proposal

## Why

Conspectus depends on two fast-moving projects: Tern's plugin API and the JSON output of the OpenSpec CLI. `plugin.toml` has no field for a minimum Tern version. If OpenSpec changes the format of `openspec list --json`, the panel breaks without warning. Users need to know which versions work, and the project needs to notice a break before users do.

## What Changes

- Add a compatibility table to the README: Tern and OpenSpec versions tested for each release.
- Keep one fixture folder per supported OpenSpec version in `tests/fixtures/`, with the output of `list`, `list --specs` and `status`. Version 2.4.1 already exists.
- Run the contract tests of `tests/cli_test.luau` against every fixture folder.
- Add a weekly scheduled workflow that:
  1. installs the latest OpenSpec CLI;
  2. generates the JSON output on a sample project;
  3. compares it with the newest fixtures;
  4. opens an issue when the format changed.
- Show a clear warning in the panel when the installed OpenSpec is older than the minimum supported version.

## Capabilities

### New Capabilities

- `compatibility`: the supported Tern and OpenSpec versions and the checks that verify them.

### Modified Capabilities

- `openspec-dashboard`: new requirement for the warning about an unsupported OpenSpec version.

## Impact

- New files: fixtures and tests in `tests/`, `.github/workflows/compat.yml`, a sample project for the workflow.
- `lib/cli.luau`: read `openspec --version` and compare it with the minimum.
- Depends on `add-ci-quality-gates`.
