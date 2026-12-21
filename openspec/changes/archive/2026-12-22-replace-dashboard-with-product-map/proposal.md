# Proposal

## Why

The dashboard of `add-openspec-dashboard` works, but it looks like many other tools. It lists changes and files, and the user still has to read every markdown file and imagine the result. That takes time and attention, and errors in the artifacts slip through.

I want Conspectus to show what the product does today and what a change will do to it, at a glance. I want it to point at the parts of the artifacts that need a correction, and to open them at the right line. Then I read markdown only where the map sends me.

Measurements on the OpenSpec repository itself (48 capabilities, 353 requirements, 6 open changes) shaped this design:

- A change touches up to 11 capabilities. So the change view stacks one section per capability, and big changes start folded.
- A scenario has 208 characters in the median, and 60% of scenarios have `AND` lines. So cards show scenario names, and the full text appears on hover.
- `openspec validate` already finds missing `THEN` steps and requirements without scenarios. It reports a missing MODIFIED target only once per file. So Conspectus uses `validate` and adds its own checks.

## What Changes

- The Conspectus panel replaces the dashboard with a product map. The block, its id and the palette command stay the same.
- A rail on the left lists "Product today" and every open change, with its task progress and a status pill.
- The today view shows the capability index: one tile per capability, with its requirement count and marks for what open changes touch. A click on a tile shows its requirements as cards.
- The change view shows only what the selected change touches: one section per capability, with a card per added, modified, removed or renamed requirement. Unchanged requirements stay in one folded line.
- Cards show scenario names, a word diff of a changed requirement text, and a hover card with the full text.
- Review signals list the problems of the change, from `openspec validate` and from Conspectus's own checks. A signal opens its file at the exact line.
- The keyboard moves through the rail, the map and the signals. `/` filters the map.
- The panel reloads within 5 seconds when any markdown file of an open change or any current spec changes.
- The panel shows one change at a time. It has no view of all open changes together.
- New stylesheet `conspectus.css`, scoped to the block. It uses only Tern theme variables, so the panel follows the light and dark theme.
- The Specs tab, the summary tiles and the expanded change card go away.
- The mockup in `mockup/` shows the expected result and guides the work.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `openspec-dashboard`: the panel becomes a product map. Requirements about the rail, artifact states, files, keys, refresh and look change. The summary, change details and spec list are removed. Capability index, change sections, requirement cards, review signals and filter are added.

## Impact

- Requires `add-openspec-dashboard` to be archived first, so that `openspec/specs/openspec-dashboard/spec.md` exists.
- Changed code: `plugin.toml`, `host.luau`, `window.luau` and `lib/view.luau`, which is rewritten.
- New code, with stubs, tests and fixtures already in the repository: `lib/lines.luau`, `lib/link.luau`, `lib/watch.luau`, `lib/layout.luau`, `lib/textdiff.luau`, `lib/mapcli.luau`, `lib/mapmodel.luau`, `lib/signals.luau`, `lib/items.luau`, `lib/nav.luau`, `tests/*_test.luau` for each of them, and `tests/fixtures/shop-api/`.
- New files written before implementation: `conspectus.css` and `lib/state.luau`.
- More CLI calls: `openspec show` for each touched capability and `openspec validate` for each open change. They run one at a time, after each reload, and their results are cached until the next reload.
- Implement this change before `prepare-public-launch`, because the README describes the panel.
- The plugin still never writes files under `openspec/`.
