# Slash dispatch

> Ka0s Multi Meters. Part of the doc set mapped in
> [ARCHITECTURE.md](ARCHITECTURE.md#documentation-map). The hub's summary is
> [Slash commands](ARCHITECTURE.md#slash-commands).

A `documentation-§3` Tier 2 doc: this addon has eight or more commands and a sub-command tree
(`window`), so the command surface lives here rather than in the hub. It moved here whole from the
hub's `## Slash commands` section; the sub-tree, the disabled gate's live list, the degraded
behavior and the refusal lines were added beside it.

## The dispatch table

`/mm` and `/multimeters` are aliases, registered through AceConsole (never a raw `SLASH_*` global).
A bare `/mm` (empty, or whitespace only) runs the `config` verb with `""` and opens the settings
panel on its landing page; `/mm help` prints the index (`slash-commands-§4`, LibKa0s-Slash minor 11).
The library-absent stub in `settings/Slash.lua` mirrors the rule, so there `config` answers that the
panel is unavailable.
`NS.COMMANDS` in `settings/Slash.lua` is the sender-authoritative dispatch table: **24 verbs**, the
fifteen reserved ones first in the order the standard fixes (`skin`, LibKa0s v1.82.0's skin picker
verb, right after `config`; `probe`, `slash-commands-§2` v2.127.0, after `version`), then this addon's nine: `profile`, the seven window verbs, then `sim`. The dispatcher, the
help renderer and the schema CLI are LibKa0s-Slash-1.0's; the verb table stays this addon's and is
passed *in*, because the settings landing page renders the same rows and library ownership would make
that a load-time cycle between two majors.

| Command | What it does |
|---|---|
| `help` | Show the command index |
| `config` | Open the settings panel on its landing page (`options` is accepted as an alias). A bare `/mm` runs this verb |
| `skin` | Open the skin picker a new profile shows, whatever `skin.pickerSeen` says (`NS.RunSkinVerb`, LibKa0s's `O.SkinVerb`, ruling D-16). In combat the library prints a gray line on every call and shows nothing; queued behind another Ka0s addon's picker it says so. A feature verb: refused while disabled. Without LibKa0s it names `/mm skin` and the missing library |
| `enable` / `disable` | Turn the addon on or off. **Aliases, never a second switch** (`slash-commands-§2`): both write `enabled` — the path General → Master controls' **Enable Multi Meters** box writes — through `NS.SetByPath`, the same single write seam, so they hold no state of their own and one `onChange` runs whichever surface was used. `/mm set enabled true` is the same write by its long name, and the acknowledgment is `slash-commands-§5`'s `path = value` line, re-read after the write. **The dispatcher survives the disabled state**: nothing unregisters the chat command, tears down `NS.COMMANDS` or drops the dispatcher, so every reserved verb — and the bare `/mm`, which opens the panel — still works with the addon off, and the pair is never one-way. `disable` **stands the addon down** rather than hiding its windows; what that means, and what the nine feature verbs answer instead, is [disabled-state.md](disabled-state.md). **On a library-absent or partial load they keep working, by `options-ui-§1` route (a)**: the `enabled` row is composed by LibKa0s-Options-1.0's MasterControls, so with that major missing there is no row for `CliSet` to parse against (and with the Slash major missing `CliSet` is the stub's). The pair then calls `NS.SetByPath("enabled", want)` directly; the Schema seam, live or stub, stores the path through its `writeThrough` list and pulls the latch in its `announce` ([schema.md](schema.md#the-degradation-stub)). The reply is `enabled = <value>`, or the seam's refusal |
| `list` | List every setting and its current value |
| `get <path>` | Read one setting |
| `set <path> <value>` | Write one setting |
| `reset <path>` | Reset one setting to its default |
| `resetall` | Reset the active profile to the shipped defaults, **after a confirmation**. It opens the General page's "Reset all settings?" popup (`MULTIMETERS_RESET_ALL`, through `NS.ShowResetAll`, the opener the button calls), and only accepting resets; No or Escape changes nothing. The reset is a **profile reset**, so it is the equivalent of a new profile: extra windows are deleted and one fresh window is left. The same act as Profiles → Reset Profile; other profiles are never touched. Until 2026-09-12 it went to the library's `CliResetAll`, which reset only the active window's rows, and then, until the owner's decision the same day, it reset without asking. See [settings-panel.md](settings-panel.md#reset-all-settings-vs-reset-profile) |
| `debug` | Toggle the console window; `on` / `off` set session logging; **`tooltip`** toggles the tooltip log channel, off by default because a tooltip is rebuilt on every mouse-over and would evict the buffer; **`diagnostics`** writes the diagnostics report, the same one as the `diagnostics` verb; **`recap`** writes the death-recap probe alone; **`identity`** writes the mid-pull identity-correlation capture (issue #22); **`feign on`** / **`feign off`** arm and disarm the feign-death recording and **`feign`** writes it (issue #25). `recap`, `identity` and `feign` are reports: each goes to the console with one chat pointer (`debug-logging-§15`, [debug.md](debug.md#reports-go-to-the-console-with-one-chat-pointer)) |
| `diagnostics` | Write the diagnostics report into the debug console, after whatever trace is already there (`debug-logging-§14`). The report is LibKa0s-DebugLog-1.0's `RunDiagnostics`: the markers, the identity header, the per-section pcall, the line cap and the escape strip are the library's, and the sections are `core/Diagnostics.lua`'s. `/mm debug diagnostics` runs the same report. It is on the live list, so it answers while the addon is disabled, and it lands with logging off, turning logging on for the session first (a `/reload` turns it off). The console's orange Diagnostics link runs the same report. With LibKa0s absent it prints the collection's placeholder line |
| `perf` | Performance capture — `/mm perf help` for the run's own verbs |
| `version` | Print the addon version, read from the TOC manifest |
| `probe <word>` | The client probes, under the top-level name `slash-commands-§2` (v2.127.0) reserves: **`recap`**, **`identity`**, **`feign on`** / **`feign off`** and **`feign`**, the same acts as the `debug` words of the same names, which stay as aliases. A bare or unknown word prints the probe words on one line and does nothing else. On the live list, so it answers while the addon is disabled. See [The `debug` words](#the-debug-words) |
| `profile [name]` | Bare, list the profiles with the current one marked. With a name, switch to that **existing** profile; an unknown name is refused and never created. See [The `profile` verb](#the-profile-verb) |
| `lock` | Lock or unlock every window for dragging. It governs movement and nothing else: unlocking no longer switches Test mode on. General → Master controls' **Lock frame** box is the same switch |
| `test` | Toggle test mode — placeholder rows, for positioning. The General page's Test mode box is the same switch. Combat starting ends it, and a start during combat is refused |
| `toggle` | Show or hide one window by name, or all of them |
| `window` | `list` · `new <name>` · `delete <name>` · `copy <source/id> <target>`. `list`, and a bare `window`, is a report: it goes to the debug console with one chat pointer (`debug-logging-§15`) |
| `reset-positions` | Move every window back to the center of the screen |
| `export` | Open the export modal for one window's segment: `/mm export [window]` |
| `insights` | Open the Insights window (issue #61) on one window's segment: `/mm insights [window]`, the window resolved as `export` resolves it. It opens in combat too, and says *Available after combat* there; refused while stood down |
| `sim` | The simulator (MultiMeters#60): a scripted fight through the real meter. The grammar (`start`, `stop`, `step`, `run`, `pause`, `resume`, `restart`, `panel`, and the bare verb's status) is LibKa0s-Sim-1.0's `RunVerb`; the host is `modules/Sim.lua`. A feature verb, so refused while disabled. The launcher's *Sim mode* entry and General → Master controls' **Sim mode** box run it too, through the one pair `NS.IsSimMode` / `NS.ToggleSim` (`core/LauncherSetup.lua`, R6-SIM): both read on while the step panel is shown or a session runs (R7-SIM); from off they run the bare verb, which opens the panel, and from on they run `stop` if a session runs and close the panel. While a session runs the step panel is pinned, with no close mark and no Escape close (`close = "session"`, test-sim 2026-12-16, TS-27); `panel` still hides it. No key binding |

## The host verbs

Nine verbs are this addon's own. `profile` works on the profile store and has
[its own section](#the-profile-verb). `sim` is the simulator's feature verb: its whole grammar is
LibKa0s-Sim-1.0's `RunVerb`, bound to this addon by `modules/Sim.lua`, and it is refused while
disabled like the window verbs. The other seven act on **windows** — instances the registry owns — rather than on schema rows, so
they are untouched by the library's absence and route straight into `modules/WindowManager.lua`
rather than duplicating its rules. Window keys accept either an id or a name: a number is an id, a
string is a name, matched case-insensitively but stored exactly as typed.

`export` and `insights` are the two window verbs that end somewhere other than the registry. `export` it resolves a window the
same way `/mm toggle` does, then hands the **config** — not the live instance — to `NS.Export:Open`. A window in the registry that has never been built still points at a segment, and
its numbers are as exportable as a drawn one's. Named with no argument it means the window the
settings panel is pointed at, falling back to the first in the registry, because the CLI has no
picker and `/mm export` on a fresh login has to mean something. Whether an export may run at all is
asked once, of `NS.Export.Available()`, and is never re-decided here — see [Taint notes](ARCHITECTURE.md#taint-notes).

`insights` resolves its window the same way and hands the config to `NS.InsightsView.Open`, which starts Insights on that window's segment (its type and its pinned segment). It does not ask about the restriction at all: the window opens and says *Available after combat* until the pull ends, because `modules/Insights.lua` reads nothing while restricted (issue #61).

### The `window` sub-tree

`/mm window` dispatches through `WINDOW_VERBS`, a table built once at file scope in
`settings/Slash.lua` rather than an `if verb == … elseif` ladder, so which sub-verbs exist is answered
by reading the table. Each handler takes the registry and the rest of the line and answers
`modules/WindowManager.lua`'s own `ok, err` pair, so `doWindow` has one place that prints a failure.

| Sub-verb | What it does |
|---|---|
| `list` | Print the registry's own listing (`WindowManager:BuildListLines`). A bare `/mm window` is `list` |
| `new <name>` | `WindowManager:Create` |
| `delete <name>` | `WindowManager:Delete` |
| `copy <source/id> <target>` | `WindowManager:CopyFrom`. The source is the first word and the target is the rest, so a target name with spaces can be typed. A source whose name has spaces, such as a default `Multi Meters #1`, is given as its window id instead (`/mm window copy 1 Second`): `WindowManager.Resolve` falls back to `tonumber`, after a name match. The number in a default name is a count of windows, so it equals the id only until a window is deleted; the settings panel's Copy settings route needs neither |

A sub-verb the table does not know prints the usage line, and so does a registry too old to carry the
member a sub-verb needs, or a `copy` with only one name.

### The `debug` words

`debug` takes seven words: `diagnostics`, `on`, `off`, `tooltip`, `recap`, `identity` and `feign`,
which takes `on` / `off` of its own. `diagnostics` is tested first and runs the same report as the
`diagnostics` verb. `tooltip` is a pure toggle of a session flag on `NS.State` and always prints the
state it landed in. `recap`, `identity` and `feign` need no console opened first: each is a report
(`debug-logging-§15`), written to the console with one chat pointer, the console revealed; any word the
ladder does not know toggles the console, exactly as a bare `/mm debug` does, and only `feign`
refuses an argument, because only `feign` reads one. `diag`, the report's old name, is one of those
unknown words: `debug-logging-§14` allows the report no other name, so it gets no alias and no hint. What each one prints is in
[debug.md](debug.md).

`recap`, `identity` and `feign` are this addon's client probes, and their top-level name is the
reserved `probe` verb (`slash-commands-§2`, v2.127.0): `/mm probe recap` runs the same
`DEBUG_REPORTS` entry `/mm debug recap` runs, and `/mm probe feign …` the same `doDebugFeign`. The
`debug` words stay as aliases. `probe` differs from `debug` in one way only: a bare or unknown word
prints the probe words and toggles nothing.

### The `profile` verb

`/mm profile` lists the profiles, sorted without regard to case, the current one marked `(current)`,
then a hint line. `/mm profile <name>` switches to that profile. The behavior is LibKa0s-Slash-1.0's
`CliProfile` (minor 17), shared across the collection; the row and the store are this addon's. The
row's handler is `cli:CliProfile(rest)`, and the descriptor's `profiles` field answers `NS.db`, asked
at call time because this file loads before `NS:InitDB` builds it.

- **The name is taken whole.** Surrounding quotes are stripped (`/mm profile "Raid Team"`), and case
  and inner spaces are kept, because AceDB's profile names are case-sensitive.
- **Only an existing profile.** An unknown name is refused, with a did-you-mean when exactly one
  stored name matches it ignoring case, and then the list. AceDB's `SetProfile` would create a
  missing profile, so the library only calls it for a name the store already holds. Creating,
  copying and deleting stay on the Profiles page.
- **Naming the current profile** says so and switches nothing, so no window rebuilds for nothing.
- **Refused in combat** (`InCombatLockdown`), like the Profiles page: a switch rebuilds every window and
  wipes the caches. The list still answers.
- **The switch is the ordinary one.** `SetProfile` fires `OnProfileChanged` in `core/Database.lua`,
  which logs the one `[Profile] switched to '<name>'` line, re-evaluates the `disabled` hold and fires
  `PROFILE_CHANGED`, so every window and an open settings panel follow
  ([profiles.md](profiles.md#what-a-profile-change-does)). The library logs nothing of its own.
- **Live while disabled.** See the next section.

## Disabled — total, and the slash surface is not

`slash-commands-§7`. **Disabled means the addon is not running.** Every game event unregistered,
every module and bus subscription dropped, every timer canceled, every window hidden at the source,
nothing written from a game event. It is one `LibKa0s-Lifecycle-1.0` latch with two named holds —
`disabled` from the stored `enabled` path, `perf` from the capture harness — and releasing one never
stands up an addon the other still holds down. It replaced a draw gate.

**The command surface is deliberately unchanged.** The library's thirteen live reserved verbs, `profile` and `probe` answer,
and the bare `/mm` opens the settings panel; only the nine feature verbs (`skin` and this addon's own eight) refuse, on one line naming
`/mm enable`. Full detail, the teardown table and the launcher's options menu while disabled:
[disabled-state.md](disabled-state.md).

**The gate is the library's, and the live set is its data** (LibKa0s-Slash minor 13; the thirteenth verb, `diagnostics`, from minor 16). The host passes
three descriptor fields. `isPerfHeld` is the capture's half, below. `isEnabled` asks `NS.IsDisabled` at dispatch time and never caches it, so the
command after `/mm enable` works. The live set is `liveVerbs`, which the host builds from the
library's `LIVE_VERBS`, the standard's thirteen reserved verbs, plus `profile` and `probe` and nothing
else. It is read from the library rather than copied, so it never narrows the reserved set. `profile`
is added because a profile switch can flip `enabled`: a player who turned the addon off in one profile
must be able to reach one where it is on. `probe` is added because its `debug` aliases are already
live, and a diagnostic (`slash-commands-§2` lets a host list it). `diagnostics` is in that set
and in `NS.COMMANDS`, so the report runs with the addon off, which is when a player is most likely
to need it (`debug-logging-§14`).

- **Still answers while disabled:** `help`, `config`, `version`, `enable`, `disable`, `debug`,
  `diagnostics`, `perf`, `get`, `set`, `list`, `reset`, `resetall`, `profile`, `probe`, and the bare `/mm`.
- **Refused while disabled:** `skin` (reserved, but a feature verb: it opens a picker), `lock`, `test`,
  `toggle`, `window`, `reset-positions`, `export`, `insights`, `sim`.

**The Show window key binding refuses like `/mm toggle`** (`launcher-§6`). The *Toggle meter windows*
key clicks `MultiMetersToggleWindows`, whose OnClick is the launcher's `toggleWindow` function: it
runs the `toggle` verb's own handler, the one this dispatcher calls. Called that way the handler skips
the gate above, so the function carries it: while stood down it prints `NS.StandDownRefusal()`, the
line the dispatcher prints for `/mm toggle` under the same hold, and returns.

**A performance capture refuses the same nine verbs in other words.** `isEnabled` asks
`NS.IsDisabled`, not `NS.IsStoodDown`: a perf-suspended addon is stood down but not disabled, and a line
telling someone mid-capture to type `/mm enable` would be the wrong advice. `isPerfHeld` (Slash minor 24)
answers that case with `Not available during a performance capture.`; the live verbs are unchanged, and
the disabled line wins when both holds are taken. The other refusal sites and their one helper:
[disabled-state.md](disabled-state.md#which-refusal-by-hold).

## Degraded behavior

`/mm` is registered unconditionally, so something always answers it. Without `LibKa0s-Slash-1.0`
`settings/Slash.lua` builds a stub, and what a player sees is this:

- **The host verbs keep working.** They never went to the library.
- **The schema CLI names the missing library.** `list`, `get`, `set`, `reset` and `resetall`'s CLI
  path each answer `/mm <verb> is unavailable. <cause>.`, where the cause is `NS.LIBKA0S_MISSING`
  (`core/CoreSetup.lua`). They never go quiet.
- **`profile` names the missing library too.** The stub carries `CliProfile` and `ProfileSwitch`
  because the live dispatcher has both; each answers `/mm profile is unavailable. <cause>.` and
  switches nothing, since there is no library to check a name against. `tests/test_surface_parity.lua`
  compares the stub with the live dispatcher member by member.
- **`help` renders plainly.** The stub carries no copy of the library's row formatter.
- **A bare `/mm` still runs `config`,** which then answers that the panel is unavailable.
- **`enable` / `disable` keep working.** They write `NS.SetByPath("enabled", want)` directly (see the
  table above).
- **The refusal line keeps the collection's wording.** The stub carries a byte copy of
  `DISABLED_LINE_FORMAT`, which `tests/test_degraded.lua` pins against the library.

## Refusal lines

Every refusal is one line in chat and changes nothing.

| When | The line |
|---|---|
| A feature verb while the addon is disabled | `Ka0s Multi Meters is disabled — enable it with /mm enable` (the library's `cli:DisabledLine()`) |
| A feature verb during a performance capture's suspended arm | `Not available during a performance capture.` (the library's `cli:PerfHeldLine()`) |
| An unknown verb, enabled or disabled | `unknown command '<verb>'`, then the index. A typo is not refused, so the disabled line never answers one |
| A schema-CLI verb or `profile` on a library-absent load | `/mm <verb> is unavailable. <cause>.` |
| `/mm profile <name>` naming no stored profile | `No profile named '<name>'.`, then `Did you mean '<stored>'?` when exactly one stored name matches ignoring case, then the list. Nothing is created |
| `/mm profile <name>` in combat | `Can't switch profiles in combat.` |
| `/mm profile` with no profile store (AceDB missing) | `Profiles are not available.` |
| `/mm set` or `/mm enable` rejected by the seam | `Invalid value for <path>`, then the seam's reason (Slash minor 15); on the direct `enabled` path, the seam's reason alone |
| `/mm window` with an unknown sub-verb or a malformed `copy` | `Usage: /mm window list, new <name>, delete <name>, copy <source/id> <target>` |
| A host verb with the window layer not loaded | `window management is unavailable — modules/WindowManager.lua did not load.` |
| `/mm export` while an export may not run | the reason `NS.Export.Available()` gives, or `export is not available right now.` |
| `/mm export <name>` naming no window | `No window named '<name>'.` |
| `/mm insights <name>` naming no window | `No window named '<name>'.` |
| `/mm debug feign <word>` with an unknown word | `unknown feign argument '<word>' — /mm debug feign on\|off, or /mm debug feign to print the recording.` |
| `/mm test` during combat | `modules/WindowManager.lua`'s own line; nothing more is printed here |

Every line goes through `NS.L`, except the profile verb's, which are LibKa0s-Slash-1.0's `PROFILE_*`
strings and reach a translation through the library's own `L` override.

So does every verb's description in `NS.COMMANDS`, which the help index and the settings landing
page read (`localization-§1`); `tests/test_locale.lua` fails on a row whose description is a bare
literal or a key `locales/enUS.lua` does not declare.

## Related

- [disabled-state.md](disabled-state.md) — the teardown the disabled gate sits on
- [debug.md](debug.md) — the `debug` words in full
- [settings-panel.md](settings-panel.md#reset-all-settings-vs-reset-profile) — what `/mm resetall`
  resets
- [schema.md](schema.md#the-degradation-stub) — the Schema seam the `enable` / `disable` pair falls
  back to
