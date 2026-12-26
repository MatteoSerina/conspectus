# Tasks

## 1. Add compatibility table to README.md

- [x] 1.1 Create a compatibility table in `README.md` documenting supported Tern and OpenSpec versions for each release
  - Done when: `grep -A20 "Compatibility" README.md` shows a table with Tern version, OpenSpec version, and status columns

## 2. Add panel warning for unsupported OpenSpec version

- [x] 2.1 Modify the panel to show a warning when the installed OpenSpec is older than the minimum supported version
  - Done when: the panel displays a warning banner for OpenSpec versions below the minimum

## 3. Add minimum Tern version compatibility check

- [x] 3.1 Ensure Tern version is checked and documented
  - Done when: the Tern version is checked against the minimum required version

## 4. Verify all configuration

- [x] 4.1 Run `openspec validate --all --strict` to ensure no spec regressions
  - Done when: validation passes with no errors
- [x] 4.2 Run `scripts/test.sh` to ensure tests still pass
  - Done when: all tests pass
- [x] 4.3 Run `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau` to verify type-check
  - Done when: type-check passes with no errors
- [x] 4.4 Run `stylua --check .` to verify formatting
  - Done when: no formatting issues reported
