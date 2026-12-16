# Test and sim mode re-look, 2026-12-16: the fix list

Phase 2a. Matrix cells are `02_COVERAGE.md`'s. Every row is Retail, the only client.

**The ids continue the earlier bundles'** (TS-1 to TS-18 on 2026-12-09, TS-19 to TS-26 on 2026-12-14),
so a Phase 2 commit subject (`TS-<n>: …`) never collides with an earlier run's in `git log`. This
bundle itself is committed as `TS2-0`, the pre-release run's id.

## Owner approval

The owner's instruction, 2026-12-16, for every addon that supports test or sim mode: *"update test/sim
mode data (we'll be releasing changes soon) for all addons that support it"*. The release carries
everything on `master` since `2.0.0-release` (`01_INVENTORY.md`, the batch table). Under that
instruction, as the run lead set it:

- **APPROVED:** every P1 row, and every P2 or P3 row that closes a gap on a feature changed since
  `2.0.0-release` (test-mode data, a held state word, a scenario or a step, a characterization case, a
  smoke row, a doc line). That is **TS-27, TS-28 and TS-29, all three rows of this list**.
- **DEFERRED for the owner:** rows only about older, unchanged features. This list proposes none of
  its own; the 2026-12-09 carry-overs below stay as that bundle left them.

The open decisions the command would have asked are settled under *Claude's calls*, below.

## P1: wrong or unsafe

### TS-27: A session can play on with nothing on screen marking it

- **Status:** APPROVED (P1).
- **Evidence.** The step panel's descriptor (`modules/Sim.lua:346-366`, `Host.PANEL`) sets `title`,
  `onShown`, `anchorTo`, `check`, `startTip`, `stopTip`, `stepLabel` and `stepTip`, and no `close`, so
  the panel keeps its close mark and its place on `UISpecialFrames` through a session. The session's
  other marker, the cyan strip, rides each meter window (`modules/Window_Frame.lua`, the sim strip),
  and every meter window can be closed mid-session: `/mm toggle`, its close mark, the *Show window* key
  binding. A player who closes the windows and then the panel (its mark, or Escape) leaves a session
  playing, its windows' data simulated, with no marker anywhere. SIM-16 (signed off) and SIM-17 even
  close the panel mid-run on purpose. The 2026-12-09 bundle saw this and left it as a side finding,
  because the standard's `close = false` clause did not cover it then; standard v2.129.0 added the
  case, and Sim minor 8 (`LibKa0s v1.130.0`) added the means. The addon vendors v1.135.0 (Sim 9), so
  the rule binds.
- **Rule.** preview-mode, *The in-game simulator*, the marker bullet ("A host pins it whenever no strip
  is certain to stay on screen for the whole session … a host whose only strip rides a window the
  player can close mid-session … It pins with `close = "session"`"); Sim document 9.3.13.8, *At version
  8.3.13.6*; H8.
- **Closes.** P2.
- **Fix kind.** Standard finding; code, one field: `P.close = "session"` beside the other `P.*` fields
  in `modules/Sim.lua`, with a comment citing the rule. While a session runs the close mark is gone
  and Escape leaves the panel; idle, the panel is closable as now. `/mm sim panel` (the library's
  `TogglePanel`), the Master-controls untick (which stops the session) and the stand-down still hide
  it. No reach into the panel's frame from shipped code.
- **Files.** `modules/Sim.lua`, a new case in `tests/test_sim_start_panel.lua` (the suite that already
  holds the panel's start contract), `docs/smoke-tests.md`, `docs/scope.md` or `docs/slash-dispatch.md`
  where the simulator's panel is described, `docs/testing.md` (the suite's row count), the regenerated
  `docs/test-cases.md` and the README badge.
- **Characterization test.** `tests/test_sim_start_panel.lua`, "Sim start panel: a running session pins
  the step panel; idle it closes as before": `/mm sim start dungeon` → the panel's close mark is hidden
  and its frame is not in `UISpecialFrames`; `/mm sim stop` → the close mark shows and the frame is back
  on `UISpecialFrames`; `/mm sim panel` mid-run still hides it. Read through the test's frame lookup
  (`__frameByName["MultiMetersSimPanel"]`, as `tests/test_sim_checkbox.lua:142` does), never from
  shipped code. `-- red under:` today's descriptor, which leaves the close mark shown mid-run.
- **Test churn.** None expected: `test_sim_checkbox.lua:158` hides the panel while idle, which stays
  closable; `test_sim_start_panel.lua:108` uses `HidePanel`, which the pin does not refuse.
- **Smoke.** New **SIM-26**: `/mm sim start dungeon` → the step panel has no close mark and Escape
  leaves it up; `/mm toggle` closes every meter window → the panel still shows the run; `/mm sim panel`
  hides it and again shows it; `/mm sim stop` → the close mark is back and Escape closes the idle
  panel. Result blank. **SIM-16** (signed off 2026-11-04): its "close the panel while it runs" step
  becomes "hide the panel with `/mm sim panel` while it runs", so its Result is cleared and it owes a
  new sign-off. **SIM-17** (blank): its "with a run going, close the panel" step reads `/mm sim panel`
  the same way.

## P3: depth

| ID | Status | Gap | Fix kind | Files | Test that pins it | Smoke |
|---|---|---|---|---|---|---|
| TS-28 | APPROVED (the fade, FF-2, changed since 2.0.0-release) | **Test mode's and a session's fades are drawn but pinned and checked by nothing** (F5, F6, E10). Test mode puts a rule-hidden window on screen through `RefreshVisibility` (`modules/Window_Lifecycle.lua:96-107`, `core/MultiMeters.lua:684`), and a simulated context fades one out and back (`contexts#4`, `#6`), but no `test_fade` case toggles test mode or plays a step with the fader live, and WIN-64 and SIM-19 do neither. A test-mode edge that showed the frame directly would pass every suite. preview-mode, *A display fades in and out* ("whether a test or sim mode, … a visibility rule … starts it"); *Kept current*, **Coverage** | suite-only case; smoke row | `tests/test_fade.lua`, `docs/smoke-tests.md`, `docs/testing.md`, `docs/test-cases.md`, `README.md` (badge) | `tests/test_fade.lua`, "Fade: test mode fades a rule-hidden window in and out, and a simulated zone does too": `master.visibility = "never"` out of combat, fader live → `SetTestMode(true)` starts a fade-in (alpha below rest, logically shown) and settles at the window's opacity; `SetTestMode(false)` starts a fade-out with `IsShown` false at once and the frame hidden after `FadeFinish`; with test mode off and a window whose `visibility.arena` is false, the `contexts` scenario's arena step fades it out and its next step fades it in. `-- red under:` a `TEST_MODE_CHANGED` handler or a session resync that calls `frame:Show()` / `:Hide()` directly (no fade started). A pin of behavior that is right today, so it is seen red by planting the direct call in a scratch copy, never in the repo | New **WIN-67**: Settings → General → Master controls → Visibility *Never*; out of combat `/mm test` → every window fades in with the amber strip; `/mm test` off → they fade out; `/mm test` again, then attack a target dummy → test mode ends and the windows fade out. Then Visibility back to *Always*, untick one window's **Arena** context, `/mm sim start contexts` → that window fades out on *Enter Cage of Carnage* and back in on the next step. Result blank |
| TS-29 | APPROVED (the fold's marker, FF-3, changed since 2.0.0-release) | **The folded word's placement is checked only in game** (M4, M5). `PlaceFoldMarker` (`modules/Window_Header.lua:519-541`) lays the word after the name for LEFT and CENTER and before it for RIGHT, so it never runs under the controls; no case sets `header.align` or renames a minimized window, so a word anchored past the name on the right would pass every suite while covering the window's marks. preview-mode, *A test mode MUST say so on the display* (readable without hovering, in every layout), *A minimized window keeps a marker*; *Kept current*, **Coverage** | suite-only case | `tests/test_window_header.lua`, `docs/testing.md`, `docs/test-cases.md`, `README.md` (badge) | `tests/test_window_header.lua`, "Test mode: the fold's word sits beside the name by alignment, and follows a rename": minimized in test mode, for LEFT, CENTER and RIGHT the marker's first point is `LEFT`/`LEFT`/`RIGHT` against the title (`LEFT`, `CENTER`, `RIGHT`) at the name's width plus the gap (negated for RIGHT); a rename re-places it at the new width; under a session the same holds for `SIM`. `-- red under:` a `PlaceFoldMarker` that anchors to the title's span regardless of justify. A pin, seen red in a scratch copy as TS-28 | None new: WIN-65 (signed off) already walks the three alignments, the rename and the skin; it is unchanged |

## Side findings, reported and left alone

1. **Leaving test mode drops the strip before the fade-out starts.** The `TEST_MODE_CHANGED` handler
   hides the strip (`ApplyTestStrip`, `modules/Window_Lifecycle.lua:104`) and then starts the fade-out
   (`RefreshVisibility`, `:105`), and the rows stay on the frame until the real Hide (FF-2's
   `releaseOnHide`). So a window test mode alone was showing may fade out for up to General → Window's
   fade-out duration (0.2 s by default, 1 s at most) with placeholder rows and no strip. Not seen in
   game; WIN-64 and WIN-67 would show it. Left alone: the display is leaving the screen, the standard
   fades the display "as one unit", and making the strip outlive the mode it marks would put a TEST
   strip on a window that is no longer in test mode. Raised for the owner's eye only.
2. **A stale currency note.** `modules/SimWorld.lua:62-65` still says the arena is "the newest the
   12.0.5 Map table holds" and asks for a re-check "when ## Interface moves to a new season". The TOC
   moved to 120107 on 2026-12-10, and this run re-checked every zone and spell against 12.1.7.71423
   (`01_INVENTORY.md` §1.4): all current. The comment's build number is the only stale part. An older,
   unchanged feature, so not a row here; the next sync-docs or seed re-check can restamp it.
3. **The last release answer is current.** `docs/automated-tests/20261210-233553/ANALYSIS.md` answered
   **Refreshed**. The next `/dev-copilot:bump-version` asks again; the 2026-12-14 bundle's commits and
   this bundle's Phase 2 commits are the evidence for *Refreshed*.

## Upstream items

- None new. The fade, the fold's marker, the grip and the panel pin are all library surfaces that
  behave as documented here; TS-27 adopts an existing descriptor field rather than working around a
  defect.
- Carried from 2026-12-09 and 2026-12-14: the Sim API document's slash-only wording (KickCD's and
  BankLedger's gap rows).

## Deferred carry-overs

| ID | Gap | Why it stays |
|---|---|---|
| TS-11 (2026-12-09) | Unowned ally and delve companion rows are K only | Deferred then; an older, unchanged feature. The owner may take it later |
| TS-12 (2026-12-09) | No number in the billions | Deferred then; an older, unchanged feature |
| TS-18 (2026-12-09) | The mid-pull view (identity keys, secrets) cannot be simulated | Declined then. A4, A5 and A12 of 2026-12-14 stay `n/a` for both modes |

## Trade-offs, and the choice made

| Trade-off | Choice | Why |
|---|---|---|
| One data set against many states | No state word, no new data | The new features are chrome that every data set draws the same; what was missing is a pin and a smoke row, not a state |
| Overflow without noise | Not applicable | No new list or grid |
| Determinism | Unchanged | No builder moves |
| A scenario against a suite case | No new scenario or step; `contexts` already plays the context fades, so TS-28 adds a case and a smoke row over it | A fade is a 0.2 s look a player checks once; a case pins the routing cheaply |
| Per-client scenarios | Not applicable | Retail only |
| Test churn | TS-27: none expected in cases; SIM-16 re-opened, SIM-17 reworded. TS-28, TS-29: additive cases, the badge and `test-cases.md` move | Named per row |

## Claude's calls

- **Ids TS-27 to TS-29**, continuing the earlier bundles, so their commit subjects stay unambiguous.
- **TS-27 is `close = "session"`, not `close = false`.** The rule allows either; `"session"` keeps the
  idle panel's close mark and Escape, which SIM-16 and the box's R7-SIM cases rely on, and pins only
  while there is something to mark. No deviation row is written: the code meets the rule.
- **TS-27 is P1 although it is not a feature added since 2.0.0-release**, because it is a MUST on a
  sim surface; the run lead's approval takes every P1.
- **TS-28 adds a case and a smoke row, not a step.** `contexts` already plays the fade on its arena and
  delve steps; adding a step would only repeat it. E10 (combat ending test mode) cannot be a step,
  because a session refuses combat, so the case and WIN-67 cover it.
- **TS-28's smoke row is WIN-67, not an amendment of SIM-19.** SIM-19 is signed off and its steps are
  unchanged; amending it would clear the sign-off for a check that still holds.
- **TS-29 owes no smoke row.** WIN-65, signed off on 2026-12-16, walks exactly the alignments and the
  rename the case pins.
- **The currency re-check is recorded, not a row.** Every id and zone resolves on 12.1.7.71423, so
  nothing needs changing; the stale build number in a comment is side finding 2.
