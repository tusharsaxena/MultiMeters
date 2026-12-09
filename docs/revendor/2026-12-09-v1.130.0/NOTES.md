# Notes: gap-triage consumer items and the standards refresh (2026-12-09)

Written 2026-12-09 by the LG consumer pass of the 2026-12-09 addon polish (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/GAPS.md`), on `feat/2026-12-09-addon-polish`, after standard v2.129.0
and LibKa0s v1.130.0. Nothing pushed, no GitHub write. The run's own `docs/test-sim/2026-12-09/`
(every ledger row `Done`, closed in `8065a1a`) and `docs/settings-rework/2026-12-09/` (phase 2b landed)
bundles are complete, so they are frozen (documentation-§3 from v2.129.0) and this pass records its
outcomes here instead.

## Per-item outcome

Every GAPS cluster whose consumer list or member rows name MultiMeters, plus the *Late rows* table.

| Gap | Consumer note for this addon | Outcome |
|---|---|---|
| G-04 | Compliant as is (one-row *Layer* on Frame > Size and position); the settings-rework proposal should cite the new options-ui-§16 wording and its gap note closes | Done in `3b4bea7`. The live citations moved to options-ui-§16's strata bullet (v2.129.0): the Size and position comment in `settings/Schema.lua` and the Frame row of `docs/settings-panel.md`. The settings-rework bundle (`02_PROPOSAL.md`, `APPROVAL.md` amendment 2) is frozen and keeps its wording; the gap it filed upstream is closed by v2.129.0, which rules this layout compliant. No code change. |
| G-05 | Already conforms (Behavior > Simulator subsection) | Nothing owed. |
| G-11 | May drop `testMode` from the Master controls spec's `defaults` (optional) | Done by the re-vendor: B2, `fbdc559`. The composer's own `default = false` ends test mode on Reset all settings, and `tests/test_schema.lua` pins it. |
| G-15 | Already compliant (test-mode recap guard, real `PREVIEW_SPELLS` ids); update the comment citations to the new bullet | Done in `3b4bea7`, comments only: `openDeathRecap`'s docblock (`modules/DrillDown.lua`), the `PREVIEW_SPELLS` comment (`modules/Aggregator_Preview.lua`) and the drill-down test-mode case (`tests/test_drilldown.lua`) cite preview-mode's *MUST NOT hand an invented game-content id to the client* (v2.129.0). The Fidelity citation stays where it is about the id-only breakdown shape. |
| G-23 | Pick up the kit at the re-vendor; name both stores in the Documentation map's out-of-scope sentence | Done. Kit revision 73 came in with `2f87daa`; the Documentation map already names `docs/settings-rework/` and `docs/test-sim/` as frozen stores (`docs/ARCHITECTURE.md:345`, and the store rows below it). There was no local skipDirs waiver to retire. |
| G-27 | File the amendment-1 issue (page Defaults unlocks every window) and decide it | Decided: **keep the unlock**, as the settings rework's Q2 ruling (c) left the behavior. In `3b4bea7` the `docs/ARCHITECTURE.md` options-ui-§15 deviation row (`master.locked`) gained the reset consequence: the General page's Defaults and Reset all settings write Lock frame false, which unlocks every window, both Defaults tooltips say so, and `tests/test_options_tabs.lua` measures it. No behavior change, so no test or tooltip moved. The issue the amendment asks for is side-findings row `MM-G27-1` (low), which names the other route (an `applyDefault` predicate beside the minimap veto) should the owner prefer it. |
| G-28 | Already conforms (Windows page tooltip opens with the fixed sentence) | Nothing owed. |
| G-37 | Settings-page StaticPopup sweep at the re-vendor | Done by the re-vendor: B1, `e27bc1b` (Reset all and Delete window refuse at `OnAccept` through `H.RefuseInCombat`). |
| G-46 | Declined upstream; names MultiMeters' *Meter data* heading as compliant | Nothing owed. |
| G-47 | Every skin-adopted composer host picks up the wording at re-vendor; no smoke update unless a row quotes the old tooltip | Done by the copy (`2f87daa`). No smoke row, test or doc quotes the old "Skin tab" tooltip. |
| G-02 (late row, joined) | Names AbsorbTracker only | Nothing owed. The corrected Sim document arrived as class A in the re-vendor, and no doc here restates its host contract. |
| G-48 (late row) | Names AbsorbTracker; the simulator refusal under the unlock-is-preview exception | Nothing owed. MultiMeters does not take the unlock-is-preview exception: unlocking a window only allows the drag ("Nothing else changes", Lock window's tooltip), and placeholder rows are Test mode's alone, so the unlocked view is never the test mode the refusal keys on. |

## Standards refresh (`/dev-copilot:wow-revendor-standards`, this repo only)

- Standard resolved: **v2.129.0, 2026-12-09**, from the run branch
  (`https://raw.githubusercontent.com/tusharsaxena/WowAddonStandards/feat/2026-12-09-addon-polish`;
  v2.129.0 is not on `master` yet). `STANDARDS.md` plus the 32 section files its Sections list links
  were fetched.
- 3a, the three-place reference: the TOC `## X-Standard:` URL (`MultiMeters.toc:14`), the bare README
  badge (`README.md:6`) and the `CLAUDE.md` *Standards compliance (read first)* block (stop-and-flag
  and the two-way classification intact) all match documentation-§6. No edit. None of them carries a
  version, and none should.
- 3b sweep: `grep -rEn '§[0-9]+\.[0-9]' . --exclude-dir=.git --exclude-dir=libs --exclude-dir=_kit
  --exclude-dir=audits --exclude-dir=reviews --exclude-dir=automated-tests` gives 10 hits. None cites the
  standard: 3 sit in the frozen `docs/revendor/2026-09-23-v1.55.0/` bundle and 3 in the frozen
  `docs/test-sim/2026-12-09/` bundle, citing a common-tasks spec and that bundle's own inventory; 2 in
  `docs/superpowers/plans/2026-08-24-shared-dropdown-and-export-ux.md` cite that plan's spec; and 2 code
  comments (`modules/SimScenario.lua:3`, `modules/SimDrivers.lua:3`) cite sections of a common-tasks
  design document. All are left as they are. A range check of every `filename-§N` against the fetched
  heading counts found no out-of-range, unknown or malformed citation outside `libs/` and the frozen
  `docs/audits/` and `docs/reviews/` bundles. No code or config hit needed confirmation.
- 3c: the root set is `README.md`, `CLAUDE.md`, `DEPENDENCIES.md` and `LICENSE`. The `docs/` canonical
  trio, the five verification-and-record docs and the six Tier 1 docs are all present. No retired name,
  no bare doc-set count and no drop-in wording was found.
- 3d: Clients is `retail` (from `roster_clients.py`), so the addon carries `docs/midnight-quirks.md`
  only. The vendored block was already byte-identical to v2.129.0's `client-quirks`, so the refresh
  moves only its stamp, v2.127.0 -> v2.129.0. Nothing in the own section was pruned.
- 3e: there is no `docs/agent-context.md`.
- 3f: the gate statements in `docs/testing.md` (*two checkpoints*, its suite table) and
  `docs/automated-tests/README.md` already name the commit and release checkpoints. No edit. The
  `docs/automated-tests/RESULTS.md` lead-in is written by the runner, so this sweep does not touch it.
- 3g: `.gitattributes` is byte-identical to line-endings-§5's client body. Worktree stragglers: 0, from
  the line-endings-§7 check command. No renormalization was run.
