# Analysis — 20261210-130818

- **Addon:** MultiMeters 1.2.0 (record schema 2, client interface 120107 — Retail)
- **Record validated:** dump `addon` = `MultiMeters`, the repository this bundle sits in; dump
  `version` = `1.2.0`, matching `MultiMeters.toc:7` (`## Version: 1.2.0`); dump `schema` = 2, matching
  the vendored `libs/LibKa0s/Perf.lua:54` (`lib.SCHEMA = 2`). Both arms have frames (10336 and 12118),
  so the delta was computed rather than zeroed. Every rounded figure in [`report.md`](report.md)
  reconciles with the four-decimal figure in [`dump.json`](dump.json): all 32 bucket cells (8 rows ×
  calls / total ms / ms/s / max ms), both arms' seconds, frames, fps and ms/frame, and the delta
  (−0.04 against −0.0366). Two cells needed a second look and pass: `meterEvent` ms/s prints `0.180`
  for 14.4412 / 80.447 = 0.17951, and `providerRead` ms/s prints `0.282` for 22.7251 / 80.447 =
  0.28249. One note, not a failure: dump `interface` 120107 is the client's build, one patch ahead of
  the TOC's `## Interface: 120105` (`MultiMeters.toc:1`). The record carries the client's number by
  design, so nothing in the record is wrong; the TOC is behind the client the capture ran on. Nothing
  failed. The lead checked addon, version, schema and frames before handing the paste over; the
  rounding reconciliation and the file:line citations were re-checked here.
- **Captured:** 2026-12-10 13:08 local (`timestamp` 1796888298 → `20261210-130818`, IST, taken from the
  record and not reconstructed; it is when the run finished and the report printed), label
  `2026-12-10 13:04` (the harness default, so the run was started without a label)
- **Who / where:** Trâxex-Frostmourne, level 90 Beast Mastery Hunter · Silvermoon City — Falconwing
  Square · solo
- **Delta:** −0.04 ms/frame (`deltaMsPerFrame` −0.0366) — **unresolved**, far below the floor
- **Previous capture:** [`20260924-141756`](../20260924-141756/ANALYSIS.md)

This capture is a **retake**. A first attempt the same afternoon (label `2026-12-10 12:59`) produced
arms of about 0.6 s each and was deliberately not recorded; this bundle supersedes it. That fact comes
from the lead's hand-off, not from anything in this bundle.

## Headline

The first capture on 1.2.0 and the first on a hunter: solo, one window, eight columns, one row, the
same Falconwing Square fixture as the two September captures, with two long Retail arms (80.4 s and
94.8 s). The addon's bracketed Lua cost **1.803 ms per second of combat** (145.0473 ms over
80.447 s, [`dump.json`](dump.json)), **0.0140 ms of a 7.78 ms frame** (0.18%). The frame-time delta
(−0.0366 ms/frame) resolves nothing, as in every earlier capture. The run log's `[Visibility]
#1=hide(world)` line does **not** mean a hidden window was aggregated and rendered:
`WindowProto:Refresh` returns at once for a hidden frame (`modules/Window_Render.lua:306`), and the
log itself shows the window on screen until the suspend. The debug line reports the context rule's
answer, not whether the window is shown, and that mismatch is the one new thing worth acting on. Read
every figure with one caveat: debug logging was on, and part of its work sits inside the `aggregate`,
`render` and `refresh` brackets.

## The arms

Both figures come from [`dump.json`](dump.json)'s `fps` block; the rounded forms are in
[`report.md`](report.md).

| Arm | Seconds | Frames | Avg fps | ms/frame |
|---|---|---|---|---|
| active (addon running) | 80.4470 | 10336 | 128.4821 | 7.7832 |
| suspended (addon inert) | 94.7600 | 12118 | 127.8810 | 7.8198 |
| **delta** (active − suspended) | −14.3130 | −1782 | +0.6011 | **−0.0366** |

**Unresolved.** −0.0366 ms/frame is about an eighth of the ±0.3 ms/frame spread, and these arms are
the kind that spread was measured on: Retail, 80.4 s and 94.8 s, at or above the 60–80 s range. So
the floor applies as stated, and the instrument did not see the addon. That is a fact about
resolution, not a finding of zero cost. The sign is nominally backwards (the suspended arm slower),
but at this size it carries no information. Nor could the delta have resolved anything here: the
buckets put the addon at 0.0140 ms/frame (145.0473 ms / 10336 frames), about a twentieth of the
floor. The buckets are the answer.

