# ci-quality-gates Specification

## Purpose

Provides continuous integration quality gates that run on every push and pull request, ensuring type safety, test passing, spec validity, consistent formatting, and clean markdown. Adds a CI badge for visibility, Dependabot for Actions updates, and documents branch protection recommendation.

## Requirements

### Requirement: CI workflow runs on push and on pull requests ready for review
The repository SHALL contain a GitHub Actions workflow at `.github/workflows/ci.yml` that triggers on push to main and on pull_request to main only when the PR is ready for review (not draft), using types: opened, synchronize, reopened, ready_for_review.

#### Scenario: Workflow triggers on push to main
- **WHEN** a commit is pushed to main
- **THEN** the CI workflow runs all quality checks

#### Scenario: Workflow triggers on pull request opened targeting main
- **WHEN** a pull request is opened targeting main
- **THEN** the CI workflow runs all quality checks

#### Scenario: Workflow triggers on pull request synchronized targeting main
- **WHEN** a pull request is synchronized (new commits pushed) targeting main
- **THEN** the CI workflow runs all quality checks

#### Scenario: Workflow triggers on pull request reopened targeting main
- **WHEN** a pull request is reopened targeting main
- **THEN** the CI workflow runs all quality checks

#### Scenario: Workflow triggers on pull request marked ready for review
- **WHEN** a pull request is marked ready_for_review targeting main
- **THEN** the CI workflow runs all quality checks

#### Scenario: Workflow does not trigger on draft pull request
- **WHEN** a draft pull request is opened or updated targeting main
- **THEN** the CI workflow does not run

### Requirement: CI runs Luau type-checking
The CI workflow SHALL run `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau` and fail on any type error.

#### Scenario: Type-check job executes
- **WHEN** the CI workflow runs
- **THEN** a type-check job executes the luau-lsp analyze command

#### Scenario: Type-check fails on errors
- **WHEN** the code has type errors
- **THEN** the type-check job fails and the workflow fails

### Requirement: CI runs unit tests
The CI workflow SHALL run `scripts/test.sh` and fail if any test fails.

#### Scenario: Test job executes
- **WHEN** the CI workflow runs
- **THEN** a test job executes the test script

#### Scenario: Test job fails on test failures
- **WHEN** any unit test fails
- **THEN** the test job fails and the workflow fails

### Requirement: CI runs OpenSpec validation
The CI workflow SHALL run `openspec validate --all --strict` and fail on any validation error.

#### Scenario: OpenSpec validate job executes
- **WHEN** the CI workflow runs
- **THEN** an openspec-validate job executes the validation command

#### Scenario: OpenSpec validate fails on errors
- **WHEN** any spec validation fails
- **THEN** the openspec-validate job fails and the workflow fails

### Requirement: CI checks Luau formatting with StyLua
The CI workflow SHALL run `stylua --check .` using `stylua.toml` and fail if any file needs formatting.

#### Scenario: Format-check job executes
- **WHEN** the CI workflow runs
- **THEN** a format-check job executes stylua --check

#### Scenario: Format-check fails on unformatted files
- **WHEN** any Luau file does not match stylua.toml rules
- **THEN** the format-check job fails and the workflow fails

### Requirement: CI lints markdown files
The CI workflow SHALL run `markdownlint-cli2` on all `.md` files using `.markdownlint.json` and fail on any lint error.

#### Scenario: Markdown-lint job executes
- **WHEN** the CI workflow runs
- **THEN** a markdown-lint job executes markdownlint-cli2

#### Scenario: Markdown-lint fails on violations
- **WHEN** any markdown file violates the lint rules
- **THEN** the markdown-lint job fails and the workflow fails

### Requirement: Repository has StyLua configuration
The repository SHALL contain a `stylua.toml` file at the root with Luau formatting rules.

#### Scenario: stylua.toml exists
- **WHEN** a user checks the repository root
- **THEN** a stylua.toml file is present with indent_width = 4 and column_width = 120

### Requirement: Repository has markdownlint configuration
The repository SHALL contain a `.markdownlint.json` file at the root with markdown linting rules.

#### Scenario: .markdownlint.json exists
- **WHEN** a user checks the repository root
- **THEN** a .markdownlint.json file is present with configuration for line length and heading style

### Requirement: Repository has Dependabot for GitHub Actions
The repository SHALL contain a `.github/dependabot.yml` file configuring weekly updates for GitHub Actions only.

#### Scenario: dependabot.yml exists
- **WHEN** a user checks the .github directory
- **THEN** a dependabot.yml file is present with package-ecosystem: "github-actions"

#### Scenario: Dependabot runs weekly
- **WHEN** the weekly schedule triggers
- **THEN** Dependabot opens pull requests for outdated GitHub Actions

### Requirement: README displays CI status badge
The repository SHALL contain a README.md with a CI status badge linking to the GitHub Actions workflow.

#### Scenario: README has CI badge
- **WHEN** a visitor reads the README
- **THEN** a badge is shown with the CI workflow status for the main branch

### Requirement: CONTRIBUTING.md recommends branch protection
The CONTRIBUTING.md file SHALL recommend protecting the default branch and requiring a green CI before merging.

#### Scenario: CONTRIBUTING.md has branch protection section
- **WHEN** a reader opens CONTRIBUTING.md
- **THEN** it contains a section recommending branch protection with required CI checks
