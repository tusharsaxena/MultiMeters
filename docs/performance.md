# Measuring the addon's performance

Two harnesses answer two different questions, and neither substitutes for the other.

| | Question | How | Where the output lands |
|---|---|---|---|
| **Offline** ([`tests/perf.lua`](../tests/perf.lua)) | Does a hot path do more work — more meter reads, more refreshes, more allocation — than it used to? | `lua tests/perf.lua`, under the headless mock | the run bundle, `docs/automated-tests/<run>/perf.txt` + `perf.json` |
| **In-game** (`/mm perf`) | What does this addon actually cost a live client, and is that cost even ours? | a guided A/B in a real client | a frozen bundle under [`perf-analysis/`](perf-analysis/) |

WoW's built-in Addon Profiler cannot answer the second one. It bills a **shared** library's dispatch
frame to whichever addon created it, so enabling and disabling addons moves the blame around and the
first-alphabetical Ace addon in an install absorbs cost belonging to its siblings. The only
trustworthy answer is an A/B on the **same fight** with load order and shared-frame ownership held
fixed — which is what the `perf` verb's suspend/resume contract provides.

## Where the cost actually is

Worth saying plainly, because a bucket list is easy to misread as a claim that everything in it is
expensive.

This addon has **exactly one hot path, and it is event-driven rather than per-frame.** There is no
`OnUpdate` doing work, no combat-log parsing, and no per-unit polling. What there is:

1. **`DAMAGE_METER_*` on a busy pull.** `DAMAGE_METER_CURRENT_SESSION_UPDATED` fires far faster than
   anything needs to redraw. Each of the three handlers in `core/MultiMeters.lua` does one thing —
   fan the event out on the message bus — and that fan-out walks every subscribed window's callback
   synchronously. That is the `meterEvent` bucket, and it scales with **event rate × number of open
   windows**.
2. **Coalescing.** Every window's message handlers do nothing but set `dirty`. A single `OnUpdate`
   tick spends `data.throttle` (0.25 s by default, clamped to `[0.05, 2.0]` by
   `Constants.THROTTLE_MIN/MAX`) and only then draws. So a burst of two hundred events costs **one**
   pass, not two hundred. That is the single most important performance property in the addon, and
   `tests/perf.lua` asserts it as a number rather than trusting the comment.
3. **The pass itself.** One coalesced refresh is: one `C_DamageMeter` session read **per enabled
   column**, a GUID join across the group, an ordering pass, and then one cell drawn per row per
   column. A twenty-player raid with seven columns is 140 cells.

**The animated bar fill adds nothing to this model** (issue #23, `window.bars.animate`, on by
default). The slide is the client's: `Cell:SetValue` passes an interpolation enum to the same two
setters it already called, so a refresh makes the same number of widget calls, and there is no
`OnUpdate` per cell, no ticker to stop when a bar settles, and nothing to measure between refreshes.
The added Lua per cell is one table read and one `Compat.BarInterpolation` call, which
`refresh20x7` and `refresh20x7Restricted` cover with no new scenario. What the client spends drawing
the ease-out is outside the addon's buckets; `/mm perf` against `/mm set window.bars.animate false`
is the A/B if a capture ever asks.

**The row animations add one walk over the drawn rows per refresh and nothing per frame** (issue #62,
`modules/Row_Anim.lua`: `bars.animateRank`, `animateFade` and `animatePulse`). The pass fills a reused
snapshot of the drawn keys, reads each running slide's residual, and starts at most one
AnimationGroup per row; the client plays them, and every one is shorter than a refresh
(`Constants.ROW_ANIM`). The groups are built once on the pooled row, so a pass allocates nothing.
`rerank20` and `rerank20NoAnim` measure the worst case, a full re-rank every tick, with and without
them.

So the whole cost model is: **event rate → coalesced to a throttle → times open windows → times
columns per window → times rows**. If a capture shows anything, it shows there. Everything else in
this addon runs on context transitions — zone-in, roster change, settings write — and is not worth
measuring.

## The harness

`LibKa0s-Perf-1.0`, vendored under `libs/LibKa0s/`. The probe, the guided A/B run, the record schema,
the saved-variable ring and the clickable step panel are **the library's** — not hand-rolled here.

[`core/PerfSetup.lua`](../core/PerfSetup.lua) supplies only the part that this addon alone can know:
which paths are worth measuring, and what "inert" means here. It sits **thirteenth in the core block**,
after `core/LifecycleSetup.lua` and before `core/DebugLogSetup.lua`. That position is load-bearing in two
directions:

- It must load **before every module**, because each module file takes `local Perf = NS.Perf` as a
  load-time upvalue. Move it below `modules/` and every bracket in the addon captures nil.
- It must load **after `core/Namespace.lua`**, because the descriptor takes `version` as a plain
  string resolved once at `:New`. Higher in the block it would capture nil and stamp every capture
  record `v?` — unattributable the moment it leaves the session.

