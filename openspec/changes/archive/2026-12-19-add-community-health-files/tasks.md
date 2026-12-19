# Tasks

## 1. Verify LICENSE

- [x] 1.1 Confirm LICENSE exists with MIT license and correct copyright
  - Done when: `cat LICENSE` shows MIT license with "Copyright (c) 2026 Matteo Serina"

## 2. Create CONTRIBUTING.md

- [x] 2.1 Write CONTRIBUTING.md in repository root
  - Done when: `cat CONTRIBUTING.md` shows all sections: OpenSpec workflow, language rule, local verification commands, commit/PR style, AGENTS.md reference

## 3. Create CODE_OF_CONDUCT.md

- [x] 3.1 Write CODE_OF_CONDUCT.md in repository root based on Contributor Covenant v2.1
  - Done when: `cat CODE_OF_CONDUCT.md` shows Contributor Covenant content with project-specific contact

## 4. Create SECURITY.md

- [x] 4.1 Write SECURITY.md in repository root directing to GitHub private vulnerability reporting
  - Done when: `cat SECURITY.md` shows the reporting instruction

## 5. Create GitHub issue templates

- [x] 5.1 Create `.github/ISSUE_TEMPLATE/bug_report.yml` with fields for Tern version, OpenSpec version, OS, steps to reproduce
  - Done when: file exists and `cat .github/ISSUE_TEMPLATE/bug_report.yml` shows all required fields

- [x] 5.2 Create `.github/ISSUE_TEMPLATE/feature_request.yml`
  - Done when: file exists and `cat .github/ISSUE_TEMPLATE/feature_request.yml` shows the template

## 6. Create GitHub pull request template

- [x] 6.1 Create `.github/PULL_REQUEST_TEMPLATE.md` asking for related OpenSpec change
  - Done when: `cat .github/PULL_REQUEST_TEMPLATE.md` shows the template with change reference

## 7. Create README.md

- [x] 7.1 Write README.md with project description and independence note
  - Done when: `cat README.md` shows Conspectus description and "not affiliated with Fission AI (OpenSpec) or Stencil Labs (Tern)"

## 8. Verify all files

- [x] 8.1 Run `openspec validate --all --strict` to ensure no spec regressions
  - Done when: validation passes with no errors

- [x] 8.2 Run `scripts/test.sh` to ensure tests still pass
  - Done when: all tests pass
