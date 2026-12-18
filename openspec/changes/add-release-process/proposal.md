# Proposal

## Why

Tern has no plugin registry and no update command. Tern's distribution guide says that:

1. `tern plugin install` always takes the default branch;
2. Tern shows the `version` field of `plugin.toml` but never compares it;
3. users update by running the install again with `--force`, or with `git pull` in a linked checkout.

So users need named releases, a list of changes, and a way to pin a version.

## What Changes

- Use Semantic Versioning for the `version` field of `plugin.toml`.
- Add `CHANGELOG.md` in the Keep a Changelog format.
- A release means: update `version` and `CHANGELOG.md`, create a `vX.Y.Z` tag, publish a GitHub Release with the changelog notes.
- Add an "Upgrading" section to the README:
  - update with `tern plugin install github.com/OWNER/conspectus --force`;
  - pin a version by cloning the tag and installing that folder.
- Keep the default branch installable at all times. Unstable work lives on other branches.
- Add a release checklist in `RELEASING.md`.
- Evaluate release-please to automate tags, changelog and releases.

## Capabilities

### New Capabilities

- `release-process`: versioning, changelog, tags, releases and upgrade instructions.

### Modified Capabilities

None.

## Impact

- New files: `CHANGELOG.md`, `RELEASING.md`, maybe a release workflow.
- `plugin.toml`: the first release sets `version` to `0.1.0` or `1.0.0`. The author decides.
- Depends on `add-ci-quality-gates`: a release starts only from a commit with a green CI.