The arms differ in length: B ran 14.313 s longer than A (17.8%). Combat gating equalizes what was
measured, never how much. Both arms ran near 128 fps (128.48 and 127.88), which rules out a 120 fps
limiter. The previous capture's two arms both sat near 8.44 ms/frame, close to a 120 fps cap, and
could not rule one out. This one can.

## The buckets — what the addon actually cost

Every figure from [`dump.json`](dump.json)'s `buckets`; `ms/s` is `totalMs` over the **active** arm's
80.447 s, as [`report.md`](report.md) computes it. Buckets nest — **do not sum the column**.

| Bucket | Calls | Total ms | ms/s | Max ms | Parent |
|---|---|---|---|---|---|
| `meterEvent` | 2812 | 14.4412 | 0.180 | 0.0508 | none declared — a root (`core/PerfSetup.lua:104`) |
| `spellEvent` | 104 | 0.3823 | 0.005 | 0.0052 | none declared — a root (`core/PerfSetup.lua:110`) |
| `systemEvent` | 1 | 0.0027 | 0.000 | 0.0027 | none declared — a root (`core/PerfSetup.lua:111`); **first time it has fired in this store** |
| `refresh` | 317 | 130.2211 | 1.619 | 1.0587 | none declared — a root (`core/PerfSetup.lua:112`) |
| `providerRead` | 2536 | 22.7251 | 0.282 | 0.1451 | declares none (`core/PerfSetup.lua:113-120`); `observedWithin: aggregate` — **observed**, and only there |
| `aggregate` | 317 | 70.4241 | 0.875 | 0.7801 | declares `refresh` (`core/PerfSetup.lua:121`); `observedWithin: refresh` — **observed** |
| `render` | 317 | 43.5482 | 0.541 | 0.2570 | declares `refresh` (`core/PerfSetup.lua:122`); `observedWithin: refresh` — **observed** |
| `renderRow` | 317 | 35.1792 | 0.437 | 0.2302 | declares `render` (`core/PerfSetup.lua:123`); `observedWithin: render` — **observed** |
| `tooltip` | — | — | — | — | declared at `core/PerfSetup.lua:124`, **absent: never fired** |
| `targets` | — | — | — | — | declares `tooltip` (`core/PerfSetup.lua:130`), **absent: never fired** |

**Total accounted cost: 1.803 ms per second of combat.** That is the four roots: `meterEvent` +
`spellEvent` + `systemEvent` + `refresh` = 14.4412 + 0.3823 + 0.0027 + 130.2211 = 145.0473 ms over
80.447 s, or 0.0140 ms per frame against a 7.7832 ms frame. The four nested rows are already inside
`refresh` and are not added. `providerRead` declares no parent, but the record shows it observed
inside `aggregate` and carries no `observedMixed`, so it never ran at top level and adding it would
double-count. The total is exact, not a bound.

### Declared vs observed nesting

The report footer reads: *"providerRead observed inside aggregate, aggregate observed inside refresh,
render observed inside refresh, renderRow observed inside render — do not sum"*. Every nest says
**observed**, as in both September captures. None is declared-but-unobserved and none disagrees with
its declaration. `providerRead` was observed only inside `aggregate`, because the tooltip path, where
it would run inside `targets`, never fired. The report prints `providerRead` at the root indent
because it declares no `within`; the footer is what says where it ran. Because containment is
measured, the remainders are quotable:

- `aggregate` − `providerRead` = 47.6990 ms, **0.15047 ms per pass** (the identity join and ordering,
  without the column reads).
