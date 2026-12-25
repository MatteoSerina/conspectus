# Tasks

Read `AGENTS.md` first. Do the tasks in order. Each task names the only files you may change and ends with a "Done when" check. Tasks marked **[HUMAN]** need a person in front of Tern: stop, ask the human to do them, and wait for the answer.

## 1. Setup

- [x] 1.1 Create `CHANGELOG.md` with an `## [Unreleased]` heading at the top, following the Keep a Changelog format. Files: `CHANGELOG.md`. Done when: the file exists and follows the Keep a Changelog format with an `## [Unreleased]` heading.
- [x] 1.2 Create `RELEASING.md` with a release checklist for contributors. Files: `RELEASING.md`. Done when: the file exists and contains a checklist with the items from D3 of design.md.
- [x] 1.3 Set `version` field in `plugin.toml` to `0.1.0` (first release). Files: `plugin.toml`. Done when: the `version` field is `0.1.0` and `luau-lsp analyze` reports no errors.
- [x] 1.4 Add an "Upgrading" section to `README.md` with upgrade and pinning instructions. Files: `README.md`. Done when: the "Upgrading" section exists and contains the instructions from D4 of design.md.

## 2. Versioning and Release Process

- [x] 2.1 Bump `version` in `plugin.toml` following semantic versioning (MAJOR.MINOR.PATCH). Files: `plugin.toml`. Done when: the `version` field is updated following semver and `luau-lsp analyze` reports no errors.
- [x] 2.2 Update `CHANGELOG.md` with the changes for the new version under `## [VERSION] - DATE`. Files: `CHANGELOG.md`. Done when: the changelog entry exists with a version and date.
- [x] 2.3 Run all quality gates from `add-ci-quality-gates` to ensure a green CI before releasing. Files: `.github/workflows/ci.yml` (or relevant quality gate files). Done when: all quality gates pass.
- [x] 2.4 Create an annotated Git tag `v<VERSION>`. Files: Git. Done when: the tag exists with the format `vX.Y.Z`.
- [x] 2.5 Publish a GitHub Release with the tag, using the changelog notes as the release body. Files: GitHub. Done when: the release is published with the correct tag and body.
  - Tag `v0.1.0` pushed to origin; `.github/workflows/release.yml` triggers on `v*.*.*` and publishes the release from `CHANGELOG.md`.

## 3. Workflow Automation

- [x] 3.1 Evaluate `release-please` to automate tags, changelog and releases. Files: research `release-please`. Done when: a decision is documented whether to use `release-please` or not.
- [x] 3.2 If using `release-please`, configure it to automate the release process. Files: `.github/workflows/release-please.yml` (if applicable). Done when: the workflow is configured and tested.
  - Decision: `release-please` not adopted. Tags stay manual (`vX.Y.Z`); `.github/workflows/release.yml` automates the GitHub Release from the tag.

## 4. Verification

- [x] 4.1 Run `openspec validate --all --strict` on the `add-release-process` change. Files: none (validation). Done when: it prints that the change is valid.
- [x] 4.2 Run `scripts/test.sh`. Files: `scripts/test.sh`. Done when: it prints `all tests passed`.
- [x] 4.3 Verify `luau-lsp analyze --definitions=@tern=types/tern.d.lauau host.luau window.luau lib/*.luau` reports no errors. Files: `host.luau`, `window.luau`, `lib/*.luau`. Done when: the analyzer reports no errors.