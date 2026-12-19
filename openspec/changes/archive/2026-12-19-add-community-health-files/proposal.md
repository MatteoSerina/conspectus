# Proposal

## Why

Visitors decide in seconds whether a repository is cared for. GitHub shows a "community profile" checklist that looks for README, LICENSE, CODE_OF_CONDUCT, CONTRIBUTING and issue templates. Without these files the project looks abandoned or private, and nobody knows how to report a bug or a vulnerability.

## What Changes

- Add `LICENSE` with the license the author picks. OpenSpec and the Tern SDK both use the MIT license.
- Add `CONTRIBUTING.md`. It explains:
  - the OpenSpec workflow: every change starts in `openspec/changes/`;
  - the language rule: everything in English;
  - how to run tests and type checks locally;
  - commit and pull request style;
  - that `AGENTS.md` holds the rules for coding agents.
- Add `CODE_OF_CONDUCT.md`, based on the Contributor Covenant.
- Add `SECURITY.md`. It asks reporters to use GitHub's private vulnerability reporting, not public issues.
- Add templates in `.github/ISSUE_TEMPLATE/`: bug report and feature request. The bug report asks for the Tern version, the OpenSpec version, the operating system and steps to reproduce.
- Add `.github/PULL_REQUEST_TEMPLATE.md`, which asks for the related OpenSpec change.
- Add a note to the README: Conspectus is an independent project, not affiliated with Fission AI (OpenSpec) or Stencil Labs (Tern).

## Capabilities

### New Capabilities

- `repository-health`: the files that describe license, contribution rules, conduct, security and how to report problems.

### Modified Capabilities

None.

## Impact

- Documentation and GitHub configuration only. No change to the plugin code.
- Depends on one decision by the author: the license.
