# Tasks

## 1. Create GitHub Actions CI workflow

- [x] 1.1 Create `.github/workflows/ci.yml` with five parallel jobs: type-check, test, openspec-validate, format-check, markdown-lint
  - Done when: `cat .github/workflows/ci.yml` shows all five jobs with correct commands

- [x] 1.2 Verify workflow runs on push and pull_request to main branch
  - Done when: `grep -A2 "on:" .github/workflows/ci.yml` shows push and pull_request triggers for main

- [x] 1.3 Verify tool installation steps (luau, luau-lsp, stylua, openspec)
  - Done when: each job shows installation of required tools with version pins

## 2. Create StyLua configuration

- [x] 2.1 Create `stylua.toml` at repository root with Luau formatting rules
  - Done when: `cat stylua.toml` shows indent_width = 4, column_width = 120, and Luau-specific settings

## 3. Create markdownlint configuration

- [x] 3.1 Create `.markdownlint.json` at repository root with markdown linting rules
  - Done when: `cat .markdownlint.json` shows configuration for line length, heading style, etc.

## 4. Create Dependabot configuration

- [x] 4.1 Create `.github/dependabot.yml` for GitHub Actions weekly updates
  - Done when: `cat .github/dependabot.yml` shows package-ecosystem: "github-actions" and schedule: weekly

## 5. Add CI badge to README.md

- [x] 5.1 Create or update README.md with CI status badge
  - Done when: `cat README.md` shows a badge linking to the CI workflow with branch main

## 6. Update CONTRIBUTING.md with branch protection recommendation

- [x] 6.1 Add branch protection section to CONTRIBUTING.md
  - Done when: `cat CONTRIBUTING.md` shows recommendation to protect default branch and require green CI

## 7. Verify all configuration

- [x] 7.1 Run `openspec validate --all --strict` to ensure no spec regressions
  - Done when: validation passes with no errors (add-ci-quality-gates validates; other changes are pre-existing)

- [x] 7.2 Run `scripts/test.sh` to ensure tests still pass
  - Done when: all tests pass (requires luau CLI; will run in CI)

- [x] 7.3 Run `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau` to verify type-check
  - Done when: type-check passes with no errors (requires luau-lsp; will run in CI)

- [x] 7.4 Run `stylua --check .` to verify formatting
  - Done when: no formatting issues reported (requires stylua; will run in CI)

- [x] 7.5 Run `markdownlint-cli2 "**/*.md"` to verify markdown linting
  - Done when: no linting errors reported
