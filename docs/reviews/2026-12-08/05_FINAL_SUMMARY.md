# Final summary — Ka0s Multi Meters review of 2026-12-08

*Written assuming every check in `03_SMOKE_TESTS.md` has passed. The commit range is filled in at merge.*

## Headline

This cycle made two guards trustworthy again. `Disabled 6` now proves that every event it fires reaches a handler. Before, 15 of its 37 names reached nothing and it still passed. The restricted-pass allocation ceiling was re-derived from 18.5% headroom back to 3.5%. The cycle also cleared the release gate by peeling six functions under CCN 15 along named seams, and gave the brand one constant. The verb help now goes through the locale, and three misleading comments were corrected. Nothing a player sees changed, apart from the brand now being guaranteed identical on every surface.

## Counts

`Critical fixed: 0, High fixed: 0, Medium fixed: 3, Low fixed: 3`. None deferred.

## Changes by theme

### A — Evidence that can go red

- **What changed:** `Disabled 6` asserts at least one handler was reached for every event and bus message it fires, and its red-under note names a mutation it actually catches. `tests/perf.lua`'s `RESTRICTED_BYTES_CEILING` was re-derived from three runs, with the commit that moved it recorded, and `docs/performance.md`'s restricted figures were corrected.
- **Why it mattered:** a test that passes when it dispatched nothing reads as coverage while providing none (`testing-§12`). A ceiling five times looser than its comment would have let roughly 67 KB/iter of new mid-pull allocation through.
- **Findings / changes:** F-001, F-003 / C-01, C-03.
- **Files:** `tests/test_disabled.lua`, `tests/perf.lua`, `docs/performance.md`.

### B — Release gate clear

- **What changed:** six functions were peeled under CCN 15: `besideBlind`, `lineStyle`, `barColor`, `loadInstance`, `WindowProto:ApplyMinimized` and `HeaderControls:Apply`. Each is a pure move to a helper named for what it does. `barColor` dispatches on a table built once at load.
- **Why it mattered:** the tag is gated on zero functions above CCN 15 (`automated-tests-§3`). Four of the six had crossed since the last record and two were owed peels.
- **Findings / changes:** F-002 / C-02.
- **Files:** `modules/Tooltip.lua`, `modules/Tooltip_Lines.lua`, `modules/Row.lua`, `tests/run.lua`, `modules/Window_Header.lua`, `modules/HeaderControls.lua`, plus `tests/test_tooltip_place.lua` if a characterization case was added.

### C — One name per fact

- **What changed:** `NS.Constants.BRAND` is the one spelling of `Ka0s Multi Meters`, read by the launcher label, the Keybindings header, the debug console, the skin owner, the perf title, the settings parent and the slash descriptor. The brand is no longer routed through `NS.L`. All 22 slash verb descriptions are routed. Three `modules/Row.lua` comments now describe the code.
- **Why it mattered:** `launcher-§6` requires the binding header to come from the one brand constant. `localization-§1` names slash help in its routing SHOULD. A comment inviting raw provider rows into `RowProto:Update` would lead a future change into a secret-boolean truth test.
- **Findings / changes:** F-004, F-005, F-006 / C-04, C-05, C-06.
- **Files:** `core/Constants.lua`, `core/LauncherSetup.lua`, `core/DebugLogSetup.lua`, `core/SkinSetup.lua`, `core/PerfSetup.lua`, `settings/OptionsSetup.lua`, `settings/Slash.lua`, `locales/enUS.lua`, `tests/test_launchersetup.lua`, `modules/Row.lua`.

## API / behavior changes

- None to slash verbs, settings paths, SavedVariables or defaults.
- Locale: 20 new `locales/enUS.lua` keys (the verb descriptions). The `L["Ka0s Multi Meters"]` key is removed if nothing else reads it.

## Saved-variable / migration notes

None. `NS.SCHEMA_VERSION` is unchanged and no migration step was added.

## Deprecated-API migrations

None.

## Performance impact

The only perf-tagged change is C-03, the ceiling, which changes no shipped code. C-02 was held to "no rise" on `tests/perf.lua`'s `refresh20x7` (297216.1 bytes/iter before), and the after figure is the value the pre-flight run records. No in-client capture was required.

## Test and complexity movement

- Pass count before: **2703** (0 failed, 1 skip, 2704 total), equal to `docs/test-cases.md` and the README badge.
- After: 2703, or 2704 if C-02 added a characterization case to `tests/test_tooltip_place.lua`. In that case `docs/test-cases.md` and the badge moved in the same commit.
- Complexity: 6 warnings (max CCN 19) → 0. The next release's `RESULTS.md` regeneration should confirm the four new entries and the two owed ones gone, and should record `core/Diagnostics.lua` (1033) in the band list.

## Known follow-ups

- **`docs/automated-tests/RESULTS.md`** is 90 commits behind HEAD. It is refreshed by the next release run, not by this cycle.
- **LibKa0s re-vendor.** MultiMeters vendors `v1.124.1`, while LootHistory (`v1.128.0`) and TradeCraft (`v1.127.0`) are ahead. That is a `/dev-copilot:wow-revendor-libka0s` sweep item, not a defect.
- **Kit `RegisterCallback` recording** (open-evolutions) would let `Disabled 6`'s bus half drop its hand-written receiver walk.
- **Prior F-009** (vehicle pair unit filter) remains deferred pending a capture.

## Verification evidence

- `03_SMOKE_TESTS.md` with the sign-off table filled in.
- Commit range: `RV1208-01..11` on `feat/2026-12-08-collection-sweep`. To be filled in at merge.

## Suggested commit message / PR description

```
MultiMeters: review remediation 2026-12-08 (F-001..F-006)

- Disabled 6 asserts every fire reached a handler; 15 of its 37 names
  (the bus messages) reached none and it still passed (F-001)
- Six functions peeled under CCN 15 so the release gate is clear:
  besideBlind, lineStyle, barColor, loadInstance, ApplyMinimized,
  HeaderControls.Apply (F-002)
- RESTRICTED_BYTES_CEILING re-derived at +3.5% (was 18.5% loose);
  performance.md figures corrected (F-003)
- One NS.Constants.BRAND for every brand surface and the binding header
  (F-004); slash verb descriptions routed through NS.L (F-005); three
  stale Row.lua comments corrected (F-006)

Review bundle: docs/reviews/2026-12-08/
```
