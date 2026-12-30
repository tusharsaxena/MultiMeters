# Test and sim mode re-look, 2026-12-30: the inventory

Run by `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.0), as the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `6d9aaa3`. A whole-addon look.
What has not moved since an earlier inventory (2026-12-09, 2026-12-14, 2026-12-16, 2026-12-26) is cited
there, not repeated.

## What changed since the last re-look

`git log df8202d..HEAD` on `core/ modules/ settings/ locales/ defaults/`, and the re-vendors:

| Commit | Player-visible change | Reaches test or sim mode? |
|---|---|---|
| `ae039b3` MM-171 | The Export modal and its copy window say their rows are samples or simulated (LibKa0s#171) | **Yes.** It closes TS-30, the one open row of 2026-12-26 |
| `9ed23da` | Insights fits its chart columns to their texts, and an open window follows a new font | Yes: the same view draws test and simulated data |
| `c5c5e35`, `a8bd0f6`, `8275967` | Tool window scale, and its tooltip | The step panel takes the scale, inside the library |
| `f6621a1` and the 2.2.0 release | `bindRow` split in `settings/ColumnBlocks.lua` | No |
| LibKa0s v1.142.0 to v1.150.0 | `SimPanel`, `SimPanelRender` and `WidgetsMarker` changed; `Sim.lua` is still minor 9 | The panel and the strips are the library's |

`modules/Sim*.lua`, `core/SimSetup.lua` and `modules/Aggregator_Preview.lua` had no change since `3427573`.

## Inputs read

| Input | What was read |
|---|---|
| The standard | `STANDARDS.md` **v2.153.1 (2026-12-30)**, from the sibling checkout, clean, HEAD `2a41941` equal to `git ls-remote origin master`. `preview-mode` read whole. Since v2.142.0 that section changed only in *Kept current at every release*: the re-look runs before the bump, and an open P1 row blocks the release. The neighbor sections were not read again; the audit of 2026-12-30 read `slash-commands` closely |
| The Sim document | LibKa0s `v1.150.0`, vendored `Sim.lua` minor 9 and `SimPanel.lua` minor 14. The contract this addon uses is the one 2026-12-26 read |
| Deviations | `docs/ARCHITECTURE.md`, `## Documented deviations`: no row about test mode or the simulator |
| Last release answer | `docs/automated-tests/20261226-134104/ANALYSIS.md`: **Refreshed**, with TS-30 deferred to LibKa0s#171 |
| Clients | `roster_clients.py MultiMeters` prints `retail`: one column per source |

## 1.1 What the addon draws: the rows this re-look adds or takes up again

| Row | State | Source |
|---|---|---|
| X1 to X3 | The Export modal and copy window, in test mode and in a session, with a marker | `modules/Export.lua` `rowsAre`, the descriptor's `marker` |
| N1 | An open Insights window redrawn after a font change, in either mode | `modules/Insights_View.lua` `View.Redraw` |
| G15 | A guardian no group member owns, as a row of its own | `modules/Aggregator.lua` `unownedAllyRow` |
| G16 | A delve companion, filed under `None` with a class (issue #56) | the same, through `companionClass` |
| G19 | A total in the billions, and with it a length in hours | the client's formatter; `modules/Format.lua` `Format.Duration`'s hour branch |

G15, G16 and G19 are the 2026-12-09 rows TS-11 and TS-12 deferred. A `release` run takes every row it can
close in the data and the scenarios, and the visibility contexts since added the delve TS-11 was waiting for.

## 1.2 The inventory of test and sim data

- **A. Test mode.** Unchanged: ten deterministic rows (`PREVIEW_SEED = 1`), one pet, cross-realm names, the
  recap, the breakdown and three enemies. New reader of the mode: the Export marker.
- **B. The unlock preview.** None; the explicit test mode is the preview.
- **C. The simulator.** Six scenarios at the start of this run: `dungeon`, `raid`, `wipe`, `zone`, `ranks`,
  `contexts`. All Retail.
- **D. One-shot previews.** The skin picker's, unchanged.
- **E. Sample people.** The library's `Sample`, `SampleCrowd` and `SampleYouAs` only.
- **F. Suites.** New since 2026-12-26: the Export marker cases in `tests/test_export_modal.lua`. The
  unowned rows were pinned only by `tests/test_aggregator.lua` and `tests/test_aggregator_identity.lua`.
- **G. Smoke rows.** EXPORT-66 and EXPORT-67 (the marker) read pass, owner-marked 2026-12-29. SIM-13 still
  reads *not run*.
- **H. Docs.** `docs/scope.md`, `docs/module-map.md`, `docs/data-flow.md`, `docs/ARCHITECTURE.md`,
  `docs/testing.md` and the README's *Sim mode*, each naming six scenarios.

## 1.4 Currency

`## Interface: 120107`. The newest Retail build on wago.tools is **12.1.7.71586** (2026-12-18), newer than the
71423 build the last check read, so every id was read again:

| Data | Result |
|---|---|
| 52 spell ids (test mode, class, pet and enemy spells) | All in `SpellName`; every name the data carries matches |
| Arcanotron Custos, Seranel Sunlash, Gemellus | In `JournalEncounter`, instance 1300 (Magisters' Terrace) |
| Imperator Averzian | In `JournalEncounter`, instance 1307 (The Voidspire) |
| Windrunner Spire; Harandar | `JournalInstance` 1299; `UiMap` 2413 |
| Maps 2759, 2799, 2952, 3074 | Names and instance types match; 2952 has difficulty 208, 3074 has 12 |
| Valeera Sanguinar, creature 248567 | The name is in `Creature` under other ids. 248567 is not in that partial table; it was measured in game (`core/Constants.lua`) |

The comments that named 12.0.5 now name the build checked (TS-34).

## 1.5 Secret values and combat

Unchanged. Neither mode can show a restricted pull; the secret paths are covered by the headless cases and the
COMBAT smoke rows. In a live delve the companion's display type is secret mid-pull and identity mode builds the
grid; the new `delve` scenario shows the state out of combat, as every scenario does.

## 1.7 The baseline

`ka0s-bounded luacheck .`: 0 warnings, 0 errors in 210 files. `lua tests/run.lua --jobs auto`: 2857 passed,
0 failed, 1 skipped. Green.
