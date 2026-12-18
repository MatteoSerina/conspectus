-- Generated from status-add-dark-mode.json (OpenSpec CLI 2.4.1). Do not edit by hand.
return [==[{
  "changeName": "add-dark-mode",
  "schemaName": "spec-driven",
  "planningHome": {
    "kind": "repo",
    "root": "/tmp/fx",
    "changesDir": "/tmp/fx/openspec/changes",
    "defaultSchema": "spec-driven"
  },
  "changeRoot": "/tmp/fx/openspec/changes/add-dark-mode",
  "artifactPaths": {
    "proposal": {
      "outputPath": "proposal.md",
      "resolvedOutputPath": "/tmp/fx/openspec/changes/add-dark-mode/proposal.md",
      "existingOutputPaths": [
        "/tmp/fx/openspec/changes/add-dark-mode/proposal.md"
      ]
    },
    "specs": {
      "outputPath": "specs/**/*.md",
      "resolvedOutputPath": "/tmp/fx/openspec/changes/add-dark-mode/specs/**/*.md",
      "existingOutputPaths": [
        "/tmp/fx/openspec/changes/add-dark-mode/specs/theming/spec.md"
      ]
    },
    "design": {
      "outputPath": "design.md",
      "resolvedOutputPath": "/tmp/fx/openspec/changes/add-dark-mode/design.md",
      "existingOutputPaths": [
        "/tmp/fx/openspec/changes/add-dark-mode/design.md"
      ]
    },
    "tasks": {
      "outputPath": "tasks.md",
      "resolvedOutputPath": "/tmp/fx/openspec/changes/add-dark-mode/tasks.md",
      "existingOutputPaths": [
        "/tmp/fx/openspec/changes/add-dark-mode/tasks.md"
      ]
    }
  },
  "isPlanningComplete": true,
  "isComplete": true,
  "applyRequires": [
    "tasks"
  ],
  "nextSteps": [
    "All planning artifacts are complete. Run openspec instructions apply --change \"add-dark-mode\" --json to inspect implementation progress."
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
