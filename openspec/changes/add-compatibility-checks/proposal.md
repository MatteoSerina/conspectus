# Proposal

## Why

Conspectus depends on two fast-moving projects: Tern's plugin API and the JSON output of the OpenSpec CLI. `plugin.toml` has no field for a minimum Tern version. If OpenSpec changes the format of `openspec list --json`, the panel breaks without warning. Users need to know which versions work, and the project needs to notice a break before users do.

## What Changes

- Add a compatibility table to the README: Tern and OpenSpec versions tested for each release.
- Show a clear warning in the panel when the installed OpenSpec is older than the minimum supported version.

## Capabilities

### New Capabilities

- `compatibility`: the supported Tern and OpenSpec versions and the checks that verify them.

### Modified Capabilities

- `openspec-dashboard`: new requirement for the warning about an unsupported OpenSpec version.

## Impact

- `README.md`: compatibility table.
- Panel: warning banner for unsupported OpenSpec version.
- `lib/cli.luau`: read `openspec --version` and compare it with the minimum.
- Depends on `add-ci-quality-gates`.
