# Proposal

## Why

Tern has no official plugin registry. Tern's distribution guide lists three steps to be found: the exact install command in the README, the GitHub topic `tern-plugin`, and an entry in the community catalog Awesome Tern.

Tern's security page adds one more point. Tern has no permissions and no approval prompts: a plugin runs with the user's full rights as soon as it is installed. The page asks authors to say in the README which programs the plugin runs, which servers it contacts and which files it writes. A plugin that does not say it asks for blind trust.

## What Changes

- Complete the README:
  1. a GIF or short video of the panel in use, near the top;
  2. the exact install command, `tern plugin install github.com/OWNER/conspectus`;
  3. requirements: Tern version, the `openspec` CLI and where the plugin looks for it;
  4. a section "What Conspectus runs, reads and writes";
  5. the section "The name", with the text of D12 in change `add-openspec-dashboard`.
- Content of "What Conspectus runs, reads and writes":
  - programs: `openspec` with fixed arguments, and `$SHELL -lc 'command -v openspec'` once, to find it;
  - files read: the content of `openspec/` and the optional `conspectus.json`;
  - files written: none;
  - network: no server contacted, no telemetry.
- Check in the code that every external program runs through an argument list, never through a shell string built from project data.
- Repository settings: description, topics `tern-plugin`, `openspec` and `spec-driven-development`, social preview image.
- Open a pull request to the Awesome Tern catalog, adding an entry to its `list.yml` as its `CONTRIBUTING.md` asks.

## Capabilities

### New Capabilities

- `public-listing`: public README, transparency about the plugin's behavior, and presence in the community catalog.

### Modified Capabilities

None.

## Impact

- `README.md`, plus images in `docs/`.
- A review of `host.luau`, `lib/bin.luau` and `lib/cli.luau`.
- Depends on `add-community-health-files`, `add-ci-quality-gates` and `add-release-process`: the launch needs a license, a green CI and a first tagged release.
