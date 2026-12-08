# Architecture

Orient-yourself map for **Ka0s Multi Meters**. A single-frame, multi-column group meter for Retail
(Midnight, 12.x): one row per group member, one column per statistic, each cell a `StatusBar` with a
`FontString` on it. Every number is read from Blizzard's built-in damage meter through
`C_DamageMeter`; the addon never parses the combat log.

**Retail only by the owner's decision** (2026-11-23, clients-§7). On WoW Forever the built-in meter
hides each player's specialization as well as their identity in combat, so players can be matched
only by class and a number in the middle of a fight cannot be tied to the player it belongs to. The
owner chose not to ship the addon there rather than show a grid that cannot be trusted. The TOC
carries one interface number plus `## AllowLoadGameType: standard` and
`## ExcludeLoadGameType: camelot` (toc-file-§3), so the Forever client never lists it; every feature
serves Retail, and no file reads the client (`tests/test_clients.lua`).

This file is the hub. Topic detail lives in `docs/` and is linked from each section — a section here
that outgrows a screen belongs in its topic doc with a summary and a link left behind.

## Overview


Seventy-five non-vendored source files: 1 locale, 23 `core/`, 1 `defaults/`, 32 `modules/`, 18 `settings/`.

The addon is built on the **private namespace** WoW hands each file. `core/MultiMeters.lua` calls
`AceAddon-3.0:NewAddon(NS, addonName, …)`, which promotes that table in place — so **`NS` *is* the
addon object**. There is no `_G.MultiMeters` and no rebind. `NS.addon` is published for callers that
want to name "the AceAddon object" without assuming the promotion.

Three things define the shape of everything else:

- **The data source is Blizzard's.** `C_DamageMeter` accumulates the numbers; this addon reads,
  joins, orders and draws them. `modules/Provider.lua` is the only caller, through `core/Compat.lua`'s
  guarded shims — so an 11.x client, or a PTR build missing one function, degrades to a window
  rendering Blizzard's own failure reason rather than erroring at load.
