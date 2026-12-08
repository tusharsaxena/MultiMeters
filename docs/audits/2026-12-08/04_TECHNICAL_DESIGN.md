# 04 — Technical design (Ka0s Multi Meters, 2026-12-08)

Keyed to `02_DEVIATIONS.md`. The work falls into four groups. Only the first touches runtime code a
player reaches.

## A. Runtime: timers the stand-down owns (MM-A-31)

**Shape.** Both survivors move onto a timer the stand-down already cancels, so there is no second
teardown path (`slash-commands-§7`, anti-pattern #85):

- `core/SkinSetup.lua` `NS.MaybeShowSkinNotice`: replace the `_G.C_Timer.After(NOTICE_RETRY, …)` with an
  AceTimer on the addon object, `NS:ScheduleTimer(retry, NOTICE_RETRY)`. `standDownEvents`
  (`core/LifecycleSetup.lua`) already calls `NS:CancelAllTimers()`, so the retry dies with the
  stand-down. Reset `noticeWaiting` to false in the same step (or let `NS.ResetStatePending` do it), or
  the next login's combat-deferred notice will never re-arm. Keep the `C_Timer.After` rung only where
  AceTimer is absent (the degraded load), as the file's other optional reaches do.
- `modules/Export.lua` `sendStaggered`: hold the handles. Use `C_Timer.NewTimer(Export.SendDelay(i), fn)`,
  collect the handles in the module's queue, and have `cancelQueue` (which `Export.CancelSend` reaches
  from `standDownExport`) call `:Cancel()` on each and clear the list. The generation check can stay as
  a second guard. The `NeedsHardwareEvent` branch is unchanged.

**Tests.** In `tests/test_disabled.lua`, one case per site: arm the retry (force `why == "combat"`) or
queue a three-line dump, disable through `NS.SetByPath("enabled", false)`, run the kit's timer
flush, and assert zero SV writes and zero sends. A `-- red under:` comment names the `C_Timer.After`
revert. The kit's timer mock must record `NewTimer` handles; if it does not, the case drives the
handle's `Cancel` directly.

**Risk.** Low. AceTimer is already embedded (`core/MultiMeters.lua:354`, `:462`). The notice retry must
still re-ask while combat lasts.

## B. Tests and records (MM-A-32, MM-A-38, MM-A-38a, MM-A-26)

- **MM-A-32.** In "Disabled 6", replace the inner loop with a per-event reach sum:
  `local reached = 0; for target in pairs(targets) do reached = reached + inst.mocks.__fireUnconditional(target, event, "player") end; assertTrue(reached >= 1, event .. " reached no handler")`.
  Before the loop, assert that `events` contains `PLAYER_REGEN_DISABLED`. Extend the red-under comment
  with "a harness that dispatched nothing".
- **MM-A-38.** Six functions above CCN 15. Peel along the named seams, under `performance-§11` (no
  meaningless helper names, no per-call tables, a characterization test first where a function has
  none):
  - `besideBlind` (19, `modules/Tooltip.lua`) and `lineStyle` (17, `modules/Tooltip_Lines.lua`): read each
    first to say whether the CCN is guarding/defaulting or branching. If it is a run of `x or D.x`,
    move the defaults into a module-level table read once.
  - `barColor` (16, `modules/Row.lua`): on the refresh path, so no allocation; one helper for the mode
    switch.
  - `WindowProto.ApplyMinimized`, `HeaderControls.Apply`: the dispositions already name
    `collapsedHeight` and the anchor helper.
  - `loadInstance` (16, `tests/run.lua`): authored test code is in scope (`layout-§1`'s denominator);
    split option parsing from the load.
  - Then run the release record (`/dev-copilot:wow-automated-tests`), which closes MM-A-26 and
    refreshes the watch list.
- **MM-A-38a.** Reword `## Complexity register` to point at `RESULTS.md`'s watch list rather than
  asserting "None".

## C. Docs, register and store (MM-A-24, -33, -34, -35, -37, -39, -40, -43, -06, -41)

One doc-sync change, ideally through `/dev-copilot:sync-docs`:

- **MM-A-33:** add `skinNotice` to `docs/schema.md`'s `db.global` block with its naming sentence (owner
  `core/SkinSetup.lua`; writer `noticeStore.set`, called by `O.SkinNotice`).
- **MM-A-35:** three *Not applicable* rows in `### Conditional` (`known-limitations.md` with the 50-line
  count, `taint.md` with 59, `forever-probes.md` with "Clients is Retail"), and the `midnight-quirks.md`
  row restated against Clients. Spilling *Taint notes* to `taint.md` now turns that row to *Present*
  and helps MM-A-06.
- **MM-A-24:** "eight bound" in the hub's Compat row; `docs/compat-layer.md` states its count method
  (39 `function` shims plus 8 bound assignments, 47 entry points); `docs/midnight-quirks.md:7` restated
  against Clients (the preamble sits outside the vendored block, so editing it is allowed); the three
  `.pkgmeta` comments cite `packaging` and describe the two lines as optional.
- **MM-A-39:** the TOC note reads "all four" and names `Diagnostics_Runtime.lua` as the addon-state
  sections; drop "Last in the block".
- **MM-A-43:** `tests/test_reports.lua:60` names `debug-logging-§15`.
- **MM-A-06:** move `## Skins` out of the hub (Tier 3 doc, registered in `### Addon-specific`), cut
  `## Load order` to its link. Shape target: under ~400 lines.
- **MM-A-37:** add a top-level `probe` row (`/mm probe recap|identity|feign`), keep the `debug` words
  as aliases dispatching to the same acts, optionally list `probe` in `liveVerbs`, regenerate the help
  and `docs/test-cases.md`, and update the README badge if the case count moves. The owner may
  instead rule the topic probes are not "the client probe" and send a harvest note.
- **MM-A-34:** owner decision first (see `05_EXECUTION_PLAN.md` step 1). Either adopt
  `place = true` for the toggle half with `SetShownState` and `Relayout`, narrowing the row to Control
  size, color modes, hover reveal and art ladder, or retire it. Rewrite the Why's "lays a strip once".
- **MM-A-40:** relabel #60 `state:done` with `gh issue edit 60 --remove-label state:triaged --add-label state:done`.
- **MM-A-41:** owner picks a register row or a harvest note; no code change.

## D. Settings words before the next tag (MM-A-36)

`settings/Schema_Compose.lua`: delete the `labels` table from the `MasterControls` spec. Diff each
composed label against what the addon passes; where the canonical label already matches, nothing is
lost. Move each `desc` sentence that adds addon-specific fact into `notes = { enabled = …,
visibility = …, scale = …, alpha = …, locked = …, debugConsole = … }` (one sentence each, appended
after the canonical tooltip), and the Reset position wording into `resetPositionTooltip`. Keep
`dress` for the non-word fields (`onChange`, `get`/`set`, `values`, `sorting`, `validate`, `fmt`,
`sessionOnly`); make `dress` refuse `label`/`desc`/`tooltip` on composed rows so the rule cannot come
back silently. Update `tests/test_schema*.lua` cases that pin the old tooltips.

**Risk.** The *Lock frame* row's semantics are a ratified deviation (`docs/ARCHITECTURE.md:616`); its
`notes` sentence must still say the row locks every window, or a player loses that information.

## Ordering constraints

- A before the next release (it is the one player-reachable item).
- MM-A-38 and MM-A-36 before the next tag (release gate; commencement of the composed-words rule).
- C can land any time, in one commit; MM-A-34 waits on the owner.
