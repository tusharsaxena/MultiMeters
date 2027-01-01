# MultiMeters: version proposal, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

- Base: 2.2.0 (2.2.0-release)
- Level: minor
- **Proposed: 2.3.0.** The owner confirms it.
- Set by b8ec4c1 (Show tooltips, Maximum deaths), 917b6e8 (Insights window scale), 13129e3 (Column spacing) and c5c5e35
  (Tool window scale).
- `proposal.flags`: none (no default key removed). No slash verb was removed. Nothing found is a breaking change.
- W4 does not hold: player files changed.

## Drafted highlights for the next version

Drafted by the version step of today's earlier run, which ran the de-AI pass; no player file changed since. No words of the owner's are stored.

- Added Show tooltips, which can switch off a window's tooltips, and Maximum deaths, which sets how many deaths the Deaths tooltip lists (0 lists them all)
- Added Column spacing for the gap between columns, and Insights window scale and Tool window scale on General > Window
- The Insights window has a settings button, and the Insights and Export title bars now say Multi Meters
- The export window says when its rows are test mode samples or come from a simulation
- Turning the addon off now closes the export and simulator windows, and turning it back on during a fight no longer brings back test mode's made-up players

Perf sentence: none. The perf suite ran.

## Commits since the tag

| Commit | Level | Reason |
|---|---|---|
| 1b3702b Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| fac5a5c Smoke tests: the open release checks passed, the owner's word 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 12b3f7d Pre-release: the owner waives the in-game capture for this release, 2027-01-01 | none | touches only paths .pkgmeta ignores |
| b5ac9c4 Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| f925593 Record automated tests 20270101-125651 for 2.3.0 | none | touches only paths .pkgmeta ignores |
| 8b78e60 PERF:ceiling:windowsTab_frame2: fit the byte ceiling to a recorded run | none | touches only paths .pkgmeta ignores |
| 47098b8 Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| c149cb6 Record automated tests 20270101-103345 for 2.3.0 | none | touches only paths .pkgmeta ignores |
| 24ffbaf DOCS: Sync the docs with MM-A-52 and MM-A-53 | none | touches only paths .pkgmeta ignores |
| bc17e11 TEST-SIM: Test and sim re-look of 2027-01-01, one smoke row corrected | none | touches only paths .pkgmeta ignores |
| 7a18298 DEBUG: Debug coverage check of 2027-01-01, one small gap recorded | none | touches only paths .pkgmeta ignores |
| cdc2dca SETTINGS: Settings panel review of 2027-01-01, nothing to ask | none | touches only paths .pkgmeta ignores |
| 4b03cfa MM-A-52: name the addon in the Insights and Export title bars | patch | player files changed, nothing new named |
| a68ca82 MM-A-53: end test mode when the addon stands up in a fight | patch | player files changed, nothing new named |
| dc9132e Pre-release: the owner's answers to the last list, 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 91b8e4a DOCS: Sync the docs, one file size corrected | none | touches only paths .pkgmeta ignores |
| b6856a1 TEST-SIM: Third test and sim re-look of 2026-12-31, no data to fix | none | touches only paths .pkgmeta ignores |
| 7cfc9ce DEBUG: Debug coverage check of 2026-12-31, third run, nothing to fix | none | touches only paths .pkgmeta ignores |
| fd8fd0a DC-1: Say that Copy needs a source window, in chat and in the log | patch | player files changed, nothing new named |
| 1cd19c0 SETTINGS: Third settings panel review of 2026-12-31, nothing to ask | none | touches only paths .pkgmeta ignores |
| 84e046c AUDIT: Standards audit 2026-12-31, third run, against v2.154.0 | none | touches only paths .pkgmeta ignores |
| 8fd5962 Docs: quirks catalog stamped at standard v2.154.0 | none | touches only paths .pkgmeta ignores |
| 037fe35 Pre-release: the owner's answers to the last list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 72bced4 DOCS: Sync the docs with the stand-down and refusal changes | none | touches only paths .pkgmeta ignores |
| 3532627 TEST-SIM: Second test and sim re-look of 2026-12-31, nothing to fix | none | touches only paths .pkgmeta ignores |
| a4a02a2 DEBUG: Debug coverage check of 2026-12-31, second run, and one question | none | touches only paths .pkgmeta ignores |
| f1d1c9a DC-1 + DC-2: Log refusals from the menu, the key, Insights and the settings pages | patch | player files changed, nothing new named |
| d32c55f SETTINGS: Second settings panel review of 2026-12-31, nothing to ask | none | touches only paths .pkgmeta ignores |
| 9c57773 PERF:ceiling:windowsTab_frame2: leave the ceiling, it holds | none | touches only paths .pkgmeta ignores |
| e94f59e MM-A-48:followup: record that Insights has no minimize mark | none | touches only paths .pkgmeta ignores |
| 3fdc715 MM-A-50: close the export and simulator windows when the addon stands down | patch | player files changed, nothing new named |
| 24635b4 AUDIT: Standards audit 2026-12-31, second run, against v2.153.1 | none | touches only paths .pkgmeta ignores |
| 79067c8 Pre-release: the owner's answers to the second list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 0ef1221 SB-SET: Window name is a plain settings box again; LibKa0s v1.152.0 | patch | player files changed, nothing new named |
| 32005e5 README: Say how to sort by a column and how to leave a breakdown | patch | player files changed, nothing new named |
| b730cb1 DOCS: Sync the docs with the code before the release | none | touches only paths .pkgmeta ignores |
| 580cd3a TS-35: test/sim re-look 2026-12-31, with fifteen deaths in the raid night | patch | player files changed, nothing new named |
| 16f402c DEBUG: Debug coverage check of 2026-12-31, and three questions | none | touches only paths .pkgmeta ignores |
| 98f1c37 DC-3 + DC-15: Name the rule behind a shown window, and split the dropped-source line by segment | patch | player files changed, nothing new named |
| 7a9c851 DC-10, DC-11, DC-14 to DC-17: Name the segment and the feigns, quiet Insights, and shorten the report | patch | player files changed, nothing new named |
| 8c88f2b DC-6 to DC-9, DC-12, DC-13, DC-16: Log refusals, a meter reset, held work and caught errors | patch | player files changed, nothing new named |
| 92659ae DC-1 to DC-5: Say what opened, what was migrated and why a view is empty | patch | player files changed, nothing new named |
| 5f3a4d6 SETTINGS: Settings panel review of 2026-12-31, and one question | none | touches only paths .pkgmeta ignores |
| f49a75a SETTINGS: Sweep the docs and re-pin the page budgets | none | touches only paths .pkgmeta ignores |
| 1c40ee1 SETTINGS D-21 + D-22: Reword the minimap note and General > Behavior | patch | player files changed, nothing new named |
| 72a6322 SETTINGS D-19 + D-20: Reword Visibility > Rules and Column header | patch | player files changed, nothing new named |
| 3317af5 SETTINGS D-17 + D-18: Reword Tooltip > Bar and Text | patch | player files changed, nothing new named |
| cda868d SETTINGS D-16: Reword Tooltip > Contents and gray each Maximum row with its list | patch | player files changed, nothing new named |
| 7bd981c SETTINGS D-15: Reword Tooltip > General | patch | player files changed, nothing new named |
| 5240d3d SETTINGS D-14: Reword Bars > Icons and gray its rows with no icon | patch | player files changed, nothing new named |
| 81f81a9 SETTINGS D-13: Reword Bars > Text | patch | player files changed, nothing new named |
| fd88732 SETTINGS D-12: Reword Bars > Bar and gray the border rows with no border shown | patch | player files changed, nothing new named |
| fbfba46 SETTINGS D-11: Reword Header > Controls and gray Control opacity with the reveal off | patch | player files changed, nothing new named |
| cc9c608 SETTINGS D-10: Reword Header > Text | patch | player files changed, nothing new named |
| 274e55b SETTINGS D-9: Reword Header > Title bar and drop its headings | patch | player files changed, nothing new named |
| b378d4d SETTINGS D-8: Reword Frame > Rows | patch | player files changed, nothing new named |
| 81b1f1f SETTINGS D-7: Gray the window border rows while the skin draws the edge | patch | player files changed, nothing new named |
| 1f7e4cb SETTINGS D-6: Reword Frame > Size and position | patch | player files changed, nothing new named |
| 98af4c9 SETTINGS D-5: Name the button Delete window… | patch | player files changed, nothing new named |
| 965892c SETTINGS D-4: Register what is fixed by design | none | touches only paths .pkgmeta ignores |
| b8ec4c1 SETTINGS D-1: Add Show tooltips and Maximum deaths | minor | adds default key(s) maxDeaths, show |
| 917b6e8 SETTINGS D-3: Add Insights window scale | minor | adds default key(s) insights |
| 13129e3 SETTINGS D-2: Add Column spacing beside Row spacing | minor | adds default key(s) columnSpacing |
| b8aa373 SETTINGS D-6 to D-22: Say each setting's default in its tooltip | patch | player files changed, nothing new named |
| bdd0ccd SETTINGS: Record the owner's rulings on the 2026-12-30 settings review | none | touches only paths .pkgmeta ignores |
| b487be0 MM-A-48: Give the Insights window the settings gear | minor | raised from patch: a settings button a player can use |
| 0f50eb8 DEAD:core/Diagnostics.lua:Diagnostics.SetEmit: Remove the unused export | patch | player files changed, nothing new named |
| 8b8f4e7 MM-A-47: Mark the answer applied | none | touches only paths .pkgmeta ignores |
| c6fbab1 MM-A-47: name the pre-release checklist in the documentation map | none | touches only paths .pkgmeta ignores |
| 2544cc2 MM-A-46: Check every menu entry and the exact restored set while disabled | none | touches only paths .pkgmeta ignores |
| 7db2c25 MM-A-45: Put the two one-frame timers on handles the stand-down cancels | patch | player files changed, nothing new named |
| 7f4c4b7 MM-A-44: Answer a performance capture with the one standard line | patch | player files changed, nothing new named |
| 3aba870 Record standards audit 2026-12-31 (v2.153.1), and one new question | none | touches only paths .pkgmeta ignores |
| 5b07ab9 Re-vendor LibKa0s v1.151.1 | patch | reads as a fix, re-vendor or wording change |
| 662b2d4 SB-MM-02: Window name stores on Enter or Save and shows whether it did | patch | player files changed, nothing new named |
| 288c4cc SB-MM-01: re-vendor LibKa0s v1.151.0 | patch | reads as a fix, re-vendor or wording change |
| c1e21e4 Pre-release: LibKa0s findings filed upstream | none | touches only paths .pkgmeta ignores |
| 8e64495 Pre-release: the owner's answers of 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 436b46b Record release checklist 2026-12-31: rename a heading the doc test refuses | none | touches only paths .pkgmeta ignores |
| 0b73f8b Record release checklist 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 137a724 README: How the grid works heading (documentation-§1 item 6), the segment menu's order, and two questions | patch | player files changed, nothing new named |
| 1e53b52 DOCS: sync docs with the code (36 addon-wide rows, observed perf nesting, WebP showcase deck), and two dead-export questions | none | touches only paths .pkgmeta ignores |
| 66aad73 TS-32 + TS-33 + TS-34: test/sim re-look 2026-12-30, with a delve and a raid night scenario | minor | raised from patch: adds the delve and night scenarios to `/mm sim start` |
| 6d9aaa3 DEBUG: debug coverage check of 2026-12-30, and its 18 questions | none | touches only paths .pkgmeta ignores |
| b5805ea SETTINGS: settings panel review of 2026-12-30, and its 22 questions | none | touches only paths .pkgmeta ignores |
| 2485377 AUDIT: standards audit of 2026-12-30 against v2.153.1, and its six questions | none | touches only paths .pkgmeta ignores |
| 14632f9 Re-vendor LibKa0s v1.150.0 (test kit revision 84) | none | touches only paths .pkgmeta ignores |
| ffb44e6 Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | none | touches only paths .pkgmeta ignores |
| 56ca66e MM-64: new ceilings for four Insights perf checks, for the secret checks of the fitted chart columns | none | touches only paths .pkgmeta ignores |
| 8275967 R2-MM: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| 5d783a3 Smoke: the owner passed the 4 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| a8bd0f6 RV-MM-F: a re-dressed composed row says its default | patch | player files changed, nothing new named |
| ae039b3 MM-171: mark sample exports | patch | player files changed, nothing new named |
| c5c5e35 RV-MM: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | reads as something new a player can use |
| 3db5f58 Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| 9ed23da Re-vendor LibKa0s v1.145.0: the chart bars reach close to their names and numbers, and an open Insights window follows a new font | patch | lowered from minor: a re-vendor that fixes the chart layout and a font refresh |
| f3bb8de Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| a0cc4a4 Showcase: publish to CurseForge | patch | player files changed, nothing new named |
| 03871c2 Showcase: render the deck | none | touches only paths .pkgmeta ignores |
| 0f358cf Re-vendor LibKa0s v1.143.0: the Insights cards take the figure box look | patch | reads as a fix, re-vendor or wording change |