- `render` − `renderRow` = 8.3690 ms, **0.02640 ms per pass** (the render pass outside the row loop).
- `refresh` − `aggregate` − `render` = 16.2488 ms, **0.05126 ms per pass** (the availability check,
  the stale-segment drop, the drill-down check and the aggregator's debug line; see below).

### The ratios that survive a change of combat duration

- **3.940 refresh passes per second** (317 / 80.447), the window's 0.25 s throttle clock.
- **8.000 column reads per pass** (2536 / 317), one per configured column (`cols=8` in the log).
- **1.000 rows drawn per pass** (317 / 317). Every `[Aggregator]` line reads `rows=1`.
- **0.41079 ms per refresh pass**, of which `aggregate` is 0.22216, `render` 0.13738 and the rest
  0.05126.
- **0.00896 ms per column read; 0.11098 ms per drawn row** (0.01387 ms per row-cell,
  35.1792 / (317 × 8)).
- **34.955 meter events per second at 0.00514 ms each.** The `meterEvent` bracket times the bus
  fan-out of each `DAMAGE_METER_*` event (`core/MultiMeters.lua:567-590`), not the redraw, which waits
  for the throttle tick.
- **1.293 casts per second through `spellEvent`, 0.00368 ms each.** `NS:OnSpellSucceeded`
  (`core/MultiMeters.lua:530-535`) times the feign-death check on every `UNIT_SPELLCAST_SUCCEEDED`.
- **Worst single call anywhere: 1.0587 ms** (`refresh`), 13.6% of one 7.78 ms frame.

### Is this the cost of a hidden window? No

The lead's notes ask whether the addon aggregated and rendered a window its visibility rule had
hidden, because the log prints `[Visibility] #1=hide(world)` at combat start and the post-run
diagnostics (taken after the run, per the lead's notes) report the window's ladder answer as
`ShouldShow=false (world)` and its last pass as hidden (world). The code and the run log say the 317
passes ran for a window that was **on screen**:

1. **`Refresh` does nothing for a hidden frame.** Its first line is `if not (self.frame and
   self.frame:IsShown()) then return end` (`modules/Window_Render.lua:306`), before the bracket opens
   at `:315`, so a hidden window records no `refresh` call at all. `ShouldPoll` refuses for a hidden
   frame too (`modules/Window_Render.lua:202`), and a hidden frame runs no `OnUpdate`. So 317
   `refresh` calls are 317 passes on a shown frame.
2. **The window was shown when the suspend landed.** `WindowProto:Hide` writes `[Window] <id> hidden
   (<reason>)` only when the frame is shown at that moment (`modules/Window_Placement.lua:299-303`).
   The log has `[Window] 1 hidden (suspended)` at 13:06:29 ([`report.md`](report.md), run log), so
   window 1 was on screen at the end of arm A.
3. **Combat start did not hide it.** `PLAYER_REGEN_DISABLED` publishes `COMBAT_CHANGED`
   (`core/MultiMeters.lua:426`), and each window re-runs its show ladder on that message
   (`modules/Window_Lifecycle.lua:93-95` → `WindowProto:RefreshVisibility`). Had that ladder hidden
   the window, `Hide` would have logged `[Window] 1 hidden (world)`. No such line is in the log.
4. **Why the `[Visibility]` line says hide anyway.** `Visibility:Evaluate` logs
   `Visibility.ShouldShow(window)`, the context module's own answer, and only under debug
   (`modules/Visibility.lua:391-433`). It never sees the override in
   `WindowProto:RefreshVisibility`, where a window the player explicitly showed (`/mm toggle` sets
   `forcedShow`, `modules/Window_Placement.lua:270`) stays up against a **context** rule:
   `if not show and self.forcedShow and not UNFORCEABLE[reason] then show, reason = true,
   "requested" end` (`modules/Window_Placement.lua:246-248`). `world` is a context rule, not one of
   the `UNFORCEABLE` reasons (`modules/Window_Placement.lua:231-240`). `forcedShow` clears only on a
   zone change or on entering the world (`modules/Window_Lifecycle.lua:72-79`), and the log has
   neither. Test mode would also force a show (step 1 of `NS.ShouldShow` in `core/MultiMeters.lua`),
   but the diagnostics' `ShouldShow=false (world)` is that ladder's answer, and test mode would have
   answered `true (test)`, so it was off at least when the diagnostics ran.

So the cost is real, and it is the cost of a window the player could see. The likeliest reading is a
`forcedShow` window under `visibility.world = false` (the setting value comes from the post-run
diagnostics in the lead's notes, not from this bundle). The diagnostics' window line also prints
`shown=` and `forcedShow=` (`core/Diagnostics_Runtime.lua:250-253`), and those two values would
settle it directly; the hand-off does not quote them. What *is* misleading is the debug line and the
diagnostics' `last pass` wording, which report the context rule as though it were the window's
state. The module header even says "a window whose answer is false is never built and never
refreshed" (`modules/Visibility.lua:19-20`), which is untrue for a window under `forcedShow`. See
Action 1.

The log also has no `[Render] window 1 drew 1/1 rows` line, where the September captures had one.
That is not evidence that `render` did not run (the bucket says 317 calls). `NS.DebugSteady` writes a
line only when its arguments change (`core/DebugLogSetup.lua:178-209`), and a window drawing one row
before the run and through it never changes those arguments. The `[Aggregator]` line printed because
its `sort=` field flipped from `value/value` to `value/provider` at combat start. The `(x317)` run
that closes at 13:06:25 counts 317 `value/provider` passes, which matches `refresh`'s 317 calls.

### Debug logging was on, and part of its cost is inside the brackets

The `[Event]`, `[Visibility]`, `[Aggregator]`, `[Lifecycle]`, `[Window]` and `[Provider]` lines are
written only with debug on, so debug was on through the run. Three pieces of debug-only work sit
inside the measured brackets:

- **Inside `aggregate`:** the identity-correlation rectangle. `pass.corrSeen` is allocated only when
  `State.debug` is set (`modules/Aggregator.lua:439`), and the `identityStats` count and its
  `DebugSteady` call run under `if pass.corrSeen` inside the identity build
  (`modules/Aggregator_Identity.lua:686-692`), which runs inside the `aggregate` bracket
  (`modules/Aggregator.lua:1229-1264`).
- **Inside `render`:** the `DebugSteady` call for the `[Render]` line
  (`modules/Window_Render.lua:520-527`), before the `render` note at `:530`.
- **Inside `refresh` but outside `aggregate`:** `logPass` runs after the `aggregate` note
  (`modules/Aggregator.lua:1264-1266`) and before `refresh` closes (`modules/Window_Render.lua:360`).

Each goes through `NS.DebugSteady`, which compares arguments and usually writes nothing, but the
comparison and the argument evaluation still cost something. How much is not measured. These figures
are therefore an **upper bound** on a debug-off session's cost. The same was true of the September
pair (their logs carry `[Aggregator]` and `[Render]` lines), so the comparison below is like-for-like
on this axis.

### Which buckets fired

`core/PerfSetup.lua:103-131` declares **ten** buckets. Eight fired. Two never did:

- **`tooltip`**: no cell, name or spell tooltip was built in arm A, so nothing was hovered
  (`modules/Tooltip_Builders.lua:751`, `:925` and `:992` carry the bracket).
- **`targets`**: declared `within = "tooltip"`, so its absence follows from `tooltip`'s. This is the
  path `core/PerfSetup.lua:125-129` names as the expensive one (a provider call per enemy), and it is
  still unmeasured in game.

**`systemEvent` fired for the first time in this store:** one `CHAT_MSG_SYSTEM` message reached
`NS:OnSystemMessage` (`core/MultiMeters.lua:521-526`) and cost 0.0027 ms. One call is a reading of
the path, not a rate; it does not answer MultiMeters-R-17's question of what the registration costs
at raid rate.

What else the run did **not** exercise: a group (solo, so one source row, one drawn row and none of
the roster growth this addon's cost scales with), more than one window, the drill-down (an open
breakdown returns from `Refresh` before the aggregator runs, `modules/Window_Render.lua:350-354`, and
the `[Aggregator]` lines show the aggregator ran), and every tooltip.

## What the capture did not hold constant

From the context block and the run log in [`report.md`](report.md):

1. **Arm duration.** 80.447 s against 94.760 s, B 17.8% longer. `ms/s` and per-call ratios absorb
   it; the frame-time aggregates do not.
2. **A 13-second gap between the arms.** Arm A ended at 13:06:25, the suspend landed at 13:06:29, and
   arm B began recording at 13:06:38. Nothing but the suspend's own lines falls in the gap.
3. **No `/reload` and no zone change.** One `run started` banner, no `[Init]` line anywhere in the
   paste, and no world transition. The `where:` line is taken once, at 13:04:53, so arm B's zone is
   inferred from the absence of a transition.
4. **The suspend is clean in the log.** `addon SUSPENDED — inert`, `[Lifecycle] stood down: added
   perf (holds: perf)`, `[Window] 1 hidden (suspended)` and `[Provider] suspended` all precede
   `experiment B armed`, and `stood up: released perf (holds: none)` and `addon RESUMED` follow
   `Experiment B ENDED`. Arm B has no `[Event]` lines at all, not even `PLAYER_REGEN_DISABLED`,
   which is the total stand-down unregistering the addon's game events
   (`core/PerfSetup.lua:141-146`); the harness gated B on the polled combat state instead. As in
   every earlier capture, `dump.json` carries one aggregate `buckets` object for the run, so "arm B
   contributed nothing" is the library's design rather than something this record shows.
5. **The target.** The record has no target field. The lead's notes, from the post-run diagnostics,
   name the Cleave Training Dummy in Silvermoon, the same as the September pair, and list the two
   arms as meter sessions #9 (80 s) and #10 (94 s), on Retail 12.1.7 build 71401. That is context
   from the diagnostics, not from this bundle.
6. **A capital-city subzone.** Other players, their effects and their nameplates are outside the
   run's control in Falconwing Square. Both arms ran near 128 fps here against 118.5 in the previous
   capture, so per-call timings were taken in a somewhat different scene.
7. **Debug logging on throughout** (above), as in the two September captures.
8. **Solo, one window, eight columns, one row.** This addon's cost scales with group size × open
   windows × columns × rows, and this capture measures this fixture and nothing else.

## What moved

Against [`20260924-141756`](../20260924-141756/ANALYSIS.md) (its
[`dump.json`](../20260924-141756/dump.json)), compared on `ms/s` and per-call ratios. The fixture is
the same (solo, the same dummy and subzone, window 1, 8 columns, 1 row, debug on), but three things
make the comparison weaker than the September BEFORE/AFTER pair: **addon version** 1.2.0 against
1.0.0, **class** Beast Mastery Hunter against Protection Paladin (a different character, a pet, a
different event mix), and **client** interface 120107 against 120100. The frame rate also differs
(128.5 against 118.5 fps). Small per-call differences are not attributed.

| Figure | 20260924-141756 | 20261210-130818 | Change |
|---|---|---|---|
| Total accounted | 1.626 ms/s | 1.803 ms/s | +10.9% |
| Accounted per frame | 0.0137 ms | 0.0140 ms | +2% (the higher fps spreads it thinner) |
| `refresh` | 1.509 ms/s, 0.38474 ms/pass | 1.619 ms/s, 0.41079 ms/pass | +6.8% per pass |
| refresh passes/s | 3.923 | 3.940 | same (the 0.25 s throttle) |
| `aggregate` | 0.715 ms/s, 0.18215 ms/pass | 0.875 ms/s, 0.22216 ms/pass | +22.0% per pass |
| `aggregate` outside `providerRead` | 0.12617 ms/pass | 0.15047 ms/pass | +19.3% |
| `providerRead` | 0.00700 ms/call, 8.000/pass | 0.00896 ms/call, 8.000/pass | +28.0% per call; calls/pass unchanged |
| `render` | 0.654 ms/s, 0.16682 ms/pass | 0.541 ms/s, 0.13738 ms/pass | −17.6% per pass |
| `render` outside the row loop | 0.02713 ms/pass | 0.02640 ms/pass | −2.7%, flat |
| `renderRow` | 0.13969 ms/row | 0.11098 ms/row | −20.6% |
| `refresh` outside `aggregate` + `render` | 0.03578 ms/pass | 0.05126 ms/pass | +43.3% |
| `meterEvent` | 26.06/s at 0.00432 ms | 34.96/s at 0.00514 ms | +34% rate, +19% per event |
| `spellEvent` | 1.096/s at 0.00391 ms | 1.293/s at 0.00368 ms | −6% per call |
| `systemEvent` | never fired | 1 call, 0.0027 ms | first reading |
| Max ms: `providerRead` / `aggregate` | 1.8151 / 1.9682 | 0.1451 / 0.7801 | the outlier did not recur |
| Max ms: `refresh` / `render` | 2.1557 / 0.3097 | 1.0587 / 0.2570 | lower |
| Nesting | all observed | all observed | unchanged |
| Frame-time delta | −0.0267 (unresolved) | −0.0366 (unresolved) | neither resolves the addon |

- **The aggregate half rose and the render half fell.** Per pass, `aggregate` +0.04001 ms and
  `render` −0.02944 ms. Neither is attributed to a code change. One input visibly differs: the
  identity line reads `filled=2/7` here against `filled=0/7 … absent=7` throughout the previous
  capture ([`report.md`](report.md); [`../20260924-141756/report.md`](../20260924-141756/report.md)),
  so this run's identity join matched cells where the paladin's matched none. More matched cells
  means more correlation work inside `aggregate` (including the debug-only rectangle above), which is
  consistent with the rise, though one run cannot prove it.
- **`renderRow` per row fell 20.6%** across two minor versions and a class change. The row still drew
  8 cells. Not attributed.
- **The `meterEvent` rate rose 34%**, the kind of change a hunter with a pet against a paladin would
  bring: more sources and spells for the game's meter to update. The per-event cost is the bus
  fan-out to one window, and it moved by 0.00082 ms.
- **`refresh` outside its two children rose 43%** (0.01548 ms per pass). It holds `logPass` and the
  per-pass checks; not attributed.
- **Did not move:** column reads per pass (8.000), rows per pass (1.000), refresh cadence (≈3.9/s),
  `render` outside the row loop (0.0264 against 0.0271), every nest observed, and `tooltip` and
  `targets` never firing.
- **`20260924-141756`'s Action 3 is answered:** its 1.8 to 2.0 ms `providerRead`/`aggregate` maxima
  did not recur (0.1451 and 0.7801 here), so that pass reads as a one-off.
- **The limiter half of its Action 6 is answered for this run:** both arms near 128 fps rule out a
  120 fps cap.

## Actions

1. **Make the visibility debug line and the diagnostics say what the window actually did.**
   `Visibility:Evaluate` logs the context module's answer alone (`modules/Visibility.lua:391-433`),
   and the `forcedShow` override lives in `WindowProto:RefreshVisibility`
   (`modules/Window_Placement.lua:246-248`), so a shown, refreshing window logs `#1=hide(world)`.
   This capture's first reader took that line to mean a hidden window was paying the full pipeline
   cost. Either log the effective outcome (`show(requested)`) or append the override to the line,
   and make the diagnostics' `last pass` wording say it is the context rule's answer. Also correct the
   module header's "never built and never refreshed" (`modules/Visibility.lua:19-20`), which is
   untrue under `forcedShow`. **New here.**
2. **Quote the diagnostics' window line with the next capture.** `#1 … shown=… forcedShow=…`
   (`core/Diagnostics_Runtime.lua:250-253`) confirms directly what this analysis infers from the run
   log: that the window was shown under a forced show. **New here.**
3. **Take one capture with debug logging off.** The last three captures ran with debug on, and the
   identity-correlation rectangle, the `[Render]` comparison and `logPass` all sit inside the
   `aggregate`, `render` or `refresh` brackets (see above). A debug-off run on the same fixture gives
   the production figure these are an upper bound on. **New here.**
4. **Take a multi-row capture.** Still one drawn row per pass, so the per-row scaling this addon's
   cost depends on (and MM-20's per-row half) is unmeasured. A group, or a session with more sources
   in the window, would show it. **Carried forward** from `20260924-141756` Action 1 (itself from
   `20260924-133043` Action 2).
5. **Start every capture with its label** (`/mm perf start <label>`). This run, like the last,
   carries only the harness default (`2026-12-10 13:04`). **Carried forward** from `20260924-141756`
   Action 2.
6. **Exercise `tooltip` and `targets`.** Hover a cell during arm A. `targets` is the path
   `core/PerfSetup.lua:125-129` calls expensive, and four captures have never reached it.
   **Carried forward** from `20260924-141756` Action 4.
7. **Settle MultiMeters-R-17 from a rate, not a reading.** `systemEvent` fired once here, which shows
   the bracket works and costs 0.0027 ms per message, but one solo `CHAT_MSG_SYSTEM` says nothing
   about the registration's cost in a busy group. A group capture would. **Carried forward**,
   narrowed, from `20260924-141756` Action 5.

Closed by this capture: `20260924-141756` Action 3 (the max outlier did not recur) and the limiter
half of its Action 6 (128 fps arms). The other half of Action 6 (a quieter location for the delta)
is dropped rather than carried: at 0.0140 ms/frame this addon sits about twenty times below the
floor on this fixture, so no location will resolve it, and the buckets already answer the question.

**Baseline for 1.2.0 (Retail, solo, one window, 8 columns, 1 row, debug on):** 1.803 ms/s accounted,
0.41079 ms per refresh pass (`aggregate` 0.22216, `render` 0.13738), 0.11098 ms per drawn row,
0.00896 ms per column read, 0.00514 ms per meter event, 1.0587 ms worst call.
