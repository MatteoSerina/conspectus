# Design

This design is written for an implementing agent. Every API below was checked against the proposal.md for `add-release-process` and the Tern/GitHub workflows. Follow it literally. When reality differs from this document, stop and ask the human (see `AGENTS.md`).

## Context

The plugin is called **Conspectus**. Plugin id `conspectus`, block kind `conspectus.dashboard`. The proposal.md explains the need for a release process: Tern has no plugin registry and no update command, so users need named releases, a list of changes, and a way to pin a version.

A Tern plugin is a folder with `plugin.toml` and two Luau entry files:

- `host.luau` runs in the session daemon. It defines blocks with `tern.block.define`.
- `window.luau` runs in each window. It adds palette commands and link routes.

### Verified API

No new APIs are introduced by this change. The release process uses existing Git and GitHub Actions APIs.

## Goals / Non-Goals

**Goals:**

- Add a `CHANGELOG.md` file in Keep a Changelog format
- Add a `RELEASING.md` file with a release checklist
- Add semantic versioning to `plugin.toml` (`version` field)
- Add an "Upgrading" section to `README.md`
- Create Git tagging and GitHub Release workflow for the release process
- Ensure the default branch remains installable at all times
- Evaluate `release-please` to automate tags, changelog and releases

**Non-Goals:**

- Publishing the plugin to a public registry (out of scope for this change)
- Creating a full CI pipeline from scratch (depends on `add-ci-quality-gates`)

## Decisions

### D1. Semantic Versioning for `plugin.toml`

The `version` field in `plugin.toml` SHALL follow Semantic Versioning `MAJOR.MINOR.PATCH` format.

- First release sets `version` to `0.1.0` (initial release) or `1.0.0` if the plugin already has users.
- Subsequent releases increment:
  - `MAJOR` for breaking changes
  - `MINOR` for new features, backward-compatible changes
  - `PATCH` for bug fixes, backward-compatible bug fixes

### D2. CHANGELOG.md Format

The repository SHALL contain a `CHANGELOG.md` file at the root, following the [Keep a Changelog](https://keepachangelog.com/) format.

- Unreleased changes go under an `## [Unreleased]` heading at the top.
- Each version section follows `## [VERSION] - DATE` format.
- Changes are categorized under: `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`.

### D3. RELEASING.md Checklist

The repository SHALL contain a `RELEASING.md` file with a release checklist for contributors.

The checklist SHALL include:

- [ ] Bump `version` in `plugin.toml` (following D1)
- [ ] Update `CHANGELOG.md` with changes since last release
- [ ] Run all quality gates (`add-ci-quality-gates`)
- [ ] Commit all changes
- [ ] Create Git tag `v<VERSION>` (annotated, signed if possible)
- [ ] Publish GitHub Release with the changelog notes
- [ ] Verify the release assets are correct

### D4. README "Upgrading" Section

The `README.md` SHALL include an "Upgrading" section with:

- Instructions to update: `tern plugin install github.com/OWNER/conspectus --force`
- Instructions to pin a version: clone the tag and install that folder
- Reference to the `CHANGELOG.md` for change details

### D5. GitHub Release Workflow

A GitHub Actions workflow SHALL be created at `.github/workflows/release.yml` that:

- Triggers on tags matching `v*.*.*`
- Generates the release notes from `CHANGELOG.md`
- Creates or updates a GitHub Release with the tag
- Publishes the changelog as the release body

## Open Questions

- Should release notes be auto-generated from `CHANGELOG.md` or manually written?
- Should Git tags be signed with GPG? (requires GPG setup)
- What is the exact format for the "Upgrading" section in `README.md`?