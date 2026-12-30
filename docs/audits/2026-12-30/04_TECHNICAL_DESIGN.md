# 04 — Technical design (Ka0s Multi Meters, 2026-12-30)

## MM-A-44 and 44a — one refusal, chosen by hold

**Today:** three refusal sites with three different lines, and seven commands that run during a capture.

**After:** every feature verb, menu entry and key press answers one line,
`Not available during a performance capture.`, while only the `perf` hold is taken. The disabled line stays
for the disabled hold and wins when both are taken. Reserved verbs, `profile` and `probe` keep answering.

1. `settings/Slash.lua`: pass `isPerfHeld`, reading the latch's `IsHeld("perf")` at call time. The library's
   dispatcher then refuses every verb outside `liveVerbs`.
2. Add one helper, for example `NS.StandDownRefusal()`: the disabled line while disabled,
   `Sl:PerfHeldLine()` while only the perf hold is taken, else nil.
3. Use it in `modules/Sim.lua` (`CHECKS`), `modules/Insights_View.lua` (`View.Open`),
   `modules/WindowManager.lua` (`M:Toggle`) and `core/LauncherSetup.lua` (`toggleWindows`). The menu entries
   call handlers directly, past the dispatcher, so each of them needs it too.
4. Remove the two retired locale keys and correct the stub's comment.
5. Tests first. In `tests/test_disabled.lua`: with the perf hold alone, every feature verb prints exactly
   that line, writes nothing and shows nothing; with both holds, the disabled line. Pin the string with
   `Kit.assertLibraryConstant`. Move the two existing pins to it.
6. Docs: `docs/slash-dispatch.md`, `docs/disabled-state.md`, and one smoke row with a blank Result.

**Risk:** a tester can no longer lock, export or create a window during the suspended arm. That is the
point: such an act disturbs the capture. `perf` itself stays live.

**Alternative:** let feature verbs act during a capture. The refusal is a SHOULD, so this needs all three
refusals reworked and a register row. The addon already refuses in part, so this is the longer way.

## MM-A-45 — cancelable timers

Keep a `C_Timer.NewTimer(0, …)` handle at each site. Cancel the picker's in `NS.HideSkinPicker` and the
sections' in `View.Hide`, which also clears `sectionsBooked`. Both are already stand-down steps. Add one
`test_disabled` case per timer: arm, disable, flush, assert the callback never ran.

## MM-A-46 — conformance steps

Add `"Sim mode"` to the list in "Disabled 8b". In "Disabled 9", also walk `after` and assert each key is in
`before`, with a `-- red under:` comment naming an extra registration at stand-up.

## MM-A-47 — Documentation map

Add to *Addon-specific*: `pre-release-checklist/` — one dated record per pre-release check, and the
attempt file (`attempt.json`) while a chain runs.

## MM-A-48 — Insights

- **Option A (recommended):** drop `companion = true`. `W.HeaderButtons` then draws the gear, which opens
  this addon's settings. Hide the window when the panel opens (`hideOnSettings`) if it covers it. Whether it
  then owes a minimize mark is settled in the same change (`standalone-windows`, *Title-bar controls*).
- **Option B:** keep it a companion and close it when the meter window it was opened from hides.
- **Option C:** the owner rules it a companion as it is, and the ruling becomes a register row.

## MM-A-06 — hub length

Move the history out of the *Complexity register* section and shorten the longest register rows to the
rule, the difference, the reason and the trigger. No deadline.
