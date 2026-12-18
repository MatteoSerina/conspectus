-- Generated from status-fix-login-timeout.json (OpenSpec CLI 2.4.1). Do not edit by hand.
return [==[{
  "changeName": "fix-login-timeout",
  "schemaName": "spec-driven",
  "planningHome": {
    "kind": "repo",
    "root": "/tmp/fx",
    "changesDir": "/tmp/fx/openspec/changes",
    "defaultSchema": "spec-driven"
  },
  "changeRoot": "/tmp/fx/openspec/changes/fix-login-timeout",
  "artifactPaths": {
    "proposal": {
      "outputPath": "proposal.md",
      "resolvedOutputPath": "/tmp/fx/openspec/changes/fix-login-timeout/proposal.md",
      "existingOutputPaths": [
        "/tmp/fx/openspec/changes/fix-login-timeout/proposal.md"
      ]
    },
    "specs": {
      "outputPath": "specs/**/*.md",
      "resolvedOutputPath": "/tmp/fx/openspec/changes/fix-login-timeout/specs/**/*.md",
      "existingOutputPaths": [
        "/tmp/fx/openspec/changes/fix-login-timeout/specs/auth/spec.md"
      ]
    },
    "design": {
      "outputPath": "design.md",
      "resolvedOutputPath": "/tmp/fx/openspec/changes/fix-login-timeout/design.md",
      "existingOutputPaths": [
        "/tmp/fx/openspec/changes/fix-login-timeout/design.md"
      ]
    },
    "tasks": {
      "outputPath": "tasks.md",
      "resolvedOutputPath": "/tmp/fx/openspec/changes/fix-login-timeout/tasks.md",
      "existingOutputPaths": [
        "/tmp/fx/openspec/changes/fix-login-timeout/tasks.md"
      ]
    }
  },
  "isPlanningComplete": true,
  "isComplete": true,
  "applyRequires": [
    "tasks"
  ],
  "nextSteps": [
    "All planning artifacts are complete. Run openspec instructions apply --change \"fix-login-timeout\" --json to inspect implementation progress."
  ],
  "actionContext": {
    "mode": "repo-local",
    "sourceOfTruth": "repo",
    "planningArtifacts": [
      "proposal",
      "specs",
      "design",
      "tasks"
    ],
    "linkedContext": [],
    "allowedEditRoots": [
      "/tmp/fx"
    ],
    "requiresAffectedAreaSelection": false,
    "constraints": [
      "Repo-local change artifacts and implementation edits are scoped to this project."
    ]
  },
  "artifacts": [
    {
      "id": "proposal",
      "outputPath": "proposal.md",
      "status": "done",
      "requires": []
    },
    {
      "id": "specs",
      "outputPath": "specs/**/*.md",
      "status": "done",
      "requires": [
        "proposal"
      ]
    },
    {
      "id": "design",
      "outputPath": "design.md",
      "status": "done",
      "requires": [
        "proposal"
      ]
    },
    {
      "id": "tasks",
      "outputPath": "tasks.md",
      "status": "done",
      "requires": [
        "specs",
        "design"
      ]
    }
  ],
  "root": {
    "path": "/tmp/fx",
    "source": "nearest"
  }
}
]==]