The version itself is read from the **TOC manifest** through `NS.Version()` (`core/EnvSetup.lua`), with `NS.version` as the
fallback, so `/mm version` and a capture record cannot disagree, and neither can drift from the
packaged build.

When the library is absent, `core/PerfSetup.lua` publishes a stub covering **every** member the addon
reaches — `on`, `Note`, `suspended`, `Open`, `Close`, `OnCommand` — because `/mm perf` is registered
unconditionally in `settings/Slash.lua` and something has to answer it. A stub that omits a member is
not a fallback; it is a crash moved to a rarer code path.

## The buckets

Declared once, on the descriptor in `core/PerfSetup.lua`, with their **nesting declared** rather than
left as prose — a reader comparing two captures months apart cannot be expected to know which totals
overlap, and **a parent must never be summed with its children**.

| Bucket | Inside | What it brackets | Call sites |
|---|---|---|---|
| `meterEvent` | — | one `DAMAGE_METER_*` handler, i.e. the bus fan-out to every window | `core/MultiMeters.lua`: `NS:OnMeterUpdated`, `NS:OnMeterSession`, `NS:OnMeterReset` |
| `spellEvent` | — | one `UNIT_SPELLCAST_SUCCEEDED` handler — the Feign Death check, early returns included | `core/MultiMeters.lua`, `NS:OnSpellSucceeded` |
| `systemEvent` | — | one `CHAT_MSG_SYSTEM` handler — the whisper-to-nobody check offered to `modules/Export.lua` | `core/MultiMeters.lua`, `NS:OnSystemMessage` |
| `refresh` | — | one coalesced window refresh pass | `modules/Window_Render.lua`, `WindowProto:Refresh` (every exit) |
| `providerRead` | — (observed: `aggregate`, `targets`) | one `C_DamageMeter` column read | `modules/Provider.lua`, `Provider.GetColumn` |
| `aggregate` | `refresh` | the GUID join and the ordering pass | `modules/Aggregator.lua`, `Aggregator.Build`; `modules/DrillDown.lua`, `DrillDown:BuildRows` (both exits) |
| `render` | `refresh` | the window's draw | `modules/Window_Render.lua`, `WindowProto:Render` |
| `renderRow` | `render` | one row's cells | `modules/Row.lua`, `RowProto:Update` |
| `tooltip` | — | one tooltip build | `modules/Tooltip_Builders.lua`: `Tooltip:CellTooltip`, `Tooltip:NameTooltip` (two exits), `Tooltip:SpellTooltip` (three exits) |
| `targets` | `tooltip` | the enemy cross-reference behind the Targets section | `modules/Targets.lua`, `Targets.ForPlayer` (opened only once a player was asked about) |

`spellEvent` and `systemEvent` are **measurement only** (MultiMeters-R-17). Both events stay
registered for the whole session for one narrow use apiece, and `UNIT_SPELLCAST_SUCCEEDED` fires for
every cast in the group. Whether either registration should narrow — to a feign-capable group, or to
the seconds a whisper dump is in flight — is decided from a capture's numbers, not assumed.

The buckets under `refresh` exist to answer "which third of the pass is it" — reading the columns
off `C_DamageMeter`, joining them by GUID and ordering them, or drawing.