- **Those numbers are secret in combat.** See [Taint notes](#taint-notes). This is the defining
  constraint and it is why the aggregator has two builds rather than one, why the formatter exists,
  and why there is no column drag editor.
- **A window is an instance, not a singleton.** There are no global display settings: `frame`,
  `header`, `rows`, `bars`, `text`, `icons`, `tooltip`, `visibility`, `columns` and `data` all live
  inside one window's own config. That is what makes multi-window and copy-settings-from cheap — a
  copy is a deep table copy, optionally filtered to one group — and it is why the profile itself is
  nearly empty: an array of windows, an id counter, two addon-wide toggles, and the `export` group,
  which remembers an **action** the player takes rather than how any one window looks.


The stat catalog, the eight statistics and the one this addon reads without cataloging, what a
window owns, and the two features that are structurally impossible rather than merely unbuilt are
all in **[scope.md](scope.md)**. Which LibKa0s majors are consumed, which seam file reaches each and
what each degrades to are in [module-map.md](module-map.md#libka0s-seams).

## Module map

Every file, what it owns, what it publishes, what it consumes, plus TOC
load order and the AceAddon lifecycle: **[module-map.md](module-map.md)**. The shape at a glance:

| Layer | Files | Responsibility |
|---|---|---|
| `locales/` | `enUS.lua` | `NS.L`, with the key-is-the-string fallback. Loads first. |
| `core/` boundary | `Compat.lua` | 47 entry points on `NS.Compat`: 39 shims of its own (`documentation-§3`'s count), including the twelve world reads the simulator answers, the eight `C_DamageMeter` reads and the chat export's `ChatSender`, plus eight bound to `LibKa0s-Compat-1.0` (the spell and spec readers and the four identity readers), which answer the absent table's value without it. No logic. |
| `core/` boundary | `EnvSetup.lua` | The `LibKa0s-Env-1.0` seam: `NS.Meta` / `NS.Version`, the TOC-manifest reader `Compat.lua` used to own. |
| `core/` values | `Constants.lua`, `Namespace.lua`, `State.lua` | The stat catalog, the bus catalog, identity, session-only flags and the shared cache. |
| `core/` the rule | `Secrets.lua` | **The only file that inspects a meter value.** Its guards `IsSecret` / `CanAccess` / `IsSafeKey` are `LibKa0s-Compat-1.0`'s, with a guard arm that re-implements each body when the library is absent. |
| `core/` seams | `MediaSetup`, `CoreSetup`, `SkinSetup`, `LifecycleSetup`, `PerfSetup`, `DebugLogSetup`, `PoolSetup`, `LauncherSetup` | LibKa0s wiring, the art and font seam, the skin seam ([Skins](#skins)), and the window row pool. `LifecycleSetup` is the ONE latch and the ONE teardown — `disabled` and `perf` are two holds on it — and it loads **before** `PerfSetup`, which raises without a `lifecycle`. The `LSM30_Border` fixup that used to make a seventh file here is gone: every media row is the library's `Ka0sMedia_*` picker (`OptionsMedia.lua`), so there is no third-party widget left to fix. `LauncherSetup` hands `LibKa0s-Launcher-1.0` the descriptor for the one LDB object. The library owns the clicks and draws the status tooltip and, since Launcher minor 4 (`launcher-§2`, v2.67.0), the options menu: left-click opens the settings panel, right-click opens the menu (Enabled · Locked · Test mode · Sim mode · Show window, then Open settings and Open skin selector, Launcher minor 7). The descriptor only answers: `version`, four accessor-and-toggle pairs whose toggles are the `enable`/`disable`, `lock`, `test` and `toggle` verbs' own `NS.COMMANDS` handlers, the sim pair `NS.IsSimMode` / `NS.ToggleSim` the Master controls Sim mode box shares, and `openSkinPicker`. No host tooltip lines. `LauncherSetup` also owns the Show window key binding (`launcher-§6`): the plain, hidden `MultiMetersToggleWindows` button the root `Bindings.xml` clicks, whose OnClick is the descriptor's `toggleWindow` function and refuses exactly as `/mm toggle` does. Every `<Binding>` is in the category `BINDING_HEADER_MULTIMETERS` (the brand, so the client's Keybindings page gives the addon a section of its own) with no `header`. `LauncherSetup` declares `NS.BINDINGS`, the one bindings table in `Bindings.xml` order, which the General page's Keybindings tab (`options-ui-§20`, `O.KeybindingsTab`) draws. It is built before the library-absent fork, so a degraded install still answers the key. |
| `core/` runtime | `MultiMeters.lua`, `Database.lua`, `Database_Migrations.lua` | The single game-event listener and the show ladder; AceDB and migrations. |
| `core/` diagnostics | `Diagnostics.lua` + `Diagnostics_Runtime`, `Diagnostics_DeathRecap`, `_Identity`, `_Feign` | `/mm diagnostics`, its addon-state sections (`_Runtime`), and the three per-issue probes hung off it. Each probe is self-contained so it can be deleted with the issue it answers. |
| `defaults/` | `Profile.lua` | The window template. The only place a profile default is hardcoded. |
| `modules/` data | `Provider`, `Roster`, `Feign`, `Aggregator` (+ `_Identity`, `_Preview`, `_Order`), `Format` | Read → join → order → render as text. `Feign` is the one source row the addon deliberately discards; `Aggregator_Identity` is the grid drawn while the GUID is secret; `Aggregator_Preview` is test mode's invented meter, whose first five people are LibKa0s-Sim-1.0's shared sample characters (`Sample("retail")`, LibKa0s#87; a copy without the library) and whose other five follow the same `Sample`/`Mock` naming convention (preview-mode); `Aggregator_Order` holds the orderings and the row cap. |
| `modules/` display | `WindowManager`, `Window` (+ `_Frame`, `_Render`, `_Lifecycle`, `_Header`, `_Placement`), `HeaderControls`, `Row` (+ `_Border`, `_Cells`, `_NameCell`), `Targets`, `Tooltip` (+ `_Lines`, `_Builders`), `DrillDown`, `Visibility` | The registry, one window (with its test-mode strip, `LibKa0s-Widgets-1.0`'s `TestStrip` under the title, placed by `Window_Header`'s narrow `ApplyTestStrip` on the toggle; the red TEST MODE title word is written only while the strip is not shown — a minimized window, or a load without the Widgets library — and never while a simulation runs; and its simulation strip, the same `TestStrip` in its `kind = "sim"` flavor, in the same slot and on the same narrow path on `SIM_CHANGED`, shown while a `/mm sim` session runs, with no title word at all), one row, the enemy cross-reference, the two hover surfaces, the breakdown and the context predicate. The launcher left this block when it was adopted from `LibKa0s-Launcher-1.0`: it is `core/LauncherSetup.lua` now, a seam like the other six rather than a module of its own. |
| `modules/` simulator | `Sim`, `SimWorld`, `SimDrivers`, `SimScenario` | `/mm sim`'s session host (`modules/Sim.lua`: `NS.Sim` on LibKa0s-Sim-1.0, the refusals, the real-event classifier, the session-only stores and the stop's resync) and its invented world (MultiMeters#60): the real player plus seeded mates, zones, segments, deaths and recaps, and the providers `core/SimSetup.lua`'s seam answers from while a session runs. Plain invented numbers; it never reads a client meter value. The drivers edit that world and fire the client's events through `NS.Sim:Fire`, in the client's order; a fight's ticks are booked on the session's timer. The four #60 scenarios (`dungeon`, `raid`, `wipe`, `zone`) are timelines of labeled, tipped steps that `NS.SimHost.Play` plays through the drivers; `tests/test_sim_e2e.lua` runs each one stepped and auto-run through the real engine. |
| `modules/` output | `Export`, `Export_Modal` | The segment a window is pointed at, as CSV or as ranked chat lines — the pure half and the dialog that drives it. Calls no meter API: it asks the aggregator, exactly as a window does. |
| `settings/` | `Schema_Vocab` → `Schema_Compose` → `Schema` → `Schema_General` → `Schema_Skin` → `Schema_Paths`, `Slash`, `OptionsSetup`, `ColumnBlocks` + 3 pages and 6 Windows-page entries | One schema drives the panel, the CLI and the defaults reset: what the array is composed from, the array, the seven skin rows appended to it, and the path and write seams. `ColumnBlocks` is the Columns entry's row, drawn into `LibKa0s-Widgets-1.0`'s `ReorderList`. |

Thirteen of those files were created on 2026-09-09 and **none of them is a new module.** They are
`layout-§1` peels of the seven source files that stood over the 1500-line cap, each cut along a seam
its own header had already named, and each hanging its functions on the **same** prototype or module
table its parent builds. That is why so many of the new TOC lines are load-bearing: the parent
publishes what used to be a file-local and the child resolves it at *file scope*, so a peel that
loaded first would capture nil and stay nil for the session, silently. The per-file reasons are in
[module-map.md](module-map.md#load-order); `MultiMeters.toc` states each at its own line.

The path a number takes through those layers — the throttle, the GUID join, pet folding, the sort
identity build, the formatter and the widget setters — is **[data-flow.md](data-flow.md)**. Read it before
touching the data path.

## Settings schema

`NS.Schema` in `settings/Schema.lua` is the single source of truth: **205 rows across 8 page keys**
(windows 1, frame 30, header 36, bars 35, tooltip 38, visibility 17, columns 13, general 32; the eight
skin rows are appended by `settings/Schema_Skin.lua`), each one
wiring automatically into its panel widget — one tab per distinct `group`, via
`LibKa0s-Options-1.0`'s `RenderTabbedSchema` — its `/mm get|set|list|reset` coverage, and the
per-page and global defaults reset. A ninth registered page, Profiles, hosts no schema rows at all.
Adding a setting is one row and never a parallel mutator; adding a tab is a `group` no existing row
on that page uses, and nothing else.

**Roughly a third of those rows are COMPOSED rather than written out.** `options-ui-§15`, `§16` and
`§17` fix the master-controls set and the font, border and bar blocks across the whole collection,
and `LibKa0s-Options-1.0`'s composers emit each from one declaration — a hand-written copy is
anti-pattern #73. What comes out is an array of ordinary rows, so nothing downstream changed. See
[settings-panel.md](settings-panel.md#the-composed-blocks) for which block is used where, and the
[deviation register](#documented-deviations) for what a load without LibKa0s does to them.

**The runtime is `LibKa0s-Schema-1.0` minor 2's** (issue #52): `settings/Schema_Paths.lua` builds
`NS.SchemaRuntime` from the rows, a window-aware `resolveRoot` and the announce, or a log-silent
[degradation stub](schema.md#the-degradation-stub) without LibKa0s. The write seam is `NS.SetByPath`
(its `Set`), batched by `NS.SetByPaths` (`SetMany`); the reader is `NS.GetSetting`. The panel and the
CLI both point at them: same validation, debug line, `CONFIG_CHANGED` and panel re-sync.

**The window-relative path model** is the one thing here that is not standard-issue. A window row's
path is relative (`window.frame.width`) and the seam resolves it against `NS.State.activeWindowId`,
which the settings panel's window picker moves, or against a window id the caller passes. The other
twenty-nine rows keep absolute paths against `db.profile`, so moving one integer retargets **158**
rows ([schema.md](schema.md#the-window-relative-path-model) lists both sets).

Profiles carries **zero** rows: AceDBOptions' own tree, the one place `AceConfigDialog` is permitted,
and vetoed from reset-all ([profiles.md](profiles.md)). Columns carries nine
`window.columnHeader.*` rows beside its block editor, whose array is a hidden 189th row, [`window.columns`](schema.md#the-columns-row).

**The window registry has one writer** (`architecture-§5`), since no row can name a window's
existence. Its storage keys are `db.profile.windows` (entries carry their `id` and unique `name`) and
the id counter `db.profile.nextWindowId`. Its writer is `modules/WindowManager.lua` (`Create`,
`Delete`, `Duplicate`, `Rename`'s uniqueness check) with its helpers `Database.NextWindowId` and
`Database.EnsureWindowShape`. Its load pass is `Database.SeedWindows`, run only by `NS:RunMigrations`.
Rows inside a window stay the seam's even when the registry writes them, through the seam's optional
window id ([schema.md](schema.md#the-window-registry-and-its-writer)).

**Named non-setting state** (`architecture-§5`) is written outside the seam and needs no register
row. Each piece has one owner, and every writer is listed with the act that reaches it:

| Storage key | Class | Owner | Writers — and the act |
|---|---|---|---|
| `frame.position` in each `db.profile.windows` entry ([detail](schema.md#frameposition-is-named-non-setting-state)) | geometry only a drag determines | `WindowProto` (`modules/Window_Placement.lua`) | `WindowProto:SavePosition` (title-bar drag-stop); `WindowManager:ResetPosition` / `:ResetPositions` (General's *Reset position*, `/mm reset-positions`) put back the shipped center; `WindowManager:Create` (whole, via `NS.DefaultWindow`) and `:Duplicate` (its 24 px offset); `Database.EnsureWindowShape`'s backfill when `Create`, `Duplicate` or `CopyFrom` calls it |
| `db.global.roster` (`byGuid`, `pets`, `count`) ([detail](schema.md#dbglobal--account-wide)) | learned data | `modules/Roster.lua` | `build()` and its `linkPetOf`, recording every member and pet-owner link the live build sees (the lazy rebuild after a roster invalidation), and `count` beside them; past `4 * MAX_ROWS` members a complete build prunes every member not in the live group, with their pet links; `Roster.Forget` clears it on `METER_RESET`. **Bounded by that prune, not forgotten at login**: smoke check INSTALL-5 (2026-09-24) saw the meter keep the previous fight's data (two Cleave Training Dummy segments, 1:09 with 128.8K damage and 1:13) across a full logout and fresh login, so a login forget would drop the owners of numbers still on screen. Every writer runs from a build or a bus message, both gone while stood down, so no game event writes it while disabled |
| `db.global.minimap`'s `minimapPos` ([detail](schema.md#minimap)) | a vendored library's own writes | `core/LauncherSetup.lua` (the descriptor's `minimap` closure hands LibDBIcon the table) | LibDBIcon, when the player drags the minimap button. `hide` is what the `global.minimap.shown` row stores (inverted), written through the seam by the row's own inverting `set` |
| `MultiMetersPerfDB` | recorded data a vendored library writes | `core/PerfSetup.lua` (hands LibKa0s-Perf the key) | LibKa0s-Perf's `P.Save` on `/mm perf finish`: appends, trims the ring to 10, discards an older schema |

**Sort, session type and the pinned segment are preferences, not a remembered view**: a header
click and the segment menu choose them, so the five `window.data.*` fields are hidden rows written
through the seam by window id; the pin's none is `NO_SEGMENT` (0) ([schema.md](schema.md#data)).

`NS.ValidateSchema()` proves every row's `default` equals `defaults/Profile.lua`'s. Panel behavior:
[settings-panel.md](settings-panel.md); persisted shape and migrations: [schema.md](schema.md).

## Message bus

Fifteen `AceEvent` messages, declared once in `core/Constants.lua`'s `MSG` catalog through
`LibKa0s-Bus-1.0`'s `Catalog`, are the only channel between modules. Each has **one sender**, and every
receiver that is not an AceAddon module owns a private target from `NS.NewBusTarget()`. The catalog
with sender, consumers and payload, the two `METER_RESET` paths and the stand-down record:
**[message-bus.md](message-bus.md)**. The newest is `SIM_CHANGED { active }`, which `modules/Sim.lua`
sends at a simulation's start and stop so every window shows or hides its sim strip; that stop is
also the one sanctioned second sender of `ENTERING_WORLD`, `METER_SESSION` and `COMBAT_CHANGED`.

## Slash commands

`/mm` and `/multimeters` dispatch `NS.COMMANDS` (`settings/Slash.lua`) through LibKa0s-Slash-1.0:
**23 verbs**, the thirteen reserved ones, the reserved `skin` (LibKa0s v1.82.0) and the reserved `probe` (`slash-commands-§2`, v2.127.0), then this addon's eight, plus the `window` sub-tree. The eighth
is `sim`, the simulator (MultiMeters#60), whose whole grammar is LibKa0s-Sim-1.0's `RunVerb`. A bare `/mm`
opens the settings panel. The verb table, the sub-tree, the `debug` words, the degraded behavior and
every refusal line: **[slash-dispatch.md](slash-dispatch.md)**.

The report verbs (`window list` and the three probes, `/mm probe recap|identity|feign` with their `/mm debug` aliases) write to the debug console through
LibKa0s-DebugLog-1.0's `D:Report`, ungated, with one chat pointer line; acknowledgments, refusals,
usage, `list` and the help index stay in chat (`debug-logging-§15`, the owner's ruling of 2026-11-08,
LibKa0s#79). The list and the shape: [debug.md](debug.md#reports-go-to-the-console-with-one-chat-pointer).

### Disabled — total, and the slash surface is not

`slash-commands-§7`. Disabled means the addon is not running, and the command surface stays: all
thirteen live reserved verbs and the `profile` and `probe` verbs answer and only the eight feature verbs (the reserved `skin`, LibKa0s v1.82.0, and this addon's seven) refuse, on one line naming `/mm enable`.
The gate and its live list: [slash-dispatch.md](slash-dispatch.md#disabled--total-and-the-slash-surface-is-not);
the teardown: [disabled-state.md](disabled-state.md).

## Event subscriptions


**`core/MultiMeters.lua` registers every game event this addon listens to, and no other file
registers any.** Each handler does the minimum translation and republishes onto the bus; none reads a
value and — with two stated exceptions, the feign filter and the system-message filter below — none
decides anything, which is what lets that section be read as a wiring diagram.

Every `EVENTS` row goes through `NS.SafeRegisterEvent` (`events-frames-taint-§1`; a refused name lands
in `NS.State.rejectedEvents`) with the ONE handler `NS:OnGameEvent`, which drops the event when
`NS.RealEventFilter` (the simulator's hook, `nil` outside a session) answers true, else calls
`NS.DeliverEvent` to run the method `NS.HANDLER_BY_EVENT` names. While a `/mm sim` session runs, the
filter is `modules/Sim.lua`'s real-event classifier: real `DAMAGE_METER_*` traffic, a roster edge while
still solo and a zone edge while still outside an instance are consumed (the invented world owns them);
real combat, a loading screen, a real group or a real instance stop the session, then deliver. Detail:
[data-flow.md](data-flow.md#10-the-simulator-path).

| Event | Dispatch row (method) | Becomes |
|---|---|---|
| `PLAYER_ENTERING_WORLD` | `OnEnteringWorld` | `ENTERING_WORLD { isLogin, isReload }` |
| `GROUP_ROSTER_UPDATE` | `OnRosterUpdate` | wipes the `Roster` cache **first**, then `ROSTER_CHANGED` |
| `ZONE_CHANGED_NEW_AREA` | `OnZoneChanged` | `ZONE_CHANGED` |
| `ADDON_RESTRICTION_STATE_CHANGED` | `OnRestrictionChanged` | mirrors `NS.State.restricted`, then `RESTRICTION_CHANGED { type, state }` |
| `DAMAGE_METER_CURRENT_SESSION_UPDATED` | `OnMeterUpdated` | `METER_UPDATED` |
| `DAMAGE_METER_COMBAT_SESSION_UPDATED` | `OnMeterSession` | `METER_SESSION { type, sessionID }` |
| `DAMAGE_METER_RESET` | `OnMeterReset` | wipes every cache, then `METER_RESET` |
| `PLAYER_REGEN_DISABLED` / `PLAYER_REGEN_ENABLED` | `OnCombatChanged` | `COMBAT_CHANGED` |
| `PLAYER_MOUNT_DISPLAY_CHANGED`, `UNIT_ENTERED_VEHICLE`, `UNIT_EXITED_VEHICLE`, `UPDATE_SHAPESHIFT_FORM`, `PLAYER_CAN_GLIDE_CHANGED`, `PLAYER_IS_GLIDING_CHANGED`, `PET_BATTLE_OPENING_START`, `PET_BATTLE_CLOSE`, `PLAYER_DEAD`, `PLAYER_ALIVE`, `PLAYER_UNGHOST` | `OnPlayerStateChanged` | `PLAYER_STATE_CHANGED` |
| `UNIT_SPELLCAST_SUCCEEDED` | `OnSpellSucceeded` | **the one handler that decides something** — Feign Death (5384) only, straight into `modules/Feign.lua`. Nothing reaches the bus: republishing every cast in a raid to save one comparison would be worse, and no other file may see a game event |
| `CHAT_MSG_SYSTEM` | `OnSystemMessage` | **the second handler that decides something** — offered straight to `modules/Export.lua`'s `NoteSystemMessage`, which answers `false` unless a whisper dump is in flight. Nothing reaches the bus, for the reason above it: the line is chatty, one file cares, and the filter belongs with the queue it cancels |

The three `DAMAGE_METER_*` handlers carry the `meterEvent` perf bracket. It measures the **fan-out**,
not the redraw: `SendMessage` walks every subscribed window's callback synchronously, which is the
cost that scales with window count at raid event rate. What a window then does on its own throttle
tick is the separate `refresh` bucket. `OnSpellSucceeded` and `OnSystemMessage` carry their own
top-level buckets, `spellEvent` and `systemEvent`: measurement only, so a capture can say whether
their all-session registration is worth narrowing (MultiMeters-R-17).

The player-state block exists for `modules/Visibility.lua`'s rules and carries **no payload**,
because those rules read their inputs live at the moment they are asked.

While debug logging is on, the world-entry, roster, zone, restriction and both `PLAYER_REGEN_*`
handlers write one `[Event]` line each; the rest do not ([debug.md](debug.md)).

**These edges are load-bearing, not an optimization** — there is no fallback poll, so a visibility
input with no edge on the bus is a rule that never fires. Why, and which rule it cost, is in
[module-map.md](module-map.md#game-event-edges-are-load-bearing). The three edges that exist because
of what a particular client has — the newest-of-the-set `PLAYER_IS_GLIDING_CHANGED`, the event-name filter, and
the settle pass over client state that lags its own event — are in
[midnight-quirks.md](midnight-quirks.md#client-version-workarounds-on-the-event-edges).

Everything else is a bus subscription. Registration by module is tabulated in
[module-map.md](module-map.md#what-each-file-publishes-and-consumes).

Perf buckets, declared in `core/PerfSetup.lua` with their nesting: `meterEvent` · `spellEvent` ·
`systemEvent` · `refresh` (→ `aggregate` → `providerRead`, `render` → `renderRow`) · `tooltip`
(→ `targets` → `providerRead`). The tree and why `providerRead` declares no parent:
[performance.md](performance.md) and [perf-analysis/README.md](perf-analysis/README.md).

## Taint notes

**This is the constraint that shapes the whole addon.** Read it before changing anything on the data
path; the full trip is in [data-flow.md](data-flow.md).

`C_DamageMeter`'s session returns are `SecretWhenInCombat`. While the **`Combat`** addon restriction
is active, the numeric fields come back to tainted code — which is all of ours — as **secret values**.

| Tainted code MAY | Tainted code MAY NOT |
|---|---|
| store them in variables and in table **values** | do arithmetic on them |
| pass them to Lua functions and return them | compare them, or boolean-test them |
| concatenate with `..`, and `string.format` / `string.join` them | use them as table **keys** |
| pass them to `StatusBar:SetValue` / `SetMinMaxValues` and `FontString:SetText` | apply the `#` length operator |
| call `type()` on them, and test `== nil` | index them |
| call `AbbreviateNumbers` on them (`FormatNumber` refuses them, R3) | call `table.concat` with them |

Each forbidden operation raises **immediately**. The single exception the addon leans on is that a
**non-boolean** secret may still be tested for nil-ness, which is why `== nil` appears everywhere a
truth test would be natural — `value or 0` is a truth test and raises; `value == nil and 0 or value`
does not. `table.concat` is worth naming twice: it is the one string operation that raises on a
secret, which is exactly why LibKa0s uses it as the detection probe.

`classFilename`, `specIconID`, `isLocalPlayer` and `deathRecapID` are `NeverSecret` and always
readable — all four verified in-game under an active restriction. `name` is `ConditionalSecret`.

**`sourceGUID` is NOT.** The addon was built on the reading that a meter source GUID is never secret
and is therefore its only legal join key; in-game it comes back secret *and* inaccessible for the
whole of a pull, so the join has no key while the restriction is active. `isLocalPlayer` is what row
identity is rebuilt from — see Known limitations below.


Three design rules follow, and they are enforced in one place each rather than remembered in twenty:

- **R1 — `modules/Provider.lua` is the only caller of `C_DamageMeter`, and `core/Secrets.lua` is the
  only file that inspects a value.** Everything downstream treats a value as an opaque handle it may
  hand to a widget setter or the native formatter, and to nothing else. If a module needs to know
  something about a value — is it secret, may I sort these, how many entries does this array have —
  it asks `NS.Secrets`.
- **R2 — row order is never computed from values while comparison is illegal.** `orderByValue`
  proves comparability in a separate pass *before* `table.sort` is entered, because a comparator that
  discovers an illegal comparison halfway through has already raised.
- **R3 — layout is computed from config and test-mode state, never read back off a frame.** The
  strip slot's room (`layout.stripHeight`, `TEST_STRIP.HEIGHT`, 18 px, while test mode is on or a simulation runs: the docked strip's `BodyOffset`, AD-88-MM) is the one
  input that is not config, and it too is arithmetic over state rather than a measurement. It sizes the row capacity; the column headers and the body are placed by the strip's own `strip:BodyOffset()` (Widgets minor 27, relayed through the dock's `onOffset` on each show and hide), flush under the strip, which hangs off the title band's bottom edge (`WindowProto:BandBottom`); the strips never take a meter value, so asking them reads no secret frame. While a strip shows, neither the title nor the session line carries a mode word. `SetValue(secret)` marks a
  frame `HasSecretValues`, which makes its position data secret and propagates that to anything
  anchored to it. There is not one `GetPoint` / `GetWidth` / `GetLeft` in `modules/Row.lua`, in
  `modules/Row_NameCell.lua`, the name cell peeled out of it, in `modules/Row_Border.lua` or in `modules/Row_Cells.lua`; a window keeps drag and resize on a
  bare `inst.anchor` frame that never holds a value.

Two consequences worth stating once, because both look like bugs: **percentage text slots go quiet in
combat** (a percentage is a division), and **a pet keeps its own row rather than being summed into its
owner's while restricted** (a sum is arithmetic, and the native formatter renders but does not sum).
The second is why the scoring feature is deferred — [scope.md](scope.md#deferred-scoring).

The rest of the model — secret GUIDs out of the unit API, what R3 buys when it runs the other way,
why an export refuses entire rather than degrading, and why secrecy keys off `Combat` rather than
`ChallengeMode` — is in **[midnight-quirks.md](midnight-quirks.md)**.

## The segment selector

The header strip's **segment control** pins a window to one session the client still holds. The
pin is `window.data.sessionID` (`Constants.NO_SEGMENT` when none), read through
`Database.PinnedSegment`; every read path honors it, a stale pin is dropped at the top of the refresh,
and `modules/Provider.lua` stays the only caller of `C_DamageMeter`. The menu, the threading and why
the skinned menu now opens under the Combat restriction too are in
**[data-flow.md](data-flow.md#the-segment-selector)**.

## Frame layering

Every strata and level the addon sets is read from one table, `NS.Constants.LAYERS` in
`core/Constants.lua`, whose header comment is the stack (frame-layering-§5); the tiers are not
copied here. Back to front: the window **anchor** (invisible, MEDIUM, fixed); each meter window at
`STRATA.HUD` or the player's Frame strata, toplevel and raised on drag and on a header-control click,
with its chrome, rows, cells, the rows' mouse-off **overlay** (self edge, hover wash), header controls
and the library grip on named bands over it; the export modal at `STRATA.MODAL`, toplevel and raised
on open, beside the library's DIALOG tool windows; the library's copy window, menus and the tooltip
tiers above. Tooltip spell lines share GameTooltip's level, re-stated per draw. In-client checks:
[smoke-tests.md](smoke-tests.md) WIN-53, WIN-54, GRID-34 and PANEL-49.

## Tooltip placement

A meter row is a body element (standalone-windows, *Tooltip placement*; AD-92-MM, LibKa0s#92), so
the cell, name and breakdown-row tooltips (`modules/Tooltip.lua`'s
`openTooltip` and `applyPlacement`) are owned at `ANCHOR_NONE` and, after the Show, placed by
`LibKa0s-Tooltip-1.0`'s `PlaceBeside`: beside the window, right then left (`tooltip.anchor` BESIDE,
the default) or left then right (BESIDE_LEFT, the owner's option A of 2026-11-17), top level with the
hovered row, one absolute point on UIParent. The group is the window's clean `anchor` frame and the
element the hovered cell's row, so no geometry is read off a cell that may hold a secret (rule R3).
The X/Y offsets nudge the measured rects before the point is computed, and the result is still clamped
on screen. The X nudge widens the group on the side it points to rather than moving it, so it pushes a
tooltip on that side further out and leaves one on the other side 2 px off the window: it never carries
the tooltip over the rows (body rule 3). When the placer writes nothing because only GameTooltip's own
size reads back secret (tainted code measuring inside Blizzard's shared tooltip mid-pull),
`besideBlind` still places it beside the window from the window's rect and the row's top, hanging from
TOPLEFT at the right edge + 2 px or TOPRIGHT at the left edge - 2 px, on the side with more room (the
screen-half method the client bags use; the player's side wins a tie). Only when the window or the
row cannot be read either (or the library is absent) does the tooltip attach centered above the row,
`pcall`'d, never on the cursor. The v26 to v27 step moved every stored anchor
to BESIDE. The title-bar controls are chrome, on `AttachTitleTip` (above, AD-86-MM).

**Tooltips this addon does not place, and why** (the rule's *What it does not bind* list, or the
library's own placement):

| Tooltip | Placed by | Why it stays |
|---|---|---|
| The Columns editor's show/hide glyph (`settings/ColumnBlocks.lua`) | `LibKa0s-Tooltip-1.0`'s `ShowLines` with `PlaceOr`'s `body` chain (beside, then attached, then above the glyph), hidden through `HideFor`; without the library, attached above the glyph and hidden outright | The page is on the Settings canvas, which the rule does not bind. It is placed like the `ReorderList` handle beside it, so a row's two tooltips open in one place, and no longer at `ANCHOR_RIGHT`. `HideFor` leaves a tooltip another frame took over (RV124A-MM, LibKa0s v1.124.0). |
| Every other Settings-canvas tooltip (rail entries, row descriptions, Defaults) | LibKa0s Options | Settings canvas pages are options-ui's, not this rule's. |
| The minimap button's status tooltip | LibKa0s Launcher (`PlaceLauncher`) | The library's site. No host tooltip lines. |
| The launcher's right-click options menu | The client's `MenuUtil` | A menu the client's menu system draws places its own entries' tooltips. |
| A LibDataBroker display's bar (Titan Panel and the like) | The display | The display draws the frame and places the tooltip. |
| Title-bar marks, the Export modal's marks, the debug console, the sim panel, the copy window | LibKa0s (`AttachTitleTip`, `W.HeaderButtons`, the library windows) | The library's own sites follow the rule in its code. |
| Blizzard's death recap frame, the fallback for a Deaths click | Blizzard | Blizzard's own frame; this addon writes no line on it. |

In-client checks: [smoke-tests.md](smoke-tests.md) TIP-23, TIP-29 and TIP-38 to TIP-41, and PANEL-41.

## Skins

Ka0s Multi Meters wears a LibKa0s skin (skinning-§1 to §7), adopted in the 2026-10-29 skinning rollout
(Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items MM-01 to MM-04; the calls are its
`DECISIONS.md`, cross-cutting X1 to X13 and the MultiMeters section's D1 to D16).

- **The seam.** `core/SkinSetup.lua` registers the owner `"MultiMeters"` (the folder name) at file load
  with its read and write seams (`NS.SkinChoice`, `NS.WriteSkinChoice`, both through the schema seam)
  and its ten owner tokens (`NS.SKIN_TOKENS`: `mm.rowHover`, `mm.rowStripe`, `mm.tipHint`, `mm.dim`,
  `mm.testWord`, `mm.warn`, `mm.tipBarBg`, `mm.hudShadow`, `mm.skinStripe`, `mm.skinSelfEdge`), each holding the exact pixel Ka0s Default drew before and following the
  nearest library role token under every other skin (X1, X2, X12). It publishes `NS.Skin` (the owner's
  facade) and the call-site helpers `NS.SkinColor`, `NS.SkinEscape`, `NS.SkinWindowLooks`, `NS.SkinMediaKey`,
  `NS.SkinPaintAce` and `NS.SkinPaintAceTree`. Its degraded arm answers every facade name, its colors
  from `NS.SKIN_FALLBACK`, a host copy of the Ka0s Default values `tests/test_skinsetup.lua` holds to
  the library's.
- **The choice** is eight addon-wide profile keys under `skin` (`source`, `skin`, the Scope's
  `ignorePanel` and `ignoreFonts`, the overrides `font` and `texture`, the Font outline `outline`, and `pickerSeen`), skip-render
  rows in `settings/Schema_Skin.lua` written only through `NS.SetByPath` ([schema.md](schema.md)). A new
  profile's skin is `NS.DEFAULT_SKIN`, `Skin:DefaultSkin()` read once at file load (skinning-§2: Ka0s
  Default on Retail, `ka0s` without the library), and so is the read before the store exists. The
  library's Skin tab (key `Appearance`, `O.AppearanceTab`) draws every one but `pickerSeen` on the General page,
  after Statistic colors and before Keybindings ([settings-panel.md](settings-panel.md)).
- **Repaint flow.** `NS.ApplySkinChoice` runs right after `NS:InitDB` and on every profile event
  (`core/Database.lua`'s rebuild), applying the stored Scope, overrides and Font outline with the stored skin, and
  from each Skin tab row with only its own half. `Skin:SetChoice` repaints every frame recorded for
  this owner and then fires `NS.Skin.OnLooksChanged`, whose one listener, `WindowManager:Reskin`,
  re-runs `ApplyConfig` on every live window, so the chrome's `skin` colors are resolved again (into
  the window's `skinLooks`), `ApplyBorder` re-runs after the Shell's repaint, the player's own edge,
  fill and header are laid over the new skin where a mode says Custom or Class, and the HUD media
  resolve again.
- **The meter window** paints through `S.Shell` with no top bar (`modules/Window_Frame.lua`), and its chrome
  follows the skin (item MM-A1, the owner's ruling R-3, which overrules X4 for this window: the
  inventory's D1, D3, D4 and D16). Five color modes carry `skin` beside `class` and `custom` and ship on
  it: the fill (`frame.backdropColorMode`, `win.bg`); the edge (`frame.borderColorMode`, the skin's
  whole edge, which the Shell draws on its edge holder in `win.borderStyle`, `win.borderSize`,
  `win.border` and `win.inner`); the title and session line (`header.colorMode`, `title.text`); and
  the header controls at rest and under the pointer (`frame.controlColorMode`, `icon.tint`;
  `frame.controlHoverColorMode`, `text.link` since smoke round 1's SR-MM, `btn.hover` before it;
  the close takes `close.rest`, which follows `icon.tint`, and `close.hot`). Every control carries a
  one-line tooltip above it (`LibKa0s-Tooltip-1.0`'s `AttachTitleTip`, in `gtip.title`; the settings mark's is `W.HeaderButtons`' own). The meter window's title bar reads, left to right, its extras · settings · close (standalone-windows, *Title-bar controls*, AD-86-MM), its seven marks built by `LibKa0s-Widgets-1.0`'s `HeaderButtons`, the settings mark opening this addon's settings. The Export modal is a companion of the meter window that opened it (standard v2.119.0, *Settings is on every window but a companion*; FB-MM-01): it opens only from that window's export mark or `/mm export`, exports that window's segment and keeps no position, so `HeaderButtons` builds it with `companion = true` and it carries the close alone, as does the library's copy window it opens (WidgetsCopyWindow 7); the meter strip keeps its own placement and player options (*Documented deviations*). This addon builds no `DragHandle`, so no drag-strip settings mark is owed. The title bar background has a companion instead,
  `header.bgColorFromSkin` (`title.bg`, clear for a skin with no title band). The v21 step put every
  stored window on all six once. Under `class` or `custom` the Shell draws no edge and `ApplyBorder`
  lays the player's LSM edge and fill over it, tinting Core's inner rule from `win.inner`; the stored
  colors are never rewritten, so a mode set back to Custom draws them again. Under Ka0s Default the
  window now wears Ka0s Default's `win.*` fill and edge and its `title.bg` band, which the owner
  accepted. Without the library (`NS.SKIN_LIVE` false) a `skin` mode falls back to its swatch and the
  edge to the player's, the pre-skin look. The Shell is called with `noTopBar`: the title bar is this
  window's own band (`headerBand`, filled by the strip `headerBG`), because its height is the player's
  Padding and Header height and its color can be the player's swatch. Since R5-MM1 (Ka0sAddonsCommonTasks
  `docs/2026-11-03-SMOKE_ROUND5/`, the owner's item 2) it is laid like LootHistory's bar: flush inside
  the edge at the edge's own inset (S.Shell's rule, a flat edge's `win.borderSize` else 1, under the
  skin's edge; the player's edge size under theirs), `TitleBandHeight()` high (30 shipped), in the
  skin's title gradient (`title.bgTop` to `title.bgBottom`) while the companion is on and flat for a
  flat skin or the swatch. Every header child is anchored by its middle to the band at y 0 (R5-WIN),
  and a collapsed window is the band plus its two edges. The HUD's colors and shadows follow through their own companions (below). The notice, the
  empty state, the session line's dim notes (`mm.dim`) and the TEST MODE word (`mm.testWord`) read
  tokens, and both mode strips are handed the owner. The rows' hover wash (`mm.rowHover`), their
  alternating stripe (`mm.rowStripe`), the self edge (`text.accent`) and a classless name
  (`text.highlight`) follow the skin too, each Ka0s Default's old pixel, except the hover wash and
  the stripe: AD-82-MM raised them to white .15 and .08 (were .10 and .05) to clear LibKa0s#82 and
  #84's row floors in CIE L* (a stripe 6 off the window, a hover 12 off it and 3 off a striped row),
  which `tests/test_skinsetup.lua` holds on Ka0s Default's window. With both settings off a skin
  still draws its stripe and edge through `rows.alternatingBackgroundFromSkin` and
  `rows.highlightSelfFromSkin` (`mm.skinStripe`, `mm.skinSelfEdge`), which are clear under Ka0s Default. `RefreshUpvalues` resolves
  them, the chrome's five `skin` colors and the session line's two escapes, once into the window's `skinLooks`
  (`NS.SkinWindowLooks`), so no row and no refresh pass reads a token (R2).
- **The HUD** (skinning-§6; X4 reversed by the owner's rulings of 2026-11-01, FS-MM-FLIP). The face,
  bar texture, border style and thickness, the HUD text, label and border colors, the tooltip bar's
  backdrop and the four text shadows follow the skin, each through a companion read behind any class
  or per-statistic mode. Every string takes `S.HudFont` through `NS.SkinHudFont`, since a 12.0.7 client
  draws no shadow set on a FontString; shared GameTooltip lines take it too, and `restoreFonts` puts
  `GameTooltipText` back. `mm.hudShadow` and `mm.tipBarBg` keep this addon's pixels under Ka0s Default.
  `S.BarGloss` draws gloss on cell and tooltip bars (A3): it reads no value or color off a bar, so it
  is safe on a cell holding a secret, where `S.BarTexture` is not. Each HUD media picker has the composer's "Use the skin's ..." companion beside it
  (`<key>FromSkin`: `columnHeader`, `text`, `tooltip` `.fontFromSkin` follow `hud.font`, `header.fontFromSkin` `font.title`;
  `bars.textureFromSkin` and `tooltip.barTextureFromSkin` follow `bar.texture`;
  `bars.borderStyleFromSkin` and `tooltip.barBorderStyleFromSkin` follow `bar.borderStyle`), default
  on for every new window (X3), and the Quick style tab carries a meta pair that broadcasts them
  (D11). `NS.SkinMediaKey` resolves through `S.Resolve` on `ApplyConfig` and on a tooltip's build,
  never on the refresh path, and never through `S.BarTexture`, which reads a StatusBar back (D6;
  a cell holds a secret value). The stored pick is never rewritten. The schema's v20 step put every
  stored window's companions on once through `Skin.ResetToSkin` (owner ruling O2), so under Ka0s
  Default the HUD draws Ka0s Prototype (Oxanium SemiBold until LibKa0s v1.82.0) and the Ka0s Default bar where it drew Friz Quadrata
  and Blizzard Raid Bar (X5); every other skin draws its own HUD face (LibKa0s v1.81.0). The v20 step
  names the companions themselves, so `ResetToSkin` (Skin minor 8) sets an absent one with no seeding.
  **Ignore fonts covers the HUD:** while the owner ignores fonts, `S.Resolve` answers the stored pick
  for `hud.font` whatever the companion says, so every face above draws each window's own pick, live
  through `OnLooksChanged`; a nil answer falls back to the stored pick in `NS.SkinMediaKey`. Textures
  and borders are not fonts and keep following.
- **Font flags and HUD sizes** (LibKa0s v1.82.0, rulings D-07 and D-09). Every font setting is the
  minimum set (size, color with a class option, flags, shadow), and each flags row leads with From
  skin (`"@skin"`), the default, which `NS.SkinFontFlags` draws through `S.FontFlags` and the Skin
  tab's Font outline (`skin.outline`); a picked flag wins. The schema's v22 step moved every stored
  flag still at its old default onto From skin, once. While a face follows the skin, its size draws
  at `S.HudFontSize` (`NS.SkinHudFontSize`, the skin's HUD scale; the name column's width follows the
  drawn size); its own face and Ignore fonts draw the stored size, which is never rewritten.
- **The tooltips.** GameTooltip's frame stays Blizzard's (skinning-§7); the lines this addon writes
  take `gtip.title`, `gtip.value` and `mm.tipHint` (X8), and the tooltip's bars, borders and face
  follow the HUD companions above. `modules/Tooltip.lua` still sets the font on the GameTooltip lines
  it writes and restores Blizzard's object on teardown (D10). Class and statistic colors stay theirs.
- **The export modal** wears `S.Shell`, `S.TitleBar`, `S.Button`, `S.Inset`, `S.Text` and `S.Font`;
  its copy window and dropdowns take the owner. Under Ka0s Default it gains a title band and its
  buttons' fill, edge, icon and disabled gray move slightly (D8), and its strings, like the empty
  state's two lines (`S.Text`), draw Ka0s Default's own face (Ka0s Prototype since LibKa0s v1.82.0, Oxanium before it) where they drew Friz Quadrata:
  v1.79.0's Ka0s Default reaching every surface the skin paints, kept unless **Ignore fonts** is
  ticked ([SKIN-2](smoke-tests.md)).
- **The settings pages** follow the owner through the library unless **Ignore settings panel** is on
  (the shipped default). The AceGUI widgets this addon acquires itself (the Windows page's action
  dropdown and window-name box, the Columns blocks' slots and rule, the Profiles page's
  AceConfigDialog tree) are painted through `NS.SkinPaintAce` / `NS.SkinPaintAceTree`. The Columns
  editor's reorder list (`W.ReorderList`, its drop line, carried copy and drag handle) is panel-scoped
  by the library (WidgetsReorder minor 3), and the three colors this addon paints there itself (the
  block labels, the carried copy's text, the glyph's tooltip line) read `NS.SkinPanelColor`, which
  answers the stock pixel while `Skin:GetIgnore` says the panel is ignored (the skin library
  follow-ups' D-03), so the page never mixes two looks.
- **The first-run picker** (owner ruling O3). `NS.MaybeShowSkinPicker` shows the library's
  `O.SkinPicker` two seconds after a login or reload, and after every profile event, while the
  profile's `skin.pickerSeen` is false and the addon stands up; a start in combat is held for the
  `PLAYER_REGEN_ENABLED` edge `core/MultiMeters.lua` already receives. A pick previews; Apply, the
  gear and Apply to all save through `NS.WriteSkinChoice`, which is what gives it the Skin tab's Font, Texture, Font outline and Scope rows (LibKa0s v1.83.0; a preview left unapplied is put back on close); the player's close sets `pickerSeen`, and
  `NS.HideSkinPicker` (the stand-down, a profile event) takes it down without setting it. Its preview
  is test mode (`spec.preview`, LibKa0s OptionsSkinPicker 11, R6-PV): shown with no meter window on
  screen, the picker puts the windows in test mode; the eye toggles it; every close (Apply, Apply to
  all, the gear, the close mark, Escape, `NS.HideSkinPicker`) puts back the state it opened on. Each
  enter and exit is `WindowManager:SetTestMode`, the switch `/mm test`, the General page's Test mode
  box and the launcher share, so its combat and simulation refusals hold and the box follows; the
  exit passes `keepShown = false`, so the windows go back where the visibility rules put them, and a
  window `/mm toggle` had closed is closed again. The library titles it "Choose a skin" and puts the owner label,
  "Ka0s Multi Meters", on its own line above the dropdown (OptionsSkinPicker minor 2). The reserved `/mm skin` verb opens the same window whatever `pickerSeen` says (`NS.RunSkinVerb`, `O.SkinVerb`).
- **The EllesmereUI provider** is the library's (`SkinEUI.lua`), chosen by `skin.source = "eui"`; when
  its gate fails the addon wears its Ka0s skin and the Skin tab names the condition.
- **What stays.** Chat output (X7), inline help markup (X9), StaticPopups, the class and spell art,
  the statistic palette (D14) and the diagnostics report's escapes (D15).

In-client checks: [smoke-tests.md](smoke-tests.md) SKIN-1 to SKIN-24, SKIN-50 to SKIN-52, INSTALL-15 and DEGRADED-11.

## Known limitations

Every one of them, with its measurement and its issue number, is in
**[scope.md](scope.md#known-limitations)**. The shape of the list, so a reader knows what kind of
thing is in it before opening it:

- **Identity mid-pull.** `sourceGUID` is secret for the whole of a pull, so the grid is rebuilt by
  identity correlation; two players of one class and spec cannot be told apart, and in a raid
  `specIconID` does not arrive at all, which makes the grid 98% blank mid-pull
  ([#22](https://github.com/tusharsaxena/MultiMeters/issues/22),
  [#24](https://github.com/tusharsaxena/MultiMeters/issues/24)). Since owner ruling R4
  (2026-11-23) only the sort column and the player's own row are filled mid-fight, and every other
  player's other cells wait for the end of combat. Blanking is correct: a mislabeled
  number is a lie the player cannot see.
- **Arithmetic mid-pull.** Percentages go quiet, pets keep their own rows whatever `data.mergePets`
  says, and the feign-death filter has no plain key to join on until combat ends.
- **Serializing mid-pull.** Both halves of export refuse, in a sentence, because `tostring` on a
  secret answers a secret string rather than raising.
- **What the data source does not carry.** A past death cannot be dated against its run; a feign's
  death row carries nothing a real death's lacks, so the provider cannot filter one
  ([#25](https://github.com/tusharsaxena/MultiMeters/issues/25)); pet attribution has no owner link
  and is best-effort; the provider-order assumption is measured rather than proven.
- **A new delve companion stays off the grid** until its creature id is added to
  `Constants.COMPANION_CREATURE_IDS`, because a class alone no longer admits a `None` source
  ([#56](https://github.com/tusharsaxena/MultiMeters/issues/56)).
- **Test mode at the minimum height.** The test-mode strip takes its 18 px out of the rows and never
  out of the window, so the resize floor does not move. At the minimum height the one row it leaves is
  pushed 18 px down, partly past the window's bottom edge (18 px less the padding), until test mode
  ends or the window is made taller ([#59](https://github.com/tusharsaxena/MultiMeters/issues/59)).
- **What `/mm sim` does not simulate** ([#60](https://github.com/tusharsaxena/MultiMeters/issues/60)).
  No secret value and no `Combat` restriction: its numbers are plain, so a session runs the
  out-of-combat build and the secret paths keep their proof in the headless `mock_secrets` suites. The
  feign filter and the player-state hide rules stay live. A window pinned to a real segment reads no
  session for the length of a run and shows the empty state; no window is force-shown at the start; a
  minimized window shows no sim marker (the step panel marks the run); and a `/reload` mid-run leaves a
  simulated pin in the profile that heals on the next refresh.
- **Deliberate ceilings.** English only, Retail only, a 40-row export cap, no in-window column drag
  editor (rule R3), wheel-only scrolling, a sticky roster, a drill-down list that is a snapshot, and
  session-only debug logging.
- **A bus with no library.** On an install missing `libs/LibKa0s`, `NS.NewBusTarget()` still hands
  every receiver a private target, but through the untracked-target stub (`options-ui-§1`), which
  records nothing. A disable there leaves bus-target registrations live. The game events are still
  unregistered at their one listener, so little is ever sent to them. The same install has already
  lost the options toolkit, the slash dispatcher and the latch, and says so in chat.

**A meter tooltip's bottom is not kept on screen mid-pull.** A tooltip showing a secret amount can
answer this addon a secret size. It still opens beside the window (`besideBlind`,
[Tooltip placement](#tooltip-placement); smoke TIP-41), but with no height to measure only its top is
kept on screen, so a tall tooltip off a row near the screen's bottom can run past the edge.

## Documentation map

Every `.md` under `docs/` appears in exactly one of the four tables below (`documentation-§3`).
**A store gets one row; its dated bundles get none.** `docs/automated-tests/` and
`docs/perf-analysis/` register only their live docs; `docs/revendor/` and `docs/superpowers/` are
frozen through and through and get one row apiece. `perf-analysis/README.md` sits in
`### Conditional` rather than beside `automated-tests/README.md` because it is the one member of the
verification group with a Tier 2 trigger. `docs/issues/` (issue screenshots) is gone: a closed
issue's image links are pinned to the commit that last carried them (issue #1's to `dcb29ad`).

### Required (documentation-§3, Tier 1)

| Doc | Covers |
|---|---|
| `ARCHITECTURE.md` | This file — the hub: overview, module map, schema, bus, slash, events, taint, limitations, this register, deviations |
| `scope.md` | What the addon does and deliberately does not, including why scoring cannot be computed in combat |
| `module-map.md` | Every non-vendored file, its responsibility, TOC load order, the AceAddon lifecycle |
| `schema.md` | The persisted shape, every default, and the migration seam |
| `settings-panel.md` | The three pages (the Windows page carries seven entries on a nav rail), per-option behavior, and the write seam |
| `data-flow.md` | `C_DamageMeter` → pixel, and the secret-value rules that shape every hop |
| `common-tasks.md` | Recipes for the changes made most often here |

### Conditional (documentation-§3, Tier 2)

Each trigger was measured against the source, and each row carries the count that decided it, so a
re-check re-runs the count rather than re-arguing the verdict. **Seven ship; four are Not applicable.**

| Doc | Status | Trigger, as measured |
|---|---|---|
| `perf-analysis/README.md` | Present | **The performance harness is wired**: `core/PerfSetup.lua` plus `Perf.Note` brackets in eight files (`performance-§12`). `docs/perf-analysis/20260909-014604/` is the standing example. |
| `compat-layer.md` | Present | **`core/Compat.lua`: 916 lines, 39 shims** by `documentation-§3`'s grep (8 `C_DamageMeter`, 4 death-recap among them; the eight entry points bound to `LibKa0s-Compat-1.0` are the library's and not counted, per that section), against a trigger of three or more addon-specific shims. |
| `midnight-quirks.md` | Present | **Four client-version workarounds of the addon's own** (isolated event registrations, `ADDON_RESTRICTION_STATE_CHANGED` against a namespace a client may lack, the settle pass, the secret-value model); the file is required because the roster's **Clients** value includes Retail (documentation-§3, client-quirks-§1, since v2.117.0) and also carries the vendored client-quirks catalog. The detail moved here from [Taint notes](#taint-notes) rather than being copied. |
| `forever-quirks.md` | Not applicable | Clients is `Retail`, by the owner's decision; the Forever catalog is carried only where Clients includes Forever (documentation-§3, forever-quirks-§1) |
| `forever-probes.md` | Not applicable | Clients is `Retail`, so there is no WoW Forever port and no unanswered Forever probe (documentation-§3, v2.127.0). |
| `known-limitations.md` | Not applicable | **[Known limitations](#known-limitations) is 50 lines** (heading to the next section, measured 2026-12-08), under the roughly 60-line spill threshold. |
| `taint.md` | Not applicable | **[Taint notes](#taint-notes) is 59 lines** (heading to the next section, measured 2026-12-08), at but not past the roughly 60-line spill threshold; the next line added spills it. |
| `debug.md` | Present | **One diagnostics report, three probe verbs, the report verbs on `D:Report`, the `tooltip` session flag and the `NS.Debug` channels** (`debug-logging-§14`, `§15`). Written 2026-09-09, when the row's own re-check trigger fired. |
| `slash-dispatch.md` | Present | **23 verbs in `NS.COMMANDS` (as measured on 2026-12-08) and a sub-command tree** (`window` takes four sub-verbs), against eight or more commands or any tree. The hub's `## Slash commands` detail moved there on 2026-09-24. |
| `message-bus.md` | Present | **15 distinct messages**, against more than ten; one catalog (`core/Constants.lua` `MSG`), one sender each. Moved out of the hub on 2026-09-24. |
| `profiles.md` | Present | **User-visible profiles**: `settings/Profiles.lua` registers AceDBOptions-3.0's tree as a settings page. |

### Verification and record (documentation-§3)

| Doc | Covers |
|---|---|
| `testing.md` | How to run the harness and lint; the green commit gate |
| `smoke-tests.md` | The in-game smoke-test suite |
| `test-cases.md` | The generated case inventory (authoritative pass count) |
| `performance.md` | The addon performance page: buckets, offline scenarios, the in-game A/B |
| `automated-tests/README.md` | What the automated-test record is and how to produce it |
| `automated-tests/RESULTS.md` | One row per run; generated by the runner, never hand-edited apart from the watch list's `Disposition` column (automated-tests-§4) |

### Addon-specific (documentation-§3, Tier 3)

| Doc | Covers |
|---|---|
| `disabled-state.md` | What *disabled* means here — the one latch, its two holds, the full teardown and rebuild, what survives because it is setup, and the slash and launcher surfaces while the addon is off |
| `texture-paths.md` | The hard-coded texture-path census (`library-stack-§8`): every `Interface\` path in authored source, its disposition, and the command that measures it |
| `superpowers/` | Tier 3 planning history, frozen — the approved design specs and build plans behind each feature, under `specs/` and `plans/`, dated and never revised after the fact. The `/mm sim` simulator's is `specs/2026-10-23-simulator-design.md` (MultiMeters#60) |
| `revendor/` | Frozen — one dated bundle per LibKa0s re-vendor: the payload delta and what was adopted, declined or filed from it |
| `audits/` | Frozen — one dated bundle per `/dev-copilot:wow-standards-audit` run: the state, the deviations and the evidence as they stood on that date |
| `reviews/` | Frozen — one dated bundle per `/dev-copilot:review` run: the findings, the proposed changes and the plan as they stood on that date |

## Documented deviations

The **single home** for a ratified deviation from the Ka0s WoW Addon Standard. A deviation not in this
table is not ratified: an audit that cannot find the decision here re-files it as an open MUST
failure, and the same argument gets had every cycle. The reasoning may live at length in the topic doc
named in **Why**; the row is what makes it a decision rather than a note.

**Re-check trigger** is the condition that *ends* the deviation, written so a reader can tell whether
it has already fired. A row without one is a permanent opt-out wearing a table's clothes. When a cited
rule changes so that the behavior becomes mandated or permitted outright, the row is **retired** —
this table must not become a graveyard.

Rows are shaped `| Rule | What differs | Why | Decided | Re-check trigger |`.

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| `skinning-§9` (*Every option default follows the skin*) | Three swatch companions default off: `bars.customColorFromSkin`, `bars.bgColorFromSkin` and `tooltip.barColorFromSkin`. Each can still be ticked. | The R-2 pass of 2026-11-20 turned a classless tooltip bar from gray to the skin's fill. The owner restored the looks on 2026-11-23; schema v29 takes back what the retired step wrote. | 2026-11-23 | The owner names these options. A collection-wide follow-the-skin sweep or audit is not a trigger |
| `options-ui-§17` — every color picker carries a "use class color" companion | `window.header.bgColor` — the title bar's own background — ships with **no** color mode. Every other non-palette swatch in the addon has one. (Its one companion, since the 2026-10-29 skinning rollout, is "Use the skin's background", `header.bgColorFromSkin`, which says nothing about class or statistic.) | Neither answer a companion could give is true of this surface. The title bar is **one strip spanning the whole window**, so "per statistic" could only ever mean the sort column's color — a fact already on screen twice, in that column's own header and in its arrow — and that is the same argument that took the mode off the title bar's *text* background and off the divider's `stat` option (the divider itself is gone since R4-SEP). The strip beside it, the column-header background, **does** keep a mode, and the difference is the point: that one labels the columns, so per-statistic tints each label with its own column's color and means something (`settings/Schema_Compose.lua`, the note above `window.columnHeader.bgColorMode`). A companion added here would be a control wired to a color nobody chose. | 2026-09-02 | The title bar grows a surface that belongs to one column or to one player — a per-row header, a sort-column tint on the strip itself — at which point "which class" and "which statistic" both have an answer and the row retires. |
| `options-ui-§17` — "one resolver": the class-color lookup is the library's | `NS.ClassRGB(classFilename)` (`core/Namespace.lua`) stays as a **second** reader of `RAID_CLASS_COLORS`, beside the library's `NS.ClassColor(unit)`. | The two answer different questions. `LibKa0s-Core-1.0`'s `ClassColor` takes a **unit token**; a meter row is a GUID and a `classFilename` out of `C_DamageMeter`, and most rows have no token at all — a player who left the group, an NPC in a damage-taken column, a follower-dungeon companion. Retiring `ClassRGB` in favor of the unit-keyed lookup would silently uncolor every one of them. The **surface** question — the window's chrome, its header, its backdrop and its border — does go through the library, via `NS.PlayerClassRGB`, which is the case the standard's clause is about; what stays private is the roster reader. Neither has a fallback the other lacks: the degraded reader in `core/CoreSetup.lua` calls `ClassRGB` too, so there is still exactly one table lookup in the addon. | 2026-09-02 | `LibKa0s-Core-1.0` grows a class-**filename** overload of `ClassColor` (or a sibling reader), at which point `ClassRGB` becomes the private copy the clause forbids and is deleted. |
| library-stack-§8 — "where the addon needs a mark it MUST use the catalog's" | `settings/ColumnBlocks.lua:61-62`'s column-block enable/disable glyph stays on Blizzard's `ReadyCheck-Ready` / `ReadyCheck-NotReady` pair **while the owner ignores its settings panel, the shipped Scope**, although `LibKa0s-Media-1.0` **does** carry the marks. With the Scope cleared it is `confirm` / `close` through `S.Mark` in `sem.good` / `sem.bad` (cause L6, 2026-11-01), which answers reason (1) below; the pair is the panel's stock look, which reason (2) still holds to. This is the one site in the addon where the catalog has the mark and the stock look declines it. | **Three reasons, and only the third is the one that binds.** (1) *Color.* The catalog's art ships white with its shape in the alpha channel, because the collection tints by multiplying — so `circle-check` and `ban` would both draw white, and enabled-vs-disabled would be carried by shape alone where the pair on screen today carries it in green and red as well. Reconstructing that means a vertex color per state, which is a second vocabulary for one signal rather than one fewer. (2) *Degradation.* `NS.Icon` answers **nil** on a load without the payload (`core/MediaSetup.lua`), and this glyph has no ladder beneath it the way `modules/HeaderControls.lua`'s art does — the block would lose its tick outright, where a Blizzard path is part of the client and cannot go missing. (3) *Parity, which is why the line exists at all.* These are the same two textures ConsumableMaster's priority list wears (`settings/StatPriority.lua`'s `INCLUDED_TEX`/`EXCLUDED_TEX`, with `modules/KCMItemRow.lua`'s `OWNED_TEX`/`NOT_OWNED_TEX` and `settings/Category.lua`'s `OWNED_ICON`/`NOT_OWNED_ICON` beside them — named rather than numbered, because no gate in this repository can follow a line number into another one and one of those three had already slipped a lane's worth of edits by the next morning), so a player running both reads one glyph vocabulary rather than two. Moving one addon alone does not reduce the deviation; it converts a shared vocabulary into a split one, which is strictly worse than the state being ratified here. The 2026-09-07 remediation plan reaches the same conclusion in as many words — the two sites "move in both repositories together or in neither", and filing the row in both is the other half of the same choice. This repository can only file its half. **Re-challenged 2026-09-08 and unchanged.** The item's acceptance asks for two things at once — both named sites on `NS.Icon`, *and* MultiMeters' parity comment still true — and from inside this repository alone the two are not simultaneously satisfiable while ConsumableMaster's three sites stand: the move that meets the first clause is what makes the second false. The finding the item traces to says so in its own words, offering "in MultiMeters and ConsumableMaster together, **or** file the register row in both" (`MM-A-07` in `docs/audits/2026-09-07/`), and this is that second branch taken deliberately rather than a site left unvisited. LootHistory's half of the same item shipped meanwhile and settles reasons (1) and (2) on the record rather than in argument — its `NS.IconMarkup` carries the state color in the escape's own vertex fields and keeps the Blizzard path underneath as the fallback rung — which is why the row has always said only the third reason binds. | 2026-09-08 | ConsumableMaster's three sites adopt the catalog, or its priority list is retired — at which point the parity argument has no second half and this pair moves in the same cycle it does. Reasons (1) and (2) are answered upstream instead and each retires this row on its own: a `LibKa0s-Media-1.0` that publishes a tinted state pair, or an `NS.Icon` contract that carries a Blizzard fallback. |
| library-stack-§8 — "where the addon needs a mark it MUST use the catalog's" | `modules/Tooltip.lua:107` hard-codes `Ability_Hunter_FocusedAim` for the TARGET line's icon instead of the catalog's `target`. | A white alpha glyph in a column of colored spell icons reads as foreign ([texture-paths.md](texture-paths.md#the-census)). Ratified as MM-A-25's option (b); the owner's option (a), `NS.Icon("target")` with this path as the nil fallback, stays open. | 2026-09-23 | The catalog ships a colored or iconic variant of `target`, or the tooltip stops drawing spell icons. |
| options-ui-§15 — the per-instance scale, alpha and lock stay on the instance's own page: "the two are different settings and MUST NOT be conflated" | Master controls' **Lock frame** (`master.locked`) is a view over every window's own `frame.locked`, not a separate addon-wide lock. It reads ticked only when every window is locked (`WindowManager:IsLocked`), and ticking or unticking it writes each window's own lock through `WindowManager:SetLocked`, the same switch as `/mm lock on` and `/mm lock off`. The row is `sessionOnly` and stores nothing; `core/Database.lua`'s v13 → v14 step carried a stored `master.locked = true` onto every window and pruned the key. A window's own padlock (its header, or Frame → Lock window) still locks that window alone. Master scale and Master alpha are unchanged and still compose with the per-window pair. | With a separate master lock ORed over the per-window locks, `/mm lock` set the per-window locks, and the Lock frame checkbox could then neither unlock the windows nor visibly lock them (owner-reported bug, 2026-09-16). The owner chose one switch over two. Implementation: the `master.locked` entry in `settings/Schema_Compose.lua`'s Master controls `dress()`, and `WindowProto:RefreshUpvalues` in `modules/Window.lua`. | 2026-09-16 | The standard defines a master lock that coexists with per-window locks without this trap, or MultiMeters drops per-window locks. |
| `skinning-§6` — a skin's real `bar.borderStyle` wins with the companion on, even with *Show border* off | A cell's outline shows only when `bars.border` (*Show border*) is on, in every skin; `NS.SkinBorderShown` (`core/SkinSetup.lua`) no longer asks `S.BarBorder` whether a real style should draw. Style, thickness and color still follow the skin when it does show. Every other border (window, header, tooltip, icon) keeps its skin. | Owner ruling of 2026-11-02 (smoke feedback SF-MM-2, images 56 to 62): cell borders are off by default in every skin; a skin's edge around every cell read as clutter. | 2026-11-02 | The standard ratifies an addon's own default for a bar border, or `S.BarBorder` gains a way for a host to decline a skin's real style. |
| `documentation-§6` (v2.102.x) — a present-tense citation of the repo's own code names a symbol or heading, never a bare line number (SHOULD) | Two citations in this register keep their bare line numbers: `settings/ColumnBlocks.lua:61-62` and `modules/Tooltip.lua:107`, in the two `library-stack-§8` rows above. Every other own-code citation in the live docs names a symbol. | `tests/test_texture_paths.lua` parses these two citations and asserts that the line numbers still match the declarations they name, so a line that moves turns the suite red. The rot the rule targets cannot happen here, and a symbol would take away the check that the cited line is the one declared. Owner ruling 2026-11-06. | 2026-11-06 | `tests/test_texture_paths.lua` stops checking these citations, or the two `library-stack-§8` rows retire. |
| standalone-windows, *Title-bar controls* (v2.113.0) — the marks share "one size, one pitch and one paint path", and an addon that adopted `W.HeaderButtons` "builds every window's marks with it rather than placing them by hand" | The meter window's seven marks are built by `W.HeaderButtons` (the order extras · settings · close, the settings mark, the close through `MakeCloseButton`) with `place = false`, and `modules/HeaderControls.lua` places them itself, at the library's own `HEADER.PAD` and `HEADER.GAP` read at call time. Over the library's paint it keeps the strip's player options: a per-mark show toggle (a hidden mark yields its slot), **Control size** (`frame.controlSize`, 18 by default, the rule's size), the two color modes (`skin` by default, which is the rule's `icon.tint` / `text.link` / `close.rest` / `close.hot`; `class` and `custom` are the player's), the hover reveal (off by default) and the art ladder under the shipped icon. The Export modal is on `W.HeaderButtons` outright, as a companion (the close alone, FB-MM-01). Each `HeaderButton` records a rest repaint with the library that its one per-owner skin listener re-runs after every switch; that listener is registered after WindowManager's Reskin, so `HeaderControls` registers its own after it (at the first build) and re-lays every strip from config, and it drops the skin's font record on a word it adopts as an ASCII glyph, which keeps a Custom or Class color and the header font across a switch (AD-86-MM review). | Since `LibKa0s-Widgets-1.0`'s WidgetsHeader minor 3, a library-placed strip can hide a mark and re-lay itself (`btn:SetShownState`, `hb:Relayout`), so the per-mark show toggle alone no longer needs the host to place the strip; the rest still does. The library places every mark at its one `HEADER.SIZE` (no per-window size such as **Control size**) and paints only the skin's two colors (no `class` or `custom` mode, no hover reveal, no host art ladder), while these options are stored schema rows (Windows > Header > Controls and Button style) that re-lay and repaint the strip on every `ApplyHeader`. Building the marks through the library and placing them from the same constants gives the rule's order, settings mark, close, pitch and shipped look while keeping every stored profile's choices; dropping the options would take features players set and migrate every saved window. The shipped profile draws exactly the rule's strip. AD-86-MM (Ka0sAddonsCommonTasks `docs/2026-11-17-LIBKA0S_V1_105_ADOPTION/`, LibKa0s#86). Re-ruled 2026-12-08 (audit MM-A-34): the hidden-mark half of the old trigger fired with WidgetsHeader minor 3, but adopting `place = true` for the toggle alone retires nothing while the size, color modes, hover reveal and art ladder still need host placement and paint, so the row narrows to those and the header-mark-state adoption stays declined (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/DECLINES.md`). | 2026-11-17; re-ruled 2026-12-08 | `W.HeaderButtons` places a strip at a per-window mark size (it could then honor **Control size**) and paints a host-chosen color or art per mark, or the owner retires the strip's size, color-mode, hover-reveal and art-ladder options. |

Retired rows keep a one-line pointer here; their reasoning stays in the frozen record that holds it.

- **Retired on 2026-10-02: the window's size-grabber pair** (`library-stack-§8`). The grip is
  `LibKa0s-Core-1.0`'s `MakeResizable` now ([#58](https://github.com/tusharsaxena/MultiMeters/issues/58)),
  so the paths live in the library. Record: `docs/revendor/2026-10-02-v1.67.0/`.
- **Retired on 2026-09-09: the seven mirror suites over the cap** (`layout-§1`). Its trigger fired
  when every mirrored module was peeled and each suite followed. Record: `docs/audits/2026-09-08/`.
- **Retired on 2026-09-08: the composed blocks on a degraded load** (`options-ui-§15`/`§16`).
  `options-ui-§1` now rules that composed content needs no row. Record: `docs/audits/2026-09-08/`.
- **Retired on 2026-08-27: the drag-to-reorder block list.** The second consumer arrived and the
  gesture moved to `LibKa0s-Widgets-1.0` as `ReorderList`
  ([#21](https://github.com/tusharsaxena/MultiMeters/issues/21)). Record: `docs/audits/2026-09-07/`.
- **Retired on 2026-08-11: the root `TODO.md`.** The backlog moved to
  [GitHub issues](https://github.com/tusharsaxena/MultiMeters/issues). Record: `docs/audits/2026-09-07/`.

Rows above are ratified. The paragraph below is why the section is never *removed* even when it is
empty: an audit needs to be able to tell "nothing has been ratified" from "the register was never
written".

Three things read like deviations and are not, recorded here so the same question is not re-opened:

- **`NS.Format` is a callable table.** `core/CoreSetup.lua` publishes LibKa0s's chat printer under
  that name and the design brief names the same field for the number formatter.
  `modules/Format.lua` resolves the collision in one place rather than renaming either contract, and
  publishes `NS.Numbers` / `NS.NumberFormat` as unambiguous aliases. That is a naming decision inside
  this addon, not a departure from a numbered rule.
- **`modules/Roster.lua` does not send `ROSTER_CHANGED`.** The build brief made it the sender; it
  cannot be, because `core/MultiMeters.lua` is the single game-event listener and already owns
  `GROUP_ROSTER_UPDATE`. The direction is inverted and the module subscribes instead. The message
  still has exactly one sender — which is what the rule asks for.
- **`METER_RESET` has two dispatch sites.** Both are inside the one-sender contract's intent: the
  game's event and the addon's own `Provider.Reset`, which must announce even if the event never
  arrives. Every handler is idempotent. Reasoned in `modules/Provider.lua`.

### Files over the 1500-line cap

Nothing is over the cap today. On 2026-09-09 the last of fifteen breaches was peeled, each source
file along the seam its own issue named and each suite behind the module it mirrors, and the census
table that used to stand here went with them. The heading stays and carries this sentence, because
`layout-§1` treats an empty census as a **result**: a heading with nothing under it cannot be told
apart from a census nobody wrote.

`tests/_kit/test_layout_cap.lua` (test-kit revision 25, vendored with LibKa0s v1.55.0) keeps that
honest, replacing the hand-written `tests/test_layout_cap.lua` this repository carried until then. A
file that crosses 1500 lines turns it red until a row naming the file and its terminal state is added
here, a row that outlives its breach turns it red the other way, and this section going blank or
losing its heading is red as well.

The **1000–1500 on-notice band** is busier than it has ever been, because a peel lands a file wherever
its seam falls. `modules/Window.lua` reached 1490 after the bound-slot render (review F-007) and was peeled
first, as ruled: the bus wiring and the lifecycle tail went to `modules/Window_Lifecycle.lua`,
leaving it at 1321. `modules/Row.lua` reached 1446 after its live-cell set and `Release` left for
`modules/Row_Cells.lua`, and was peeled again in the 2026-09-26 automated-tests sweep: the cell outline — the flat
edges, the edge-art backdrop and the per-row re-tint — went to `modules/Row_Border.lua`, leaving it
at 1226. `modules/Window.lua` grew back to exactly 1500 and was peeled again on 2026-10-31 (an owner
ruling over issue #29's one-file loop): the build-and-apply half went to
`modules/Window_Frame.lua` and the pool-and-draw half to `modules/Window_Render.lua`, leaving it at
414. `modules/Row.lua` is still source, on the refresh path, and the file every identity, spec-icon and
pet-fold change has historically landed in. `modules/Aggregator.lua` had grown back to 1432 and was
peeled in the same sweep: the orderings and the row cap went to `modules/Aggregator_Order.lua`, leaving
it at 1230, while the ladder that picks an ordering stayed with the rest of the pipeline. The band's figures are
tabulated in [automated-tests/RESULTS.md](automated-tests/RESULTS.md#files-by-layout-1-band), not
here: `automated-tests-§4` makes that one overwritten file their home, and two copies of a
measurement stay equal only by there being one.

### Hard-coded texture paths

The census of every hard-coded `Interface\` path in authored source, with a disposition per
file/path pair and the command that measures it, is **[texture-paths.md](texture-paths.md)**, and
`tests/test_texture_paths.lua` compares it with the tree in both directions. Its two
`library-stack-§8` declines of a mark the catalog does carry are ratified in the register above.

## Complexity register

None. The live register is [`docs/automated-tests/RESULTS.md`](automated-tests/RESULTS.md)'s
*Complexity watch list*, regenerated by every recorded run; this section says only what it held last.
On 2026-09-09 the last of this addon's twenty-three warned functions came under CCN 15, and the table
that used to stand here went with them. Six crossed again by 2026-12-08 (`besideBlind` 19,
`lineStyle` 17, `barColor` 16, `loadInstance` 16, `WindowProto:ApplyMinimized` 16,
`HeaderControls:Apply` 16; MM-3) and were peeled the same day along decision-removing seams
(`screenRect` + `pickSide`, `lineBorder` + `lineTextBase`, a load-time `COLOR_MODES` dispatch,
`initStore`, `collapsedHeight`, `stripAnchor`), so the sighted complexity suite reads 0 warnings,
max CCN 15. The watch list in `RESULTS.md` still names the last two until the next recorded run
regenerates it.

`performance-§10` makes the complexity report a *report* that a commit MUST NOT be gated on, and asks
that every function `lizard` warns on carry a one-line disposition. The register answered its
twenty-three with eleven peels and twelve accepts, and then all twenty-three came down, accepts
included: an accept is a compliant *watch-list* state but not a release gate, and
`automated-tests-§3` refuses a tag while any function sits above CCN 15. Each of the twelve turned out
to be one of `performance-§11`'s permitted shapes away from the line. Two had already spent a trigger
this repository wrote itself (`Cell:ApplyBorder` and `WindowProto:BuildLayout`, on the v0.1.0 *At the
ceiling* list at CCN 15, read 30 and 24 by 2026-09-08), which is the argument for the register.

`tests/test_complexity_register.lua` still guards the shape and holds vacuously over an empty table;
each of its checks (the stated tally, a Location that exists, no function twice, a followable
disposition) comes back the moment a row does. `lizard` is never run from the suite, because a test
that shelled out to it would be the commit gate `performance-§10` forbids. The measurement lives in
`docs/automated-tests/RESULTS.md` and each run's `docs/automated-tests/<stamp>/complexity.txt`.

## Load order

`MultiMeters.toc` is the source of truth; the order is dependency, not alphabetical. Full
per-file reasoning in [module-map.md](module-map.md#load-order). The root `Bindings.xml` is not in
the TOC: the client reads it from the addon folder by name. The binding constraints:

1. `libs/` — Ace3, LibKa0s, LibSharedMedia, LibDataBroker, LibDBIcon.
2. `locales/enUS.lua` — first, so `NS.L` exists for every declaration below.
3. `core/Compat.lua` **first** in the core block — it is the boundary every later file's cross-patch
   call goes through — then `core/SimSetup.lua` **straight after it** (LibKa0s-Sim-1.0's seam wraps
   every `NS.Compat` member in place at load, so a file between the two could capture or call a member
   before the wrap: host contract H2, a LOAD-BEARING TOC note), and `core/EnvSetup.lua` after that and
   **before `core/Namespace.lua`**, whose `resolveVersion()` runs at *file scope* and reads the TOC manifest
   through the `NS.Meta` seam that file publishes. A seam that loaded later would pin `NS.version` to
   `FALLBACK_VERSION` for the whole session, silently.
4. `core/MediaSetup.lua` **before `core/Constants.lua`**, which resolves `FONT_MONO` from the
   `NS.MediaFont` it publishes. It is the one seam outside the cause clause, so it is free to load
   first and has to.
5. `core/PoolSetup.lua` after the `libs/` block and **before `modules/Window.lua`**, ahead of the
   pool's only consumer, `modules/Window_Render.lua`. It carries no other constraint: it publishes `NS.Pool` and captures nothing.
6. `core/CoreSetup.lua` before `core/MultiMeters.lua`, whose AceConsole reclaim reads
   `NS.Util.print`; and **first of the six seams that share the cause clause**, because it defines
   `NS.LIBKA0S_MISSING`. `core/SkinSetup.lua` follows it and sits **above every file that builds a
   frame** and above `settings/Schema_Skin.lua`: it registers the owner and publishes `NS.Skin` and
   the skin rows' value tables at file load.
7. `core/LauncherSetup.lua` **after `core/Constants.lua`**, whose `LOGO_128` its descriptor reads at
   *file scope*: `LibKa0s-Launcher-1.0` raises on a launcher with no icon, and one wearing nothing
   draws nothing and raises nothing (`launcher-§4`, anti-pattern #82). Everything else it names —
   `NS.db`, `NS.WindowManager`, `NS.OpenOptionsPanel` — is resolved at *call* time, so it is free to
   load before all three, and `Register()` runs from `OnInitialize` after `InitDB`.
8. `core/PerfSetup.lua` after `core/Namespace.lua` (a nil `version` stamps every capture record `v?`)
   and **before every `modules/` file that takes `local Perf = NS.Perf` as a load-time upvalue**.
9. `defaults/Profile.lua` after `core/Constants.lua`, whose stat catalog it captures at load.
10. `modules/Format.lua` first in the module block; `modules/Row.lua` resolves `Tooltip` and
   `DrillDown` at *call* time because both load after it. `modules/Targets.lua` loads before
   `modules/Tooltip.lua`, its only caller. **Each of the fourteen `modules/` peels follows the parent it
   was cut from, and every one of those positions is load-bearing**: each resolves at *file scope*
   something its parent publishes, so a peel loading first captures nil and stays nil for the
   session. `modules/Export.lua` was the one file in the block whose position carried no constraint
   at all, and that is no longer true — `modules/Export_Modal.lua` reads `Export.__EM_DASH`,
   `Export.__cfgOf` and `Export.__channelRow` at file scope, so it must follow it.
11. The settings block opens with the schema files in the order `settings/Schema_Vocab.lua` →
    `settings/Schema_Compose.lua` → `settings/Schema.lua` → `settings/Schema_General.lua` →
    `settings/Schema_Skin.lua` → `settings/Schema_Paths.lua`, and each position is
    load-bearing: the composers resolve `NS.SchemaVocab` at *file scope*, the array resolves every `NS.SchemaCompose` member at *file
    scope*, the path seam builds its `path → row` index by walking `NS.Schema` at *file scope*, and
    `Slash.lua` and `OptionsSetup.lua` both point their seams at the `NS.SetByPath` / `NS.GetSetting`
    that `settings/Schema_Paths.lua` — not `Schema.lua` — publishes. That pins the path file from
    **both** sides, which is why splitting the schema took three files rather than two.
    `settings/Schema_General.lua` appends the array's tail to what `Schema.lua` declared and runs the
    two passes over it. `settings/Schema_Skin.lua` follows it: it appends the eight
    skin rows to the finished array, which the path file then indexes. Then
    `settings/OptionsSetup.lua` before every page file, which call `NS.Helpers` members inside
    schema-row literals at file load.
