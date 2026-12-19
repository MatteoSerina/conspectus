# Proposal

## Why

A green CI badge tells visitors that the code type-checks and the tests pass. Without CI, every external pull request needs a manual check, and one mistake can break the default branch. The default branch matters more than usual here: `tern plugin install` always installs the default branch, so a broken commit reaches users at once.

## What Changes

- Add a GitHub Actions workflow that runs on every push and pull request. It:
  1. runs `luau-lsp analyze` against `types/tern.d.luau`;
  2. runs `scripts/test.sh` with the `luau` CLI;
  3. runs `openspec validate --all --strict`;
  4. checks Luau formatting with StyLua;
  5. lints the markdown files.
- Add a CI status badge to the README.
- Add Dependabot for GitHub Actions versions only.
- Recommend in `CONTRIBUTING.md`: protect the default branch and require a green CI before merging.

## Capabilities

### New Capabilities

- `continuous-integration`: the automatic checks that run on every push and pull request.

### Modified Capabilities

None.

## Impact

- New files: `.github/workflows/ci.yml`, `.github/dependabot.yml`, `stylua.toml`.
- The workflow installs `luau`, `luau-lsp`, `stylua` and the `openspec` CLI.
- `types/tern.d.luau` is already in the repository, with its MIT notice in `types/LICENSE-tern-sdk`. CI cannot generate it because it has no Tern.
- Branch protection is a repository setting on GitHub, not a file. The author turns it on by hand.