**Every nested bracket passes the parent it ran inside** as `Perf.Note`'s third argument, so a
capture reports the tree as *observed* rather than declared (`performance-§3`, issue #47). `render`,
`renderRow` and `targets` each run inside exactly one bracket and pass it as a literal. `aggregate`
passes what its caller hands it: the refresh passes `refresh`, the drill-down's build runs only
inside a refresh, and an export build passes nothing because it runs inside no bracket.
`providerRead` has **no single parent**. It runs inside `aggregate` on a refresh, inside `targets`
on a tooltip, and inside nothing from a diagnostic, so it declares no `within` and
`Provider.GetColumn` forwards whichever parent its caller names. A capture that exercised both paths
reports it *observed inside more than one parent*; one that never hovered a Damage cell with Targets
on reports it observed inside `aggregate` alone.

`targets` nests inside `tooltip` because a tooltip is the only thing that triggers one, and it is the
expensive half: the cross-reference makes a provider call **per enemy** to reconstruct a list the API
does not carry. Its own bucket precisely so the cost of the Targets section stays separable from the
cost of the tooltip that holds it — the section is off by default, and a reader comparing two
captures needs to know which of them had it on.

`renderRow` nests inside `render` rather than sitting beside it because twenty players times seven
columns is 140 cells per pass, and per-row is the only grain at which *"the window is slow"* becomes
*"the window is slow because of how many rows it has"*.

**Every bracket instruments every exit.** A bucket recorded on the happy path only reports a
cheaper-than-real average, because the early returns it skipped are exactly the cheap ones.

Two notes on reading a report, both important enough that
[`perf-analysis/README.md`](perf-analysis/README.md) repeats them: a capture from a current build
reports the nesting above as **observed**, because every nested call site passes its `parentKey` (the
first capture, `20260909-014604`, predates that and printed it as declared only), and `Note()`
records an undeclared key anyway — so a new bucket can be added ad hoc the moment a capture points at
one, and it simply will not appear in the report until it is declared here.

## The gated bracket idiom

```lua
local Perf = NS.Perf                       -- once, at file load

local t0 = Perf.on and debugprofilestop()
...
if t0 then Perf.Note("renderRow", debugprofilestop() - t0) end
```

**When capture is off, that costs one upvalue read plus one boolean test.** `Perf.on` is false,
`and` short-circuits, `debugprofilestop()` is never called, `t0` is false, and the closing `if` is a
second boolean test on a local. No function call, no table allocation, no string built, nothing
appended to a list. This is why the brackets can sit on a path that runs at raid event rate without
anyone having to argue about whether to remove them later.

Two details that keep it that way:

- **The upvalue is resolved at load, never per call.** `NS.Perf` is a table index; doing it inside
  the bracket would put a hash lookup on the hot path to save nothing. `core/PerfSetup.lua` loads
  before `modules/`, so the upvalue is always either the live harness or its stub — never nil.
- **`core/MultiMeters.lua` deliberately does the opposite** and resolves `NS.Perf` at call time
  (`local Perf = NS.Perf; local t0 = Perf and Perf.on and ...`). Its handlers are an *event* path,
  not a per-frame one, so one extra table index behind an `and` is affordable — and it buys immunity
  to the seam being republished after load on a degraded install or under test.

`core/Secrets.lua` carries **no instrumentation at all**, deliberately: it loads before
`core/PerfSetup.lua` so an upvalue would freeze nil, and a per-value `NS` lookup is precisely the
per-call cost this contract forbids. Its callers — the aggregator's join and the window's render —
carry the brackets instead, which is also where a reader wants to see the number.

The offline `probeOverheadOff` / `probeOverheadOn` pair turns all of the above into evidence rather
than a claim; see below.

## Suspend and resume — one hold on the addon's one latch

The A/B's B arm makes the addon inert **without a `/reload`**. Reloading, or disabling the addon
through the AddOns list, shifts shared-frame ownership — the exact confound that makes the built-in
profiler untrustworthy for this question. So the flip happens in place, live, mid-session.

**`suspend` and `resume` are no longer this file's.** From LibKa0s v1.41.0 (Perf minor 12) the perf
descriptor takes a `lifecycle` and nothing on it reads `suspend` or `resume` any more.
`P.Suspend()` takes the **`perf` hold** on `core/LifecycleSetup.lua`'s latch and `P.Resume()`
releases it; the teardown and the rebuild are that latch's `standDown` and `standUp`, which the
**`disabled`** hold reaches too. There is exactly one definition of *inert* in this addon, and both
reasons to be inert go through it — a second teardown path beside this one is the anti-pattern, not
the implementation detail (`slash-commands-§7`, anti-pattern \#85). The full teardown table is
[disabled-state.md](disabled-state.md).

Two consequences worth stating here:

- **`P.Resume()` releases its own hold and nothing else.** Whether the addon actually comes back is
  the latch's decision, and it says no while `disabled` is still taken. `/mm disable` is a live verb,
  so a player *can* switch the addon off mid-capture; with a boolean, the run finishing afterwards
  brought it back to life under them.
- **`P.suspended` is a VIEW of the latch**, not a stored boolean, and **assigning to it raises**.
  A raw write would create a shadowing field that wins forever after, and from that moment there
  would be two answers to "is this addon inert".

> **Visibility is refused at the SOURCE, never by hiding frames.** `NS.ShouldShow` reads **the
> latch** as **step 0** of its ladder, above everything. Nothing — a combat transition, a zone-in, a
> roster change, a settings write — can re-show a window behind a suspend's back, or behind the
> master switch's. `standDown` calls `Visibility:Refresh()` and one per-window pass only to make the
> already-shown windows act on that step *now* rather than at the next event; it never hides a frame
> imperatively, because the ladder would win at the next context change, silently, mid measurement.

The rebuild restores from **current** state, not from a snapshot: `standUp` re-registers from the
columns and windows enabled *now*, so a column toggled or a window created while the addon was down
comes back correctly. `WindowManager:Resume()` calls `Init()` first for exactly that reason. No
`CONFIG_CHANGED` is published from the latch — the modules' own paths re-register and re-render, so
it never becomes a second sender of a message the bus already has an owner for.

Perf output is **not** gated on `NS.State.debug`, unlike `NS.Debug`. That gate exists to keep the
addon free when idle; a perf run is explicit user action and none of it executes unless someone typed
`/mm perf start`.

## 1. Offline — `tests/perf.lua`

```sh
lua tests/perf.lua                                   # print the table
lua tests/perf.lua --out /tmp/mm.json --label wip    # also emit a record
```

**Outside the green gate.** `lua tests/run.lua` does not invoke it and no commit depends on it. The
vendored runner drives it as its `perf` suite and keeps the output in the run bundle; that suite is
recorded: it never fails a run and never gates a commit, and the release (the tag) is gated on it,
evaluated by `/dev-copilot:bump-version` from the run's `manifest.json` (see [testing.md](testing.md)).

It asserts on the **deterministic** half only — API calls, column reads, refresh counts, unit-API
walks and bytes allocated per iteration, isolated by a full collect either side of the measured loop
**with the collector stopped for the duration**. (`collectgarbage("count")` reports the live heap, so
with the incremental collector running the delta across a loop is whatever survived the sweeps that
happened to land inside it — a figure that moved kilobytes between identical runs and once reported
the *armed* arm as cheaper than the dormant one, which is impossible.)

Its hot-path scenarios assert **no wall-clock threshold**: timings move with the machine, the CPU
governor and whatever else is running, and a gate that flakes is a gate everyone learns to bypass.
Timings are printed for orientation only — read them as ratios between scenarios inside one run. The
one exception is the frame-budget checks below, which hold the largest iteration to the owner's
budget times the kit's documented machine factor, so the slack is in the rule rather than left out.

### The fixture

Twenty group members in a raid, standing in a **dungeon** (`visibility.world` ships false, so an
open-world fixture would hide the window and the whole refresh path would never run — refusal at the
source, again), a **locked** seven-column window so it draws live data rather than the preview grid,
and every column backed by a real session.

### The scenarios

| Scenario | What it drives | What is asserted |
|---|---|---|
| `refresh20x7` | one full coalesced pass — 7 session reads, a 20-source join per column, 140 cells | **exactly one `Provider.GetColumn` per enabled column**; exactly one `GetCombatSessionFromType` per column per refresh; at most one `IsDamageMeterAvailable` across the whole run; **zero** unit-API walks in steady state |
| `refresh20x7Restricted` | the same pass **mid-pull**, where `sourceGUID` is secret and `modules/Aggregator.lua` takes the identity build instead of the GUID join | **exactly one `Provider.GetColumn` per enabled column** — correlating a column must not re-enter the provider per row; **zero** unit-API walks; an absolute allocation ceiling |
| `throttleBurst` | 200 bus events, then 100 sub-interval ticks, then one tick that spends the throttle | **exactly one** refresh, reading exactly one pass worth of columns; zero refreshes before the interval elapses |
| `throttleIdle` | ticks with nothing dirty | zero refreshes, zero column reads |
| `drillOpenClose` | `DrillDown:Enter` / `BuildRows` / `Exit` | zero `GetColumn` calls — a breakdown reads `GetSourceDetail`, never a whole column — and the view is really closed afterwards |
| `refreshWhileDrilled` | a full refresh with a breakdown open | zero column reads; the grid is not being drawn behind the drill-down |
| `rosterRebuild` | one `ROSTER_CHANGED` plus one refresh | the cache really was invalidated (walks > 0) |
| `rosterBurst` | **ten** `ROSTER_CHANGED` plus one refresh, 300 times | the same walk count as a single message — `modules/Roster.lua` rebuilds **lazily**, on the next read, not eagerly in the handler. It ran a single iteration until 2026-10-31, and that one timer sample read anywhere from 1.2 to 17.9 ms on the same tree (issue #54) |
| `rosterCached` | refreshes with an unchanged roster | zero unit reads |
| `rosterPartial` | refreshes with one raid member's unit token unresolved, so the roster stays **partial** and is retried | more than zero unit reads (the map is still retried) and **no more than one rebuild's** — `Roster.BeginPass` arms one retry per aggregate pass. Measured 2026-10-07: 20 unit reads per refresh against `rosterRebuild`'s 21, 0.70 ms and 314375 bytes/iter; before the fix (retry on every lookup) the same scenario read **3200** units per refresh, 9.76 ms and 3041542 bytes/iter (MM-R-03) |
| `applyConfig` | a settings change re-applying config and re-laying every row | an absolute allocation ceiling (`APPLY_CONFIG_BYTES_CEILING`, 27100 against a measured 26194.5, three runs, 2026-10-31) |
| `probeOverheadOff` / `probeOverheadOn` | the same refresh with brackets dormant, then armed | the zero-overhead assertions below |
| `suspended` | a refresh with the provider suspended | **zero** meter API calls — suspend stops the reads at the source |
| `spellEventOff` / `spellEventOn` | `OnSpellSucceeded` with a spell that is **not** Feign Death — the early return nearly every cast in a raid takes — brackets dormant, then armed | the dormant arm allocates **exactly 0** bytes/iter; neither arm reaches the meter API |
| `rerank20` / `rerank20NoAnim` | the window made tall enough for all twenty rows, the sort column flipped end to end on every refresh (each tick's slides finished by hand, as the client would), with the row animations on and then off (issue #62) | **one slide per drawn row per pass**; **no** AnimationGroup created after the first passes; the animations allocate at most 64 bytes/iter over the off arm (measured: 0); exactly one `GetColumn` per column |
| `feignTraceAbsent` / `feignTraceOff` | a **Deaths-only** refresh with `core/Diagnostics_Feign.lua`'s `TraceFeign` removed, then present and disarmed | the disarmed trace is **never called** and allocates **nothing** measurable against the absent arm |

**A restricted pass costs about 21% more than an unrestricted one** — 360212.1 bytes against
297216.1 for the same 20×7 window, both re-measured 2026-12-08 over three runs (the gap was 36% on
2026-09-08 and narrowed at 6aa3d06, MKF-MM-03, which correlates only the sort column and the local
row mid-fight). A large part of that
gap is the harness rather than the addon: the mock simulates a secret value as a *table* with a
trapping metatable, so every secret field becomes an allocation the client does not make. The rest is
identity correlation itself: one key per source per non-sort column, the lookup maps per column, and
the cells they produce — cells that must carry `amountPerSecond` as well as the total, because the
shipped text layout renders the rate for a rate stat. That breakdown was measured by re-running the
scenario with pieces removed, not estimated, and `tests/perf.lua` carries it with the three component
sizes; the sizes still describe the shape of the gap, but they were taken against older totals and
their percentages of today's figure are not re-derived here.

**The regression guard worth knowing by name is `refresh20x7`'s column count.** One refresh used to
make *two* `GetColumn` calls per column: `modules/Window.lua` re-entered the provider for each
column's group total so the cells could divide by it, while `modules/Aggregator.lua` already held
both operands and had already divided (`cell.percent`). That doubled the addon's entire session-read
cost on its hot path, and it was invisible because nothing counted. Now something counts.

**`applyConfig` read 63874.5 bytes/iter at the 2026-10-31 pre-merge run, up from 46232.3, and nearly
all of that was the harness.** Bisecting the 106 commits since the 1.2.0 release run lands the rise on
the test and sim strips and the skin paint, the largest step being `44b21ad`, the Shell's edge ring
and inner rule. A line-attributed profile put 60.6K of the 63.9K in `tests/mock_frame.lua` recording
widget calls that the client's C setters make without touching Lua memory. The mock recycles its
`SetPoint` records now, and `PlaceTestStrip` no longer builds three tables a pass, so the scenario
reads 26194.5. The scenario's ms/iter stays near 0.45 against 0.26 at the release run: the extra
widget calls are real, each settings write pays them once, and no refresh pays them. Every other
scenario's bytes/iter held, apart from `refresh20x7`, which lost its one-time 21 bytes.

### The frame budgets (performance-§13)

[`tests/perf_budgets.lua`](../tests/perf_budgets.lua), run last by `tests/perf.lua`, holds one check
per window first open, repaint and transition through the kit's `tests/_kit/perf_budget.lua`. Each
prints one `budget:` line, and a breach is a failure of the run. The budgets are the owner's
(2026-12-19): a first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms. Offline, ms is
the largest iteration held to the budget times the kit's factor (2). The deterministic figures are
held to the file's `CEIL` table, which is the measured figure plus about 2%: bytes, client API calls,
frames created, AceGUI widgets, `Provider.GetColumn` reads, `Provider.GetRecap` reads, rows and
report lines.

The fixture is a 40-player raid with every stat on Current and Overall, three deaths per player (120
recaps) and twelve-spell breakdowns. The checks cover:

- **the meter window:** first build, repaint, drill-down in and out, a sort click, a segment pick,
  the fold, the lock toggle, a reskin, and the cell, name and deaths tooltips;
- **Insights:** first open, the first open's deferred sections, refresh (an unchanged model), rebuild
  (the refresh a meter edge books), a segment pick and a reopen;
- **Export:** first open (with the metric seed, counting window `applies`), reopen, the CSV build and
  the copy window;
- **the settings pages:** the Windows page (first open, every entry and each entry's tabs, the
  Columns block editor among them), the General page and its tabs, and Profiles;
- **the report verbs:** `/mm diagnostics`, `/mm window list` and `/mm list`;
- **the test and sim mode starts;**
- **the login build:** the login frame (`loginInit`) and the stepped build of the other windows
  (`loginWindowSteps`, steps exact).

The kit's AceConfigDialog draws nothing, so the Profiles check pins only this addon's own cost. Change
a ceiling only in a commit that says why.

### What the perf run of 2026-12-20 changed (PL-R-MultiMeters)

Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (01_AUDIT section 5, MultiMeters). Figures
are the 40-player fixture above, mock client:

| Fix | Where | Before | After |
|---|---|---|---|
| Insights model, segment and recap caches | `modules/Insights.lua` (`Insights.Model`, `Insights.Invalidate`) | a refresh read 8 columns and 120 recaps, 1.5 MB | an unchanged refresh reads nothing and draws nothing (384 bytes); a meter edge's rebuild reads the columns and no known recap |
| The deaths panel's page | `Insights.DEATH_BLOWS` (Charts `K.LIST_MAX`, 10) | 120 recaps a build | 10 |
| Redraw only on a new model | `modules/Insights_View.lua` `draw` | every refresh released and rebuilt every section | a refresh with the same model releases nothing |
| The first open split | `modules/Insights_View.lua` (THE FIRST OPEN IS SPLIT) | 170 frames, 4.2 MB in the open frame | 38 frames, 1.7 MB; the sections (134 frames) a frame later behind `W.LoadingState` |
| The login build stepped | `modules/WindowManager.lua` (THE LOGIN BUILD IS STEPPED) | every window in the login frame | the first window; the rest one a frame (largest step 1.9-2.6 ms) |
| Export open | `settings/Schema_Paths.lua` (`group`), `modules/Window_Lifecycle.lua` (`WINDOWLESS_GROUPS`) | the metric seed re-applied every window (api 513) | no window re-applies (api 97) |

The invalidation the caches rest on is named beside them: `Insights.Invalidate` runs from
core/MultiMeters.lua's meter, restriction and combat handlers (open or not) and from the view's bus
refresh; a meter reset and a profile swap wipe it with the other `State` caches; test mode, a
simulation and the addon-wide Merge pets setting (`data.mergePets`, which every read bakes in and whose
write fires no meter event) are part of every key.

**Recorded, not done:**
- **The first open's deferred sections frame may go over 16 ms in the client.** The split moved 134 of
  the about 170 frames (about 2.5 MB) into the frame after the open; offline that frame is 9.7 ms,
  inside the 16 ms budget times the factor, but performance-§13 puts the mock's understatement at 2 to
  30 times. INSIGHTS-14's `[TIMING] Insights sections (first)` line is the measurement; if it shows
  `(over the 16 ms budget)`, the next step is to build the four sections a frame each.

- **No `W.VirtualList` in Insights.** The deaths and avoidable-spell panels are LibKa0s-Charts list
  panels, which draw a fixed first page (`K.LIST_MAX`, 10 rows) and no more, so they are already
  visible-rows-first; the model now resolves only that page. A scrolled list of every death would be a
  new feature, not a fix.
- **A login step is one window.** A window build (about 130 frames, 4-6 ms offline) is one unit, so the
  stepped build cannot split it further; offline its largest step is 1.9-2.6 ms against the 5 ms step
  budget. The first window still builds in the login frame (`OnEnable`): it is on screen at login.
- **`insightsRebuild` is still about 1.45 MB.** The re-read itself (`Aggregator.Build` over the eight
  stats) is the remaining cost; it runs only after a meter edge, once a burst (MM-REV).

### What the LibKa0s v1.138.0 run changed (IR-R-MultiMeters)

Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`.

- **`/mm diagnostics` fills a step a frame** (LibKa0s#154, DebugLogDiagnostics 19). The console was
  already built with `stepReports = true`, so every `D:Report` past 100 lines stepped, but the
  library's `RunDiagnostics` wrote its whole report (about 225 lines, 7.5-8.2 ms offline) in the verb's
  frame, which this page recorded as a limitation. It now writes the begin marker in the verb's frame
  and the rest at most 50 lines and 5 ms a step; chat reads "Diagnostics: N lines written, M to come"
  while lines are still to come. Nothing in this addon changed: the opt-in was already there.
  `tests/perf_budgets.lua` drains the stepped report after `reportDiagnostics`, outside any
  measurement.
- **Icon art through the library's crop** (skinning-§11). `CropIcon` guards a value with
  `issecretvalue` before it crops, so `drillEnter` and `testModeStart` count about one client call more
  an icon (api ceilings 28 -> 38 and 341 -> 349, reasons on the rows). Under a frame's noise in time.
- **The CSV through `LibKa0s-Export-1.0`'s `Serialize`** (LibKa0s#159). The job object, the column
  closures and the per-cell `CanAccess` add about 42 KB and 100 client calls to `exportCsv` and
  `exportCopyFirstOpen` over the same 40 rows (still one frame of about 5 ms). No stepped build: 40
  rows is far under the library's 1000-row step.
- **The Columns editor on the pooled reorder list** (LibKa0s#161). The first visit builds the list's
  rows (frames 23 -> 31 on `windowsEntry_columns`); every later visit and every repaint builds none and
  binds one row a column, held exact by the new `columnsRepaint` check (`built` 0, `binds` 7). The
  page releases one AceGUI SimpleGroup where it released ten and a Heading, so the next entry measured,
  `windowsEntry_visibility`, makes the SimpleGroups it used to take warm from AceGUI's pool (bytes
  507166 -> 736542, an ordering artifact, unchanged with no list drawn at all).

### Large data and the login, world-entry and regen frames (performance-§14)

- **Large data: none.** No LoadOnDemand dependency, no ForeverDB, no embedded data table (the largest
  Lua file is `locales/enUS.lua`, 96 KB), and no SavedVariables walk that grows with play. So the
  diagnostics report has no load line to print, and `DEPENDENCIES.md` says `Large data: none`.
- **No login timer walks the SavedVariables.** The migrations run once in `OnInitialize`; the only
  login timer is the first-run skin picker's, two seconds after a login or reload.
- **Nothing unasked in those frames.** The login frame builds the first meter window only (the rest are
  stepped); the world-entry frame books the picker two seconds out; the regen frame fans out one
  message, and a picker combat held shows a frame later (`C_Timer.NewTimer(0)`, which the stand-down cancels). The LibSharedMedia font
  preload and the skin picker's warm run in LibKa0s-Stepper's idle slot (`fontPreload = "idle"`,
  `skinPickerWarm = "idle"`, settings/OptionsSetup.lua).
- **The static check** runs as `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }` in
  `tests/run.lua`; this addon calls no `LoadAddOn` of any kind.

### The [TIMING] lines (performance-§13, measured in game)

`NS.OpenTimer(label, kind)` (core/DebugLogSetup.lua, over the console's `OpenTimer`) brackets each open
and heavy transition. With `/mm debug` on, each writes one `[TIMING]` line with its parts, the heap move,
`(first)` on its first use in the session and `(over the N ms budget)` past it; the counts are kept with
logging off too, and `/mm diagnostics` lists them in its `timing` section. `D:WatchLongFrames(true)`
names any frame past 100 ms while logging is on.

| Label | Kind | Parts | Where |
|---|---|---|---|
| `Insights` | open | frame, model and draw | `modules/Insights_View.lua` `View.Open` |
| `Insights sections` | transition | | the first open's deferred frame |
| `Insights pick` | transition | | `View.Pick` |
| `Export` | open | seed, window | `modules/Export.lua` `Export.Open` (the window is LibKa0s-Export-1.0's) |
| `Window build` | open | | `modules/WindowManager.lua`: each login step, a pending window built on demand, `/mm window new` |

Smoke rows INSIGHTS-14, INSIGHTS-15, WIN-68, EXPORT-61, DIAG-52, DIAG-53 and SKIN-59 name the lines to read.

### The disarmed feign trace

The same rule the probe pair is held to, applied to the other piece of instrumentation on the hot
path. `Diagnostics.TraceFeign` returns on its first line when nothing is armed — but Lua evaluates a
call's arguments before the call, so the `judge` site in `modules/Aggregator.lua` built a fields table
and its nested order list **per Deaths source per refresh** whether or not anybody was recording. That
is what `Diagnostics.feignArmed` exists for: the call sites read the flag, so the tables are never
built. `Diagnostics.IsFeignTraceArmed()` is the accessor over the same field, for everything that is
not on the refresh path.

It is measured as a **difference**, not an absolute. One refresh's absolute figure is dominated by the
harness (see the caveat below) and would drown two small tables per source. The baseline arm removes
`TraceFeign` from the namespace — the addon's own documented degradation path, since both readers
resolve `NS.Diagnostics` at call time precisely so `core/Diagnostics_Feign.lua`, which is where the
ring, the armed flag and the trace itself now live, may be absent — so the delta between the
arms is the trace and nothing else. Deaths alone, because `scanColumn` takes the feign path on
`stat.isCount` and Deaths is the one counted stat a shipped window carries.

Two assertions, and the load-bearing one is the integer: a disarmed trace must not be **called**,
because the call is where the tables are built. The byte comparison carries a 16-byte-per-iteration
tolerance rather than demanding equality, because two measurements of an identical path in this
harness land within a byte of each other. On the run that closed this, both arms measured 71224.1
bytes/iter exactly, against 77944.1 and 71224.1 before the fix.

Re-measured 2026-09-24 with `tests/perf.lua`: `feignTraceAbsent` and `feignTraceOff` both 71544.1
bytes/iter; the arms are still equal. Re-measured 2026-10-31: both 65344.1, still equal. The figures
above are the closing run's and stay as recorded.

### The zero-overhead pair

`performance-§9` requires this scenario by name, and it carries four assertions:

- the dormant arm stays under an **absolute byte ceiling** (`PROBE_OFF_BYTES_CEILING`, currently
  314000, against a measured 303415.8 for a 20×7 pass — three runs, 2026-09-08, 3.5% of headroom).
  The relation alone is not enough: if a regression adds allocation to `Refresh` itself, both arms
  rise together and `off <= on` still holds. **A rise in that figure IS the finding** — raise the
  ceiling only with a recorded reason. It is re-derived downward too, and for the same reason: the
  ceiling this replaced had drifted to 10.7% of headroom, and the disarmed feign trace's 6720
  bytes/iter walked in underneath it while the suite exited 0. A ceiling three times looser than it
  reads is not guarding anything. `tests/perf.lua` carries the run-by-run derivation for both this
  and `RESTRICTED_BYTES_CEILING` (372800 against 360212.1). Re-measured 2026-10-31, three runs: the
  dormant arm 297216.1 and the restricted pass 406173.3. Re-measured 2026-12-08 (MM-5), three runs:
  the dormant arm 297216.1 and the restricted pass 360212.1, so the restricted ceiling, then 427000
  and 18.5% loose, was re-derived downward to 372800 (+3.5%).
- the dormant arm allocates no more than the armed one, which is what the gating idiom buys.
- the probe changes neither how many meter API calls nor how many columns a pass costs.
- the dormant arm reproduces the plain `refresh20x7` figure, proving the two are the same path.

**Read that absolute figure with one caveat.** Most of it is the *harness*, not the addon:
`tests/wow_mock.lua` materializes a fresh session table on every `C_DamageMeter` read — that is what
lets the same fixture arrive plain or secret — so seven columns times twenty sources is a deep copy
per pass that the client never makes. The ceiling still does its job (it catches a rise in what one
refresh allocates) and the ratio between the two arms is unaffected, because both arms pay the
identical harness cost.

Exit code is non-zero on an assertion failure, so this is CI-usable even though nothing gates on it
today.

## 2. In-game — `/mm perf`

```
/mm perf                       # usage
/mm perf start [label]         # begin a run; zeroes the counters, stamps who and where you are
/mm perf measure a             # arm Experiment A — addon ACTIVE; records only while combat is up
/mm perf measure b             # arm Experiment B — same, with the addon SUSPENDED first
/mm perf finish                # end the run, save it to MultiMetersPerfDB, lift any suspend
/mm perf report                # totals for the run
/mm perf dump                  # the raw record, one line of JSON, ready to paste
/mm perf cancel                # abandon the run; nothing is saved
/mm perf show | hide | toggle  # the clickable step panel
```

`/multimeters` is the long form and works identically. The step panel runs the identical code path
as the typed verbs — the library returns lines, `settings/Slash.lua` prints them through the tagged
printer — so clicking and typing cannot diverge.

`perf` is a **reserved verb across the collection** and is registered by the addon, in
`NS.COMMANDS`, never by the library behind the verb table's back. A verb registered elsewhere is a
verb the help index, the settings landing page and the README all miss.

### The A/B protocol

1. Pick a **repeatable** fight — a training dummy with a fixed rotation, not a raid pull. The two
   arms must be the same work, not the same clock.
2. Hold everything else fixed: same zone, same group state, same addons loaded and in the same order.
   Suspend holds shared-frame ownership fixed; you hold the rest. Hold the **window layout** fixed
   too — this addon's cost scales with open windows and columns per window, so an arm with a second
   window open is not the same measurement.
3. `/mm perf start <label>`, then `measure a`, fight; then `measure b`, fight the same fight. Each
   arm records only while combat is up.
4. `/mm perf finish`, then `report` and `dump`. `/reload` to flush `MultiMetersPerfDB` to disk.
5. Press **Copy** on the debug-log window and commit the run as a bundle under
   [`perf-analysis/`](perf-analysis/) if it is worth keeping. One paste carries the report, the dump
   and the run's lifecycle lines — all three of the bundle's artifacts.

Caveat before you read a delta: `fps.deltaMsPerFrame` has a resolution floor. Treat anything below
roughly 0.5 ms/frame as **unresolved** rather than as zero, and read the bucket figures instead —
those measure the addon directly and are unaffected by arm mismatch or frame pacing. A client with a
frame limiter pinned produces an unusable delta and the record cannot tell you so; judge that from
the arms (two arms at the same frame time, or at a round one like 8.33 ms).

## 3. Where the numbers go

- **In-game captures worth keeping** → [`perf-analysis/`](perf-analysis/), standing and cumulative,
  so captures compare across addon versions. One frozen bundle per capture at
  `docs/perf-analysis/<YYYYMMDD-HHMMSS>/`, holding exactly three artifacts: `report.md`,
  `dump.json` and `ANALYSIS.md`. That directory's README documents the naming, the artifacts, the
  schema and how a capture is taken.
- **Offline runs** → the bundle for the run that produced them, under
  [`automated-tests/`](automated-tests/). They are reproducible from the repo, so they need no
  standing store.
- **An interpretation without its record is an assertion.** If a decision is taken off a capture, the
  capture gets committed and the decision cites its bundle. The first in-game capture is
  `docs/perf-analysis/20260909-014604/`; no decision in `core/PerfSetup.lua` quotes a figure out of
  it yet, so the bucket list there is still reasoned from the addon's structure, and it says so.

## 4. Complexity

Cyclomatic complexity is measured by the same vendored runner, as its `complexity` suite:

```sh
bash tests/_kit/run-automated-tests.sh --suite complexity
```

Recorded and compared, **never thresholded into a build failure** — though the **release** does gate
on zero functions above CCN 15. Both checkpoints are stated in full in
[testing.md](testing.md#automated-test-records--the-consolidated-run).
