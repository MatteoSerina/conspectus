# Releasing

Release checklist for Conspectus.

- [ ] Bump `version` in `plugin.toml` (semantic versioning: MAJOR.MINOR.PATCH)
- [ ] Update `CHANGELOG.md` with changes since last release
- [ ] Run all quality gates (`add-ci-quality-gates`)
- [ ] Commit all changes
- [ ] Create annotated Git tag `v<VERSION>`
- [ ] Publish GitHub Release with the changelog notes
- [ ] Verify the release assets are correct

## Automation decision

`release-please` was evaluated and not adopted: it would automate tag creation and
version bumps, while this process keeps tags manual (`vX.Y.Z`) and only automates
the GitHub Release from the tag via `.github/workflows/release.yml`.
