# 02 — Candidates (MultiMeters, LibKa0s v1.131.1 -> v1.132.0)

Sources, in order: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` (10 commits, `01_DELTA.md` 3a); the
tag's `CHANGELOG.md` block `## v1.132.0 — 2026-12-13`; and the documents of every major whose minor moved:
`docs/api/Sim/version-9.3.13.7-docs.md`, `docs/api/Perf/version-19.1.1.14-docs.md`,
`docs/api/Widgets/version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md`, `docs/api/Skin/version-19.1.28.11.20.19.2.1.21.1.5.10-docs.md`,
the Options document keyed `41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2`, and
`docs/api/testkit/version-75-docs.md`, each against its predecessor. No contract blocker (`01_DELTA.md` 3g).

## Class A — reached the addon on the re-vendor alone (delivered, not offered)

| Item | What arrives | Evidence |
|---|---|---|
| LK-136, Perf 19 | `/mm perf` records `context.client` and its report opens the context block with `client:    Retail (<interface>)`; the `who:` line is unchanged on Retail | CHANGELOG `## v1.132.0`, *A perf capture names its client*: "Nothing to adopt: every host with a Perf probe records the client from the re-vendor on" |
| LK-EUI, SkinEUI 5 | Under the `eui` source, a checkbox painted with `borderInset`/`hover` hands both to EllesmereUI. Additive; this addon's checkboxes pass neither, so nothing it draws moves | CHANGELOG `## v1.132.0`, *An EllesmereUI-painted checkbox keeps its inset and hover* |
| v1.131.1 (span) | SimPanelRender 7's close-mark slot, carried by `b961afa` | `../2026-12-13-v1.131.1-v1.131.1/` |

## Not applicable

| Item | Why |
|---|---|
| LK-TABS, OptionsTabs 19 `muted` | No tab here stands for a section a switch turns off; the Header page's tabs stay live under Show title bar (their rows say so instead, LibKa0s#135 MM-RV130-1) |
| LK-135, OptionsComposeMaster 3 | This addon does not set `lockIsPreview`; its Lock frame tooltip is its own `notes.locked` wording |
| LK-FP, WidgetsFramePick 1 | No setting here anchors a window to another frame by name |

## Class B — host change required

| # | Candidate | Evidence | Touches | Recommendation | Blast radius |
|---|---|---|---|---|---|
| 1 | LK-138: draw `Sim.SampleYouAs(nil, <real classFile>, <real specID>)` wherever test or sim names the player, and wrap the fixture in `T.assertNoRealName` | Sim doc `version-9.3.13.7-docs.md`, *The sample "you"*; kit doc `version-75-docs.md`; CHANGELOG names Multi Meters' sim group | `modules/Sim.lua` (`realPlayer`), `modules/SimWorld.lua` (comment), `tests/test_sim_sample_you.lua` (new) | Adopt (run brief) | Replaces the drawn label only; the GUID and class stay real |
| 2 | LK-137: `HeaderButtons`' `spec.minimize` and `W.Fold` in place of `ApplyMinimized` | Widgets doc `version-32.4.7.19.3.8.8.8.5.2.3.1-docs.md`, *minimize* and *Fold*; CHANGELOG *What a consumer owes* names Multi Meters first | `modules/HeaderControls.lua`, `modules/Window*.lua` | Defer to MM-137 (run brief: "Do NOT adopt the header fold here") | Replaces code the addon owns |

## Class C — whole-module adoption

**None.** No major is new in this range.

## Where test and sim draw the player (LibKa0s#138 grep)

`grep -rnE 'UnitName\("player"\)|UnitFullName|GetRealmName|GetNormalizedRealmName|CharacterKey|RealmKey' --include='*.lua'`
outside `libs/` and `tests/_kit/`:

- `modules/Sim.lua` `realPlayer` read `C.UnitName("player")` into the sim world's local player, whose name
  every sim row, tooltip, recap and export then drew. **The one site.** Fixed (candidate 1).
- `core/Compat.lua:90-91`, `core/SimSetup.lua:62`: the `CharacterKey`/`RealmKey` wiring, a SavedVariables key
  and never drawn. Untouched.
- Test mode (`modules/Aggregator_Preview.lua`) draws no player of its own: its local row is the last of the
  library's sample people (`Sim.Sample` and `Sim.SampleCrowd`), never `UnitName("player")`. Untouched.
