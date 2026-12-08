# 02 — Candidates (MultiMeters, LibKa0s v1.124.1 -> v1.129.0)

Sources, in the command's order: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` (69 commits); the
CHANGELOG blocks v1.125.0, v1.126.0, v1.127.0, v1.128.0 and v1.129.0 at the tag (each block's *What a
consumer owes* line); the `docs/api/<Major>/` documents of every major whose minor moved. The run's own
mandates (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/01_SPEC.md` §6) pre-decide two of them.

## A — reached the addon on the re-vendor alone (delivered, not offered)

- The LKA-7 receiver renames across fourteen majors (`function lib.New(_, d)`): colon calls land as before.
- LKA-25: three more number readers ask `issecretvalue` first (Toast, Feed, Charts paths; none drawn here).
- LKA-22 to LKA-24 (Feed), LIB-IS-43 (TooltipBlock), LKA-21 (ForeverDB combat refusal), LKA-20 (Recipes'
  fresh empty answers): on no MultiMeters path.
- ISS-LK128: the IconBrowser peel into `IconBrowserLease.lua`, every member kept (and not consumed here).
- Kit revisions 69 to 72: `mock_recipes.lua`, `afterSuite`, the cheaper `M.__fire`, the hook recorder and
  `Kit.flushNotes`, which the #127 adoption's test uses.

## B — host change required (candidates)

| # | Surface | Evidence (tag) | Files here | Recommendation | Blast radius |
|---|---|---|---|---|---|
| B1 | `O.SkinNoticeArm(spec, store, opts)` (OptionsSkinPickerQueue 2, LIB-PCS-25) | CHANGELOG v1.129.0 *The skin notice's combat retry, owned by the library*; `LibKa0s/OptionsSkinPickerQueue.lua:184-199` | `core/SkinSetup.lua` | **adopt** (mandated: this addon carried `NOTICE_RETRY`) | replaces host code (the hand-rolled retry) |
| B2 | `O.TextRow(ctx, text, { gapBelow = true })` (OptionsWidgets 47, ISS-LK127) | CHANGELOG v1.129.0 *A note's gap below it*; `inputs/issue-LK-127.md` MultiMeters row | `settings/Columns.lua`, `settings/General.lua` | **adopt** (mandated #127 sites) | replaces two host gap constants |
| B3 | Sim `panel.onShown(shown)` (Sim 7, SimPanel 12, LIB-ABT-13) | CHANGELOG v1.129.0 *The step window says when it is shown*; `LibKa0s/SimPanel.lua` THE SHOWN EDGE | `modules/Sim.lua` | **adopt**: retires `Host.HookPanel`, `Host.PANEL_FRAME` and the `NS.Sim.ShowPanel` wrapper, the exact workaround the field was made for | replaces host code |
| B4 | DebugLog descriptor `unchangedSuffix` (DebugLogGates 2, LIB-CM-17) | CHANGELOG v1.129.0 *The change gate counts what it held back*; `LibKa0s/DebugLogGates.lua:42-48` | `core/DebugLogSetup.lua` | decline: the count lands on the next line, not the ended state's `(xN)` line this sink writes | would replace the steady sink and change output |
| B5 | `Skin.Escape` / `S.Escape` (Skin 19, LIB-TC-35) | CHANGELOG v1.129.0 *A color token's inline escape* | `core/SkinSetup.lua` | decline: `NS.SkinEscape` answers a bare prefix, a different shape | none retired |
| B6 | Slash `isPerfHeld` (Slash 24, LIB-ABT-6) | CHANGELOG v1.129.0 *The perf-hold refusal* | `settings/Slash.lua` | decline: no workaround; a new refusal is a behavior change | additive behavior change |
| B7 | Sim `panel.close = false` (LIB-RNG-3) | CHANGELOG v1.129.0 *A pinned step panel* | `modules/Sim.lua` | decline: the panel is meant to close (R7-SIM) | behavior change |
| B8 | `Core.PixelStop`, Footer `pixelStopAt` (ISS-LK132) | CHANGELOG v1.129.0 *The pixel watch stops where the host says* | none | decline: no chrome under a foreign frame | n/a |
| B9 | `place.width` (WidgetsDragPlace 3, ISS-LK131) | CHANGELOG v1.129.0 *The width a placed handle takes* | none | decline: not a `spec.place` host | n/a |
| B10 | `O.Section(..., { gapAbove = true })` (OptionsWidgets 47) | CHANGELOG v1.129.0 *A note's gap below it* | none | decline: no site | n/a |
| B11 | function `tooltip` / `desc` (OptionsWidgets 47, ISS-LK133) | CHANGELOG v1.129.0 *Function tooltips* | none | decline: every description is static | n/a |
| B12 | `lib.CreateMediaPicker` (OptionsMedia 5, LIB-LKST-17) | CHANGELOG v1.129.0 *A public media picker* | none | decline: no picker outside a row | n/a |
| B13 | `btn:SetTint(token)` (WidgetsHeader 4, v1.126.0) | CHANGELOG v1.126.0 *A header mark's rest tint* | `modules/HeaderControls.lua` | decline: player RGB color modes, host-painted strip | n/a |
| B14 | Kit `M.__hooks()` / `M.__fireHooks()` (kit 72, LIB-DW-18) | CHANGELOG v1.129.0 *Test kit: a cheaper M.__fire, and one-way registrations recorded* | none | decline: no hand-rolled hook recorder in the suites | n/a |

Not candidates: IconBrowser `req.fileIdOnly` and `onPickerOpen` / `onPickerClose` (LIB-ORB-17,
LIB-QCS-15), the Feed style keys (v1.125.0, v1.126.0, v1.128.0) and Export's `WINDOW` constants: members
of majors this addon does not look up (3e).

## C — whole-module adoption

| # | Major | Evidence | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Export-1.0` (new, v1.129.0) | CHANGELOG v1.129.0 *LibKa0s-Export-1.0*; `inputs/issue-LK-122.md` (MultiMeters a declined adopter) | decline: outside the owner's #122 scope; the chat-send path has no library counterpart |
| C2 | `LibKa0s-Recipes-1.0` (new, v1.127.0) | CHANGELOG v1.127.0 *LibKa0s-Recipes-1.0* | decline: Forever recipe data, Retail-only damage meter |
