# Design

## Context

Conspectus depends on two fast-moving projects: Tern's plugin API and the JSON output of the OpenSpec CLI. The `plugin.toml` has no field for a minimum Tern version. If OpenSpec changes the format of `openspec list --json`, the panel breaks without warning. Users need to know which versions work, and the project needs to notice a break before users do.

See proposal.md - Why.

## Goals / Non-Goals

**Goals:**

1. **Compatibility table in README**: Add a table documenting supported Tern and OpenSpec versions for each release, so users can verify compatibility.

2. **Fixture folders**: Keep one fixture folder per supported OpenSpec version in `tests/fixtures/`, containing the output of `list`, `list --specs`, and `status` commands. Version 2.4.1 fixture already exists.

3. **Contract tests**: Run the contract tests of `tests/cli_test.luau` against every fixture folder to verify the JSON output format remains consistent.

4. **Weekly compatibility workflow**: Add a GitHub Actions workflow that:
   - Installs the latest OpenSpec CLI
   - Generates JSON output on a sample project
   - Compares it with the newest fixtures
   - Opens an issue when the format changed

5. **Panel warning**: Show a clear warning in the panel when the installed OpenSpec is older than the minimum supported version.

**Non-Goals:**

- No changes to the core plugin logic beyond version checking
- No changes to the OpenSpec CLI itself

## Decisions

1. **Minimum supported versions**: Define minimum Tern and OpenSpec versions that Conspectus supports. These will be documented in the compatibility table and checked in the panel.

2. **Version detection**: Use `openspec --version` and `tern --version` (or equivalent) to detect the installed versions. Compare against the minimum supported versions.

3. **Fixture format**: Each fixture folder contains JSON output from `openspec list`, `openspec list --specs`, and `openspec status` for a specific OpenSpec version. The fixture name follows the pattern `openspec-<version>`.

4. **Compatibility table format**: A markdown table in the README with columns for Tern version, OpenSpec version, and status (supported/unsupported).

5. **Warning threshold**: The panel warning triggers when the installed OpenSpec version is more than one minor version below the minimum supported version, or when the JSON format has changed (detected by the workflow).

## Risks / Trade-offs

- [Risk] OpenSpec CLI format may change between minor versions → Mitigation: The weekly workflow detects format changes and opens issues automatically.
- [Risk] Tern plugin API may change → Mitigation: The compatibility table documents tested version combinations.
- [Risk] Fixture folders may become outdated → Mitigation: The weekly workflow updates fixtures when format changes are detected.