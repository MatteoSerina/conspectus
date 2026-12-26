# Tasks

## 1. Add compatibility table to README.md

- [ ] 1.1 Create a compatibility table in `README.md` documenting supported Tern and OpenSpec versions for each release
  - Done when: `grep -A20 "Compatibility" README.md` shows a table with Tern version, OpenSpec version, and status columns

## 2. Create and maintain fixture folders

- [ ] 2.1 Ensure fixture folder `tests/fixtures/openspec-2.4.1/` exists with output of `list`, `list --specs` and `status`
  - Done when: the folder contains `list.json`, `list-specs.json`, and `status-*.json` files with valid JSON output
- [ ] 2.2 Add fixture folders for additional OpenSpec versions as needed
  - Done when: each supported OpenSpec version has a corresponding fixture folder

## 3. Run contract tests against fixtures

- [ ] 3.1 Verify contract tests of `tests/cli_test.luau` run against every fixture folder
  - Done when: `luau tests/cli_test.luau` passes for all fixture folders

## 4. Add weekly compatibility workflow

- [ ] 4.1 Create `.github/workflows/compat.yml` that runs weekly and:
  - [ ] 4.1.1 Installs the latest OpenSpec CLI
  - [ ] 4.1.2 Generates the JSON output on a sample project
  - [ ] 4.1.3 Compares it with the newest fixtures
  - [ ] 4.1.4 Opens an issue when the format changed
  - Done when: `.github/workflows/compat.yml` exists with all required steps

## 5. Add panel warning for unsupported OpenSpec version

- [ ] 5.1 Modify the panel to show a warning when the installed OpenSpec is older than the minimum supported version
  - Done when: the panel displays a warning banner for OpenSpec versions below the minimum

## 6. Add minimum Tern version compatibility check

- [ ] 6.1 Ensure Tern version is checked and documented
  - Done when: the Tern version is checked against the minimum required version

## 7. Verify all configuration

- [ ] 7.1 Run `openspec validate --all --strict` to ensure no spec regressions
  - Done when: validation passes with no errors
- [ ] 7.2 Run `scripts/test.sh` to ensure tests still pass
  - Done when: all tests pass
- [ ] 7.3 Run `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau` to verify type-check
  - Done when: type-check passes with no errors
- [ ] 7.4 Run `stylua --check .` to verify formatting
  - Done when: no formatting issues reported