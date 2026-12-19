# Design

## Context

The project already has a LICENSE file (MIT, copyright 2026 Matteo Serina). No other community health files exist. The proposal lists seven files to add or update. This is a documentation-only change with no code modifications.

See proposal.md - Why.

## Goals / Non-Goals

**Goals:**
- Add all community health files listed in the proposal
- Use the existing MIT LICENSE (already present)
- Create CONTRIBUTING.md, CODE_OF_CONDUCT.md, SECURITY.md
- Create GitHub issue templates (bug report, feature request)
- Create GitHub pull request template
- Create or update README.md with independence note

**Non-Goals:**
- No code changes to the plugin
- No changes to OpenSpec workflow or specs
- No CI/CD configuration

## Decisions

1. **LICENSE**: Already exists with MIT license. No action needed.

2. **CONTRIBUTING.md**: Write as a new file in the repository root. Structure:
   - OpenSpec workflow (changes in `openspec/changes/`)
   - Language rule (everything in English)
   - Local verification (tests: `scripts/test.sh`, type-check: `luau-lsp analyze --definitions=@tern=types/tern.d.luau host.luau window.luau lib/*.luau`)
   - Commit and PR style (conventional commits, reference OpenSpec change)
   - Reference to AGENTS.md for coding agent rules

3. **CODE_OF_CONDUCT.md**: Use Contributor Covenant v2.1 text, adapted for this project. Place in repository root.

4. **SECURITY.md**: New file in repository root. Directs to GitHub private vulnerability reporting.

5. **Issue templates**: Create `.github/ISSUE_TEMPLATE/bug_report.yml` and `.github/ISSUE_TEMPLATE/feature_request.yml` using GitHub's YAML form schema. Bug report asks for Tern version, OpenSpec version, OS, steps to reproduce.

6. **PR template**: Create `.github/PULL_REQUEST_TEMPLATE.md` asking for related OpenSpec change name.

7. **README.md**: Create new file (doesn't exist yet) with project description and independence note.

## Risks / Trade-offs

- [Risk] Contributor Covenant text is long → Mitigation: Use the standard concise version, link to full version online
- [Risk] Issue template YAML syntax errors → Mitigation: Follow GitHub's documented schema exactly, validate locally
- [Risk] README independence note could be missed → Mitigation: Place prominently at top of README
