# add-compatibility-checks Specification

## Purpose

Provides compatibility checks between Conspectus, Tern, and OpenSpec versions. Ensures that JSON output format changes are detected early and users are warned about unsupported version combinations.

## Requirements

### Requirement: Compatibility table in README

The repository SHALL contain a compatibility table in `README.md` documenting the supported Tern and OpenSpec versions for each release.

#### Scenario: Compatibility table exists

- **WHEN** a user reads the README
- **THEN** a compatibility table is shown with columns for Tern version, OpenSpec version, and status (supported/unsupported)

#### Scenario: Table is kept up-to-date

- **WHEN** the weekly compatibility workflow runs
- **THEN** the compatibility table is updated with new version combinations as they are tested

### Requirement: Fixture folders per OpenSpec version

The repository SHALL maintain fixture folders in `tests/fixtures/`, one per supported OpenSpec version, containing the JSON output of `openspec list`, `openspec list --specs`, and `openspec status`.

#### Scenario: Fixture folder exists for a version

- **WHEN** a new OpenSpec version is supported
- **THEN** a fixture folder is created with the name `openspec-<version>` containing `list.json`, `list-specs.json`, and `status-*.json` files

#### Scenario: Fixture folder contains expected output

- **WHEN** the contract tests run against a fixture folder
- **THEN** the JSON output structure matches the expected schema for that OpenSpec version

### Requirement: Contract tests against fixtures

The repository SHALL run the contract tests of `tests/cli_test.luau` against every fixture folder to verify JSON output format consistency.

#### Scenario: Contract tests execute

- **WHEN** the CI workflow runs
- **THEN** contract tests are executed against all fixture folders in `tests/fixtures/`

#### Scenario: Contract tests pass

- **WHEN** all fixture folders have compatible JSON output
- **THEN** all contract tests pass and the CI workflow continues

#### Scenario: Contract tests fail on format change

- **WHEN** the OpenSpec CLI JSON output format changes
- **THEN** contract tests fail and the workflow opens an issue or updates fixtures

### Requirement: Weekly compatibility workflow

The repository SHALL contain a GitHub Actions workflow at `.github/workflows/compat.yml` that runs weekly to verify OpenSpec format compatibility.

#### Scenario: Workflow runs weekly

- **WHEN** the weekly schedule triggers
- **THEN** the workflow installs the latest OpenSpec CLI, generates JSON output on a sample project, compares it with the newest fixtures, and opens an issue when the format changed

#### Scenario: Workflow detects format change

- **WHEN** the generated JSON output differs from the fixture
- **THEN** the workflow opens a GitHub issue describing the format change

#### Scenario: Workflow updates fixtures on format change

- **WHEN** a format change is detected and approved
- **THEN** the workflow updates the fixture folders with the new JSON output

### Requirement: Panel warning for unsupported OpenSpec version

The Conspectus panel SHALL show a clear warning when the installed OpenSpec is older than the minimum supported version.

#### Scenario: Warning displayed for old OpenSpec

- **WHEN** a user opens Conspectus and the installed OpenSpec version is below the minimum
- **THEN** a warning banner is shown in the panel indicating the minimum supported version and suggesting an upgrade

#### Scenario: No warning for supported version

- **WHEN** the installed OpenSpec version meets or exceeds the minimum
- **THEN** no warning is shown

### Requirement: Minimum Tern version compatibility

The repository SHALL document and check the minimum Tern version required by Conspectus.

#### Scenario: Tern version check

- **WHEN** the CI workflow runs or the panel initializes
- **THEN** the installed Tern version is checked against the minimum required version

#### Scenario: Warning for unsupported Tern version

- **WHEN** the installed Tern version is below the minimum
- **THEN** a warning is shown in the panel or CI fails