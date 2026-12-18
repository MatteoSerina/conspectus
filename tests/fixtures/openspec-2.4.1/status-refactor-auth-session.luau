-- Generated from status-refactor-auth-session.json (OpenSpec CLI 2.4.1). Do not edit by hand.
return [==[{
  "changeName": "refactor-auth-session",
  "schemaName": "spec-driven",
  "planningHome": {
    "kind": "repo",
    "root": "/tmp/fx",
    "changesDir": "/tmp/fx/openspec/changes",
    "defaultSchema": "spec-driven"
  },
  "changeRoot": "/tmp/fx/openspec/changes/refactor-auth-session",
  "artifactPaths": {
    "proposal": {
      "outputPath": "proposal.md",
      "resolvedOutputPath": "/tmp/fx/openspec/changes/refactor-auth-session/proposal.md",
      "existingOutputPaths": [
        "/tmp/fx/openspec/changes/refactor-auth-session/proposal.md"
      ]
    },
    "specs": {
      "outputPath": "specs/**/*.md",
      "resolvedOutputPath": "/tmp/fx/openspec/changes/refactor-auth-session/specs/**/*.md",
      "existingOutputPaths": []
    },
    "design": {
      "outputPath": "design.md",
      "resolvedOutputPath": "/tmp/fx/openspec/changes/refactor-auth-session/design.md",
      "existingOutputPaths": []
    },
    "tasks": {
      "outputPath": "tasks.md",
      "resolvedOutputPath": "/tmp/fx/openspec/changes/refactor-auth-session/tasks.md",
      "existingOutputPaths": []
    }
  },
  "isPlanningComplete": false,
  "isComplete": false,
  "applyRequires": [
    "tasks"
  ],
  "nextSteps": [
    "Run openspec instructions specs --change \"refactor-auth-session\" --json before writing that artifact."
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
      "status": "ready",
      "requires": [
        "proposal"
      ]
    },
    {
      "id": "design",
      "outputPath": "design.md",
      "status": "ready",
      "requires": [
        "proposal"
      ]
    },
    {
      "id": "tasks",
      "outputPath": "tasks.md",
      "status": "blocked",
      "requires": [
        "specs",
        "design"
      ],
      "missingDeps": [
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
