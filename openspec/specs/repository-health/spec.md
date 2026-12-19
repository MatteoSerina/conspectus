# repository-health Specification

## Purpose

Provides the community health files that make a repository look cared for and tell visitors how to contribute, report issues, and understand the project's license and conduct.

## Requirements

### Requirement: Repository has a LICENSE file
The repository SHALL contain a LICENSE file with the MIT license text and the author's copyright.

#### Scenario: LICENSE file exists
- **WHEN** a visitor checks the repository root
- **THEN** a LICENSE file is present with MIT license text

### Requirement: Repository has a CONTRIBUTING.md file
The repository SHALL contain a CONTRIBUTING.md file explaining the OpenSpec workflow, language rule, local test and type-check commands, commit and PR style, and the AGENTS.md rules.

#### Scenario: CONTRIBUTING.md file exists
- **WHEN** a visitor checks the repository root
- **THEN** a CONTRIBUTING.md file is present with the contribution guidelines

#### Scenario: CONTRIBUTING.md describes OpenSpec workflow
- **WHEN** a reader opens CONTRIBUTING.md
- **THEN** it explains that every change starts in `openspec/changes/`

#### Scenario: CONTRIBUTING.md describes language rule
- **WHEN** a reader opens CONTRIBUTING.md
- **THEN** it states that everything in the project is in English

#### Scenario: CONTRIBUTING.md describes local verification commands
- **WHEN** a reader opens CONTRIBUTING.md
- **THEN** it lists `scripts/test.sh` for tests and `luau-lsp analyze` for type checking

#### Scenario: CONTRIBUTING.md references AGENTS.md
- **WHEN** a reader opens CONTRIBUTING.md
- **THEN** it notes that AGENTS.md holds the rules for coding agents

### Requirement: Repository has a CODE_OF_CONDUCT.md file
The repository SHALL contain a CODE_OF_CONDUCT.md file based on the Contributor Covenant.

#### Scenario: CODE_OF_CONDUCT.md file exists
- **WHEN** a visitor checks the repository root
- **THEN** a CODE_OF_CONDUCT.md file is present based on the Contributor Covenant

### Requirement: Repository has a SECURITY.md file
The repository SHALL contain a SECURITY.md file directing reporters to use GitHub's private vulnerability reporting.

#### Scenario: SECURITY.md file exists
- **WHEN** a visitor checks the repository root
- **THEN** a SECURITY.md file is present

#### Scenario: SECURITY.md directs to private reporting
- **WHEN** a reader opens SECURITY.md
- **THEN** it asks reporters to use GitHub's private vulnerability reporting, not public issues

### Requirement: Repository has issue templates
The repository SHALL contain bug report and feature request templates in `.github/ISSUE_TEMPLATE/`.

#### Scenario: Bug report template exists
- **WHEN** a visitor opens the issue template chooser
- **THEN** a bug report template is available asking for Tern version, OpenSpec version, operating system, and steps to reproduce

#### Scenario: Feature request template exists
- **WHEN** a visitor opens the issue template chooser
- **THEN** a feature request template is available

### Requirement: Repository has a pull request template
The repository SHALL contain a PULL_REQUEST_TEMPLATE.md in `.github/` asking for the related OpenSpec change.

#### Scenario: PR template exists
- **WHEN** a contributor opens a pull request
- **THEN** a template is shown asking for the related OpenSpec change name

### Requirement: README notes project independence
The repository SHALL contain a README.md (or update an existing one) noting that Conspectus is an independent project, not affiliated with Fission AI (OpenSpec) or Stencil Labs (Tern).

#### Scenario: README contains independence note
- **WHEN** a visitor reads the README
- **THEN** it states Conspectus is independent and not affiliated with Fission AI or Stencil Labs
