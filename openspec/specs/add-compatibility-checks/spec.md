# add-compatibility-checks Specification

## Purpose

Provides compatibility checks between Conspectus, Tern, and OpenSpec versions. Ensures that users are warned about unsupported version combinations.

## Requirements

### Requirement: Compatibility table in README

The repository SHALL contain a compatibility table in `README.md` documenting the supported Tern and OpenSpec versions for each release.

#### Scenario: Compatibility table exists

- **WHEN** a user reads the README
- **THEN** a compatibility table is shown with columns for Tern version, OpenSpec version, and status (supported/unsupported)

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