# Design

## Context

The repository currently has no CI/CD configuration. The proposal lists five checks to run on every push and pull request, plus a CI badge, Dependabot for Actions, and a branch protection recommendation. This is a configuration-only change with no plugin code modifications.

See proposal.md - Why.

## Goals / Non-Goals

**Goals:**
- Create `.github/workflows/ci.yml` with five jobs: type-check, test, openspec validate, format check, markdown lint
- Add StyLua configuration (`stylua.toml`)
- Add markdownlint configuration (`.markdownlint.json`)
- Add Dependabot configuration (`.github/dependabot.yml`) for GitHub Actions only
- Add CI status badge to README.md
- Update CONTRIBUTING.md with branch protection recommendation

**Non-Goals:**
- No changes to plugin code
- No changes to OpenSpec workflow or specs
- No branch protection enforcement (repository setting, not a file)

## Decisions

1. **CI workflow file**: `.github/workflows/ci.yml` using GitHub Actions on `ubuntu-latest`. Single workflow with multiple jobs running in parallel for speed. Triggers on push to main and on pull_request to main only when the PR is **ready for review** (not draft), using `types: [opened, synchronize, reopened, ready_for_review]`.

2. **Tool installation**: Use `actions/setup-lua` or direct binary downloads for `luau`, `luau-lsp`, `stylua`. Install `openspec` CLI via `npm` (published package). Cache `~/.cache/luau` and `~/.cache/stylua` for speed.

3. **Type-check job**: Runs `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau`. Fails on any type error.

4. **Test job**: Runs `scripts/test.sh`. Requires `luau` on PATH.

5. **OpenSpec validate job**: Runs `openspec validate --all --strict`. Requires `openspec` CLI.

6. **Format check job**: Runs `stylua --check .` using `stylua.toml` at repository root. Fails if any file needs formatting.

7. **Markdown lint job**: Runs `markdownlint-cli2` on all `.md` files. Uses `.markdownlint.json` for configuration.

8. **StyLua config**: `stylua.toml` at root with standard Luau settings (indent 4, line width 120, etc.).

9. **Markdownlint config**: `.markdownlint.json` at root with reasonable defaults (line length, heading style, etc.).

10. **Dependabot**: `.github/dependabot.yml` with `package-ecosystem: "github-actions"` only, weekly schedule.

11. **CI badge**: Add to README.md (create if missing) with workflow name "CI" and branch "main".

12. **CONTRIBUTING.md update**: Add section recommending branch protection on default branch requiring green CI.

## Risks / Trade-offs

- [Risk] Tool versions may drift → Mitigation: Pin versions in workflow or use Dependabot
- [Risk] `openspec` CLI not on npm → Mitigation: Verify package exists; if not, install from source
- [Risk] `luau-lsp` binary not easily available → Mitigation: Download from GitHub releases
- [Risk] Parallel jobs may race on cache → Mitigation: Separate cache keys per job
- [Risk] Markdown lint may flag existing files → Mitigation: Configure rules to match current style, fix violations
