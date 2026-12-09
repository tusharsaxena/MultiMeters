# 02 — Candidates (MultiMeters, LibKa0s v1.129.0 -> v1.130.0)

Sources, in order: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` (26 commits); the tag's
`CHANGELOG.md` block `## v1.130.0` (lines 13-109 at the tag; each entry's *What a consumer owes* line is
cited below as `CHANGELOG:<line>`); the `Since` / *What changed at this version* sections of
`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (cited `Opt41:<line>`),
`docs/api/Sim/version-8.3.13.6-docs.md` (`Sim8:<line>`) and `docs/api/testkit/version-73-docs.md`
(`Kit73:<line>`), each read against the v1.129.0 page. The one contract blocker (the Options stub's
`RefuseInCombat`, `01_DELTA.md` *Blockers*) is in none of the classes below; it lands in the re-vendor
commit.

Run-lead ruling for this run: adopt every candidate the polish run's `GAPS.md` names for MultiMeters in a
consumer list, plus any other whose value clearly beats its cost; decline the rest with a reason.
`GAPS.md` names MultiMeters in the consumer lists of G-11 (LG-03) and G-23 (LG-13, line 1336). It also
names it by class in G-37 (LG-07: "every other addon with a settings-page StaticPopup") and G-29 (LG-04:
"every addon with a composed group under a feature toggle").

## Class A — reached the addon on the re-vendor alone (delivered, not offered)

| Item | What arrives | Evidence |
|---|---|---|
| LG-05 | The composed *From skin*, *Use the skin's font* and *Use the skin's texture* tooltips name "the General page > Skin" (options-ui-§21's location form). Every composed `FontGroup` / `BarGroup` here (`settings/Schema_Compose.lua:829`, `:875`, `:1020`, `:1076`, `:1198`, `:1248`) picks it up with no host edit | CHANGELOG:47, Opt41:73 |
| LG-13 | The kit's prose gate skips `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`. This addon keeps the last two (`docs/test-sim/2026-12-09/`, `docs/settings-rework/2026-12-09/`), and `tests/prose_waivers.lua` carries no `skipDirs` entry to retire. The Documentation map already names both stores as frozen and out of scope (`docs/ARCHITECTURE.md:342-345`, rows at `:402-403`), which is the host half G-23 asks for (GAPS.md:1336). **Already conforms; no commit.** The count moved by one (the kit's new prose self-test), so `docs/test-cases.md` and the badge move in the re-vendor commit | CHANGELOG:97, Kit73:23 |
| LG-09 | The flow engine reports a stray no-subgroup row. None on any of the eight pages (`01_DELTA.md` 3g), so nothing to fix; the report guards the next row added | CHANGELOG:72, Opt41:20 |
| LG-01 | The Sim 7.3.12.5 document's host contract, corrected in place. This addon's docs restate none of H5, H7, H8 or C.11, so there is nothing to re-read into them | CHANGELOG:23 |
| LG-REL | Three library functions split under CCN 15, no behavior change | CHANGELOG:99 |

## Class B — host change required (candidates)

### B1. `O.RefuseInCombat` on the two settings-page confirmations (LG-07, G-37)

- **What:** the press that opens a settings-page `StaticPopup` and that popup's `OnAccept` both refuse in
  combat through `O.RefuseInCombat(kind, subject)`, which prints the library's gray notice once per combat
  and writes one `Cfg` line.
- **Evidence:** Opt41:40-46 and the instance-surface row Opt41:2752; `LibKa0s/Options.lua:541-549`;
  CHANGELOG:60. The standard makes it a MUST at this re-vendor: WowAddonStandards
  `standards/standards/options-ui.md:89` (options-ui-§2, *A host confirmation is refused in combat too*), and
  anti-pattern #132 (`anti-patterns.md:161`), "a host-confirmed act whose `OnAccept` does not refuse in combat".
- **This addon:** two settings-page popups and neither `OnAccept` refuses. `MULTIMETERS_RESET_ALL`
  (`settings/General.lua:76-86`) is opened by Master controls' *Reset all settings*
  (`settings/Schema_Compose.lua:639-641`, through `NS.ShowResetAll`). `MULTIMETERS_DELETE_WINDOW`
  (`settings/Windows.lua:366-374`) is opened by the Windows page's *Delete window* (`settings/Windows.lua:452-458`).
  The library refuses both buttons at the press (`InlineButtonPair`'s combat refusal,
  `libs/LibKa0s/OptionsWidgets.lua`, minor 23), but a popup opened before the pull and accepted during it
  profile-resets or deletes a window mid-combat, past every write seam. The third popup,
  `MULTIMETERS_RESET_METER_DATA` (`settings/General.lua:130-143`), is opened from a window's header control
  (`modules/HeaderControls.lua`), not from a settings page, so options-ui-§2 does not reach it.
- **Touches:** `settings/General.lua`, `settings/Windows.lua`, `settings/Schema_Compose.lua`, one new suite.
- **Blast radius:** additive. Two guard lines per act; nothing the addon ships is deleted.
- **Recommendation: adopt.** It fixes a live defect and an anti-pattern the standard names from this tag.
  The cost is a few lines and a suite.

### B2. Drop the redundant `defaults.testMode` (LG-03, G-11)

- **What:** the composed *Test mode* row now declares `default = false` itself, so Reset all settings ends
  test mode without the host's override.
- **Evidence:** Opt41:85-92 (":92 ... one that passes `defaults = { testMode = false }` (MultiMeters,
  BankLedger, PremadeGroupsFilterExtension) may drop it"); CHANGELOG:35; `LibKa0s/OptionsComposeMaster.lua`.
- **This addon:** `settings/Schema_Compose.lua:570-580` passes `defaults = { testMode = false, debugConsole = false }`,
  with a comment explaining the composer emits no default, which is no longer true.
  `debugConsole` stays, because the composer still emits no default for the console.
- **Touches:** `settings/Schema_Compose.lua` (the field and its comment), `tests/test_schema.lua` (a
  characterization case: the row's `default == false` comes from the composer with the override gone, and
  Reset all settings still ends the mode).
- **Blast radius:** replaces host code with the library's, one table field. The existing
  *Reset all settings ends test mode* cases (`tests/test_schema.lua:1432`, `tests/test_options_tabs.lua:574`)
  hold the rendered and reset behavior.
- **Recommendation: adopt.** GAPS names it, and a comment that states something false about the library
  misleads the next reader.

### B3. `needs`, the dependent tail on composed rows (LG-04, G-29)

- **What:** `spec.needs` on `ColorPair`, `PositionBlock`, `FontGroup`, `BorderGroup`, `BarGroup` appends
  " Needs <label>." to every emitted row.
- **Evidence:** Opt41:61-68; CHANGELOG:41 ("MAY pick it up at re-vendor (a SHOULD, never a blocker)");
  options-ui-§21 *Dependent rows (SHOULD)* (`options-ui.md:564`).
- **This addon:** the composed title text group (`HEADER_TEXT_ROWS`, `settings/Schema_Compose.lua:829`, on
  the Header page's Text tab) does nothing while *Show title bar* (`settings/Schema.lua:497`, Title bar tab)
  is off. So do the hand rows beside it (`window.header.height`, `bgColor`, `bgColorFromSkin`, `align`,
  `alignFromSkin`) and the Controls tab. None of those rows carries the tail today.
- **Blast radius:** wording only, but it spans three tabs. A composed-only adoption would leave the
  hand rows beside it without the tail, which is worse than either state.
- **Recommendation: not now.** The tail is a SHOULD, and it belongs in one Header-page wording pass covering
  hand and composed rows together, with tests and smoke rows. Tracked as a side finding.

### B4. `panel.close = "session"` (LG-02, G-21)

- **What:** the step panel is pinned only while a session runs.
- **Evidence:** Sim8:20-27; CHANGELOG:29 (adopter KickCD; BankLedger and RangeMaster MAY).
- **This addon:** `modules/Sim.lua:316-334` passes no `close`, and that is deliberate. Sim mode *is* the
  step panel's shown state (R7-SIM, `modules/Sim.lua:317-322`). The Master-controls *Sim mode* box reads
  ticked while the panel shows, and closing the panel is how the player leaves Sim mode, so a pin would
  remove an exit the design depends on. The windows carry the mode's marker themselves.
- **Recommendation: never.** It is structurally wrong for this addon's Sim mode.

### B5. `O.PageHeader{ layout }` (LG-06), `O.Section{ parent }` (LG-08)

- **This addon:** no page band builds its own `SimpleGroup` (`settings/Profiles.lua:91` is the page
  body's AceConfigDialog target, not a band), and no bespoke editor draws a heading by hand
  (`settings/ColumnBlocks.lua:362` is the boundary rule, an empty `Heading` used as a divider).
- **Recommendation: never** (nothing here for either to replace).

### B6. Kit secret installers (LG-12, G-22)

- **This addon:** the headless runner carries its own secret simulator (`tests/mock_secrets.lua`, with
  registries, a string library and `mocks.reveal`), wired into `Kit.expose` explicitly
  (`tests/run.lua:536-566`). It has no `issecretvalue` nil dance and no `type` shadow for the installers
  to replace.
- **Recommendation: never** (no workaround to retire; replacing the host simulator is a different job).

## Class C — whole-module adoption

No major is new in this range. Callout and WaypointArrow moved, and this addon drives neither: it has no
call-out and no waypoint arrow. Nothing to offer.
