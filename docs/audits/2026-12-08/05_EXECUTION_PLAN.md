# 05 — Execution plan (Ka0s Multi Meters, 2026-12-08)

Ordered, checkable steps keyed to `02_DEVIATIONS.md`. Counts here match that file: **16 roots, 17
entries** (Medium 1 · Low 13 · Info 3 including the one dependent). Every step ends on the green
gate: `ka0s-bounded lua tests/run.lua` and `ka0s-bounded luacheck .` at 0/0.

## Sprint 0 — Owner decisions (no code)

- [ ] **1. MM-A-34.** Rule on the standalone-windows title-bar row: adopt the library re-lay for the
      show toggles and narrow the row, or retire the row. Record the ruling in the register row
      itself (Decided date, new trigger).
- [ ] **2. MM-A-37.** Confirm the topic probes take a top-level `probe` verb, or send a harvest note.
- [ ] **3. MM-A-41.** Choose a register row or a harvest note for the AceDB profile callbacks.

## Sprint 1 — The runtime fix (before the next release)

- [ ] **4. MM-A-31a.** `core/SkinSetup.lua`: the notice retry on `NS:ScheduleTimer`, `noticeWaiting`
      reset at stand-down. New `test_disabled` case: arm, disable, flush timers, zero SV writes.
- [ ] **5. MM-A-31b.** `modules/Export.lua`: `sendStaggered` keeps `C_Timer.NewTimer` handles;
      `cancelQueue` cancels them. New case: queue a dump, disable, flush, zero sends.
- [ ] **6. MM-A-32.** "Disabled 6": assert per-event reach from `__fireUnconditional`'s count, assert
      `PLAYER_REGEN_DISABLED` is fired, extend the `-- red under:` comment.

## Sprint 2 — Release-gate items (before the next tag)

- [ ] **7. MM-A-38.** Peel or rule on the six functions above CCN 15 (`besideBlind`, `lineStyle`,
      `barColor`, `loadInstance`, `WindowProto.ApplyMinimized`, `HeaderControls.Apply`), each with a
      characterization test where none exists. Re-run
      `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` until it
      reports 0 warnings.
- [ ] **8. MM-A-38a.** Reword `## Complexity register` in `docs/ARCHITECTURE.md`.
- [ ] **9. MM-A-36.** Drop `labels` from the `MasterControls` spec; move sentences into `notes` and
      `resetPositionTooltip`; restrict `dress` to non-word fields; update the pinned tooltip cases.

## Sprint 3 — Doc-sync and register (one commit)

- [ ] **10. MM-A-33.** Name `db.global.skinNotice` in `docs/schema.md`.
- [ ] **11. MM-A-35.** Three *Not applicable* rows; restate the `midnight-quirks.md` trigger.
- [ ] **12. MM-A-24.** Compat counts (hub row, `compat-layer.md` method), `docs/midnight-quirks.md:7`,
      the three `.pkgmeta` comments.
- [ ] **13. MM-A-39.** TOC Diagnostics notes.
- [ ] **14. MM-A-43.** `tests/test_reports.lua:60`.
- [ ] **15. MM-A-37** (if step 2 says adopt). `probe` row, aliases, help, `docs/debug.md`,
      `docs/slash-dispatch.md`, regenerate `docs/test-cases.md` and the README `[tests]` badge.
- [ ] **16. MM-A-34** (per step 1). Edit or retire the register row; adopt `Relayout` if ruled.
- [ ] **17. MM-A-41** (per step 3). The register row, if chosen.
- [ ] **18. MM-A-06.** Move `## Skins` to a Tier 3 doc, cut `## Load order`, spill *Taint notes*; register
      the new docs in `## Documentation map`.
- [ ] **19. MM-A-40.** `gh issue edit 60 --remove-label state:triaged --add-label state:done`.

## Sprint 4 — Record

- [ ] **20. MM-A-26.** At release, `/dev-copilot:wow-automated-tests --release <version>`; confirm
      `blindFiles` and `crashedFiles` are 0 and the watch list is empty or fully dispositioned.

## Not planned

- **MM-A-42** (Info): `NS.DebugSteady` stays, with its written reason, until the library offers a counted
  `DebugChanged`.
- The eight accepted register rows (`03_EVIDENCE.md` §32).
- The collated adoption declines in `01_CURRENT_STATE.md` (Item, `opts.tabs`, `tooltipblock`,
  `placeor-meter`); `header-mark-state` is re-opened only through step 1.
