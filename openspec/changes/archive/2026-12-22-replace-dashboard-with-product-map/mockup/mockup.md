# Mockup

Three images show the expected result with the data of the example project (`scripts/make_example.py`). They use a light theme. In Tern the colors come from the active theme through `conspectus.css`, so a dark theme looks different and that is expected.

The images are a guide for layout, texts and states. When an image and `design.md` disagree, `design.md` wins. Fonts and exact pixel sizes may differ.

## today.png: "Product today" selected

| Area | What it is | Classes (`conspectus.css`) |
|---|---|---|
| Left column | The rail: "Product today" (selected), then the open changes with progress bar, tasks and status pill | `cs-rail`, `cs-ri`, `cs-sel`, `cs-ri-name`, `cs-pill-*` |
| Top bar | Title, project path, filter box | `cs-head`, `cs-title`, `cs-filter` |
| Grid | The capability index: one tile per spec, with requirement count and change marks (`+1`, `~2`, `−1`, `↷1`) | `cs-tiles-<n>`, `cs-tile`, `cs-marks`, `cs-op-*` |
| Tile `auth` | The capability open on the right, highlighted | `cs-tile cs-sel` |
| Right column | The requirements of `auth`: name, two lines of text, scenario names | `cs-detail`, `cs-card`, `cs-card-text`, `cs-sc` |
| Bottom bar | Key hints | `cs-keys`, `cs-kbd` |

The counts of the marks in the image may differ from the example project. That is fine: the panel takes them from `mapmodel.marks`.

## change.png: `fix-login-timeout` selected

| Area | What it is | Classes |
|---|---|---|
| Left column | The rail with `fix-login-timeout` selected | `cs-ri cs-sel` |
| Top bar | Change name and tasks | `cs-head` |
| Buttons row | Proposal, Design, Tasks with their state, then the capability count and delta counts | `cs-arts`, `cs-art` |
| Small grid | The index strip: every capability; touched ones are wider, outlined and show their counts | `cs-strip-<n>`, `cs-chip`, `cs-hit` |
| Yellow box | The review signals. The first row has the cursor (blue ring) | `cs-signals`, `cs-sig`, `cs-sig-where`, `cs-cur` |
| Box `auth` | A section: header, cards in delta order, the folded line of unchanged requirements | `cs-sec`, `cs-sec-head`, `cs-cards-<n>`, `cs-fold` |
| Green card | ADDED requirement, with the label of its signal | `cs-card cs-card-add`, `cs-labels` |
| Yellow cards | MODIFIED: "Login" marks the added scenario; "Session lifetime" shows the word diff "8" → "4" | `cs-card-mod`, `cs-sc-added`, `cs-del`, `cs-ins` |
| Red card | REMOVED, name struck through, scenarios struck through | `cs-card-rem`, `cs-struck`, `cs-sc-removed` |
| Blue card | RENAMED, with "renamed from Password reset" | `cs-card-ren` |
| Right panel | Tern's native file block, opened by Enter on the first signal at line 5. Do not implement it: `cx.docs:open` shows it | — |

The rail order in the image is only an example. The real order follows `cli.sort_changes`.

## edge-cases.png: four states

| Panel | State | What to check |
|---|---|---|
| A | `add-gift-cards`: a change with 7 sections | Sections start folded (`▸`). `checkout` comes first because it has a signal, then the new capabilities with a dashed border and "new capability", then the rest A to Z |
| B | Requirement not found | The blocking signal names the closest requirement. The card has a dashed red border (`cs-card-missing`) and the label "not in checkout" |
| C | `add-wishlist-sharing`: only a proposal | The empty state, the artifact states and the "Open proposal" button. No signal |
| D | A long requirement, real data from the OpenSpec repository | The card shows two lines of text, four scenario names and "20 more scenarios". The panel on the right shows what the hover card holds: the full text and the scenarios, rendered with `tern.ui.md` |
