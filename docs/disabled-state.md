# The disabled state

> Ka0s Multi Meters. Part of the doc set mapped in
> [ARCHITECTURE.md](ARCHITECTURE.md#documentation-map). The hub's summary is
> [Disabled — total, and the slash surface is not](ARCHITECTURE.md#disabled--total-and-the-slash-surface-is-not);
> the slash gate itself is in [slash-dispatch.md](slash-dispatch.md#disabled--total-and-the-slash-surface-is-not).

## The disabled state is total

`slash-commands-§7`. **Disabled means the addon is not running.** Not hidden, not quiet, not
skipping a repaint — not running. Unticking *Enable Multi Meters* gets the same outcome as unticking
the addon in Blizzard's own AddOns list, minus the `/reload`.

**This replaced a draw gate.** Through v1.0.0 the stored `enabled` key was one rung of
`NS.ShouldShow`'s ladder: the windows went away and all twenty-two game-event registrations, every
module's bus subscription and every window's OnUpdate stayed exactly where they were. The client went
on walking this addon's registration list on every `UNIT_SPELLCAST_SUCCEEDED` in a raid for an addon
the player had switched off — it had not stopped watching, it had stopped reacting (anti-pattern
\#85).

**One latch, two named holds.** `core/LifecycleSetup.lua` owns one `LibKa0s-Lifecycle-1.0` instance.
`disabled` is taken from the stored `enabled` path and is persisted; `perf` is taken by
`LibKa0s-Perf-1.0` for a capture's second arm and is session-only. The addon is stood down whenever
at least one hold is taken and stood up only when the last is released — so releasing `perf` on a run
that finished after the player disabled the addon mid-capture does **not** bring it back. There is no
`StandUp()` to call: the only route out is releasing the hold that put it down.

**It is not a second teardown path.** The perf arm's `suspend` / `resume` are gone from
`core/PerfSetup.lua`; their bodies ARE the latch's `standDown` / `standUp`, which the disable arm
reaches too. Two mechanisms that both mean *be inert* drift on the first module added after the
second was written.

| On the way down (`standDown`) | What it reaches |
|---|---|
| `NS.Sim:Stop("standDown")` | **first**, a running simulation (`/mm sim`, MultiMeters#60, host contract H6), while every module its resync reaches is still up |
| `NS.Sim:HidePanel()` | the simulator's window when it is open with nothing running, which `Stop` leaves up (MM-A-50) |
| `NS.HideSkinPicker()` | the first-run skin picker, taken down **without** marking it seen (its pending preview put back, a combat-held start dropped, its one-frame `C_Timer.NewTimer` canceled), so it comes back on the next login the addon stands up for |
| `NS.CancelSkinNoticeRetry()` | the one-time skin notice's combat retry, on the handle LibKa0s `O.SkinNoticeArm` builds (v1.129.0), canceled so it never wakes; a retry that fires while stood down does nothing anyway, so it cannot write `db.global.skinNotice` from a disabled addon |
| `NS.DebugLog:CancelReport()` | a long report still filling the console a step a frame, which stops there |
| `NS:UnregisterAllEvents()` | all twenty-two game events — `core/MultiMeters.lua` is the only file that owns one |
| `NS:CancelAllTimers()` + `NS.ResetStatePending()` | the player-state settle pass, and the flag that would otherwise never re-book one |
| every AceAddon child's `UnregisterAllMessages()` | each module is its own AceEvent target, so the addon object's own call reaches none of them |
| `NS.BusStandDown()` | every event and message registration on every bus target `NS.NewBusTarget` has made — windows, `Format`, `Targets`, the export modal, the Insights window, the Profiles page — through `LibKa0s-Bus-1.0`'s record, which keeps what it took down |
| `WindowManager:Suspend()` | every window's OnUpdate, then one visibility pass so what is on screen acts on the decision now |
| `Provider:Suspend()` | stops the addon ASKING the meter for anything |
| `Export.CancelSend()` | a staggered chat dump already queued — each line's `C_Timer.NewTimer` handle is canceled (and the generation bumped), so nothing of it is left to wake |
| `Export.Hide()` | the export window and its copy window, closed, and a CSV build under way canceled (MM-A-50). It builds neither when no export was opened. Nothing reopens them at the stand-up |
| `NS.InsightsView.Hide()` | the Insights window (issue #61), closed, its model dropped and a section draw booked for the next frame canceled; `View.Open` refuses while stood down, so nothing reopens it until the stand-up |

Hiding is enforced **at the source**: `NS.ShouldShow` reads the latch as step 0, above everything,
so nothing — a combat transition, a target swap, a settings write — can re-show a window behind the
switch's back. A frame hidden imperatively comes back. The windows the ladder does not decide (the
skin picker, the simulator's, the export's two and Insights) are closed by the rows above, and every
way to open one refuses, or is off screen, until the stand-up. `standUp` rebuilds from **current state**,
never from a snapshot: a window created or a column toggled while the addon was off comes back as it
is now. Test mode survives a stand-down, but a stand-up during a fight ends it before the windows come
back (`WindowManager:EndTestModeIfFighting`), because the combat start went unheard (MM-A-53).

The paths that show a window **without** asking the ladder ask the latch themselves, through
`NS.IsStoodDown()`, which covers the `disabled` and `perf` holds both. `WindowProto:Show` (the
manual Test mode turn-off and `/mm toggle`) returns `false` and shows nothing while stood down.
`WindowManager:Toggle` refuses first, with the line for the hold that is taken
([Which refusal, by hold](#which-refusal-by-hold)). `Window.New` arms no OnUpdate while stood down, and
`WindowManager:Resume` arms every instance at stand-up, including one created while the addon was
off.

`standUp` brings the bus up **first**, before `NS:OnEnable`, and the order matters. While the bus is
down, `LibKa0s-Bus-1.0` records a registration on a bus target without making it, so a disabled
addon registers nothing even when a receiver subscribes. `NS.BusStandUp()` then replays the record
as it stands. Any later step registers straight onto a live bus and publishes to receivers that are
already listening. On an install with no LibKa0s, the stub hands out untracked targets, so this one
row does nothing there ([Known limitations](./ARCHITECTURE.md#known-limitations)).

**What survives, because it is SETUP and not a feature:** the chat command registration, the
dispatcher and `NS.COMMANDS`; the settings-category registration and the panel body; the AceDB
handle, the single write seam and AceDB's `OnProfileChanged` / `OnProfileCopied` / `OnProfileReset`
callbacks — a profile switch can flip `enabled` with nothing else touched, so `core/Database.lua`
re-evaluates the latch on all three; and the launcher's registration.

**No secure or attribute work is pended,** because this addon does none — no state driver, no
attribute driver, no secure-attribute rewrite. `slash-commands-§7` permits a disabled addon to keep
`PLAYER_REGEN_ENABLED` registered for exactly that pending completion; this addon has nothing to
complete, so it keeps **nothing** and the registration set goes to empty.

`tests/test_disabled.lua` is the conformance suite, and every assertion in it is on the registration
set, the timer set, the shown set, the SavedVariables writes and the printed lines — never on a
handler's return value, because an early return is what a draw gate does.

## The slash surface while disabled — unchanged

`slash-commands-§7`'s own ruling, and it is the half that does **not** change. **Every reserved verb
answers normally** with the addon off: `help`, `config`, `version`, `enable`, `disable`, `debug`,
`diagnostics`, `perf`, `get`, `set`, `list`, `reset`, `resetall` — plus this addon's `profile` and `probe` — and the bare `/mm` opens the settings panel,
which is the case that settled it. A player must be able to read and repair settings and reach the
panel with the addon off, which is exactly when they are most likely to need to, and `enable` above
all or the pair is one-way. The diagnostics report is live under both its forms, `/mm diagnostics`
and `/mm debug diagnostics`, and `tests/test_disabled.lua` pins that each one reaches
`RunDiagnostics` exactly once with the addon off.

**Only the nine feature verbs refuse** — the reserved `skin` (the skin picker, LibKa0s v1.82.0) and
this addon's own `lock`, `test`, `toggle`, `window`, `reset-positions`, `export`, `insights`, `sim` — on exactly one line, in the collection's one wording, naming
`/mm enable`. That is `slash-commands-§2`'s SHOULD and this addon takes it. `lock` is on that list
under `slash-commands-§8`'s own ruling (unlocking a frame that is not drawn is not a coherent
request), which says nothing about what `lock` *means* here — that is this addon's ratified deviation
and is untouched.

**The gate is the library's, not this file's.** `settings/Slash.lua` passes `isEnabled` and
`brandName` on the descriptor, and a `liveVerbs` **built from the library's own `LIVE_VERBS`** (the
standard's thirteen reserved verbs) **plus `profile` and `probe`** and nothing else. Reading the
reserved set from the library rather than copying it means it can never be narrowed here. `profile` is
on it because a profile switch can flip `enabled`, so it is one of the ways back to an enabled addon;
`probe` because it is a diagnostic whose `debug` aliases are already live (`slash-commands-§2`). The hand-rolled
`ALWAYS_LIVE` wrap this addon carried, and its own spelling of the refusal line, are both gone — the
line is `cli:DisabledLine()`, built from the format string every addon in the collection shares.
`isEnabled` is asked at dispatch time and never cached, so the command after `/mm enable` works.

### Which refusal, by hold

`slash-commands-§7`. A perf capture's suspended arm stands the addon down with `enabled` still on, so
`/mm enable` would be false advice there. The two holds therefore refuse in different words, and the
same nine feature verbs are refused under either:

| Hold taken | The one line |
|---|---|
| `disabled`, or both | *Ka0s Multi Meters is disabled — enable it with /mm enable* |
| `perf` alone | *Not available during a performance capture.* |

The dispatcher picks the line itself, from `isEnabled` and `isPerfHeld` (`NS.IsPerfHeld()`). Every
refusal site past it asks **one helper**, `NS.StandDownRefusal()` (`core/LifecycleSetup.lua`), which
answers the library's line or nil: the launcher menu's feature entries, the key binding, the *Sim
mode* checkbox, `WindowManager:Toggle`, `InsightsView.Open` and the simulator's start. No site has
words of its own. The live verbs, `perf` above all, answer under both holds.

**The launcher.** The button stays on the minimap and the broker row stays in the display —
`minimap.hide` is a per-installation display preference and says nothing about whether the addon is
running. Since LibKa0s-Launcher minor 4 (`launcher-§2`, standard v2.67.0) its buttons need no
refusal of their own. **Left-click opens the settings panel, in either state**: the panel is setup,
and it is where a disabled addon is turned back on. **Right-click opens the options menu**, and
while the addon is disabled the library grays *Locked*, *Test mode*, *Sim mode*, *Show window* and *Open skin selector* with *(enable
the addon first)*; a grayed entry calls nothing and writes nothing. *Enabled* stays live, and it
runs `/mm enable`, so the menu can turn the addon back on. **The hover still answers**: the library's
status tooltip reads *Enabled: No* and the same two fixed hints.

The menu's `isEnabled` asks `NS.IsDisabled()`, **not** `NS.IsStoodDown()`: the *Enabled* box is the
`enabled` setting, the store its toggle writes, and a perf capture must not untick it. During a
capture's suspended arm the feature entries stay live, and a click on any of them prints *Not
available during a performance capture.* and does nothing. Through Launcher minor 3 the left click was refused by the library
while stood down, reading `disabledLine` (`NS.Slash:DisabledLine()`); minor 4 retired that refusal,
and the descriptor no longer passes `disabledLine`.

**The key binding** (`launcher-§6`). *Show window*'s key, *Toggle meter windows* under Options →
Keybindings → Ka0s Multi Meters, is a feature surface too, and a key cannot be grayed the way the menu entry is. Its button's
OnClick is the descriptor's `toggleWindow` function (`core/LauncherSetup.lua`), which runs the verb's
handler directly and so would skip the dispatcher's gate; it therefore asks the helper above itself
and refuses **exactly as `/mm toggle` does**: one line, no write and no window. Under the perf hold
alone that line is the capture's, never the disabled one. `tests/test_disabled.lua` step 8 (*Disabled 8c*) drives both halves.

