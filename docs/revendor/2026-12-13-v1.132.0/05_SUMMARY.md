# 05 — Summary (MultiMeters, LibKa0s v1.131.1 -> v1.132.0)

- **Tag:** v1.131.1 -> v1.132.0 (local tag, commit `0c70eaf4`). Base v1.131.1, from the provenance line in
  `CLAUDE.md`, matching the payload (`01_DELTA.md` 3a).
- **Per-file minors:** OptionsTabs 18 -> 19, OptionsComposeMaster 2 -> 3, WidgetsHeader 4 -> 5,
  WidgetsFramePick new at 1, SkinEUI 4 -> 5, Sim 8 -> 9, Perf 18 -> 19. Every other file unchanged. Kit
  revision 74 -> 75.
- **Span bundle:** `../2026-12-13-v1.131.1-v1.131.1/`, one tag (v1.131.1, vendored by `b961afa` with no
  bundle). **Base correction:** none (Step 0 ok).
- **Delivered free (class A):** Perf 19's `client:` line and `context.client` in every `/mm perf` capture
  (smoke DIAG-48); SkinEUI 5's checkbox keys under EllesmereUI (nothing here passes them).
- **Not applicable:** OptionsTabs' `muted`, the `lockIsPreview` sentence, the frame picker.
- **Contract blockers:** none. No suite here pinned a moved minor, `KIT_VERSION`, a report's context-line
  count or a `who:` line, and nothing stubs the Widgets or Sim library table by name; the tests load the
  library from `LibKa0s.xml`, so `WidgetsFramePick.lua` arrived in its place with no list to edit.
- **Icons:** the `LibKa0s icons:` line kept unchanged (23 names, `minimise` and `expand` among them, which
  MM-137's stock minimize mark draws); the tag's prune put `media/icons/` back to the same set, so no icon
  file moves in git. Sounds: none (no `LibKa0s sounds:` line); the prune removed the 362 callout files the
  copy brought. No provenance split.
- **README:** credits unchanged (same sets ship). The test badge moves 2753 -> 2756. No dead stub mirror.
- **Refresh file:** none.
- **Adopted:**
  - LibKa0s#138 (commit 1, the re-vendor commit): `/mm sim`'s local player draws
    `Sim.SampleYouAs(nil, classFile, specID).name` (*Sampleself*) instead of `UnitName("player")`; the
    GUID and class stay real. `tests/test_sim_sample_you.lua` (two cases, one wrapped in
    `T.assertNoRealName` over a whole dungeon run) was red against the old `realPlayer`. Test mode draws
    no player of its own (its local row is a library sample person), so the sim was the one site.
  - LibKa0s#135 MM-RV130-1 (commit 2): every Header row but Show title bar carries options-ui-§21's
    tail, *Needs Show title bar.* on the Title bar tab and *Needs Show title bar (Header > Title bar).*
    on Text and Controls; the composed font block through the composer's `needs`. On a color row the
    tail sits before the swatch note `settings/Schema_General.lua` appends to every color row in one pass.
  - LibKa0s#135 MM-RM-2 and MM-SD-1: already done at HEAD (`README.md:110`, `MultiMeters.toc:189`).
- **Deferred:** LK-137's minimize mark and `W.Fold`, to item MM-137 (run brief). **Declined:** nothing.
  **Unreached:** nothing.
- **Gate:** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 203 files at both commits;
  `ka0s-bounded lua tests/run.lua` 2755 passed, 0 failed, 1 skipped at commit 1, and 2756 passed,
  0 failed, 1 skipped at commit 2.
- **Docs moved with it:** `docs/testing.md`'s kit line (revision 75, v1.132.0), `docs/test-cases.md`
  regenerated, smoke rows SIM-21, PANEL-64 and DIAG-48 added with an empty `Result:` and SIM-18 amended.
