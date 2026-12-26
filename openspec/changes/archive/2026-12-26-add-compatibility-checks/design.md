# Design

## Context

Conspectus depends on two fast-moving projects: Tern's plugin API and the JSON output of the OpenSpec CLI. The `plugin.toml` has no field for a minimum Tern version. If OpenSpec changes the format of `openspec list --json`, the panel breaks without warning. Users need to know which versions work, and the project needs to notice a break before users do.

See proposal.md - Why.

## Goals / Non-Goals

**Goals:**

1. **Compatibility table in README**: Add a table documenting supported Tern and OpenSpec versions for each release, so users can verify compatibility.

2. **Panel warning**: Show a clear warning in the panel when the installed OpenSpec is older than the minimum supported version.

**Non-Goals:**

- No changes to the core plugin logic beyond version checking
- No changes to the OpenSpec CLI itself

## Decisions

1. **Minimum supported versions**: Define minimum Tern and OpenSpec versions that Conspectus supports. These will be documented in the compatibility table and checked in the panel.

2. **Version detection**: Use `openspec --version` and `tern --version` (or equivalent) to detect the installed versions. Compare against the minimum supported versions.

3. **Compatibility table format**: A markdown table in the README with columns for Tern version, OpenSpec version, and status (supported/unsupported).

4. **Warning threshold**: The panel warning triggers when the installed OpenSpec version is more than one minor version below the minimum supported version.

## Risks / Trade-offs

- [Risk] OpenSpec CLI format may change between minor versions → Mitigation: The compatibility table documents tested version combinations; manual verification may be needed when major versions change.
- [Risk] Tern plugin API may change → Mitigation: The compatibility table documents tested version combinations.