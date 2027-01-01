# Smoke tests — Ka0s Multi Meters

These are the in-client checks for **Ka0s Multi Meters** that the headless suite cannot make.
`lua tests/run.lua` loads every source file under a mocked client and proves the logic; it cannot run
the real `C_DamageMeter`, real secret values or the real `Combat` addon restriction, and that is where
this addon's risk lives (the [COMBAT](#combat) theme). Run the suite before claiming a non-trivial
change works, before a release, and after refreshing `libs/` or bumping `## Interface:`. A change
confined to `.luacheckrc`, a headless-only gate under `tests/` or docs never reaches the client, so
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0 and a green `lua tests/run.lua` is its whole verification. Start each session from
a clean `/reload`; turn `/mm debug on` only where a step says so. Record each run on the check's
`Result:` line (date, client build, pass or what failed). IDs are `<THEME>-<n>`, stable across
rewrites: a new check takes the next free number in its theme, and a retired number is not reused.
Companion docs: [testing.md](testing.md) for the harness, [ARCHITECTURE.md](ARCHITECTURE.md) for the
secret-value rules the checks refer to.

## Index

| ID range | Theme | What it covers |
|---|---|---|
| INSTALL-1 to INSTALL-19 | [Install, load and reload](#install) | First login, SavedVariables shape, `/reload`, logout, old-file upgrades, the pruned icon set, the simulator seam at load, the one-time HUD and chrome skin resets, Retail only (the Forever client does not list it) |
| SLASH-1 to SLASH-33 | [Slash commands](#slash) | Banner, help, every verb, CLI refusals, the minimap button, the Show window key binding and the General page's Keybindings tab |
| PANEL-1 to PANEL-91 | [Settings panel](#panel) | Tree, Windows page, entry shapes, text and color controls, Defaults, combat lock, the Columns editor, color drags, widget reuse, scroll kept on refresh, the 2026-10-24 settings-layout pass, note gaps, the 2026-12-09 settings rework, confirmations refused at the accept in combat, the Header rows' title bar tails, no Show title bar row, the General page's Window tab (the fade, Tool window scale), a composed row's default, the windows Tool window scale's tooltip names, the 2026-12-30 settings review (new rows, Needs lines and defaults in every tooltip) |
| PROFILE-1 to PROFILE-17 | [Profiles](#profile) | The Profiles page, resets, the `/mm profile` verb |
| STATE-1 to STATE-15 | [Enable, disable, lock and Test mode](#state) | Stand-down, disabled refusals, perf suspension, lock, Test mode, its people all from the library, the export and simulator windows closing, Test mode ending when the addon is turned back on in a fight |
| WIN-1 to WIN-69 | [Windows and the header](#win) | Header controls, the strip's extras · settings · close order, minimize, reset, no line under the title, scale, border, drag, multi-window, the library resize grip, the empty state, the test-mode strip, the title word only while the strip is not shown, the header matched to Ka0s DPS Race's title bar, the 30px title bar, the export bubble at its neighbors' size, the segment picker in test mode, minimize on the library's mark and fold, a title bar that always draws, the window fade, the folded mode word on the library's fold, the grip hidden on a locked window, the fade on test mode's and a simulated zone's edges |
| VIS-1 to VIS-14 | [Visibility](#vis) | Contexts and hide rules, the group and combat reads through Compat, the one event dispatch entry |
| GRID-1 to GRID-44 | [What the grid shows](#grid) | Text slots, numbers, names, pets, sorting, empty states, bar animation, segments, the roster reads through Compat, the self pin, a pet and cross-realm rows in test mode, the row animations (rank slide, fades, change pulse) |
| TIP-1 to TIP-47 | [Tooltips, drill-down and deaths](#tip) | Cell and name tooltips opening beside the window, breakdowns, death list and recap, tooltip styling, Targets (in test mode and a simulation too), a test-mode death kept off Blizzard's recap, test and simulated deaths reading minutes ago, tooltips switched off, the length of the Deaths list |
| EXPORT-1 to EXPORT-67 | [Export](#export) | The modal, its close (a companion, no settings mark), the whisper box, the CSV window and file, Print to Chat, `/mm export`, an export in test mode printing only, the modal's fade, the strip on an export of samples |
| INSIGHTS-1 to INSIGHTS-20 | [Insights](#insights) | The Insights window (issue #61): its two entries, the cards, Overall, the sections, nothing computed in combat, the picker, test mode and the simulator, skins and the stand-down, one rebuild when a pull ends, the test and sim strips under its title bar, test mode's Overall, its fade, its own scale |
| COMBAT-1 to COMBAT-33 | [Restricted pulls](#combat) | Secret values mid-pull, live ranking, identity ambiguity, refusals, the number format mid-pull, only certain cells mid-fight |
| DIAG-1 to DIAG-59 | [Diagnostics](#diag) | Debug console, perf capture, the diagnostics report, the report verbs in the console with one chat pointer, measurement captures, the event trace, rejected events, resizing the console, copy windows and perf panel, the console's Diagnostics link, diagnostics turning logging on, the library's own slash and Lifecycle lines, state lines at enable, the perf capture's client line, the console's minimize mark, the library windows' fade, the trace of what opened and why it is empty, refusals and a meter reset in the log, a quiet log over a dungeon, menu, key and settings page refusals in the log, Copy with no source window |
| DEGRADED-1 to DEGRADED-12 | [LibKa0s absent](#degraded) | The library-absent install, no resize grip, the pre-skin look, a report in chat |
| SIM-1 to SIM-29 | [The simulator](#sim) | `/mm sim`: the step panel and auto-run, the refusals and stops, the eight scenarios (the contexts walk and the ranks scenario among them), the sim strip, export and diagnostics during a run, the Master controls Sim mode checkbox and its window rule, every start opening the step panel, the group from the library's sample crowd, every sample spell resolving in game, your own row wearing the sample name, a stop leaving Insights as it found it, a minimized window's SIM word, Insights in the raid and wipe scenarios, the ranks scenario's moving rows, the delve scenario's companion and guardian, the raid night's billions |
| SKIN-1 to SKIN-60 | [Skins](#skin) | Ka0s Default after the one-time HUD and chrome resets, the Skin tab, each skin live on every surface family, the HUD's "Use the skin's ..." companions, the overrides and the Scope (Ignore fonts reaching the HUD), the first-run picker, EllesmereUI on and off, profiles and combat, a stored pick of the deleted Friz, a menu's selected row apart from its plain rows |
| LOC-1 | [Non-English client](#non-english-client) | The CSV header on another locale |

## Before you start

- **`/reload`** means `/console reloadui`.
- **BugSack / BugGrabber** (or the stock Lua error frame), enabled and cleared, is the main signal.
  "No Lua error" means none at any point. Meter errors arrive four times a second mid-pull, so a
  single one fails the check even if the window looks right.
- **Restricted** means the `Combat` addon restriction is active, which is when meter numbers arrive as
  secret values. It follows combat, not Mythic+: between packs in a key the values are readable.
- **A pull** means a real one: a Mythic+ trash pack or a raid pull with the group fighting. A target
  dummy does not activate the restriction and is no substitute where a check says "a pull". Where a
  dummy is enough, the check says so.
- **Old SavedVariables.** INSTALL-6 to INSTALL-9 and INSTALL-12 to INSTALL-16 need a `MultiMeters.lua` file saved by an older
  build; copy it aside before INSTALL-1 wipes it.
- **Several windows.** Checks that say "two windows" start from Windows → General → **New window**.
- **Reporting a failure.** Give where (dungeon and key level, raid or open world; solo or grouped and
  the composition), when (in combat or between packs; login, reload or zone-in), the full Lua error
  with its stack (a secret-value error names the operation: compare, arithmetic, index, length or
  concat), the window config (`/mm list`), the diagnostics report taken right after the failure
  (`/mm diagnostics`, then **Copy** in the console), and whether it reproduces with one window and
  after `/mm set window.data.sortMode roster`, which takes value comparison out of the picture.

## INSTALL

- **INSTALL-1. Fresh install.** Quit WoW, delete `WTF/Account/<ACCOUNT>/SavedVariables/MultiMeters.lua`
  and its `.bak`, confirm the character-select AddOns list shows **Ka0s Multi Meters** enabled, log in
  → no Lua error; exactly one window, named **Multi Meters #1**, centered on screen, showing the six
  default columns after the name column, left to right: Damage · Healing · Interrupts · Dispels ·
  Avoidable Damage · Deaths. Result: pass (owner-marked 2026-10-10)
- **INSTALL-2. No schema errors.** After INSTALL-1, open the settings panel and walk every page →
  no `schema error:` line and no "schema path does not resolve" line at any point (either means a
  schema row's path or default disagrees with `defaults/Profile.lua`). Result: pass (owner-marked 2026-10-10)
- **INSTALL-3. SavedVariables shape.** After INSTALL-1, `/reload`, then read `MultiMeters.lua` on disk
  → `profileKeys`, `profiles.Default`, `global.schemaVersion = 21`, a one-entry `profile.windows`
  whose window has `id = 1`, and `profile.nextWindowId = 2`. (Amended by MM-05, 2026-10-29, the skinning rollout: the stamp is 20 since the
  v20 skin reset, MM-03.) (Amended by MM-A1, 2026-10-29, the skinning rollout: the stamp is 21 since the v21 chrome reset.) (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: the stamp is 22 since the v22 font flags move.) Result: Owner reported pass, 2026-10-31
- **INSTALL-4. `/reload` keeps the layout.** Move the window, resize it, change its bar color and its
  column set, `/reload` → position, size, color and columns survive; the window is in the same
  visibility state; no error during load; `nextWindowId` has not moved. Result: pass (owner-marked 2026-10-10)
- **INSTALL-5. Meter data survives a full logout.** Fight a target dummy, `/logout` fully, log back in
  → window #1 still shows the previous fight's segments and the people in them. A player who left the
  group keeps their row on data from before the logout. An empty meter after a fresh login means the
  observation behind `db.global.roster`'s bound (prune above `4 * MAX_ROWS`, no forget at login,
  `modules/Roster.lua`) has changed and the bound needs revisiting. Result: pass (owner-marked 2026-10-10)
- **INSTALL-6. Upgrade from v1 (uniform column widths).** Log in with a file written by v0.1.0 →
  every column is the same width and the window is wide enough to show the rightmost one; a window
  previously dragged wider keeps its width (the step only widens); after `/reload` nothing moves and
  `schemaVersion` has advanced; a second profile not activated this session has its widths lifted
  too. Result: pass (owner-marked 2026-10-10)
- **INSTALL-7. Upgrade from v12 (title bar and control colors).** Log in with a file saved at
  `schemaVersion` 12 or earlier, on a window with its title bar off and at least one of *Control class
  color* / *Control hover class color* ticked → the title bar is still off and the control colors are
  exactly as they were; Header → **Title bar** shows the toggle unticked; Header → **Button style**
  shows **Class color** for whichever flag was ticked, not Custom; after `/reload` nothing moves; a
  second, inactive profile is carried across too. A title bar back on, or colors reset to Custom,
  means the step wrote a default. Result: pass (owner-marked 2026-10-10)
- **INSTALL-8. Upgrade from v13 (Lock frame).** On a build from before v14, with two windows, unlock
  one from its header padlock, tick General → Master controls → **Lock frame**, log out; update and log
  in → every window is locked, including the one whose padlock was open; **Lock frame** reads ticked,
  and unticking it unlocks every window; after `/reload` nothing moves and `schemaVersion` is at least
  14; `/mm get master.locked` answers whether every window is locked; a second, inactive profile with
  Lock frame ticked arrives locked; one with it unticked keeps each window's own lock. Result: pass (owner-marked 2026-10-10)
- **INSTALL-9. Upgrade from v15 (minimize keys and the minimap button).** On a build from before v16
  (`schemaVersion` 15 or earlier), hide the minimap button, collapse one window with its minimize
  control, hide the minimize control on a second window (Header → Controls), log out; update and log
  in → the button is still hidden and `/mm get global.minimap.shown` answers `false`;
  `/dump MultiMetersDB.global.minimap` shows `hide = true` (plus `minimapPos` if the button was ever
  dragged) and no `shown` key; the first window is still collapsed; the second still has no minimize
  control and its Header → Controls → **Show minimize** box reads unticked;
  `/dump MultiMetersDB.global.schemaVersion` prints `19` (the current version; `18` before the 228px
  window, `17` before the 30px bar, `16` before the header match); in `/dump
  MultiMetersDB.profiles.Default.windows` every window's `frame` keys are spelled the US way
  (`minimized`, `showMinimize`; the v16 step renames the two British-spelled keys and drops them), and
  the collapsed one reads `minimized = true`. A window back expanded, or a minimize control back on
  screen, means the v16 step lost the old key. Result: pass (owner-marked 2026-10-24)
- **INSTALL-10. Every icon draws from the pruned set.** From LibKa0s v1.75.0 the build ships only the
  icons the CLAUDE.md `LibKa0s icons:` line declares, and an undeclared name draws a blank square
  with no Lua error. Check each draw site → every one shows its art, never a blank square:
  (a) the header controls: close, minimize, then expand while collapsed, lock and unlock, settings,
  segment, reset, export; and Settings → Header → Controls, where each checkbox label carries its
  icon; (b) the column headers' sort-up and sort-down arrows, and the Columns editor's block handle
  (the segment glyph); (c) `/mm export`: the three selectors' chevron, the spreadsheet and chat icons
  on **Export to CSV** and **Print to Chat**, and the CSV copy window's close X; (d) the debug console
  (`/mm debug`): the close, copy and clear buttons in its title bar; and the perf panel
  (`/mm perf start`, then show it): its close X. Result: pass (owner-marked 2026-10-23)
- **INSTALL-11. The simulator seam installs at load (SM-MM-24).** `/reload` with the addon loaded →
  no Lua error, and `/mm diagnostics` → the report loads. `core/SimSetup.lua` now wraps every
  `NS.Compat` member at load (LibKa0s-Sim-1.0's seam); idle, every read answers as before, so the
  windows, tooltips and export behave exactly as they did. Result: pass (owner-marked 2026-10-23)
- **INSTALL-12. Upgrade from v16 (the header matched to DPS Race).** On a build from before v17
  (`schemaVersion` 16), with two windows, leave the first window's header as shipped and on the second
  set Header → Text → Font outline *Thick outline* and Control size 20; log out, update and log
  in → the first window's title is unoutlined with a drop shadow, its controls are gray at full
  strength in 18px slots (WIN-49 to WIN-51); the second keeps *Thick outline* and size 20;
  `/dump MultiMetersDB.global.schemaVersion` prints `21`. A first window still outlined, white or
  faded means the v17 step did not reach it. (Amended by MM-05, 2026-10-29, the skinning rollout: the stamp is 20 since the v20 skin reset.)
  (Amended by MM-A1, 2026-10-29, the skinning rollout: the stamp is 21 since the v21 chrome reset.) (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: the stamp is 22 since the v22 font flags move, which moves the first window's NONE outline onto *From skin*: with the Skin tab's Font outline on *All text* its title is outlined, and with Font outline *Off* it is unoutlined as described; the second keeps *Thick outline*.) Result: Owner reported pass, 2026-10-31
- **INSTALL-13. Upgrade from v17 (the 30px title bar).** On the first header-match build
  (`schemaVersion` 17), with two windows, leave the first window's Header → Title bar → Header height
  at the shipped 18 and set the second's to 24; log out, update and log in → the first window's
  Header height reads 26 and its bar measures 30px from the frame's top edge to the bar's bottom (WIN-52; no divider since R4-SEP);
  the second keeps 24; `/dump MultiMetersDB.global.schemaVersion` prints `21`. A first window still on
  the short bar means the v18 step did not reach it. (Amended by MM-05, 2026-10-29, the skinning rollout: the stamp is 20 since the v20 skin reset.)
  (Amended by MM-A1, 2026-10-29, the skinning rollout: the stamp is 21 since the v21 chrome reset.) (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: the stamp is 22 since the v22 font flags move.) Result: Owner reported pass, 2026-10-31
- **INSTALL-14. Upgrade from v18 (the ten-row 228px window).** On the 30px-bar build
  (`schemaVersion` 18), with two windows, leave the first window's Window → Height at the shipped 220
  and set the second's to 300; log out, update and log in → the first window's Height reads 228 and,
  with the shipped header and rows and Max rows 0, it draws ten rows (WIN-52), with a few pixels
  under the last one; the second keeps 300; `/dump MultiMetersDB.global.schemaVersion` prints
  `21`. A first window still at 220 showing nine rows means the v19 step did not reach it.
  (Amended by MM-05, 2026-10-29, the skinning rollout: the stamp is 20 since the v20 skin reset.)
  (Amended by MM-A1, 2026-10-29, the skinning rollout: the stamp is 21 since the v21 chrome reset.) (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: the stamp is 22 since the v22 font flags move.) Result: Owner reported pass, 2026-10-31
- **INSTALL-15. Upgrade from v19 (the one-time skin reset, owner ruling O2).** On the build before the
  skinning rollout (`schemaVersion` 19), with two windows, leave the first window as shipped and on
  the second pick Bars → Bar → Bar texture *Blizzard* and Columns → Column header → Font *Morpheus*;
  log out, update and log in → `/dump MultiMetersDB.global.schemaVersion` prints `21`, and on BOTH
  windows every "Use the skin's ..." companion is ticked (Header → Text, Bars → Text, Columns →
  Column header and Tooltip → Text: *Use the skin's font*; Bars → Bar and Tooltip → Bar: *Use the
  skin's texture* and *Use the skin's border*), each picker beside it grayed out and showing the
  skin's value (*Ka0s Oxanium SemiBold*, the *Ka0s Default* bar), while the stored picks are kept
  underneath (untick a companion and *Blizzard* or *Morpheus* comes back on the second window). Both
  windows draw Oxanium and the Ka0s Default bar (SKIN-1). Untick the second window's *Use the skin's texture* → its bars go back to
  *Blizzard* at once; `/reload` → it stays unticked (the reset ran once). No stored color, size,
  outline or thickness moved on either window; the window chrome also moved onto the skin, which is
  the v21 step's (INSTALL-16). A companion left unticked, or a pick rewritten to the skin's,
  means the v20 step did not reach that window. (Amended by MM-A1, 2026-10-29, the skinning rollout: the stamp is 21, and the v21 chrome reset runs
  in the same walk.) (Amended by MM-02, 2026-10-30, the skin library follow-ups: the step no longer seeds the companions before
  LibKa0s's ResetToSkin, which now sets an absent one itself, so re-check that every companion is
  ticked; and the grayed picker shows the skin's value, as the library has always drawn it.) (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: the stamp is 22 since the v22 font flags move, and the skin's value the grayed picker shows is *Ka0s Prototype*, Ka0s Default's face since v1.82.0, where it read *Ka0s Oxanium SemiBold*; both windows draw Prototype.) Result: Owner reported pass, 2026-10-31
- **INSTALL-16. Upgrade from v20 (the one-time chrome reset, the owner's ruling R-3; MM-A1).** On the
  build before MM-A1 (`schemaVersion` 20), with two windows, leave the first window as shipped and on
  the second set Frame → Background and border → Background color mode *Class color* with a red
  Background color, and Header → Controls → Control color mode *Custom color*; log out, update and log
  in → `/dump MultiMetersDB.global.schemaVersion` prints `21`, and on BOTH windows Frame → Background
  and border shows Background color mode and Border color mode on **Skin**, Header → Text shows
  Font color mode on **Skin**, Header → Title bar shows **Use the skin's background** ticked, and
  Header → Controls shows Control color mode and Control hover color mode on **Skin**. Both windows
  wear Ka0s Default's window look (SKIN-1). The second window's swatches still hold the red
  Background color and its control color: set its Background color mode to *Custom color* → the red
  fill comes back at once; `/reload` → it stays on Custom (the reset ran once). A mode left on Class
  or Custom, or a swatch rewritten, means the v21 step did not reach that window. (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: the stamp is 22 since the v22 font flags move.) Result: Owner reported pass, 2026-10-31
- **INSTALL-17. Upgrade from v21 (the font flags onto From skin; MM-01, ruling D-07).** On the build
  before the skin fonts run (`schemaVersion` 21), with two windows, leave the first window's fonts as
  shipped and on the second set Bars → Text → Font outline *Thick outline* and Columns → Column
  header → Text → Font outline *None*; log out, update and log in → `/dump
  MultiMetersDB.global.schemaVersion` prints `22`. On the first window Header → Text, Bars →
  Text, Columns → Column header → Text and Tooltip → Text each show Font outline **From skin**, as
  does Frame → Quick style → Font outline (all surfaces), and its text is outlined (the Skin tab's
  Font outline is *HUD text only*). The second keeps *Thick outline* on its cells and *None* on its column
  labels, and the rest of its flags read From skin. Set the first window's Bars → Text → Font outline
  to *None*, `/reload` → it stays *None* (the move ran once). Result: Owner reported pass, 2026-10-31
- **INSTALL-18. The peeled settings and migration files load (FX-MM-SIZE).** `core/Database_Migrations.lua`, `settings/Schema_Vocab.lua` and `settings/Schema_General.lua` are new, so restart the client fully
  rather than `/reload`. On your usual account, then on a fresh character → no Lua error, `/mm list` still prints every
  page, the General, Visibility and Columns pages draw every row in the order they did, and
  each dropdown still offers its options. A nil dropdown or an empty page means a file loaded out of order. Result:
- **INSTALL-19. Retail only: the Forever client does not list it (MKF-MM-01).** On the Retail client,
  the AddOns list at character select shows **Ka0s Multi Meters**, enabled, and it loads as before. On
  the WoW Forever client, with the same `MultiMeters` folder in its AddOns directory, the AddOns list
  at character select does not show it at all (not grayed out, not "incompatible": absent), and no
  Multi Meters window, minimap button or `/mm` exists in game. The TOC's `## AllowLoadGameType:
  standard` and `## ExcludeLoadGameType: camelot` are what hide it; a Forever list that shows it means
  the client read neither line. Result: pass (owner, 2026-11-24)

## SLASH

- **SLASH-1. Banner and help.** `/mm help` → the help index; every line the addon prints starts with
  one cyan `[MM]`, verb names are yellow. A doubled `[MM][MM]`, a line missing the banner, or a green
  line with a trailing colon (AceConsole's printer) means `core/MultiMeters.lua`'s reclaim of
  `NS.Print` broke. Result: pass (owner-marked 2026-10-10)
- **SLASH-2. Bare `/mm`.** Type `/mm`, then `/mm` followed only by spaces → each opens the settings
  panel on the **Ka0s Multi Meters** landing page, the same as `/mm config`, and prints nothing.
  Result: pass (owner-marked 2026-10-10)
- **SLASH-3. Every verb answers.** Run `/mm help`, `/mm config`, `/mm list`, `/mm version`,
  `/mm get window.frame.width`, `/mm set window.frame.width 520`, `/mm reset window.frame.width`,
  `/mm lock`, `/mm lock off`, `/mm test`, `/mm test on`, `/mm toggle`, `/mm window list`,
  `/mm reset-positions`, `/mm debug`, `/mm debug on`, `/mm debug off`, `/mm diagnostics`,
  `/mm perf help`, `/mm profile`, `/mm export`, then `/multimeters help` and `/mm frobnicate` →
  every verb answers and none errors; `/multimeters` behaves as `/mm`; the unknown verb prints
  `unknown command 'frobnicate'` followed by the index. Result: pass (owner-marked 2026-10-10)
- **SLASH-4. Help and landing page agree.** Compare `/mm help` with the settings landing page → the
  same commands with the same descriptions, including `export` and `profile` (both read
  `NS.COMMANDS`; a difference means someone wrote a second list). Result: pass (owner-marked 2026-10-10)
- **SLASH-5. Version.** `/mm version` → matches the TOC's `## Version` line. Result: pass (owner-marked 2026-10-10)
- **SLASH-6. `set` and `get` target the active window.** With two windows, `/mm set
  window.frame.width 520` → the window the band is on changes and `/mm get window.frame.width` reads
  520; pick the other window in the band and repeat the same command → it now targets the other
  window, with no change to the typed path. `/mm reset window.frame.width` → only that row returns
  to its default. Result: pass (owner-marked 2026-10-10)
- **SLASH-7. CLI refusals and clamps.** `/mm set window.columns.2.width 90` → *Setting not found:
  window.columns.2.width* (a column has no path of its own; columns are edited under Windows →
  Columns); `/mm set window.frame.scale 5` → not refused but clamped to the top of the range, echoing
  `window.frame.scale = 2.00x`; `/mm set nonsense.path 1` → *Setting not found: nonsense.path*.
  `/mm set window.data.sortMode bogus` (a value the parser takes and the row's check refuses) → one
  line *Invalid value for window.data.sortMode* and no `window.data.sortMode = …` echo;
  `/mm get window.data.sortMode` still reads `value`. Result: pass (owner-marked 2026-10-10)
- **SLASH-8. `/mm list` and hidden rows.** `/mm list` → every setting grouped under the same page
  keys the panel uses, with the column list as `window.columns = N shown`; it includes
  `window.frame.minimized`, which the panel does not draw;
  `/mm set window.frame.minimized true` collapses the window. Result: pass (owner-marked 2026-10-10)
- **SLASH-9. `/mm toggle`.** `/mm toggle` → every window flips; `/mm toggle <window name>` (for
  example `/mm toggle Multi Meters #1`) → only that window flips, its name read with case and inner
  spaces kept. Result: pass (owner-marked 2026-10-10)
- **SLASH-10. `/mm lock`.** `/mm lock` twice → it toggles; `/mm lock off` → it sets, printing
  *Windows are unlocked — drag them into place.*; `/mm lock on` prints *Windows are locked.* Result: pass (owner-marked 2026-10-10)
- **SLASH-11. `/mm window`.** `/mm window list` → in the debug console (DIAG-44), one line per window: its name, *Enabled* when it
  is on screen or *Disabled* when hidden, and a count of every column in its list, shown or not
  (`8 Columns` on a fresh window). `/mm window new Raid` → *Window 'Raid' created.*; `/mm window new
  Solo`, then `/mm window copy Raid Solo` → *Copied everything from 'Raid'.* and Solo takes Raid's
  settings (the source is the first word, so a source whose name has a space is copied from Windows
  → General instead); `/mm window delete Solo` → *Window 'Solo' deleted.* with no confirmation (the
  panel's **Delete window…** asks first, WIN-34); `/mm window delete Raid` the same. Result:
- **SLASH-12. `/mm config` in combat.** Enter combat (a dummy is fine), type `/mm config`, then a bare
  `/mm` → each refuses with one gray notice; leaving combat does not open the panel (nothing was
  queued). Result: pass (owner-marked 2026-10-10)
- **SLASH-13. Minimap button, enabled.** Start unlocked: `/mm lock off` (SLASH-10 ends locked).
  Hover the button → the tooltip ends *Left-click: Open settings* / *Right-click: Options menu*. Left-click → the settings panel opens. Right-click → a menu
  titled *Ka0s Multi Meters* with four checkboxes in order, each ticked to match the current state:
  **Enabled**, **Locked**, **Test mode**, **Show window**. Click **Locked** → chat prints *Windows are
  locked.* and the entry reads ticked on reopen. Click **Test mode** → placeholder rows appear; again
  → they go. Click **Show window** → every window hides (or shows, if none was up), as `/mm toggle`.
  Result: pass (owner-marked 2026-10-10)
- **SLASH-14. Minimap button, disabled.** `/mm disable` (or untick **Enabled** in the menu, which
  prints `enabled = false`). Left-click → the panel still opens and nothing prints. Right-click →
  **Enabled** unticked and clickable; **Locked**, **Test mode** and **Show window** grayed, each reading
  *(enable the addon first)*, and not clickable. Tick **Enabled** → the addon comes back, as
  `/mm enable`. Result: pass (owner-marked 2026-10-10)
- **SLASH-15. The key binding is listed.** Key Bindings → AddOns lists a *Ka0s Multi Meters* header with
  one *Toggle meter windows* entry and no key preassigned (`launcher-§6`). Result: pass (owner-marked 2026-10-23)
  Superseded from the 2026-10-24 keybindings run by SLASH-30: the binding moved to a section of its own.
- **SLASH-16. The key toggles.** Bind a key and press it → every meter window hides; press again → they
  show, the same as `/mm toggle`. One press toggles once. Result: pass (owner-marked 2026-10-23)
- **SLASH-17. The key while disabled.** `/mm disable`, then press the key → exactly one chat line
  (*Ka0s Multi Meters is disabled - enable it with /mm enable*), and no window appears. Result: pass (owner-marked 2026-10-23)
- **SLASH-18. The key during a perf capture.** Start a perf capture (`/mm perf start`), then press the
  key → exactly the line `/mm toggle` prints during a capture, once, and the windows do not change.
  Result: pass (owner-marked 2026-10-23)
- **SLASH-19. The key in combat.** Press the key in combat → the windows toggle with no error and no
  taint message (the windows are not secure). Result: pass (owner-marked 2026-10-23)
- SLASH-20 to SLASH-29 were the first cut of the simulator checks (2026-10-23). They moved whole to
  the [SIM](#sim) theme, SLASH-20 to SLASH-28 as SIM-1 to SIM-9 and SLASH-29 as SIM-11, and the
  numbers are retired. SLASH-30 to SLASH-33 follow; the next SLASH check is SLASH-34.
- **SLASH-30. The binding has a section of its own** (run 2026-10-24, SM-MM-KB1). Options →
  Keybindings shows a section titled *Ka0s Multi Meters*, holding the one *Toggle meter windows*
  entry, with no blank spacer row above it and no entry left under *AddOns*. A key bound before the
  update is still bound. Result: pass (owner-marked 2026-10-24)
- **SLASH-31. The two surfaces are one store** (SM-MM-KB2, SM-MM-RV3; rewritten 2026-10-24 for the
  one key button). `/mm config` → General → the strip ends in **Keybindings**, with one *Toggle meter
  windows* row: one key button and Clear, and no second key slot. Bind a key with the button →
  Options → Keybindings → Ka0s Multi Meters shows it; set a second key on the client's page → the
  tab's button reads *<key> +1* the next time it is looked at, and its tooltip names both keys and
  says the other was set on the game's Key Bindings page. Clear removes every key. Under the tab's
  rows the set line reads *Saved for: all characters*; tick *Character Specific Keybindings* on the
  client's page and repeat → it reads *Saved for: this character only*, and both surfaces still
  agree. Result: pass (owner-marked 2026-10-24)
- **SLASH-32. The tab's key toggles, Escape cancels, combat refuses** (SM-MM-KB3, SM-MM-RV3;
  rewritten 2026-10-24 for the one key button). The key bound with the tab's button still toggles
  the windows as SLASH-16 does. Click the key button so it reads *Press a key...*, press Escape →
  the capture cancels and Settings stays open. In combat, click the key button → the outcome line
  reads *Key bindings can be changed after combat.* and no key changes. Result: pass (owner-marked 2026-10-24)

- **SLASH-33. `/mm skin` (MM-01; LibKa0s O.SkinVerb, ruling D-16).** On a profile that already closed
  the first-run picker, `/mm skin` → the **Choose a skin** window opens, the same one a new profile
  shows; preview a skin and close it → the stored skin comes back. `/mm help` lists `skin` right after
  `config` as *Choose a skin: open the skin picker*. In combat, `/mm skin` twice → each time one gray
  line says the picker cannot open during combat, and nothing opens. `/mm disable`, then `/mm skin`
  → one line saying the addon is disabled and naming `/mm enable`, and nothing opens. With another
  Ka0s addon's picker up, `/mm skin` says it is queued and opens when that one closes. Result: Owner reported pass, 2026-10-31
## PANEL

The Windows page is one page per window: the Active window band on top, the nav rail on the left
(General · Frame · Header · Bars · Tooltip · Visibility · Columns), and the entry's tab strip to its
right. Open the panel with `/mm config`.

- **PANEL-1. The Settings tree.** Settings → AddOns → Ka0s Multi Meters → the tree reads General ·
  Windows · Profiles, and nothing else: no Frame, Header, Bars, Tooltip, Visibility or Columns
  entries, nested or not. Result: pass (owner-marked 2026-10-10)
- **PANEL-2. Windows page layout.** Open Windows → the band spans the top; the rail is on the left
  with its seven entries and the page opens on General; the rail's top edge is level with the top of
  the tab art (the tab itself, not the space above it). Result: pass (owner-marked 2026-10-10)
- **PANEL-3. Only the controls scroll.** Rail → Bars, scroll to the bottom of the Bar tab → only the
  controls move; the band, the rail and the tab strip stay put. Result: pass (owner-marked 2026-10-10)
- **PANEL-4. Each entry remembers its tab.** Frame → Size and position, then Bars, then Frame → Frame
  opens on Size and position. Columns → Header background, then General, then Columns → Columns opens
  on Header background. Result: pass (owner-marked 2026-10-10)
- **PANEL-5. The band switches windows and keeps the tab.** With two windows, on Bars → Border pick
  the other window in the band → still on Bars → Border, now showing the other window's values; every
  other entry shows the newly picked window's values on the next visit; pick the first window again →
  the same. Result: pass (owner-marked 2026-10-10)
- **PANEL-6. First show draws correctly.** `/reload`, then open each page for the first time → every
  widget correctly sized, none squashed into a zero-width column, every widget in the same skin as
  your other AceGUI addons. With a skinning addon (ElvUI / AddOnSkins) loaded, the skin also reaches
  the band's window dropdown and the tab strip (both built on first show, like the Defaults button);
  a piece left unskinned is the lazy-build rule failing for it
  ([settings-panel.md](settings-panel.md#eager-category-lazy-body-lazy-defaults-button)). Result: pass (owner-marked 2026-10-10)
- **PANEL-7. Changes apply at once.** On every page and every Windows entry, move one control of each
  type present (checkbox, slider, dropdown, color, edit box) → the window changes immediately, with no
  `/reload`. Result: pass (owner-marked 2026-10-10)
- **PANEL-8. Tab strips fit one row.** `/reload`, open Windows as the first page of the session, then
  visit every entry → from the first frame, the tabs sit in one row to the right of the rail, none
  under the rail and none stacked one per row. At default UI scale no strip wraps: Frame's four, Bars'
  six, Tooltip's six, Header's four, Visibility's three, Columns' three (a wrap is `placeTabs`
  arithmetic, not a copy problem). Result: pass (owner-marked 2026-10-10)
- **PANEL-9. Clicking the current tab.** Click the tab you are already on → nothing at all: no
  flicker, no repaint, no message. Result: pass (owner-marked 2026-10-10)
- **PANEL-10. Rail tooltips and look.** Hover each rail entry → a tooltip saying what the entry holds;
  the rail reads as a tree pane (gold entries, the selected one white on a blue bar), visibly different
  from the gold tabs. Result: pass (owner-marked 2026-10-10)
- **PANEL-11. Tabs survive reuse.** On every page that draws a strip, cycle every tab three times,
  ending on the first; do Columns too, which drives the strip directly rather than through the schema
  renderer → on every pass each tab carries its own label, the selected tab is the one you pressed,
  the body belongs to that tab, and the strip's height does not change. A carried-over label, a
  highlight on the wrong tab or a moving height is the tab pool handing back a half-dressed frame
  (invisible to every headless check). No Lua error. Result: pass (owner-marked 2026-10-10)
- **PANEL-12. Tab art.** Look at any strip → a flat backing with the active tab drawn darker. Record
  whether it reads as tabs or wants Blizzard's tab atlas; changing it is a
  `LibKa0s/OptionsWidgets.lua` change, not a Multi Meters one. Result: pass (owner-marked 2026-10-10)
- **PANEL-13. Entry shapes.** Visit each entry → the tabs read, in order, each holding the rows named:
  **Frame**: General (Lock this window, Keep on screen, then the four *(all surfaces)* rows), Size and
  position (Width, Height, Scale, Opacity, Frame strata, Padding), Background and border (a
  *Background* heading with Background color and Background color mode, then a *Border* heading with
  Border style, Border thickness, Border color and Border color mode), Row (Maximum rows, Row height,
  Row spacing, Growth direction, Always show yourself, Highlight yourself, Highlight on mouseover,
  Alternating background); it opens on General, where *Font outline (all surfaces)* shows **None**
  on a fresh profile. **Bars**: Bar, Background, Border, Text content, Text style, Icons; none of the
  Row rows above appears on Bars (their paths are `window.rows.*`, and `/mm get window.rows.height`
  answers). **Header**: Title bar (Show title bar (gone since TB-MM, 2026-12-14; PANEL-65), Alignment, Header height, Header background, Use
  the skin's background; the divider rows are gone since R4-SEP), Title text (the face the window's name is drawn in: Font, Font size, Text color,
  Text color mode, Font outline, Text shadow; the name itself is typed on Windows → General), Controls,
  Button style (an *Icon* heading with Reveal controls on hover beside Control size; a *Color* heading
  with Control color and Control color mode on one line and Control hover color and Control hover
  color mode on the next; an *Opacity* heading with Control opacity beside Control hover opacity).
  **Tooltip**: General (Tooltip side, formerly Tooltip anchor, whose choices TIP-23 checks (AD-92-MM), Tooltip scale, X offset (px), Y offset (px), Hide
  tooltips in combat), Bar, Bar background, Bar border, Text, Contents (Show spell breakdown, Maximum
  spells, Show targets, Maximum targets, Name the killer, Name the killing spell, Show all statistics on name hover).
  **Visibility**: Where to show this window (the seven contexts: Dungeons, Raids, Arenas,
  Battlegrounds, Delves, Scenarios, Open world), When to hide this window (Hide when solo, Hide in
  vehicles, Hide when mounted, Hide when skyriding, Hide on flight paths, Hide in player housing, Hide
  in pet battles, Hide while dead), Combat (Hide in combat, Hide out of combat). Each tab label appears
  once, and no row sits on a tab other than the one named here. Frame has no Header controls tab, no
  Reset position button, no Show resize grip and no Minimized checkbox; Header has no Column headers
  tab. Stored paths did not move with the rows: `/mm get window.text.size` and `/mm get
  window.frame.closeButton` still answer (the close row keeps its older key; there is no
  `showClose`). (Amended by MM-A1, 2026-10-29, the skinning rollout: Use the skin's background under Title bar.) Result: pass (owner-marked 2026-10-30)
- **PANEL-14. The Controls tab reads like the strip.** Header → Controls → each checkbox draws its
  control's own icon between the tick box and the words, and the rows run in the strip's left-to-right
  order: the segment line (no icon), export, reset, segment picker, settings, lock, minimize, close.
  Each icon matches the header's; a missing icon means `NS.Icon` answered nil for that art name.
  Result: pass (owner-marked 2026-10-10)
- **PANEL-15. The General page.** Open General → it is first in the tree, draws no window band, and
  its strip reads **[ Master controls ][ Behavior ][ Statistic colors ]**. Master controls holds
  Enable Multi Meters, General visibility, Master scale, Master alpha, Lock frame, Debug console,
  Minimap button and Test mode (the last two paired on one line below Lock frame / Debug console),
  then the **Reset position** / **Reset all settings** pair and one sentence saying what each reaches,
  with no paragraph under it. No second Test mode, Debug console or *Debug* heading anywhere; no tab
  named General, Data, Maintenance or Export; no Reset meter data button on this or any page. Result: pass (owner-marked 2026-10-10)
- **PANEL-16. Master scale and alpha.** With a window at Frame → Scale 0.8, set General → **Master
  scale** to 0.5 → the window draws at 0.4; back to 1.0 → every window is exactly the size it was set
  to. **Master alpha** behaves the same way over each window's opacity. Result: pass (owner-marked 2026-10-10)
- **PANEL-17. Behavior is addon-wide.** With two windows, change General → Behavior → **Merge pets
  into their owner** and **Refresh interval (seconds)** → every window follows, not only the selected one.
  Result: pass (owner-marked 2026-10-10)
- **PANEL-18. The Minimap button toggle.** Untick General → **Minimap button** → the button leaves
  the minimap immediately; tick it → it returns at the angle it was dragged to, and
  `/mm get global.minimap.shown` reads `true`. Switch profiles → the button neither moves nor
  reappears. General → **Reset all settings** → it stays hidden if it was hidden. With Master
  controls open, `/mm set global.minimap.shown false` → the button hides and the **Minimap button** box
  unticks without a click; `/reload` → still hidden; `/mm set global.minimap.shown true` → it returns.
  Result: pass (owner-marked 2026-10-10)
- **PANEL-19. The statistic palette.** General → Statistic colors → one swatch per statistic in the
  catalog's colors, with a note saying where they are worn (check the note is true). Change Damage's
  swatch → all four palette surfaces move together: Bars → Bar color mode Per-statistic, Bars → Text
  style color mode Per-statistic, the Columns header text and background modes, and the Damage line of
  a name tooltip (which wears the palette always). General's **Defaults** → the shipped colors return.
  Result: pass (owner-marked 2026-10-10)
- **PANEL-20. The five text controls, four surfaces.** Bars → Text → Font, Header → Text, Columns
  → Header text and Tooltip → Text each carry a font picker, font outline, text shadow, text color and
  a **Text color mode**: Class / Per-statistic / Custom on Bars, Columns and Tooltip; Class / Custom
  only on Header → Text (no Per-statistic, as in WIN-20). Walk each mode the surface offers on
  each page → only that surface changes (the cells; the title and session line; the "Player | Damage
  | Healing" strip; a hovered tooltip). Per-statistic means: each cell its own column's color, the
  tooltip the hovered column's, and each column label its own column's. Columns → Header background
  has a Background color mode of Class / Per-statistic / Custom, where
  Per-statistic paints one rectangle per label; Header → Title bar's background is a plain color with
  no mode. The configured opacity survives every mode (a tint, not a slab). A control that moves the
  wrong surface means two groups share a key. Result: pass (owner-marked 2026-10-10)
- **PANEL-21. Class color on each surface.** Set Text color mode to Class on each page → Bars → Text
  style colors each row by its own class (a mixed grid is multi-colored); Tooltip → Text takes the
  hovered player's class (hover two classes); Header → Text and Columns → Header text take your
  own class. With Bars → Text → Font → **Text opacity** at 50% and mode Class → the text stays
  half-transparent. Result: pass (owner-marked 2026-10-10)
- **PANEL-22. The four meta rows.** Frame → General carries Color mode, Bar texture, Font and Font
  outline, each marked *(all surfaces)*. Set **Color mode (all surfaces)** to Per-statistic → the six
  surface dropdowns follow (Bars → Bar, Bars → Background, Columns → Header text, Columns → Header
  background, Tooltip → Bar, Tooltip → Bar background); the three text modes (Bars → Text → Font,
  Tooltip → Text, Header → Text) do not move. Set one of the six back to Custom → only that one
  changes. The bar texture reaches the grid and the tooltip; the font and outline reach the cells,
  both header strips and the tooltip (with each surface's *Use the skin's ...* unticked: while it is
  ticked the surface draws the skin's and the broadcast pick waits behind it). The tab also holds
  **Use the skin's texture (all surfaces)** and **Use the skin's font (all surfaces)**: untick the font
  one → the four surfaces' *Use the skin's font* untick together (Header → Text, Bars → Text,
  Columns → Column header, Tooltip → Text); tick it → all four tick. The texture one does the same for
  Bars → Bar and Tooltip → Bar's *Use the skin's texture*. (Amended by MM-05, 2026-10-29, the skinning rollout: the two companion broadcasts
  and the companions over the pickers.) Result: pass (owner-marked 2026-10-30)
- **PANEL-23. Media pickers see late-registered media.** Load a media pack that registers fonts,
  borders and bar textures (SharedMedia_MyMedia or similar), then open all eleven pickers: Frame →
  General's Font and Bar texture, Frame → Border style, Bars → Texture and Border style, Tooltip → Bar
  texture and Bar border style, and the font picker on Bars → Text → Font, Header → Text, Columns
  → Header text and Tooltip → Text → each list holds a name that could only have come from the pack. A
  plausible-looking stock list is not a pass: nine of these rows are built by LibKa0s-Options' schema
  composers, and a composer holding a list built before the pack registered fails silently. In each
  font picker every name is drawn in its own face, not all in the default one. First untick each
  surface's *Use the skin's ...* (or the two Quick style broadcasts): a picker governed by a ticked
  companion is grayed out and does not open. (Amended by MM-05, 2026-10-29, the skinning rollout: the companions disable the pickers they
  govern.) Result: pass (owner-marked 2026-10-30)
- **PANEL-24. The Border dropdown is flush, whoever loaded last.** Open Frame → Border style and
  Tooltip → Bar border style → the closed control's left edge is flush with the controls stacked with
  it (no ~42px gap), and opening it still draws a border preview per row on hover. Then enable KickCD,
  PanelMaster, AbsorbTracker and ConsumableMaster alongside, walk every addon's Border dropdown, change
  the load order (disable and re-enable addons, or rename a folder), `/reload` and walk them again →
  all five addons look the same on both passes (`LSM30_Border` is one process-wide AceGUI slot, now
  registered once by LibKa0s). A dropdown that differs, or changes with load order, is the finding. No
  Lua error. Superseded from 2026-11-01 by PANEL-58: `LSM30_Border` is no longer drawn at all.
  Result: pass (owner-marked 2026-10-10)
- **PANEL-25. Which pages have Defaults.** Open each page → General and Windows carry a **Defaults**
  button in the page header and Profiles does not. On Windows the one button acts on the entry on
  screen: Frame, Header, Bars, Tooltip, Visibility, Columns, or General, where it restores nothing
  (PANEL-27). Result: pass (owner-marked 2026-10-10)
- **PANEL-26. Defaults reaches the whole entry.** On each of Frame, Header, Bars, Tooltip, Visibility
  and Columns, change a value on a tab that is not showing, switch tabs, press **Defaults**, switch
  back → your change is gone too. On Columns, stay on the block editor tab, change a value on Header
  text or Header background without visiting it, press Defaults → it is reset as well. Result: pass (owner-marked 2026-10-10)
- **PANEL-27. Defaults stays on its entry and window.** With two windows and the first active: change
  Frame → Size and position → Width and Header → Title bar → Header height; select Frame and press
  Defaults → only the Frame rows reset, on the active window only (Header height keeps your value; the
  other window is unchanged). With `/mm debug on`, the press logs one `[Set] reset <page>: N rows` line
  with no `[Set] <path> = …` lines under it, and a second press logs `0 rows`. With Windows → General
  selected, click Defaults → nothing changes and one line says General has no settings to restore;
  the window keeps its name. Result: pass (owner-marked 2026-10-10)
- **PANEL-28. Panel and CLI stay in step.** With the Frame entry open, `/mm set window.frame.width
  640` → the Width slider moves to 640 without reopening the page; move the slider → `/mm get
  window.frame.width` reports the new value. Result: pass (owner-marked 2026-10-10)
- **PANEL-29. An open page locks in combat.** Open Windows on a tabbed entry (then repeat with Columns
  open), enter combat (a dummy is fine) → a gray cover reading *Settings are locked during combat.*
  falls over the whole page, band, rail and tab strip included; one gray chat line says settings are
  locked; a rail entry, a tab, a widget, a block glyph, a drag handle and the Defaults button all do
  nothing; the Settings window stays open; no Lua error. Leave combat → the cover lifts on its own and
  the page shows current values on the entry you were on. Result: pass (owner-marked 2026-10-10)
- **PANEL-30. Every page mid-combat from the Blizzard sidebar.** Close the Settings window, enter
  combat, open Settings → AddOns → Ka0s Multi Meters from the Blizzard sidebar, walk General, Windows
  and Profiles → each shows the gray cover with nothing drawn under it (on Windows the band, rail and
  strip too); the Settings window stays open; no `ADDON_ACTION_BLOCKED` and no `C stack overflow`;
  exactly one gray *settings are locked during combat* line for the whole walk. Still in combat, with
  the page open, click an action-bar button → it fires, with no *Interface action failed because of an
  AddOn*. After combat the page on screen draws without a click. "Two pages covered and one rendering"
  is the failure. Result: pass (owner-marked 2026-10-10)
- **PANEL-31. The Windows → General entry.** Rename the window in the name box and press Enter, click
  **New window**, **Duplicate window**, then **Delete window…** and confirm; then under *Copy settings
  from* pick the other window as Source window and Bars under Settings to copy, and click **Copy** → the
  entry shows one tab, General; each act works, and the band follows a new or duplicated window; the
  copy changes only the active window's Bars settings. Result: pass (owner-marked 2026-10-10)
- **PANEL-32. Columns: drag by the handle.** Out of combat, Windows → Columns → hover a block's handle
  → it turns gold and says *Drag to reorder*. Drag a block from the bottom of the ticked group to the
  top by its handle → the window's columns reorder at once and the page shows the new order. The
  handle is the full-height strip down the block's left edge; pressing anywhere else starts no drag.
  If the drag does nothing, `/mm debug on` and retry: `[Blocks] grab N at y=…` on press and
  `[Blocks] drop N -> M (R rows)` on release (no `grab`: the press missed the handle; `grab` without
  `drop`: no release path fired; `0 rows`: the cursor read did not move). Result: pass (owner-marked 2026-10-10)
- **PANEL-33. Columns: drag feedback.** During a drag → a copy of the block follows the cursor,
  including past the top and bottom of the list; the source row fades; a gold insertion line marks
  the landing spot; the list never reflows under the pointer. Result: pass (owner-marked 2026-10-10)
- **PANEL-34. Columns: tick and untick.** Untick a middle block → it drops to the top of the unticked
  group, just below the rule, and the window loses that column. Re-tick it → it lands at the end of the
  ticked group and reappears as the rightmost column. Result: pass (owner-marked 2026-10-10)
- **PANEL-35. Columns: the rule clamps a drag.** An unticked block has no handle. Drag a ticked block
  toward the unticked group → the insertion line stops at the rule and the block stays ticked (a
  clamped drop writes nothing, so the line stopping is the only feedback). Result: pass (owner-marked 2026-10-10)
- **PANEL-36. Columns: the last column stays.** Untick down to one column, then untick that one →
  refused with *A window must keep at least one column.* Result: pass (owner-marked 2026-10-10)
- **PANEL-37. Columns: one label, one glyph.** After each drag, tick and untick → every block shows one
  name and one glyph (no "DamageDeaths" overprint, no tick crossed by a cross), and clicking a glyph
  toggles the statistic you clicked. Result: pass (owner-marked 2026-10-10)
- **PANEL-38. Columns: drag twice.** Drag, drop, then drag again → the second drag works like the
  first and no carried copy is left floating over the list. Result: pass (owner-marked 2026-10-10)
- **PANEL-39. Columns: Defaults.** Reorder and untick, then press Columns' **Defaults** → the shipped
  statistics come back, ticked and in shipped order, along with the header text and background rows;
  with `/mm debug on` the console logs `[Set] reset columns: N rows`, the column list counted as one
  row. Result: pass (owner-marked 2026-10-10)
- **PANEL-40. Columns: no leftovers.** With `/mm debug on`, after every drag and every Defaults → no row
  shows two names stacked and no drag handle appears anywhere that is not a block (not by the intro
  text, not on the scrollbar). Each repaint prints, in this order, `[Blocks] released N handles, M
  boxes` and `[Blocks] released N blocks` for the list going away (skipped when there was none),
  `[Columns] paint window=N`, then `[Blocks] painted N rows, M draggable, K boxed, boundary=…` for the
  new one. The blocks and handles released always equal the rows and draggable handles the repaint
  before it painted. Result: pass (owner-marked 2026-10-10)
- **PANEL-41. Columns: glyph tooltips.** Hover a tick and a cross → each says what a click will do:
  *Click to hide this column* / *Click to show this column*. (Amended by AD-92-MM, 2026-11-18: the
  tooltip opens where the drag handle's *Drag to reorder* opens, beside the settings panel with its
  top level with the block, no longer at the glyph's top-right corner; the page is on the Settings
  canvas, which the placement rule does not bind, so this matches the library's handle.) Result:
- **PANEL-42. Columns: tabs and leaving mid-drag.** The strip reads Columns, Header text, Header
  background, and the page opens on Columns; Header text shows only the header-font rows and Header
  background only its color pair, with no section heading of their own. Drag a block, drop it, and
  click Header text at once → no handle or block survives onto that tab, and with `/mm debug` the
  `[Blocks] released N blocks` line comes before its repaint. Then start a drag and, holding the
  mouse, click Frame on the rail; release → Frame shows no drag handle on any row; back on Columns
  every block is there in a readable order and dragging still works. Result: pass (owner-marked 2026-10-10)
- **PANEL-43. Columns: the library drag.** Drag a block from the middle of the ticked group to a lower
  slot → the insertion line is in the list's own color and the order changes on the page and in the
  window. Switch the band to another window and drag in its Columns → it draws its own line, not a
  leftover. After the drop, idle frame time with the page open is what it was before the drag (no row
  `OnUpdate` left armed). Result: pass (owner-marked 2026-10-10)
- **PANEL-44. Columns: a drag held into combat.** Out of combat start a handle drag, pull a dummy while
  holding it, drop → refused with *Columns cannot be changed during combat.* and the columns do not
  change. No Lua error. Result: pass (owner-marked 2026-10-10)
- **PANEL-45. A color drag is throttled.** With `/mm debug on` and the console open, set Bars → Bar →
  Bar color mode to **Custom color**, click **Bar color** and drag around the picker for about three seconds →
  the window's bars recolor while you drag, not only on release, with no per-frame stutter; the
  console shows `[Set] window.bars.customColor = …` lines at about twenty a second, not one per frame.
  **Cancel** → the color from before the drag returns at once. Result: pass (owner-marked 2026-10-10)
- **PANEL-46. Switching windows does not leak.** With two windows, open Windows, then `/run
  collectgarbage() print(collectgarbage("count"))`. Switch the band between the two windows 30
  times and run the same line; repeat the 30 switches and read it again → the figure does not climb
  with each round of 30 (a few KB of noise is fine). `/framestack` over the band → exactly one
  Dropdown under it. No `SetParent` or `Release` error. Result: pass (owner-marked 2026-10-10)
- **PANEL-47. The panel still opens once the descriptor names the addon folder.** On LibKa0s v1.67.0
  the Options descriptor passes `addonName` (LibKa0s#42). Log in with `/mm debug on`, open `/mm config`
  and visit General, every Windows tab and Profiles → each page renders as before, with no Lua error on
  load or on open, and no `[Cfg] help art:` line in the console (no list here carries help marks, so the
  change is latent). Result: pass (owner-marked 2026-10-10)
- **PANEL-48. A structural refresh keeps the scroll position.** On LibKa0s v1.73.0 (Options minor 29)
  a refresh that rebuilds a page keeps where it was scrolled. Open a long page, scroll partway down,
  then trigger a structural refresh (for example add or remove a column on the Windows page) → the
  page redraws at the same scroll position, not back at the top. Result: pass (owner-marked 2026-10-23)
- **PANEL-49. The Frame strata tooltip (SM-MM-ZS, 2026-10-24).** Windows → Frame → hover **Frame
  strata** → the tooltip is the library's shared strata text: Background and Low under most of the
  interface, Medium the default, High over other windows in the Settings window's layer, then a
  second sentence that Dialog and above also cover confirmation dialogs, the debug console and the
  Settings window. The four choices (Low, Medium, High, Dialog) and the stored value are unchanged.
  Result: pass (owner-marked 2026-10-24)
- **PANEL-50. The settings-layout pass keeps every setting (SM-MM-LY, item 020, 2026-10-24).** Before
  updating, note a few non-default values on each Windows entry (for example Width, Lock this window,
  Row height, Show fight name, Bar color mode, Death timestamps, Tooltip X offset, one Visibility
  rule and a Column header font) and General's Master opacity. Update, `/reload`, and open the
  settings → every value reads as you left it, on its new tab; no setting is missing, none has
  changed its default (press nothing yet), and a value changed on its new tab survives another
  `/reload`. Older checks in this file that name a retired tab (Frame → General, Header → Button
  style, Bars → Background / Border / Text content / Text style, Tooltip → Bar background / Bar
  border, Visibility → Where to show this window / When to hide this window, Columns → Header text /
  Header background) mean the tab that now holds the row: PANEL-51 to PANEL-57 give the map.
  Result: pass (owner-marked 2026-10-24)
- **PANEL-51. General page (item 020).** General → Master controls reads *Master scale* beside
  **Master opacity**. Statistic colors → the note under the swatches names Windows > Bars > Bar,
  Windows > Bars > Text and Windows > Columns > Column header. Result: pass (owner-marked 2026-10-24)
- **PANEL-52. Windows band and General entry (item 020).** The band shows the Active window picker
  with **New window** beside it; clicking it creates a window and the band follows it. The General
  entry shows Window name, then **Duplicate window** and **Delete window…** on one line, then Copy
  settings from. Hover Source window → "The window to copy from. Pick what to copy beside it, then
  press Copy."; hover Copy → "Copy the chosen settings from the source window onto this one.".
  Settings to copy lists Everything, Frame and header buttons, Rows, Title bar and title text, Bars,
  Bar text and death timestamps, Icons, Tooltip, Visibility, Column list, Sort and segment; copying
  *Frame and header buttons* from a window with different header buttons copies the buttons. Hover
  the page's Defaults → "Restore every tab of the entry selected on the left, for the window in the
  band, to its defaults." then the Columns and General clauses. (Amended by the 2026-12-09 settings
  rework: the tooltip now ends "The General page's Defaults also unlocks every window.", and Settings
  to copy is unchanged; PANEL-62 checks the new sentence.) Result: pass (owner-marked 2026-10-24)
- **PANEL-53. Frame (item 020).** The strip reads Size and position, Quick style, Background and
  border, Rows, and the entry opens on Size and position: a *Geometry* heading (Width | Height,
  **Window scale** | **Window opacity**, Padding) and a *Placement* heading (Lock this window | Keep on
  screen, then Frame strata alone on its line). Hover Window scale and Window opacity → each ends
  "Multiplied by Master scale (or Master opacity) on the General page > Master controls.". Quick
  style holds only the six "(all surfaces)" rows under *All surfaces*: the four broadcasts, then Use
  the skin's texture and Use the skin's font (amended by MM-05, 2026-10-29). Rows has *Grid* (Row height |
  Row spacing, Maximum rows | Growth direction, Always show yourself) and *Highlighting* (Highlight
  yourself, Use the skin's row marker | Highlight on mouseover, Alternating background, whose tooltip
  points to Windows > Bars > Bar, Use the skin's row stripe). (Superseded in part by PANEL-62, the
  2026-12-09 settings rework: Size and position's headings are *Size*, *Position* and *Layer*, and
  Highlight on mouseover is last under *Highlighting*.) Result: pass (owner-marked 2026-10-30)
- **PANEL-54. Header (item 020).** The strip reads Title bar, Title text, Controls. Title bar → *Layout*
  shows Show title bar | **Title bar height** (Show title bar gone since TB-MM, 2026-12-14; PANEL-65), and *Background* shows **Title bar background**, then
  **Use the skin's background** on its own line, ticked (the swatch is not grayed). Title
  text → Font, Font size, **Font color** | **Font color mode**, **Font flags** | **Font shadow**, then
  **Text alignment** alone on the last line, with **Use the skin's font** on its own line after the
  block (ticked, the Font picker grayed); hover Font → "Font for the window's title and the fight
  name beside it.". Controls → *Shown* (**Show fight name** first, then the seven icon toggles; hover
  Show segment picker → it names Show fight name and no longer promises a clickable session line),
  *Size* (Control size), *Color* (the two color pairs), *Opacity* (Reveal controls on hover alone, then
  Control opacity | Control hover opacity). Every control still does what it did. (Amended by MM-05, 2026-10-29, the skinning rollout: the
  companion under Title text.) (Amended by MM-A1, 2026-10-29, the skinning rollout: the title bar's companion; every color mode on the tab opens
  on Skin, Class color, Custom color.) (Amended by FS-MM-FLIP and FS-MM-FIX, 2026-11-01: Title text also carries **Use the skin's shadow** and, after Text alignment, **Use the skin's alignment**, which grays Text alignment while ticked.) (Superseded in part by PANEL-62, the 2026-12-09 settings rework: the strip reads Title bar, **Text**, Controls, and Controls ends on one *Size and opacity* heading after *Color*.) (Superseded in part by PANEL-78: the Title bar tab has no headings, and its swatch is Background color.) Result: Passed (owner, 2026-11-02)
- **PANEL-55. Bars (item 020).** The strip reads Bar, Text, Icons. Bar → *Fill* (the bar rows with
  **Use the skin's texture** after them, fill direction, Animate bar fills), *Background* (the three
  bar background rows) and *Border* (**Show border** leads, then style, thickness, color and its mode,
  and **Use the skin's border**). Text → *Content* (Left text | Right
  text, Number format | **Maximum name length (0 = no limit)**; no Death timestamps here) and *Style* (the font rows
  with Font color / Font color mode / Font flags / Font shadow and **Use the skin's font**, then Text
  opacity). Hover Bar color mode, Bar background color mode and Font color mode → each ends
  "Per-statistic colors are set on the General page > Statistic colors.". (Amended by MM-05, 2026-10-29, the skinning rollout: the three
  companions.) (Superseded in part by PANEL-62, the 2026-12-09 settings rework: Text's second heading
  is *Font*, its three *Use the skin's ...* rows sit together and Text opacity is last.) Result: pass (owner-marked 2026-10-30)
- **PANEL-56. Tooltip (item 020).** The strip reads General, Contents, Bar, Text. General shows **X
  offset** | **Y offset**. Contents → *Breakdown* (spells and targets), *Deaths* (**Death
  timestamps** alone on its line, then Name the killer | **Name the killing spell**) and *Player name*
  (**Show all statistics on name hover**); changing Death timestamps changes the Deaths tooltip and
  the window's death list, and Tooltip's Defaults puts it back (Bars' Defaults no longer does). Bar →
  *Fill* (with **Use the skin's texture** and **Line spacing**), *Background* (Background color,
  Background color mode, Background opacity) and *Border* (Border style, Border thickness, Border
  color, Border color mode, **Use the skin's border**). Text → the canonical font labels and **Use the
  skin's font**. (Amended by MM-05, 2026-10-29, the skinning rollout: the three companions.)
  (Superseded in part by PANEL-62, the 2026-12-09 settings rework: Contents has no *Player name*
  heading, its row closes *Breakdown*, and Bar → *Background* reads Background color | Background
  color mode, Use the skin's color | Background opacity.) Result: pass (owner-marked 2026-10-30)
- **PANEL-57. Visibility and Columns (item 020).** Visibility shows one tab, **Rules**, with *Show in*
  (the seven contexts), *Hide when* (the eight hide rules) and *Combat* (the two combat rules); every
  rule still hides and shows the window as before. Columns' strip reads Columns, **Column header**;
  Column header shows a *Text* heading over the font rows (with **Use the skin's font**, amended by
  MM-05, 2026-10-29) and a *Background* heading over the background pair, with no heading repeating
  the tab name. Leaving the Columns tab mid-drag still
  leaves no handle behind (PANEL-42). (Superseded in part by PANEL-62, the 2026-12-09 settings rework:
  Columns' strip reads **Column list**, Column header, and Column header's first heading is *Font*.)
  Result: pass (owner-marked 2026-10-30)
- **PANEL-58. The font and border pickers are the skinned `Ka0sMedia_*` rows (M3-MEDIA, 2026-11-01).**
  Pick any skin other than Ka0s Default. Open Frame → Quick style → **Font (all surfaces)** → the closed
  row shows the chosen face, the pull-out wears the skin and every entry draws in its own face, on the
  first open as on the second. Pick a face → the window's text changes. Open Frame → Background and
  border → **Border style** → the row's left edge is flush with the controls stacked with it, the
  pull-out wears the skin and every entry shows its border swatch. Pick a border, then **None** → the
  window's edge follows each pick. Third-party LibSharedMedia media still lists. No Lua error. Result:
- **PANEL-59. A press outside an open picker closes it (R4-RV, LibKa0s R4-L1).** Open Frame → Quick
  style → **Font (all surfaces)** so its pull-out is open, then left-click an empty part of the settings
  page → the pull-out closes, and the press does nothing else. Open it again and click another dropdown on
  the page → the first pull-out closes and the second opens. Open **Border style** and scroll its list
  or click its scrollbar → it stays open; pick an entry → it closes on the pick as before. Repeat once
  in combat → the same. Another addon's AceGUI dropdown outside a Ka0s window keeps its own behavior.
  No Lua error. Result:
- **PANEL-60. Columns: glyph tooltip through the library (RV124A-MM, LibKa0s v1.124.0).** Settings →
  Columns, hover a tick, then a cross → each opens one line, *Click to hide this column* / *Click to
  show this column*, in the same place and color as PANEL-41 (beside the settings panel, level with the
  block, where the drag handle's *Drag to reorder* opens). Move off → it hides. Slide from a glyph
  straight onto the drag handle beside it → the handle's tooltip opens and stays up. Repeat with the
  skin's Scope **Ignore settings panel** ticked → the line keeps the stock tooltip color. Fail: a
  tooltip at a corner of the glyph, a second line, a tooltip left pinned after leaving, the handle's
  tooltip closed, or a Lua error. Result:
- **PANEL-61. A note sits one row gap from what it describes (RV-MultiMeters, LibKa0s#127, v1.129.0).**
  Settings → Windows → Columns, the Column list tab → the explanatory line ("Every statistic this build
  offers...") sits one row gap (8 px, the gap between two schema rows) above the first block, a little
  tighter than before (10). Settings → General → Statistic colors → the note under the swatches ("These
  colors are worn wherever...") sits the same one row gap under the last swatch row, where it sat about
  twice that (18). Fail: either line flush on what it describes, a visibly larger gap than between two
  rows, or a Lua error. Result:
- **PANEL-62. The 2026-12-09 settings rework (docs/settings-rework/2026-12-09/).** On a fresh profile:
  General → Behavior shows a *Meter data* heading over Merge pets into their owner | **Refresh interval
  (seconds)**, then *Simulator* over Simulation step delay (seconds); nothing on the tab is unheaded.
  Hover General's **Defaults** → "Restore Master controls, Behavior, Statistic colors and Skin to their
  shipped values. This unlocks every window and ends Test mode and Sim mode. Minimap button is kept.
  Key bindings are not changed.". Lock every window, turn Test mode on, untick Minimap button, press
  General's Defaults → every window is unlocked, Test mode is off and the minimap button stays hidden;
  repeat with `/mm sim start dungeon` running → the simulation ends. Hover the Windows page's
  **Defaults** → it ends "The General page's Defaults also unlocks every window.". Windows → Frame →
  Size and position: *Size* (**Width (px)** | **Height (px)**, Window scale | Window opacity, **Padding
  (px)**), *Position* (Lock this window | Keep on screen), *Layer* (Frame strata). Frame → Rows → *Grid*
  (**Row height (px)** | **Row spacing (px)**, ...) and *Highlighting* (Highlight yourself | Use the
  skin's row marker, Alternating background | Use the skin's row stripe, Highlight on mouseover). Header
  → the strip reads Title bar, **Text**, Controls; Title bar shows **Title bar height (px)**; Controls →
  *Shown*, *Color*, then *Size and opacity* (**Control size (px)** alone, Reveal controls on hover alone,
  Control opacity | Control hover opacity); no *Size* or *Opacity* heading of its own. Bars → Text →
  *Content* (hover **Number format** → it names the cells and the tooltip; **Maximum name length
  (0 = no limit)**) and *Font* (Font | Font size, Font color | Font color mode, Font flags | Font shadow,
  Use the skin's font | Use the skin's color, Use the skin's shadow | Text opacity); Bars → Icons shows
  **Icon size (px)**; Bars → Bar → Border and Frame → Background and border → Border show **Border
  thickness (px)**. Tooltip → General shows **X offset (px)** | **Y offset (px)**; Contents → *Breakdown*
  (Show spell breakdown | **Maximum spells (0 = all)**, Show targets | Maximum targets, then Show all
  statistics on name hover alone) and *Deaths*, no *Player name* heading; Bar → *Fill* ends with **Line
  spacing (px)**, *Background* reads Background color | Background color mode, Use the skin's color |
  Background opacity, *Border* shows **Border thickness (px)**. Columns → the strip reads **Column list**,
  Column header (the breadcrumb no longer says Columns > Columns), and Column header's headings are
  *Font* and *Background*. Every setting keeps the value it had before the update. Fail: a heading or
  label still in its old words, a row on another tab, a value reset by the update, or a Lua error.
  Older checks in this file that name a renamed tab or heading (Header → Title text, Bars → Text
  style, Columns' Columns tab) mean the one this check names. (Amended by FF-2, 2026-12-15: the Defaults
  tooltip names Window too, "Restore Master controls, Behavior, Statistic colors, Window and Skin ...";
  PANEL-66 checks it.) Result: pass (owner-marked 2026-12-10)
- **PANEL-63. A confirmation accepted in combat is refused (LG, LibKa0s v1.130.0 `O.RefuseInCombat`;
  options-ui-§2).** With two windows, open Windows → General → **Delete window…** out of combat and leave
  the popup up; pull a training dummy, then press **Yes** → the window stays, one gray *settings are
  locked during combat* line prints, and pressing **Yes** on a second such popup in the same pull prints
  nothing more. Repeat with General → **Reset all settings**, and with `/mm resetall` typed mid-pull → the
  popup opens, **Yes** changes nothing and the extra window survives. Out of combat both still act. Fail:
  a window deleted or the profile reset mid-pull, a combat sentence in other words beside the gray line,
  or a Lua error. Result: pass (owner-marked 2026-12-10)
- **PANEL-64. Every Header row says it needs the title bar (RV-MM, LibKa0s#135 MM-RV130-1;
  options-ui-§21).** Windows → Header → Title bar: hover **Title bar height (px)**, **Title bar
  background** and **Use the skin's background** → each tooltip ends *Needs Show title bar.*; **Show
  title bar** itself has no such tail. On the Text tab hover every row (Font, Font size, Font color, its
  mode, Font flags, Font shadow, the three *Use the skin's ...* rows, Text alignment) and on the Controls
  tab every row (the eight *Show ...* rows, the four color rows, Control size, Reveal controls on hover
  and both opacity sliders) → each ends *Needs Show title bar (Header > Title bar).*, once. Untick Show
  title bar → the title, its text and every control are gone from the window, as the tooltips say; tick
  it again. Fail: a Header row with no tail, a tail twice, the wrong form for its tab, or a Lua error.
  (Withdrawn by TB-MM, 2026-12-14: Show title bar and every tail it gave are gone, the owner's ruling
  D3; PANEL-65 checks the page now.) Result: pass (owner-marked 2026-12-16)
- **PANEL-65. No Show title bar row, and no row says it needs one (TB-MM, the owner's ruling D3).**
  Windows → Header → Title bar: *Layout* holds **Title bar height (px)** alone, with no **Show title
  bar** row; *Background* is unchanged. Hover every row on the Title bar, Text and Controls tabs → no
  tooltip mentions *Show title bar*. `/mm set window.header.show false` → refused (no such setting), and
  the title bar stays. Fail: a Show title bar row, a tooltip naming it, a write that
  hides the title bar, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **PANEL-66. General → Window holds the fade (FF-2, LibKa0s#98, LibKa0s v1.134.0).** Open General → the
  strip reads Master controls, Behavior, Statistic colors, **Window**, Skin, Keybindings. Window holds
  **Fade windows and displays** (ticked), **Fade-in duration (s)** and **Fade-out duration (s)** (0.20 each,
  0 to 1 in 0.05 steps). Untick the fade → both sliders gray out; tick it → they come back. Hover General's
  **Defaults** → it reads "Restore Master controls, Behavior, Statistic colors, Window and Skin to their
  shipped values. ..."; set both sliders to 0.5, press Defaults → both back at 0.20 and the fade ticked.
  `/mm set general.fadeIn 0.4` → the slider reads 0.40. Fail: a missing or misplaced tab, a slider live while
  the fade is off, a value Defaults left alone, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **PANEL-67. The Columns editor on the pooled list (LibKa0s#161, IR-R-MultiMeters).** Settings → Windows →
  Columns → Column list. Every statistic is one block; ticked ones first, a thin line in the divider color
  sits in the gap under the last ticked block (no wider heading gap any more), hidden blocks are dimmed
  and have no handle. Drag a ticked block two rows down → it lands there and the window's columns follow;
  drag it toward the hidden group → it stops at the line. Tick a hidden one → it joins the end of the
  ticked group and the line moves under it. Switch the Active window, then click Frame and back to Columns
  on the rail, then the Column header tab and back → the list redraws each time with no stray handle,
  block or line left on another entry. Mid-drag, click Frame on the rail → the drag ends, nothing moves,
  no ghost stays on screen. Fail: a block that does not land, a drag past the line, a missing or
  misplaced line, a handle on a hidden column, chrome left behind, or a Lua error. Result: owner reported pass (2026-12-25)
- **PANEL-68. Settings bodies kept across switches (LibKa0s#160, IR-R-MultiMeters).** Open General, click
  through its tabs, then Windows and each rail entry, switch the Active window, switch the skin (General →
  Skin) and the profile (Profiles) and back → every page and tab shows its current values each time,
  with no empty body, no stale value from the previous window or profile, and no flicker longer than the
  first visit. Fail: a body that shows another window's or profile's values, a blank page, or a Lua
  error. Result: owner reported pass (2026-12-25)
- **PANEL-69. Tool window scale (RV-MM, LibKa0s#167, v1.148.0).** With the debug console open (`/mm debug`),
  General → Window → set **Tool window scale** to 1.50 → the console grows around its own center. Open the
  copy window (the console's **Copy**), the Export modal (a window's export icon), the simulation panel
  (`/mm sim`), the perf panel (`/mm perf`) and the skin picker (`/mm skin`) → each is larger and opens where it
  did before. The meter windows and the Insights window do not change size. Fold the console and set the row
  to 1.00 → its title bar stays put and every open one returns to its size. Untick the fade → this slider
  stays live. Fail: a meter window that scales, a tool window that jumps, or a Lua error. Result: pass (owner-marked 2026-12-29)
- **PANEL-70. A composed row says its default (RV-MM, LibKa0s#168, v1.148.0).** Hover General → Master
  controls → **Master scale** and **Master opacity**, and Window → **Fade-in duration (s)** → each tooltip
  gives the default once ("Default: 1.", "Default: 100%." and "Default: 0.2 seconds."), before any
  "Needs ..." line. Then Windows → Columns → Column header → its font size → "Default: 11.". Fail: a tooltip with no default, or with it twice. Result: pass (owner-marked 2026-12-29)
- **PANEL-71. Tool window scale names this addon's windows (R2-MM, LibKa0s#179, v1.149.0).** Hover General →
  Window → **Tool window scale** → "Scales this addon's debug console, copy, export, simulator, performance
  and skin picker windows. Separate from Master scale.", then "Default: 1.". Open each: `/mm debug`, the
  console's **Copy**, `/mm export`, `/mm sim`, `/mm perf` and `/mm skin`. Fail: an icon window named, one of the
  six missing, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **PANEL-73. Column spacing (SETTINGS D-2).** Windows → Frame → Rows → **Column spacing (px)** 10 → in the open meter
  window the columns move apart and each header label stays over its column. Set 0 → they touch. Set 2 → the grid is
  as it was. Drag the window as narrow as it goes at 10 → every column still shows its number. Fail: a label off its
  column, a clipped last column, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **PANEL-74. Delete window… (SETTINGS D-5).** Windows → General → the button reads **Delete window…**, with the three
  dots, and still asks first. Fail: no dots, or a window gone without the question. Result: pass (the owner's word, 2027-01-01)
- **PANEL-75. Frame > Size and position, the words (SETTINGS D-6).** Windows → Frame → Size and position → hover each
  row → plain sentences with the default in each; the lock is **Lock this window**, and Window scale and Window
  opacity end on *Multiplied by Master scale / Master opacity on the General page > Master controls.* Fail: a cut
  tooltip, a default that is not the shipped one, or an old label. Result: pass (the owner's word, 2027-01-01)
- **PANEL-76. Frame > Background and border, the words (SETTINGS D-7).** Windows → Frame → Background and border: with
  **Border color mode** on Skin (as shipped), **Border style** and **Border thickness (px)** are gray and their
  tooltips end on *Needs Border color mode set to Class color or Custom color.* Choose Class color → both come alive
  at once and draw. Choose Skin → gray again, and the skin edge is back. Fail: a live row that does nothing, or a gray
  one under Class or Custom color. Result: pass (the owner's word, 2027-01-01)
- **PANEL-77. Frame > Rows, the words (SETTINGS D-8).** Windows → Frame → Rows → the count reads **Maximum rows (0 =
  as many as fit)** and its tooltip says up to 40; every row gives its default. Set 3 → three rows; 0 → as many as
  fit. Fail: a cut label, or an old sentence. Result: pass (the owner's word, 2027-01-01)
- **PANEL-78. Header > Title bar, the words (SETTINGS D-9).** Windows → Header → Title bar → three rows and no
  heading: **Title bar height (px)**, **Background color** and **Use the skin's background**. The swatch's tooltip
  names Use the skin's background and no color mode. Fail: a *Layout* or *Background* heading, or a sentence about a
  color mode beside it. Result: pass (the owner's word, 2027-01-01)
- **PANEL-79. Header > Text, the words (SETTINGS D-10).** Windows → Header → Text → **Font size** says *Height of the
  text, in points.*, **Use the skin's shadow** names **Font shadow**, and **Text alignment** says it is not read while
  Use the skin's alignment is on, when it is gray. Fail: *Draw shadow* named anywhere, or an old sentence. Result: pass (the owner's word, 2027-01-01)
- **PANEL-80. Header > Controls, the words (SETTINGS D-11).** Windows → Header → Controls: with **Reveal controls on
  hover** off, **Control opacity** is gray and its tooltip ends on *Needs Reveal controls on hover.* Tick it → the
  slider is live at once and moves the resting controls. Fail: a live slider that does nothing, or an old sentence.
  Result: pass (the owner's word, 2027-01-01)
- **PANEL-81. Bars > Bar, the words (SETTINGS D-12).** Windows → Bars → Bar → Border, under Ka0s Default: with **Show
  border** off, **Border style**, **Border thickness (px)** and **Use the skin's border** are gray and end on *Needs
  Show border.* Tick it → they come alive at once. Change to a skin that draws its own bar border and untick Show
  border → the border still draws and Use the skin's border stays live. No tooltip on the tab tells what a setting
  used to do. Fail: a live row with no border on screen, or all three gray while one shows. Result: pass (the owner's word, 2027-01-01)
- **PANEL-82. Bars > Text, the words (SETTINGS D-13).** Windows → Bars → Text → the last Content row reads **Maximum
  name length (0 = no limit)**; set 0 → whole names, 5 → five characters. **Number format** no longer explains why
  there are no separators, and **Use the skin's shadow** names **Font shadow**. Fail: a cut label, *Draw shadow*
  named, or an old sentence. Result: pass (the owner's word, 2027-01-01)
- **PANEL-83. Bars > Icons, the words (SETTINGS D-14).** Windows → Bars → Icons → untick **Show icon** → **Icon
  position**, **Use the skin's icon border** and **Icon size (px)** gray out and end on *Needs Show icon.* Tick it →
  they are live at once. Fail: a live row with no icon drawn. Result: pass (the owner's word, 2027-01-01)
- **PANEL-84. Tooltip > General, the words (SETTINGS D-15).** Windows → Tooltip → General → hover the rows → the
  offsets say which way positive goes, **Hide tooltips in combat** says what it does and no more, and all five end on
  *Needs Show tooltips.* Fail: the word nudge, or an old sentence. Result: pass (the owner's word, 2027-01-01)
- **PANEL-85. Tooltip > Contents, the words (SETTINGS D-16).** Windows → Tooltip → Contents: with **Show targets**
  off, as shipped, **Maximum targets** is gray and ends on *Needs Show targets.*; tick it → live at once. The same for
  **Maximum spells (0 = all)** under **Show spell breakdown**. Fail: a live row under a list that is off. Result: pass (the owner's word, 2027-01-01)
- **PANEL-86. Tooltip > Bar, the words (SETTINGS D-17).** Windows → Tooltip → Bar → **Line spacing (px)** and **Border
  thickness (px)** say pixels, and **Border style** says most border textures look heavy on a bar. Fail: an old
  sentence, or a missing default. Result: pass (the owner's word, 2027-01-01)
- **PANEL-87. Tooltip > Text, the words (SETTINGS D-18).** Windows → Tooltip → Text → **Font size** says points and
  **Use the skin's shadow** names **Font shadow**. Fail: *Draw shadow* named, or an old sentence. Result: pass (the owner's word, 2027-01-01)
- **PANEL-88. Visibility > Rules, the words (SETTINGS D-19).** Windows → Visibility → Rules → hover a few of the 17
  rows → each ends on *Default: on.* under Show in and *Default: off.* under Hide when and Combat, and **Hide while
  dead** says only what it does. Fail: a row with no default. Result: pass (the owner's word, 2027-01-01)
- **PANEL-89. Columns > Column header, the words (SETTINGS D-20).** Windows → Columns → Column header → **Background
  color** gives one default, the skin's color, and **Use the skin's shadow** names **Font shadow**. Fail: *Transparent
  by default*, *Draw shadow* named, or an old sentence. Result: pass (the owner's word, 2027-01-01)
- **PANEL-90. Master controls, the minimap button (SETTINGS D-21).** General → Master controls → hover **Minimap
  button** → it says *Account-wide: shared by every profile.* Fail: an older sentence about the installation. Result: pass (the owner's word, 2027-01-01)
- **PANEL-91. General > Behavior, the words (SETTINGS D-22).** General → Behavior → hover the three rows → each says
  its default, and **Refresh interval (seconds)** says how often the windows redraw. Fail: an old sentence, or a
  missing default. Result: pass (the owner's word, 2027-01-01)

## PROFILE

- **PROFILE-1. The Profiles page draws.** Open another addon's options page, then Ka0s Multi Meters →
  Profiles → the AceDBOptions controls render (current profile, New, Copy From, Delete, Reset
  Profile), never a blank page under the header. Result: pass (owner-marked 2026-10-10)
- **PROFILE-2. A fresh character shares `Default`.** Log in on a character that has never loaded the
  addon → Profiles shows it on the shared **Default** profile, not a per-character one. Result: pass (owner-marked 2026-10-10)
- **PROFILE-3. Switching on the page.** Create "Test", switch to it, change several settings and add a
  window, switch back to Default → every window rebuilds at once: the old profile's windows are gone,
  the new profile's are drawn, positioned and populated; no stale window is left; the settings panel
  and the band list the new profile's windows; profiles with different window counts work in both
  directions; no Lua error. Result: pass (owner-marked 2026-10-10)
- **PROFILE-4. Copy From.** On Default, Copy From "Test" → Test's windows come across; editing one
  profile's window afterwards does not touch the other's. Result: pass (owner-marked 2026-10-10)
- **PROFILE-5. Reset starts the profile over.** With two or more windows, each renamed and restyled
  (font size, width, a column added or removed), pick one in the band, then General → **Reset all
  settings** and accept → exactly one window, **Multi Meters #1**, at screen center in shipped
  defaults, with the six shipped columns in catalog order; the extras are deleted, not restyled. The
  popup warned about the deletion first. Profiles → **Reset Profile** gives the identical result.
  Result: pass (owner-marked 2026-10-10)
- **PROFILE-6. `/mm resetall` asks first.** With two windows and `/mm debug on`, type `/mm resetall`
  → the popup the General page's **Reset all settings** button opens (*Reset this profile to the addon
  defaults? …*, with **Yes** and **No**) appears, nothing has changed, and showing it logged no `[Set]`
  line. Click **No** (or press Escape) → both windows unchanged and no `[Set]` line. Type it again and
  click **Yes** → one fresh window, as PROFILE-5, and exactly one `[Set]` line, `[Set] reset profile
  '<name>' to defaults` (no `[Set] reset all` line). The rebuild's own `[Roster]`, `[Aggregator]` and
  `[Visibility]` lines beside it are expected. Result: pass (owner-marked 2026-10-10)
- **PROFILE-7. A reset leaves other profiles alone.** Create a second profile, switch back, reset (by
  each of the three routes) → the profile list is unchanged, you are still on the profile you were
  on, and the second profile's windows and settings are untouched. Result: pass (owner-marked 2026-10-10)
- **PROFILE-8. Export choices follow the profile.** Set different export Channel and Lines on two
  profiles, switch between them → the modal's choices switch with the profile. Result: pass (owner-marked 2026-10-10)
- **PROFILE-9. The page stays fresh after a switch made elsewhere.** Open Profiles, page away to
  General, type `/mm resetall` and accept; come back to Profiles → the profile list and the scope
  dropdowns are redrawn for the profile you are on. Repeat, switching with `/mm profile <name>` while
  Profiles is hidden, and again while it is on screen → it shows the new current profile each time
  (the `PROFILE_CHANGED` listener reaching `H.RefreshPanel`). Result: pass (owner-marked 2026-10-10)
- **PROFILE-10. `/mm profile` lists.** With profiles Default, "raid" and "Test", type `/mm profile` →
  a header line `Profiles`, then one line per profile sorted without regard to case (Default, raid,
  Test), the current one followed by `(current)`, then the hint `/mm profile <name> switches profile`.
  Every line carries the `[MM]` banner and none ends in a colon. Result: pass (owner-marked 2026-10-10)
- **PROFILE-11. `/mm profile <name>` switches.** With `/mm debug on` and the console open, on Default
  type `/mm profile Test` → chat prints `Switched to profile 'Test'.`; every window rebuilds for Test,
  as in PROFILE-3; the console shows one `[Profile] switched to 'Test'` line; an open Profiles page
  shows Test as current. Result: pass (owner-marked 2026-10-10)
- **PROFILE-12. Naming the current profile.** On Test, `/mm profile Test` → `Already on profile
  'Test'.`, no `[Profile]` line, and no window rebuilds. Result: pass (owner-marked 2026-10-10)
- **PROFILE-13. An unknown name is refused.** `/mm profile Nosuch` → `No profile named 'Nosuch'.`
  then the list; nothing switches, and the Profiles page shows no new profile. `/mm profile test`
  (wrong case) → `No profile named 'test'.`, `Did you mean 'Test'?`, then the list; still no switch.
  Result: pass (owner-marked 2026-10-10)
- **PROFILE-14. Quotes and spaces.** Create "Raid Team" on the Profiles page (creating it switches to
  it), then `/mm profile Default`. `/mm profile "Raid Team"` → `Switched to profile 'Raid Team'.`;
  `/mm profile Default`, then `/mm profile 'Raid Team'` → switches again; `/mm profile Default`, then
  `/mm profile Raid Team` → switches again (quotes stripped, inner space and case kept). Result: pass (owner-marked 2026-10-10)
- **PROFILE-15. The verb answers while disabled.** Make "Off" a profile with General → Enable Multi
  Meters unticked and switch to it (the addon stands down). `/mm profile` → the list, not the disabled
  refusal. `/mm profile Default` → switches, and since Default is enabled the addon stands back up:
  windows return and feature verbs work. Result: pass (owner-marked 2026-10-10)
- **PROFILE-16. Refused in combat.** Enter combat (a dummy is fine), `/mm profile Test` → `Can't switch
  profiles in combat.`; no switch, no `[Profile]` line, nothing rebuilds. A bare `/mm profile` in
  combat still lists. Result: pass (owner-marked 2026-10-10)
- **PROFILE-17. The verb in help.** `/mm help` and the landing page → a `profile` row reading *List
  profiles, or switch to one: profile <name>*, right after the thirteen reserved verbs. Result: pass (owner-marked 2026-10-10)

## STATE

- **STATE-1. Disabled stands the addon down.** `/mm disable` (or `/mm set enabled false`, or untick
  General → Enable Multi Meters) → every window hidden at once, nothing refreshes. Then run
  `/mm toggle`, `/mm lock`, `/mm test`, `/mm window new Raid`, `/mm reset-positions` and `/mm export`
  → each prints one line naming `/mm enable` and does nothing: `/mm window list` afterwards shows no
  `Raid`, and nothing moves on screen (a verb that printed the refusal and then acted is the failure).
  `/mm`, `/mm help`, `/mm config` (the panel opens), `/mm version`, `/mm list`, `/mm get enabled`,
  `/mm set master.scale 1.5`, `/mm reset master.scale`, `/mm resetall`, `/mm debug`, `/mm diagnostics`,
  `/mm perf help` and `/mm profile` still answer. `/mm enable` → the addon returns and the eight feature
  verbs work at once ([disabled-state.md](disabled-state.md)). (Amended 2026-10-31: the count went from six to eight after this pass was recorded; `/mm skin`'s refusal is SLASH-33's check.) Result: pass (owner-marked 2026-10-10)
- **STATE-2. Help unchanged while disabled.** While disabled, `/mm help` and the landing page → every
  verb keeps its row, the refused ones included. Result: pass (owner-marked 2026-10-10)
- **STATE-3. Nothing comes back while disabled.** `/mm disable`, then on General → Master controls
  tick and untick **Test mode** → no window appears. Result: pass (owner-marked 2026-10-10)
- **STATE-4. A window made while disabled comes up live.** `/mm disable`, create a window from
  Windows → General, `/mm enable` → the new window refreshes like the others (its rows move in Test
  mode or in a fight). Result: pass (owner-marked 2026-10-10)
- **STATE-5. A perf capture suspends the windows.** `/mm perf start`, then `/mm perf measure b` (the
  suspended arm, which stands the windows down at once). During it: type `/mm toggle` → no window
  appears and chat prints *Not available during a performance capture.*; right-click the
  minimap button → **Enabled** still ticked and nothing grayed; click **Show window** → the same line
  and no window; left-click → the panel still opens. `/mm perf cancel` afterwards brings the windows
  back. (Amended 2026-12-31, MM-A-44: this pass was recorded on the line's old wording; the new one is
  STATE-13's check.) Result: pass (owner-marked 2026-10-10)
- **STATE-6. Lock and Test mode are independent.** With Test mode off, `/mm lock off` → a real
  (possibly empty) grid, no placeholder rows. `/mm test on` with the window locked → placeholders.
  Unticking Test mode on an unlocked window clears the placeholders. Result: pass (owner-marked 2026-10-10)
- **STATE-7. Lock frame is every window's lock.** Two windows, panel on General → Master controls:
  `/mm lock on` → **Lock frame** reads ticked. Untick it → every window unlocks (drags by its title bar,
  shows its grip). Tick it → every window locks. Unlock one window from its header padlock → the others
  stay locked and **Lock frame** reads unticked until that window is locked again. Result: pass (owner-marked 2026-10-10)
- **STATE-8. The Test mode box follows the verb.** With General → Master controls open, `/mm test` on
  and off → the Test mode box ticks and unticks without a click. Result: pass (owner-marked 2026-10-10)
- **STATE-9. Test mode rows.** `/mm test` → chat prints *test mode on — showing placeholder rows*
  and ten placeholder members appear, with plausible numbers that do not change between refreshes:
  first the collection's five shared sample characters, *Samplehunter* (Hunter), *Sampleblade*
  (Paladin), *Mockflame* (Mage, marked as you), *Samplemender* (Priest) and *Mockshield* (Warrior), then
  *Mockshade*, *Samplehex*, *Mockbrew*, *Samplegrove* and *Mockfrost*, each in its class color with no
  realm (AD-87-MM, LibKa0s#87); no name reads `Ka0s…`. `/mm test` again → *test mode off*. Result: owner reported pass (2026-12-25)
- **STATE-10. Combat ends Test mode.** Test mode on, pull a dummy → one line *Test mode off — combat
  started*; the placeholders give way to the real (possibly empty) grid and the box unticks; the window
  stays up, or hides if its Visibility → Combat → hide in combat is ticked. Leaving combat does not turn
  Test mode back on. (`/mm test off` by hand always leaves the window on screen.) Result: pass (owner-marked 2026-10-10)
- **STATE-11. Test mode cannot start in combat.** With Test mode off, enter combat (a dummy is fine),
  type `/mm test`, then click the minimap menu's **Test mode** → each prints one line *Cannot start test
  mode during combat* and no placeholder rows appear. (The General page's Test mode box is under the
  combat cover then, PANEL-29, so it is not a route.) Leave combat → General → Master controls → Test
  mode reads unticked. Result: pass (owner-marked 2026-10-10)
- **STATE-12. Test mode's people all come from the library (FB2-MM-01; LibKa0s#104, Sim minor 5's
  sample crowd).** `/mm test` → ten placeholder members, the first five the collection's protagonists as
  in STATE-9 (*Samplehunter*, *Sampleblade*, *Mockflame*, *Samplemender*, *Mockshield*), then five of the
  library's shared crowd: *Samplecliff* (Shaman), *Mockcopper* (Rogue), *Samplecoal* (Warlock),
  *Samplepalm* (Demon Hunter) and *Sampleiron* (Evoker, marked as you since TS-8, test-sim 2026-12-09),
  each in its class color with its spec icon.
  Ten members, ten classes, and with Merge pets off a pet row, *Mockfang* (TS-9); `/mm test` off and on, and `/reload` → the same ten in the same order. None of
  *Mockshade*, *Samplehex*, *Mockbrew*, *Samplegrove* or *Mockfrost* appears. Unlock a window with test
  mode off → its preview rows are the same ten. Fail: a name outside those ten, a row with no spec icon,
  the order changing between loads, or a Lua error. Result: pass (owner-marked 2026-12-10)
- **STATE-13. A perf capture refuses every feature command with one line (MM-A-44).** `/mm perf start`,
  then `/mm perf measure b`. Type `/mm toggle`, `/mm test`, `/mm lock`, `/mm window list`, `/mm export`,
  `/mm insights`, `/mm skin`, `/mm reset-positions` and `/mm sim start` → each prints *Not available during
  a performance capture.* once, and nothing opens or changes. In the minimap menu click **Locked**,
  **Test mode**, **Sim mode**, **Show window** and **Open skin selector**, and press the *Toggle meter
  windows* key → the same line each time. `/mm version`, `/mm config` and `/mm perf` still answer. Type
  `/mm disable`, then `/mm toggle` → the line naming `/mm enable` instead. `/mm enable`, `/mm perf cancel`
  → every command works again. Fail: any other wording, a second line, a window opening, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)
- **STATE-14. The export and simulator windows close with the addon (MM-A-50).** Out of combat, after a
  fight, open a window's export and press **Export to CSV**, so the copy window is up over the export
  window. `/mm disable` → both close with the meter windows. `/mm enable` → the meter windows come back,
  and neither export window does. `/mm sim` without starting a scenario → the simulator's window opens;
  `/mm disable` → it closes, and `/mm enable` does not bring it back. Open the export and the idle
  simulator's window again, then `/mm perf start` and `/mm perf measure b` → both close; `/mm perf cancel`
  → neither comes back. Fail: any of the three left on screen or reopening by itself, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)
- **STATE-15. Turning the addon back on in a fight ends Test mode (MM-A-53).** `/mm test`, then
  `/mm disable`. Hit a dummy and, still in combat, `/mm enable` → chat prints *Test mode off — combat
  started* once, and the windows come back on the real (possibly empty) grid with no amber strip, or stay
  hidden if their Visibility → Combat rule says so. Out of combat, `/mm test`, `/mm disable`, `/mm enable`
  → the windows come back still in Test mode, and that line is not printed. Fail: placeholder rows during
  the fight, the line twice, or a Lua error. Result: pass (the owner's word, 2027-01-01)

## WIN

- **WIN-1. Seven header controls, our own art.** Hover the title bar → seven controls, right to left:
  close, settings, minimize, lock, segment, reset, export (the settings gear beside the close since
  AD-86-MM, WIN-60), each a white glyph from this addon's art
  (close from `libs/LibKa0s/media/icons/close.tga`, export from `.../export.tga`) at the same size,
  weight, center line and color. A plain letter (`*`, `#`, `>`) means the art and the atlas both
  failed; a thin gray multiplication sign at the close end is LibKa0s's own close button. (Amended by FS-MM-FIX, 2026-11-01: under the Skin modes close takes the skin's `close.rest` and `close.hot`, so it turns red under the pointer where its six siblings turn gold, like the library's own closes.) Result: Passed (owner, 2026-11-02)
- **WIN-2. Icons sit inside their slots.** Each icon is drawn at 72% of **Control size**, with air
  between neighbors → icons touching means the inset was lost. Result: pass (owner-marked 2026-10-10)
- **WIN-3. A hidden control closes the gap.** Header → Controls, hide the lock → everything to its left
  moves right by exactly one slot and nothing to its right moves; no hole. Result: pass (owner-marked 2026-10-10)
- **WIN-4. The title never runs under a control.** At every **Control size** from 10 to 32 and with
  any combination hidden → the title stays clear of the strip. Result: pass (owner-marked 2026-10-10)
- **WIN-5. The strip is centered.** The strip, the window name and the session line sit on one line,
  centered in the title bar, with equal gaps above the row and below it to the bar's bottom (no divider since R4-SEP). Change Header
  → Title bar → **Header height**, Header → Text → **Font size** and Header → Button style →
  **Control size** → all three stay on the shared line. Result: pass (owner-marked 2026-10-10)
- **WIN-6. Exactly one control reveals.** Sweep the pointer along the strip, on an unlocked and on a
  locked window → only the control under the pointer comes to full alpha and turns gold, following
  the pointer control by control with no flicker in the gaps; none stays bright after the pointer
  leaves; the set never lights up as a whole when crossing the title bar. Result: pass (owner-marked 2026-10-10)
- **WIN-7. Control colors.** Header → Controls → set **Control color mode** and **Control hover color
  mode** to *Custom color*, then change **Control color** (gray by default) and **Control hover color**
  (gold) → the strip follows at once, at rest and under the pointer. Back on *Skin* → the skin's icon
  and hover colors again, the swatches kept. (Amended by MM-A1, 2026-10-29, the skinning rollout: both modes ship on Skin, so the swatches are
  read under Custom color.) Result: pass (owner-marked 2026-10-30)
- **WIN-8. Each color has its own mode.** Set **Control color mode** to Class color → the resting strip
  takes your class and the hover color is unchanged. Set only **Control hover color mode** to Class
  color → the resting color is unchanged and the hovered control takes your class. Both at Class is
  allowed. Result: pass (owner-marked 2026-10-10)
- **WIN-9. Control opacities and the reveal.** An untouched window shows **Control opacity** 25% and
  **Control hover opacity** 100%; move each alone → only its end changes. Set Control opacity near zero
  and turn **Reveal controls on hover** off → the strip shows at the hover value, not invisible, and
  the hover color still marks the control under the pointer. Result: pass (owner-marked 2026-10-10)
- **WIN-10. The lock icon matches its neighbors.** Unlock a window → the padlock has the same
  brightness and color as the other six, locked or open; only the glyph changes. Result: pass (owner-marked 2026-10-10)
- **WIN-11. The export control's tooltip.** Hover the export control → *Export a segment to CSV or to
  chat*; it is the only control in the strip with a tooltip. Result: pass (owner-marked 2026-10-10)
- **WIN-12. Title bar off takes the strip.** Header → Title bar, turn the title bar off → the whole
  strip goes, export included; turn it on → all seven return. Result: pass (owner-marked 2026-10-10)
- **WIN-13. Minimize collapses to the title bar.** Click minimize → the plus/minus flips and the column
  headers, rows, *No combat data yet* empty state and resize grip all go (anything still drawn is
  parented to the frame, not the body). Result: pass (owner-marked 2026-10-10)
- **WIN-14. A collapsed window stops updating.** Collapse a window, pull → it does not tick. Result: pass (owner-marked 2026-10-10)
- **WIN-15. Expanding restores the height.** Collapse, `/reload` → it comes back collapsed; expand →
  it returns to the exact height you set, not a default. Result: pass (owner-marked 2026-10-10)
- **WIN-16. The reset control asks first.** Click the header's reset control → a confirmation opens
  in the middle of the screen asking *Clear every recorded combat session?* with **Yes** and **No**;
  nothing is cleared yet; **No** leaves the sessions intact. (The warning that it also wipes the
  game's own meter data is on the **Show reset** row's tooltip under Header → Controls, not in the
  dialog. A second popup opening on top can pull it up the stack; that is accepted.) Result: pass (owner-marked 2026-10-10)
- **WIN-17. Reset accepted.** Click reset and accept → Blizzard's own meter window empties too
  (`C_DamageMeter.ResetAllCombatSessions` is account-wide), every open drill-down closes, and the
  window shows *No combat data yet* Result: pass (owner-marked 2026-10-10)
- **WIN-18. The divider.** Header → Title bar → **Show divider** ships on. Turn it off → the hairline
  under the title strip goes and nothing else moves (title, session line and controls stay). **Divider
  thickness** grows it downward. **Divider color mode** ships as Skin (the line as the shared
  skin painted it); switch to Class color → your class; to Custom color → the swatch. With a low
  swatch opacity, switching between Custom and Class leaves the opacity alone. There is no
  per-statistic mode. (Amended by R4-SEP, 2026-11-03: the divider and its four rows are gone, so this
  check no longer applies; WIN-56 replaces it.) Result: pass (owner-marked 2026-10-30)
- **WIN-19. The header background stops at the title bar.** Header → Title bar → untick **Use the
  skin's background**, set Title bar background to something loud and Columns → Header background →
  Background color to something else → two distinct bands, the second starting where the first ends.
  Tick **Use the skin's background** → the title bar takes the skin's band and the swatch keeps its
  color. (Amended by MM-A1, 2026-10-29, the skinning rollout: the companion ships ticked.) Result: pass (owner-marked 2026-10-30)
- **WIN-20. The window name takes the header's color.** Header → Text → set **Font color mode**
  to *Custom color* and change **Font color** → the window name follows it, with its font, size,
  outline and shadow; set the mode to Class color → the title takes your class, the same as the
  session line beside it; to *Skin* → the skin's title color. With a low swatch opacity, switching
  between Custom and Class leaves the opacity alone. No per-statistic mode. The Settings window's
  footer Defaults also resets this tab (back to Skin). (Amended by MM-A1, 2026-10-29, the skinning rollout: the mode ships on Skin and offers
  it.) Result: pass (owner-marked 2026-10-30)
- **WIN-21. Scale scales the whole window.** Frame → Scale to 0.5, then 2.0 → the window's outline
  grows and shrinks with its contents (a box that keeps its size while the grid shrinks into a corner
  means the scale missed the anchor). Result: pass (owner-marked 2026-10-10)
- **WIN-22. No border means no border.** Frame → Background and border → Border color mode *Custom
  color*, then Border style **None** and Border thickness **0** → no edge of any kind (a surviving 1px
  line is the skin's `frame.innerBorder`). None at a non-zero thickness → also no edge, not the Ka0s
  edge. Back on *Skin* → the skin's own edge returns, whatever Border style says. (Amended by MM-A1, 2026-10-29, the skinning rollout: the
  Skin mode draws the skin's edge and reads neither picker.) Result: pass (owner-marked 2026-10-30)
- **WIN-24. The resize grip follows the lock.** Unlocked → the bottom-right grip shows and resizes the
  window (persistence across `/reload` is INSTALL-4); locked → no grip. There is no Show resize grip
  setting. The grip is LibKa0s-Core's since MultiMeters#58: 16 px (it was 12) and one pixel inside
  the corner; it must not cover the last row's value at the minimum size. Result: pass (owner-marked 2026-10-10)
- **WIN-25. The lock governs the title-bar drag, not the cells.** `/mm lock off` (or untick Frame →
  General → Lock this window), drag the window by its title bar → it moves as one object (persistence
  across `/reload` is INSTALL-4). `/mm lock on`, drag the title bar again → it does not move. Locked
  and unlocked alike, hovering a cell shows its tooltip. Result: pass (owner-marked 2026-10-10)
- **WIN-26. Resetting positions.** With one window, `/mm reset-positions` → *Moved 1 window back to
  the center.* Move two windows off center, `/mm reset-positions` → every window re-centers and chat
  prints *Moved 2 windows back to the center.* (a raw locale key, or *1 windows*, is the failure).
  General → Master controls → **Reset position** → only the window the band is on re-centers. Result: pass (owner-marked 2026-10-10)
- **WIN-27. A new window.** Windows → General → **New window** → the band follows it and it is named
  **Multi Meters #2** (the count of windows, not the id). Result: pass (owner-marked 2026-10-10)
- **WIN-28. Windows are independent.** Give two windows different width, bar color, column set and sort
  column → each draws its own width, color, columns and row order; changing window 2's bar color leaves
  window 1 alone (a shared sub-table means `deepcopy` was bypassed). Result: pass (owner-marked 2026-10-10)
- **WIN-29. Copy settings: one group.** Windows → General → Copy settings from, source window 1, group
  **Bars**, Copy → the target's bar settings match and its width, columns, position and visibility
  rules are untouched. Result: pass (owner-marked 2026-10-10)
- **WIN-30. Copy settings: Everything.** Repeat with **Everything** → all ten groups copy, but not the
  target's id, name or position (it does not land on top of its source). Result: pass (owner-marked 2026-10-10)
- **WIN-31. A copy is one redraw and one line.** With `/mm debug on` and the console open, copy settings
  → the target redraws once and the console shows one `[Set] copy from '<A>' to '<B>': N rows` line,
  never a line per row. Result: pass (owner-marked 2026-10-10)
- **WIN-32. Duplicate.** **Duplicate window** → the new window is offset 24px down and right. Result: pass (owner-marked 2026-10-10)
- **WIN-33. The band is keyed by id.** Name two windows "Raid" → each is still selectable in the band.
  Result: pass (owner-marked 2026-10-10)
- **WIN-34. Delete.** **Delete window…** → it confirms first; on the last window → refused with *The
  last window cannot be deleted.* Result: pass (owner-marked 2026-10-10)
- **WIN-35. Deleting the selected window.** Delete the window the band is on → every Windows entry
  re-renders against the first surviving window, with no empty widgets. Result: pass (owner-marked 2026-10-10)
- **WIN-36. Edits on another window stay there.** With the band on window 1, resize window 2 by its grip
  and click one of its column headers → the size and sort land on window 2 only (its Frame entry shows
  the new width once the band moves to it) and the band stays on window 1. Result: pass (owner-marked 2026-10-10)
- **WIN-37. The resize grip is the library's and still sizes the window.** Unlock window 1 and drag the
  bottom-right grip with the left button → it shows a pressed state while held, the window resizes,
  stops at the grid's minimum, and keeps its new size across `/reload` (INSTALL-4). With `/mm debug on`,
  one drag writes one `[Set] window.frame.width` and one `[Set] window.frame.height` line, on release,
  not one per frame. A right-click on the grip does nothing. Set Frame strata to **HIGH**, then
  **DIALOG** → the grip still draws and takes the mouse above the window's backdrop. Set Opacity to 0.3
  → the grip fades with the window. Result: pass (owner-marked 2026-10-10)
- **WIN-38. The grip survives a rule-driven hide.** With window 1 unlocked and a visibility rule that
  hides it (for example hide out of instance, or a context rule toggled), let the rule hide the window
  and then show it again → the grip is back and resizes. Lock the window → no grip. Minimize it, then
  `/mm lock off` → no grip over the collapsed window. Expand it → the grip is back. Result: pass (owner-marked 2026-10-10)
- **WIN-39. The empty state.** Reset the meter (WIN-17) out of combat → in the middle of the grid, under
  the column headers, a gold *No combat data yet* and, beneath it in white, *Your group's numbers appear
  here once combat starts.*, both centered and the size of Ka0s Drop Watcher's *No drops yet* and its line
  (the game's large and small fonts, whatever the window's text size); nothing at the top of the grid.
  Narrow the window → the white line wraps rather than runs past the edge. Minimize → it goes; pull a mob
  → rows replace it. Result: pass (owner-marked 2026-10-23)
- **WIN-40. The test-mode strip, header shown.** `/mm test` with the header shown → a yellow strip
  (*TEST MODE: placeholder numbers, not your fight. Combat ends it.*) sits under the title. The column
  headers sit under it, no row overlaps it, and the session line carries no *Test* while the strip
  shows. (The red TEST MODE title word left the title on 2026-10-23 while the strip shows: WIN-47 and
  WIN-48.) (Amended by AD-88-MM, 2026-11-17: the strip sits directly under the title bar, full width
  inside the window's edge, with no gap above it; WIN-59. Amended again by the AD-88-MM review,
  2026-11-17: the session-line *Test* goes while the strip shows, preview-mode's *Where the strip
  sits*, MUST v2.110.0; it passed 2026-10-23 with the word still there.) Result: owner reported pass (2026-12-25)
- **WIN-41. The strip with the header hidden.** Hide the header (Settings → Header), then `/mm test` →
  the strip is at the very top of the window, so the window is still marked as test data. (Amended by AD-88-MM, 2026-11-17: flush inside the window's top edge; WIN-59. Superseded by WIN-63, TB-MM 2026-12-14: the header can no longer be hidden.) Result: pass (owner-marked 2026-10-23)
- **WIN-42. A narrow window.** Make a window narrow → the strip text truncates with *...* inside the
  frame and never spills past the window edge. Result: pass (owner-marked 2026-10-23)
- **WIN-43. Test mode off.** `/mm test off` → the strip goes, the column headers and rows move back up,
  and the visible row count returns. Result: pass (owner-marked 2026-10-23)
- **WIN-44. Minimized in test mode.** Minimize a window while in test mode → the strip hides with the
  body; expand → it is back. Result: pass (owner-marked 2026-10-23)
- **WIN-45. Combat ends it without a jump.** Test mode on, pull a training dummy → one *Test mode off —
  combat started* line prints, the strip disappears, and the window does not jump, re-skin or change
  scale or position. Result: pass (owner-marked 2026-10-23)
- **WIN-46. The minimum height.** Drag a window down to its minimum height in test mode → the resize
  floor does not move, the strip takes the room of the one row, and the window size saved after test
  mode ends is the size you dragged to. Result: pass (owner-marked 2026-10-23)
- **WIN-47. One marker in test mode (SM-MM-01).** `/mm test` with the header shown → the amber strip
  sits under the title and the title text has NO red TEST MODE. Result: pass (owner-marked 2026-10-23)
- **WIN-48. The title word while minimized (SM-MM-02).** Minimize a window in test mode → the title
  shows the red TEST MODE; expand → the word goes and the strip returns. (Amended by FF-3, 2026-12-15: the
  word is the fold's marker now, in the test strip's amber; WIN-65 checks it.) Result: pass (owner-marked 2026-10-23)
- **WIN-49. The title matches DPS Race's (2026-10-24).** On a profile that never changed Header →
  Text (a window that existed before the update included: the v17 step moves it, INSTALL-12),
  open a Multi Meters window beside Ka0s DPS Race's HUD → *Multi Meters #1* and the
  session line (*Overall*) read at the same size and weight as *DPS Race*: unoutlined 12px Friz
  Quadrata with a soft drop shadow, gold, once Header → Text → **Use the skin's font** is
  unticked (it ships ticked, and the title then draws the skin's face, SKIN-1). Header → Text
  shows Font outline *None* and Text shadow ticked. (Amended by MM-05, 2026-10-29, the skinning rollout: since the v20 reset the title follows
  the skin's face, so the Friz Quadrata match needs the companion off.) (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: the title's flags ship *From skin*, so the unoutlined Friz Quadrata match also needs the Skin tab's Font outline on *Off*, or Header → Text → Font outline *None*; Header → Text shows Font outline *From skin*.) (Amended by FS-MM-FLIP and FS-MM-FIX, 2026-11-01: the title now follows the skin's `title.align`, centered under every shipped skin, and its shadow is Ka0s Default's `mm.hudShadow`. For the DPS Race match untick Use the skin's alignment as well as the font companion.) Result: Passed (owner, 2026-11-02)
- **WIN-50. The controls match DPS Race's color (2026-10-24).** Same profile, pointer away from the
  window → every header control is the light gray DPS Race's controls rest in, at full strength (none
  faded); point at one → only it turns gold, and back to gray on leaving. Header → Button style shows
  Reveal controls on hover unticked and Control color at 70/70/72% gray. Result: pass (owner-marked 2026-10-24)
- **WIN-51. The controls sit on the title's line (2026-10-24).** Same profile → each icon is 12px in an
  18px slot, its top and bottom level with the title's, and the strip's spacing matches DPS Race's
  (22px pitch; 24px, HEADER's 6px gap, since AD-86-MM, WIN-60). With Header height and Control size changed, the row stays centered as before. A
  profile that had set its own control color, size, reveal or header outline (any value other than the
  old shipped one) keeps it. Result: pass (owner-marked 2026-10-24)
- **WIN-52. The title bar is DPS Race's height, the row on its midline (2026-10-24).** Same profile,
  a Multi Meters window beside Ka0s DPS Race's HUD (a window from before the update included: the v18
  step moves it, INSTALL-13) → the two title bars are the same height, frame top to the bar's bottom (30px; no divider since R4-SEP);
  the title, the session line (*Overall*) and every icon are centered on that bar's midline, with as
  much room above as below; the drag strip answers anywhere in the bar down to its bottom; the column
  labels and rows start under the bar as before. Header → Title bar shows Header height 26. Set
  Header height to 8, 37 and 48 and Control size to 10 and 32 in turn → the row stays centered (a
  control taller than the bar hangs from the frame's top edge). The shipped 228px window shows ten
  rows, and dragging it down stops at 70px with the one row fully inside the frame. Result: pass (owner-marked 2026-10-24)
- **WIN-53. Overlapping windows stack whole (SM-MM-ZS, 2026-10-24).** Two windows, unlocked, dragged
  so they half overlap → the one on top hides the other completely where they overlap: no cells,
  rows or text of the lower window show through the upper one's backdrop. Drag the LOWER one by its
  title bar → it comes to the front as you start the drag. Click a header control (the lock) on the
  window now behind → it comes to the front. After each raise, every header control still answers
  its click on the whole button and the resize grip still sizes the window (neither has fallen under
  the window's own body). Result: pass (owner-marked 2026-10-24)
- **WIN-54. The export modal opens over a Dialog-strata meter (SM-MM-ZS, 2026-10-24).** Set a
  window's Frame strata to **Dialog**, then open Export from its header → the export window is fully
  on top of the meter, and its Metric menu opens over both. With `/mm debug on` and the debug console
  open, open Export → it comes up over the console; click the console → the console comes forward.
  Result: pass (owner-marked 2026-10-24)
- **WIN-55. The strips still sit under the title (FX-MM-PERF).** `PlaceTestStrip` lost a loop. With two windows, `/mm test` → the test strip
  sits under each title, inset by the padding on both sides. (Amended by AD-88-MM, 2026-11-17: full width inside the window's edge, directly under the title bar; WIN-59.) Change Header height while it shows → it moves with the title. `/mm test` off, `/mm sim` → the sim strip takes the same slot on
  every window, and the test strip is hidden. Result: owner reported pass (2026-12-25)
- **WIN-56. No line under the title bar (R4-SEP).** Log in on a profile that had Header → Title bar →
  Show divider on, with a Class or Custom divider color and a thickness of 4, then update → every meter
  window draws no line between its title bar and the column labels, under every skin (pick Ka0s
  Default, Obsidian, High Contrast and WoW Default in turn), and the title, the session line, the
  controls and the column labels sit exactly where they did. Header → Title bar has no *Divider*
  heading and no divider rows; `/mm list` names no `window.header.divider` path, and
  `/dump MultiMetersDB.global.schemaVersion` prints `26`. Open the Export modal, `/mm debug` and its
  copy window, and the first-run skin picker → none draws a line under its title. The Columns
  editor's rule and the segment menu's divider above Current and Overall stay. Fail: a line under any
  window title, a moved title row, or a Lua error. Result: owner reported pass (2026-12-25)
- **WIN-57. The title bar looks like Loot History's, its row on the bar's middle (R5-MM1, R5-WIN).**
  On Ka0s Default, `/mm test`, and open Loot History's window beside the meter → the meter's title bar
  runs flush inside the window's edge on the top, left and right, with no dark strip between the edge
  and the bar (round 4's "inner border", image 33), and it is the same dark gold gradient as Loot
  History's, lighter at the top. The column labels and rows keep their 6px inset below it. The title,
  the session line and every header control sit on the bar's vertical middle. Pick WoW Midnight (its
  2px edge) → the bar sits inside that thicker edge, the row still on its middle; pick Obsidian → a flat
  bar the same size. Header → Title bar → untick **Use the skin's background** and pick a color → the
  bar keeps the same size, drawn flat in that color, with no gradient left over. Frame → set the border
  color to Custom with a 3px edge → the bar sits inside that edge. Collapse the window (the minimize
  control) → it is exactly the bar and its edge, with no strip of the body under it; expand → the rows
  come back. Fail: a strip of body color around the bar, a header child high or low on the bar, a gap
  under a collapsed bar, or a Lua error. Result: owner reported pass (2026-12-25)
- **WIN-58. The export bubble is the size of the other header glyphs (R6-MM2, the owner's image 67).**
  `/mm test` → in the meter's header the export control (the chat bubble) is the same visual size as
  reset, the segment menu, the gear, the padlock, minimize and close: its bubble is as wide as the gear
  is, and it no longer reads a size smaller than its neighbors. Pick each skin on General → Skin (Ka0s
  Default, Obsidian, WoW Midnight and the rest) → the same in every one. Header → Controls → set Control size to
  its smallest and largest → the bubble keeps its neighbors' size, its edges are not clipped, and it
  stays on the bar's middle. Hover it → it takes the hover color like the rest. Fail: a smaller or
  larger bubble, a clipped edge, or a Lua error. Result: owner reported pass (2026-12-25)
- **WIN-59. The strips dock directly under the title bar (AD-88-MM; preview-mode's *Where the strip
  sits*, LibKa0s Widgets `dock = "title"`).** With two windows, `/mm test` → on each window the amber
  TEST MODE strip sits directly under the title bar with no gap, spanning the window's full width
  inside its edge (as wide as the title bar, no longer inset by the padding), and the column headers
  and rows sit flush under it, none covered; neither the title nor the session line carries a mode
  word (no TEST MODE, no *Test*). Change Header height, and set Frame → Border to a custom edge of
  4 px and back to the skin's, while it shows → the strip stays glued under the bar and the column
  headers stay flush under the strip, with no gap and no covered header (AD-88-MM review).
  Resize the window narrower and wider → the strip follows the width. Hide the header → the strip sits
  flush at the window's top edge. Minimize → the strip goes and the red title word shows; expand → back.
  `/mm test` off, `/mm sim` → the cyan SIM strip takes the same place on every window, and its
  right-click menu still ends, steps and restarts the run; the test strip's right-click still ends test
  mode. Fail: a gap or overlap between the bar and the strip, a strip inset from the edge, a covered
  column header, or a Lua error. Result: owner reported pass (2026-12-25)
- **WIN-60. The header reads extras · settings · close (AD-86-MM; standalone-windows, *Title-bar
  controls*, LibKa0s `W.HeaderButtons`).** On a meter window with every control shown, read the strip
  left to right → export, reset, segment, lock, minimize, **settings**, close: the gear now sits
  directly left of the close (it sat between the segment menu and the padlock), the close is 6 px in
  from the title bar's right corner, and every gap between two controls is the same 6 px (it was 4).
  Click the gear on the second window → the settings panel opens on that window. Hover each control →
  its one-line tooltip opens above it (the gear says *Open settings*; lock and minimize still name the
  click they will make now, changing with the state); each rests in the skin's gray and lights in its
  link color, the close in red. Header → Controls, hide minimize → the padlock and everything left of
  it move right by one slot, and the gear and the close do not move; set Control size to 10 and to 32 →
  the gaps stay even and the title never runs under the strip. Pick Obsidian and WoW Midnight → the
  same. Then Header → Button style, set the control color mode to **Custom** and pick a color (a
  blue, say) → all seven controls take it; pick another skin on the Skin tab → all seven keep the
  blue without hovering the strip (amended by the AD-86-MM review: a skin switch used to put six of
  them back to the skin's gray until the next hover). Fail: the gear anywhere but beside the close,
  uneven gaps, a control with no tooltip, a title under a control, a control that drops the Custom
  color on a skin switch, or a Lua error. Result: owner reported pass (2026-12-25)
- **WIN-61. The segment picker in test mode (TS-13, test-sim 2026-12-09).** After a few real fights,
  `/mm test`, then open a window's segment picker → it offers Current and Overall only, none of the real
  fights. `/mm test` off → the real fights are listed again, and a segment pinned before test mode is
  still pinned. Fail: a real fight offered in test mode, a pin lost, or a Lua error. Result: pass (owner-marked 2026-12-10)
- **WIN-62. Minimize on the library's mark and fold (MM-137, LibKa0s#137, `W.Fold`).** The minimize
  control and the collapse now come from LibKa0s (WidgetsHeader 5); nothing a player sees should have
  changed. On an unlocked window with rows, hover minimize → one tooltip, *Minimize window*, above it
  (never two stacked). Click it → the window shrinks to its title bar, the top edge does not move, the
  rows, the column headers, the notice and the resize grip all go, the control turns to the expand
  art and its tooltip reads *Expand window*. With Header → Button style's control color set to
  **Custom** (a blue), minimize and expand → the control stays blue both ways, never the skin's gray.
  Lock the window, expand it → no grip; unlock it while collapsed (`/mm lock off`) → still no grip;
  expand → the grip is back. Collapse, `/reload` → still collapsed, and expanding gives back the exact
  height the window had. Collapse in combat → it folds (the meter hosts no secure frames). With
  `/mm test` on, collapse → the test strip goes and the amber TEST MODE word shows (FF-3, WIN-65); expand → back. Repeat on
  a second window → only the clicked one changes. Fail: two tooltips, a moved title bar, anything
  left drawn under a collapsed bar, a gray control under Custom, a grip on a locked or collapsed
  window, a lost height, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **WIN-63. The title bar always draws (TB-MM, the owner's ruling D3 of 2026-12-14).** Before updating,
  untick Header → Title bar → **Show title bar** on one window and `/logout` (or take a SavedVariables
  copy from an older build that has it off). Log in on this build → that window has its title bar
  back: the band, the window's name and every control, at the height Title bar height (px) says, and
  the rows sit under it as on any other window. Click that window's minimize mark → it
  folds to the bar; expand → back at its height. `/mm test` → the test strip sits under the bar.
  Fail: a window with no title bar, a title or control missing, rows drawn over the bar, or a Lua error.
  Result: pass (owner-marked 2026-12-16)
- **WIN-64. A meter window fades in and out (FF-2, LibKa0s#98).** At the defaults, `/mm toggle` → every
  window fades out over a fifth of a second, then is gone; `/mm toggle` again → they fade back in to the
  opacity they had. Set Windows → Frame → Window opacity to 0.6 → the window dims at once; toggle off and on
  → it fades back to that dimmer level, never to full. Double toggle fast (bind *Toggle meter windows* to a
  key and press it twice quickly) → the second press turns the fade-out around from where it was, and the
  window never blinks off. Set General → Window → Fade-out duration (s) to 1 → hiding takes a full second;
  set both durations to 0 → the window shows and hides at once; untick **Fade windows and displays** → at
  once too. Zone into a city with a window set to hide there → it fades out. Its rows stay on it while it
  fades, and nothing is left drawn after. Fail: a window that pops instead of fading at the defaults, one
  that fades to full under a lower opacity, a blink on the double press, a fade at 0 s or with the fade off,
  an empty window fading out, or a Lua error. Result: pass (owner-marked 2026-12-16)

- **WIN-65. The folded window's mode word is the fold's (FF-3, LibKa0s v1.134.0 WidgetsHeader 6, plan
  call C6).** `/mm test`, minimize a window → it folds to its title bar and reads its name, a short gap,
  then `TEST MODE` in the test strip's amber (no longer red); expand → the word goes and the amber strip is
  back; `/mm test` off while minimized → the word goes. `/mm sim start dungeon`, minimize → `SIM` in the sim
  strip's cyan, never `TEST MODE` beside it; `/mm sim stop` → gone. Set Header → Text → Text alignment to
  Center → the word sits right after the centered name; Right → the word sits just before the name, never
  under the controls. Rename the window while minimized in test mode → the word moves with the name's end.
  Change the header font size → the word takes the new size. Switch the skin to Obsidian while minimized →
  the word takes that skin's strip color. Fail: no word on a minimized window in a mode, a word on an
  expanded one or beside a strip, both words, a word over the name or under the controls, or a Lua
  error. Result: pass (owner-marked 2026-12-16)

- **WIN-66. A locked meter window hides its resize grip (R8B-GRIP, LibKa0s v1.135.0 Core 22, the owner's
  ruling of 2026-12-16).** Retail. With window 1 unlocked, the bottom-right grip shows and drags the window
  bigger. (1) Lock it (header padlock, `/mm lock`, or General → Master controls → Lock frame) → the grip is
  gone, and pressing and dragging that corner does not resize the window. (2) Unlock it → the grip is back
  and resizes. (3) Lock it, minimize it, expand it → still no grip. (4) Lock every window with `/mm lock`
  while window 1 is hidden (`/mm toggle`, or a visibility rule), then show it → no grip; `/mm lock off` →
  the grip is back. Hover General → Master controls → Lock frame → its tooltip reads "Stop the frame being
  dragged or resized." Fail: a grip on a locked window, a locked corner that resizes, no grip after unlock,
  or a Lua error. Result: pass (owner-marked 2026-12-16)

- **WIN-67. Test mode and a simulated zone fade the windows (TS-28, test-sim 2026-12-16).** Retail. Set
  General → Master controls → Visibility to *Never* → every window fades out. Out of combat, `/mm test`
  → every window fades in with the amber strip. `/mm test` off → the windows stay up (leaving test mode
  is not closing a window; the next visibility re-check under *Never* fades them out). `/mm test` again,
  then attack a target dummy → test mode ends with its chat line and the windows fade out. Set
  Visibility back to *Always*, untick one window's Windows → Visibility → **Arena**, then `/mm sim start
  contexts` → that window fades out on *Enter Cage of Carnage* and fades back in on *Enter Slayer's
  Rise*. Fail: a window that pops on or off instead of fading at any of these edges, a window left up
  after combat ended test mode, or a Lua error. Result: pass (owner-marked 2026-12-17)
- **WIN-68. Every window is up after a login, built one a frame (PL-R-MultiMeters, perf audit rank 3).**
  With four meter windows in the profile, `/reload` → all four windows show where they were, with no
  visible gap between the first and the others; a `/reload` mid-pull (at a target dummy, in combat) → all
  four still show. Then `/mm diagnostics` → its `timing` section lists `Window build: 4x` with a largest
  figure. Fail: a window missing after the login, one that appears late enough to notice, a window
  missing after a combat reload, or a Lua error. Result: owner reported pass (2026-12-25)
- **WIN-69. The folded marker sits after a bounded title (LibKa0s#140, IR-R-MultiMeters).** Fold a meter
  window (minimize) at its narrowest width with a long segment name in the title → the title ends in an
  ellipsis rather than running under the controls, and the amber mode word sits right after the title's
  text, never on top of it or of the controls. Widen the window → the full title shows again and the
  word follows it. Fail: an overlap, a clipped word, a title under the controls, or a Lua error.
  Result: owner reported pass (2026-12-25)

## VIS

Every rule ships **off**, so each hide rule has to be switched on for its check.

- **VIS-1. A fresh profile shows everywhere.** On a fresh profile, visit solo open world, grouped open
  world, a five-player dungeon, a raid, a battleground, a delve and a vehicle → the window is visible
  in every one (all seven contexts on, all ten rules off). Result: pass (owner-marked 2026-10-10)
- **VIS-2. Open world.** Turn **Open world** off → it hides outdoors and still shows in a dungeon.
  Result: pass (owner-marked 2026-10-10)
- **VIS-3. Hide when solo.** Turn **Hide when solo** on, drop group → it hides; group up → it returns.
  Result: pass (owner-marked 2026-10-10)
- **VIS-4. Delves and scenarios.** In a delve → shown, and `/mm diagnostics` reports `type=scenario
  resolved=delve`; turn **Delves** off → it hides while **Scenarios** stays on. In an ordinary scenario
  or follower dungeon → shown, reported as `resolved=scenario`. A window hiding in both means the delve
  probe is not firing. Result: pass (owner-marked 2026-10-10)
- **VIS-5. Vehicles.** Tick Visibility → When to hide this window → **Hide in vehicles**, then enter a
  vehicle (a quest turret or a vehicle encounter) → the window hides at once; leave → it shows at once,
  on the vehicle event itself, not at the next zone change. Result: pass (owner-marked 2026-10-10)
- **VIS-6. Housing, flight paths, pet battles.** Switch each rule on → the window goes in your house,
  on a taxi and during a pet battle, and returns when you leave. Result: pass (owner-marked 2026-10-10)
- **VIS-7. Hide when mounted.** On → it goes while mounted; on a druid it also goes in Travel, Aquatic
  and Flight Form, and not in Cat, Bear or Moonkin. Result: pass (owner-marked 2026-10-10)
- **VIS-8. Hide when skyriding.** On → it goes the moment the skyriding bar appears, standing on the
  ground; a Dracthyr's Soar and a Haranir flight form count. Dismount from a ground mount and from a
  skyriding mount → it returns both times (never hiding for good after a mount). Result: pass (owner-marked 2026-10-10)
- **VIS-9. Hide while dead.** On → it goes on death and returns on release or resurrection. Result: pass (owner-marked 2026-10-10)
- **VIS-10. Hide in / out of combat.** Tick each alone and pull a dummy → it hides on its own side of
  the pull and returns promptly on the other side. Tick both → it never shows. Result: pass (owner-marked 2026-10-10)
- **VIS-11. Diagnostics names the rule.** After each of VIS-2 to VIS-10, `/mm diagnostics` → its
  `ShouldShow` line names the rule that decided (with both combat rules ticked:
  `ShouldShow -> false (in combat)` or `(out of combat)`). Result: pass (owner-marked 2026-10-10)
- **VIS-12. Test mode overrides context.** With a hide rule in force, `/mm test` → the window shows
  wherever you stand. Result: pass (owner-marked 2026-10-10)
- **VIS-13. Solo and combat rules through Compat (SM-MM-22).** Turn **Hide when solo** on → the window
  hides when you drop group and returns when you group up; turn on the out-of-combat rule and pull a
  dummy → it shows at the pull and hides when combat ends, at the same edges as before. The group and
  combat reads now go through `core/Compat.lua`. Result: pass (owner-marked 2026-10-23)
- **VIS-14. One dispatch entry for game events (SM-MM-23).** `/reload` → the windows populate. Pull a
  dummy and let combat end, then change zone → each edge still re-evaluates visibility as before.
  `/mm diagnostics` → no rejected events beyond the usual ones. Every game event now reaches its
  handler through `NS:OnGameEvent` and `NS.DeliverEvent`. Result: pass (owner-marked 2026-10-23)

## GRID

- **GRID-1. Number formats.** Bars → Text content → **Number format**, on a column with a large number
  → *Abbreviated (12.4M)*, *Abbreviated, no decimals (12M)*, *Abbreviated, two decimals (12.40M)* and
  *Full (12400000)* each render what the name says. Look hardest at two decimals: a client that
  refuses the rule falls back to its own defaults, which shows as the setting doing nothing. Result: pass (owner-marked 2026-10-10)
- **GRID-2. The text slots are literal.** Bars → Text content, set **Left text** and **Right text** in
  turn → **None** on both: a bar and no text; **Smart value (Per Second or Absolute)**: the rate on
  Damage and Healing, the total on Interrupts, Dispels, Avoidable and Deaths; **Smart value (Absolute |
  Per Second)**: both on Damage and Healing, the total alone on the other four (an Interrupts cell
  reading `9 | 3` fails); **Absolute value**: the total on every column; **Per second value**: a figure
  on Damage and Healing and nothing on the other four; **Percent**: the share. Left None with Right set
  → the figure stays on the right. Result: pass (owner-marked 2026-10-10)
- **GRID-3. Text opacity fades only the text.** Bars → Text → Font → **Text opacity** 10% → names and
  numbers go faint while bars, backgrounds, borders and class icons keep their brightness. Bars → Bar →
  **Bar opacity** dims everything; both at 50% leaves the text at 25%. Result: pass (owner-marked 2026-10-10)
- **GRID-4. Every column is a bar.** Every column draws a bar (no numbers-only column), and the columns
  share the frame width evenly (no per-column width). Result: pass (owner-marked 2026-10-10)
- **GRID-5. Abbreviation reaches the cells.** At a target dummy out of combat, push Damage past a
  million → an abbreviated figure such as `1.4M`, one decimal place at any magnitude (fewer
  significant figures than the reference screenshots is accepted), and no `/s` on the rate. Raw digits
  (`1410000`) mean neither native formatter exists on this client. Result: pass (owner-marked 2026-10-10)
- **GRID-7. A rate below 1000.** Put a Healing or Damage rate under 1000 on screen (a healer at a
  dummy), with GRID-1's Bars → Text content → **Number format** on *Abbreviated (12.4M)* then *Full
  (12400000)*, out of combat and in → a whole number (`411`), never its float (`411.90476…`). If
  digits show: `/mm debug on`, change any setting, and report the `[Format]` line
  (the rung the client took) with the `-- number formatting --` block from `/mm diagnostics`. Result: pass (owner-marked 2026-10-10)
- **GRID-8. The realm is stripped.** Group with someone from another realm → their name shows without
  `-Realm`. Result: pass (owner-marked 2026-10-10)
- **GRID-9. Truncation.** In a follower dungeon → companion names within the default cap of 15 show in
  full. `/mm set window.text.maxNameLength 8` → names truncate with a single `…` glyph, not three
  periods. `/mm set window.text.maxNameLength 0` → full names again. Result: pass (owner-marked 2026-10-10)
- **GRID-10. Truncation counts characters.** Truncate a name with an accent (`Helyâ`) right at the
  accented character → no replacement box. Result: pass (owner-marked 2026-10-10)
- **GRID-11. Spell names keep their hyphens.** Drill into a player → a spell name containing a hyphen
  keeps it (the realm strip does not reach breakdown rows). Result: pass (owner-marked 2026-10-10)
- **GRID-12. Always show yourself.** In a raid, on the shipped window (Frame → Row → **Maximum rows (0 = as many as fit)**
  0) with Frame → Row → **Always show yourself** on (the default), be ranked below the last visible row
  → the last row drawn is you and the rows above are the top of the list in order. Scroll with the
  wheel until your own row is in view → the last slot returns to its own rank and you appear once.
  Untick the option → the last slot is its own rank throughout. Result: pass (owner-marked 2026-10-10)
- **GRID-13. Sort modes out of combat.** `/mm set window.data.sortMode roster` → group order (you
  first), then role, then name. `/mm set window.data.sortMode provider` → the game's own order.
  Click a statistic's column header → value sorting again (`/mm get window.data.sortMode` reads
  `value`). Result: pass (owner-marked 2026-10-10)
- **GRID-14. An unowned ally has its own row.** After a pull, out of combat → a guardian, totem or pet
  whose owner the unit API never saw has a row under its own name. Result: pass (owner-marked 2026-10-10)
- **GRID-15. A delve companion has a row.** In a delve with Valeera → she has a row mid-pull and again
  after it, with her own name, class color and figures, and out of combat her figure plus yours equals
  the header total. A companion other than Valeera has no row until its creature id is added to
  `Constants.COMPANION_CREATURE_IDS` (issue #56); note its name and the creature id the
  `/mm diagnostics` targets section prints. Result: pass (owner, 2026-10-02)
- **GRID-16. No enemy gets a row.** Hit a PvP Training Dummy, then out of combat → the grid shows only
  you, and the `/mm diagnostics` targets section prints the dummy's `class=WARRIOR` and
  `enemies the grid would admit as a row: 0 of 1` (issue #56). After an open-world pull → no mob's
  name appears as a row, mid-pull or after. If one does, stop and report it with `/mm diagnostics`
  taken out of combat (its targets section prints each enemy's `class=`,
  `enemies carrying a player class: N of M` and the admit count). Result: pass (owner, 2026-10-02)
- **GRID-17. Pets fold into the owner when merged.** With a hunter and a warlock in the group, out
  of combat after a pull, on the shipped settings → each pet has a row of its own under its own name,
  as Blizzard's meter shows it. Note the hunter's and the pet's Damage. Tick General → Behavior →
  **Merge pets into their owner** (it ships off) → the pet rows go, and the hunter's Damage is the
  two figures added together. Leave it ticked for GRID-18. Result: pass (owner-marked 2026-10-10)
- **GRID-18. Pet swaps correct themselves.** With **Merge pets into their owner** still ticked from
  GRID-17, a hunter dismisses and re-summons, or a warlock swaps demons → the new pet's damage is in
  its owner's row again within one refresh, with no row of its own. Untick the option afterwards.
  Result: pass (owner-marked 2026-10-10)
- **GRID-19. The meter-unavailable prompt.** Turn off Blizzard's built-in damage meter (the client's
  setting or CVar), `/reload` → in place of rows, *Blizzard's damage meter is not available.*, *Multi
  Meters reads every number from the game's built-in damage meter. Enable it to see data here.*, and in
  gray *Reason: …* quoting Blizzard's `failureReason` verbatim. No Lua error, never an empty window
  with no explanation. Result: pass (owner-marked 2026-10-10)
- **GRID-20. The meter returns without a reload.** Re-enable the meter → within a few seconds (or after
  a zone change or meter event) the rows come back. Result: pass (owner-marked 2026-10-10)
- **GRID-21. The two empty states differ.** With the meter enabled and no combat data (click the
  header's reset control and accept, WIN-17; a fresh login keeps the old fights, INSTALL-5) → *Waiting
  for combat data...*, never the unavailable prompt. Result: pass (owner-marked 2026-10-10)
- **GRID-22. Bar fills slide.** With Bars → Bar → **Animate bar fills** on (the default), at a dummy →
  each fill slides to its new length instead of stepping four times a second, and when the leader grows
  the other bars shrink smoothly. Result: pass (owner-marked 2026-10-10)
- **GRID-23. Animation off snaps.** Turn Animate bar fills off (or `/mm set window.bars.animate false`)
  → the bars snap. Result: pass (owner-marked 2026-10-10)
- **GRID-24. The animation changes nothing else.** With it on and off → the same numbers, row order
  and export. Result: pass (owner-marked 2026-10-10)
- **GRID-25. The segment menu.** After two or three pulls, click the segment control → a menu of the
  stored fights with durations, a divider, then `Current` and `Overall`, anchored to the session line.
  The segment control is the only route: hovering the empty header left of "Overall" gives no glow and
  clicking there opens nothing. (Amended by FS-MM-FIX, 2026-11-01: out of combat this is the skinned Ka0s menu, with the window's own entry marked. Under the Combat restriction it stays the client's menu, because a secret label cannot be measured.) (Amended by SD-SK-MM, 2026-11-20: the owner's U-21 took the client's menu off the Combat restriction; mid-pull it is the skinned menu too, SKIN-53.) (Amended by FS-MM-GATE, 2026-11-01: the Ka0s menu is the shared context menu and has the title `Segment` and the divider too, so the two menus have one shape.) Result: Passed (owner, 2026-11-02)
- **GRID-26. Pinning a fight.** Pick a stored fight → the grid shows that fight's numbers and the header
  names it. Result: pass (owner-marked 2026-10-10)
- **GRID-27. Tooltips follow the pin.** On a pinned window, hover a cell and drill into a row → both
  describe the pinned fight, not the live pull. Result: pass (owner-marked 2026-10-10)
- **GRID-28. A pin holds through a new pull.** Pull with one window pinned and a second unpinned → the
  pinned one stays on its fight while the other follows the pull. Result: pass (owner-marked 2026-10-10)
- **GRID-29. Current clears the pin.** Pick `Current` → the window follows the live pull again. Result: pass (owner-marked 2026-10-10)
- **GRID-30. A pin survives `/reload`.** Pin a fight, `/reload` → still pinned. Result: pass (owner-marked 2026-10-10)
- **GRID-31. A reset clears a stale pin.** Pin a fight, then reset the meter from the header's reset
  control → on the next refresh the window falls back to Current on its own, never sitting empty.
  Result: pass (owner-marked 2026-10-10)
- **GRID-32. Session ids are never 0.** Run three or four pulls, `/mm diagnostics` → every stored
  `sessionID` is a positive integer; log out and in, pull, read again → still no 0. Pin each listed
  fight → each pins. `/mm get window.data.sessionID` answers the pinned id; after picking Overall it
  answers `0`. `/mm set window.data.sessionID 0` unpins; `/mm set window.data.sessionID -1` → *Invalid
  value for window.data.sessionID*. Record the lowest and highest ids seen. Result: pass (owner-marked 2026-10-10)
- **GRID-33. The roster through Compat (SM-MM-21).** In a real five-player dungeon → the grid shows
  every member with their role icon, and **Roster** sort orders them as before (player first, then
  group order). The unit and group reads now go through `core/Compat.lua`; nothing live should change.
  Result: pass (owner-marked 2026-10-23)
- **GRID-34. The row marks draw over the cells (SM-MM-ZS, 2026-10-24).** Rows → tick **Highlight
  yourself** and **Highlight on mouseover**, and do some damage so your own bar is filled → the 3px
  gold edge shows at the left of your row ON TOP of the filled name cell (before, it hid under the
  fill and showed only through the empty part). Point at any row → the faint white wash covers every
  cell of it, fill and text included. Hovering a cell still opens its tooltip, a click still drills
  down, and the edge covers at most the first pixel of a left class icon or name. Result: pass (owner-marked 2026-10-24)
- **GRID-35. The segment menu ticks the shown segment (V89A-MM, LibKa0s v1.89.0, Widgets 23).** Out of
  combat, click a window's segment control → the stored segments, Current and Overall each keep a tick
  column, and the entry the window shows (a pinned fight, or Current or Overall) carries the Ka0s tick in
  it; the title and the divider carry none. Pick another entry, reopen → the tick has moved to it. In
  combat the client's menu still opens with plain entries and no tick (amended by SD-SK-MM, 2026-11-20: mid-pull it is the skinned menu, ticked, SKIN-53). Fail: no tick, two ticks, or a
  tick that stays on the old entry. Result: not run
- **GRID-36. The self pin in test mode (TS-8, test-sim 2026-12-09).** `/mm test` → the placeholder
  marked as you is the tenth and last row, *Sampleiron*. Windows → Frame → Rows → set **Maximum rows (0 = as many as fit)**
  to 5 with **Always show yourself** on → five rows, the top four by rank and *Sampleiron* pinned into
  the fifth slot. Untick **Always show yourself** → the fifth slot is the fifth-ranked member. Set
  **Maximum rows (0 = as many as fit)** back to 0. Fail: no pinned row at a cap of 5, two rows for you, or a Lua error.
  Result: pass (owner-marked 2026-12-10)
- **GRID-37. Merge pets in test mode (TS-9, test-sim 2026-12-09).** With General → Behavior → **Merge
  pets** off (the default), `/mm test` → beside the ten members a pet row, *Mockfang*, *Samplehunter*'s
  pet, in the pet style; hover its Damage cell → a breakdown. Tick **Merge pets** → the pet row goes and
  *Samplehunter*'s Damage cell grows by about a quarter. Untick it → the pet row returns. Fail: no pet row
  with Merge pets off, a pet row with it on, or a Lua error. Result: pass (owner-marked 2026-12-10)
- **GRID-38. Cross-realm rows in test mode (TS-10, test-sim 2026-12-09).** `/mm test` → every row
  reads one bare name with no `-Realm`, as GRID-8 has it live. Open the Export modal and press **Export
  to CSV** → *Mockflame*, *Mockshield*, *Mockcopper* and *Samplepalm* keep `-Mockrealm` in the `name`
  field (they are from another realm than *Sampleiron*, marked as you), the rest carry none, as
  EXPORT-31 has it live. Fail: a realm on the grid, a cross-realm row's CSV name without its realm, or a
  Lua error. Result: pass (owner-marked 2026-12-10)
- **GRID-39. Rows slide to a new rank (MM-62, issue #62).** Windows → Bars → Bar: under **Animate bar
  fills** there are three new boxes, **Slide rows to new ranks** and **Fade rows in and out** ticked,
  **Flash changed values** unticked. `/mm sim start ranks`, its first *Pull Trash* (the tank surges past
  the damage dealers and falls back; TS-24 replaced the raid scenario here) → whenever the order changes,
  each row glides from its old place to its new one in well under half a second and ends exactly in
  line with the rows around it, with no one-frame flash at the new place before the glide starts.
  Set Windows → Frame → Rows growth to **Up** → the glide still runs the right way. Scroll the wheel
  over a long grid → the rows move at once, with no slide. Fail: a row that jumps, slides the wrong
  way, flickers at its new slot first, ends a pixel off its neighbors, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **GRID-40. The slide mid-pull (MM-62).** In a real group pull, under the Combat restriction → rows
  still glide when the live ranking reorders. Two players of the same class and spec jump rather than
  glide. At the moment combat starts and at the moment it ends, no row slides or fades: the grid
  switches between its two builds in one step. Fail: every row fading or sliding at the start or end
  of combat, a duplicate pair gliding into each other's place, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **GRID-41. Rows fade in and out (MM-62).** `/mm sim start ranks` (TS-24 replaced the zone and raid
  scenarios here): its second *Pull Trash*, after *A mate joins the group*, and its third, after *A mate
  leaves the group* → a player who joins the list fades in at their slot,
  and one who leaves fades out where they were while the rows below glide up. A fading-out row shows
  no tooltip and ignores clicks, and nothing is left behind once it has faded. Fail: a row that
  vanishes or appears instantly, a ghost row that stays on screen or answers the mouse, or a Lua
  error. Result: pass (owner-marked 2026-12-16)
- **GRID-42. Each animation has its own switch (MM-62).** Untick **Slide rows to new ranks** → a
  reorder jumps, while fades still play. Untick **Fade rows in and out** → rows appear and vanish at
  once. `/mm set window.bars.animateRank true` and `/mm set window.bars.animateFade true` bring both
  back. With all three unticked the grid behaves exactly as before this change. Hover each of the three
  rows → its tooltip ends *Watch it with /mm sim start ranks.* (TS-25, test-sim 2026-12-14). Fail: a
  switch that governs the wrong animation, a tooltip naming no scenario, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **GRID-43. Flash changed values (MM-62).** Tick **Flash changed values**, `/mm sim start ranks` (TS-24
  replaced the dungeon scenario here), its first *Pull Trash* → a cell whose number changed lights briefly, and an unchanged cell does not. In a real
  pull under the Combat restriction no cell flashes, and no error is raised. Fail: a flash on an
  unchanged cell, a flash in a real pull, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **GRID-44. Nothing is left running (MM-62).** While rows are sliding and fading in a simulation,
  `/mm disable`, then `/mm enable`; minimize a window and expand it; hide it with `/mm toggle` and show
  it → every row sits on its own slot afterwards, with no half-faded row, no row stuck between slots
  and no leftover ghost. `/mm perf` over a sim raid with the animations on and off (A/B) → no
  meaningful difference in the addon's buckets. Fail: a stuck or ghost row, or a Lua error. Result: pass (owner-marked 2026-12-16)

## TIP

TIP-1 to TIP-21 are checkable out of combat. COMBAT-18 repeats the hover, click and mouse-off checks
among them (TIP-1, TIP-4 to TIP-9, TIP-12 to TIP-17 and TIP-20) mid-pull, where they matter most.

- **TIP-1. Cell tooltip.** Hover a Damage cell → the spells behind the number, with icons, capped at
  **Maximum spells** (10 by default), with an *and N more* line when there are more. Result: pass (owner-marked 2026-10-10)
- **TIP-2. Spell order.** Out of combat → biggest first. Result: pass (owner-marked 2026-10-10)
- **TIP-3. Avoidable Damage lines.** In Test mode (`/mm test`), hover an Avoidable Damage cell → one
  line per spell and nothing else: no "Avoidable" / "Avoidable, Deadly" sub-line and no Overkill line.
  Result: pass (owner-marked 2026-10-10)
- **TIP-4. Name tooltip.** Hover a name cell → every tracked statistic for that player, including
  columns this window does not show; each line wears its own statistic's color (label and amount)
  whatever the bar color mode is; held beside the grid, the Damage line matches the Damage bars'
  red; statistics with no column here are the same hue dimmed, number included, not flat gray. Result: pass (owner-marked 2026-10-10)
- **TIP-5. Drill-down.** Click a Damage cell → the grid is replaced by that player's spell breakdown in
  the same style, with the header `<player> - <stat>`. Clicking the same cell again, or right-clicking
  any row, returns to the grid. There is no Back button. Result: pass (owner-marked 2026-10-10)
- **TIP-6. Breakdown rows show the spell's tooltip.** In a breakdown, hover rows (middle of a cell and
  the name cell) → the client's own spell tooltip, never "No data yet" or a column of zeroed
  statistics, and the row highlights. With `/mm debug on` and then `/mm debug tooltip` (it answers
  *tooltip logging ON — mouse over a row and read the console.*), one `[Tooltip] row spell=<id>` line
  per row entered; `/mm debug tooltip` again answers *tooltip logging off.* Result: pass (owner-marked 2026-10-10)
- **TIP-7. A left-click in a spell breakdown does nothing.** Open a Damage cell's spell breakdown
  (TIP-5) and left-click a row → nothing happens: no empty drill, no new window. (A death list is
  different; see TIP-17.) Result: pass (owner-marked 2026-10-10)
- **TIP-8. The wheel scrolls.** Shrink the window until rows are hidden → the mouse wheel scrolls both
  the grid and a breakdown, stops at both ends, holds through refreshes, and resets to the top on
  entering or leaving a breakdown. Result: pass (owner-marked 2026-10-10)
- **TIP-9. A breakdown holds still.** Watch an open breakdown through several refreshes → its rows do
  not reshuffle. Result: pass (owner-marked 2026-10-10)
- **TIP-10. Renaming keeps the breakdown.** Open a breakdown, rename the window from Windows → General
  → it stays open under the new title. Copy settings onto that window → it returns to the grid. Result: pass (owner-marked 2026-10-10)
- **TIP-11. Death timestamps.** Bars → Text content → **Death timestamps**, try both styles (time of
  day, time ago) → the Deaths cell tooltip and the death list always agree. Result: pass (owner-marked 2026-10-10)
- **TIP-12. Deaths cell tooltip.** Hover a Deaths cell for someone who died → one line per death,
  newest first, each `Death N` with the time on the right; never "Spell breakdown" or "No data yet".
  Result: pass (owner-marked 2026-10-10)
- **TIP-13. The death list.** Click that Deaths cell → a list of that player's deaths, one row each:
  `Death 1`, `Death 2`… numbered chronologically (so the newest-first list counts down), with the
  time of death over a full bar. A time reading `—` (recap no longer held) still has its row. Result: pass (owner-marked 2026-10-10)
- **TIP-14. The counts agree.** The number of rows in the death list equals the number in the cell you
  clicked, out of combat and in. Result: pass (owner-marked 2026-10-10)
- **TIP-15. Death tooltip layout.** A death tooltip has a header, a paragraph gap, a caption, then the
  bars; a header flush against the first bar is the failure (it also restyles every GameTooltip title
  until `/reload`). Result: pass (owner-marked 2026-10-10)
- **TIP-16. What killed them.** Hover a death row → one line per incoming hit, oldest first: seconds
  before death, spell, attacker, damage taken, HP percent remaining. Columns line up; long names clip
  inside their column and never wrap. A melee swing reads `Melee` with the weapon icon (never `#?`).
  The bar is HP remaining, emptying down the list. The last line is the killing blow with an overkill
  clause. A hidden caster shows no parentheses, never `()`. Result: pass (owner-marked 2026-10-10)
- **TIP-17. The recap is the right one.** With a player who died more than once, click a death row →
  Blizzard's own Death Recap for that exact death, not the newest; the list stays open behind it.
  Result: pass (owner-marked 2026-10-10)
- **TIP-18. Feign Death is not a death.** Out of combat, a hunter feigns and leaves combat → not
  counted in the cell or the list. Feign, then really die → the real death is counted. (Mid-pull a
  feign is counted and corrects when combat ends; see scope.md's Known limitations.) Result: pass (owner-marked 2026-10-10)
- **TIP-19. No `C_DeathRecap`.** On a client without it → a Deaths click falls back to Blizzard's
  frame, then to the ordinary breakdown; the cell is never dead. Result: pass (owner-marked 2026-10-10)
- **TIP-20. Leaving hides the tooltip.** Hover a cell, then move the mouse off the window → the
  tooltip always hides; one left pinned under the cursor is the failure. Result: pass (owner-marked 2026-10-10)
- **TIP-21. Death line switches.** Tooltip → Contents; hover a Deaths cell → on a fresh profile each
  line reads *Death 3 | <who>* (**Name the killer** on, **Name the killing spell** off). Turn the killing
  spell on → *Death 3 | <who> | <what>*. Turn Name the killer off → the caster half goes with no
  separator left; turn the spell off → the same. A fall or fire names no caster and melee reads
  **Melee**; neither takes the numbered line with it. Result: pass (owner-marked 2026-10-10)
- **TIP-22. Hide tooltips in combat.** Tooltip → General → **Hide tooltips in combat**, pull, hover a
  cell → no tooltip; leave combat → one appears as soon as the player is out of combat. Result: pass (owner-marked 2026-10-10)
- **TIP-23. Beside the window (rewritten by AD-92-MM, 2026-11-18; standalone-windows, *Tooltip
  placement*).** Tooltip → General → **Tooltip side** offers exactly two choices, **Beside the window**
  (the default) and **Beside, prefer left**. With the window in the middle of the screen and Beside the
  window, hover a Damage cell, a name cell and, after a click into a breakdown, a breakdown row → each
  tooltip opens outside the window's right edge, 2 px from it, its top level with the hovered row's top,
  covering no row of the window. Move the pointer along the row and down the rows → the tooltip moves
  only to follow the row's top, never the pointer. Drag the window against the screen's right edge →
  the same hovers open outside its left edge. Fail: a tooltip over the window's rows, one at the
  pointer, one at a corner of the cell, or a Lua error. Result: owner reported pass (2026-12-25)
- **TIP-24. Tooltip appearance.** Hover cells → every Targets line carries an icon in the spell icon
  column; the player's name is class-colored wherever a tooltip names one; the text color mode reaches
  the spell name as well as the numbers; the bar fill and the backdrop each take their own color, mode
  and opacity. Result: pass (owner-marked 2026-10-10)
- **TIP-25. The tooltip's own bar texture.** Untick Tooltip → Bar → **Use the skin's texture** and
  Bars → Bar → **Use the skin's texture**, then Tooltip → Bar → Bar texture unlike the grid's → the
  tooltip bars change and the grid's do not; change the grid's → the tooltip's do not. (Amended by MM-05, 2026-10-29, the skinning rollout: the
  companions ship ticked.) Result: pass (owner-marked 2026-10-30)
- **TIP-26. Bar spacing.** Tooltip → Bar → **Bar spacing** 6 → space opens between lines; back to 1
  (the shipped default) → the tight spacing returns. Result: pass (owner-marked 2026-10-10)
- **TIP-27. The tooltip font.** Untick Tooltip → Text → **Use the skin's font**, then font, size and
  **Thick outline** → apply to the spell names as well as both number columns. With the companion
  ticked again the size and outline still apply and the face is the skin's. (Amended by MM-05, 2026-10-29, the skinning rollout: the companion.)
  Result: pass (owner-marked 2026-10-30)
- **TIP-28. The tooltip bar border.** Untick Tooltip → Bar → **Use the skin's border**, then Bar border
  → a real LSM border at thickness 2, hover → a border around each spell bar; set it back to **None**,
  hover the same cell → no border at all (a lingering border is the pooled line not being cleared).
  (Amended by MM-05, 2026-10-29, the skinning rollout: the companion.) Result: pass (owner-marked 2026-10-30)
- **TIP-29. Offsets.** Tooltip → General → X offset (px) 60, Y offset (px) -60 → the tooltip
  moves and still stays on screen near the edges. (Amended by AD-92-MM, 2026-11-18: the offsets nudge
  the beside-the-window placement, so with the window mid-screen the tooltip sits 60 px further right
  and 60 px lower than in TIP-23; set both back to 0 → it returns to 2 px off the window's edge. Amended again by AD-92-MM review
  fixes: X offset (px) -60 with the tooltip on the window's right → it stays 2 px off the right
  edge, never over the rows; drag the window against the screen's right edge so it opens on the left →
  -60 moves it 60 px further left, +60 leaves it 2 px off the left edge. Fail: any offset putting the
  tooltip over the window.)
  Result: owner reported pass (2026-12-25)
- **TIP-30. Maximum spells 0.** Tooltip → Contents → **Maximum spells** 0, hover someone with a long
  list → every spell, up to 64, with *and N more* past that; 0 does not act like 10. Result: pass (owner-marked 2026-10-10)
- **TIP-31. Other tooltips are untouched.** After TIP-23 to TIP-30, hover a bag item, a party member's
  unit frame and a quest in the tracker → each looks exactly as always: stock font and spacing, no
  bars, no borders. Result: pass (owner-marked 2026-10-10)
- **TIP-32. The Targets section.** Tooltip → Contents → **Show targets** on, **Maximum targets** 3; out
  of combat after a pull on several enemies, hover your Damage cell → a **Targets** header under the
  spells, listing the enemies you hit, biggest first, with bars and a share column. Result: pass (owner-marked 2026-10-10)
- **TIP-33. Targets on Damage only.** Hover a Healing and an Interrupts cell → no Targets section.
  Result: pass (owner-marked 2026-10-10)
- **TIP-34. Each player's own targets.** Hover another player's Damage cell → their targets, not yours
  and not the group's. Result: pass (owner-marked 2026-10-10)
- **TIP-35. The cap trims after ordering.** Raise Maximum targets to 10 → more enemies, still biggest
  first, led by the same three as at 3. Result: pass (owner-marked 2026-10-10)
- **TIP-36. Targets off costs nothing.** Turn Show targets off → no Targets header, and a `/mm perf`
  capture while hovering shows no `targets` bucket activity. Result: pass (owner-marked 2026-10-10)
- **TIP-37. Tooltip icons have no rough corners (R5-ICON).** After a real pull with a death, hover a
  damage cell, a Deaths cell and a name with Show targets on → every spell icon, the skull on each death
  line, the target icon and the question-mark fallback are cropped just inside the art's own bevel: no
  gray or bevelled corner shows on any of them, and the icons still line up in one column with the
  names beside them. They take no border (inline icons are cropped only). Fail: a native corner on any
  tooltip icon, an icon column out of line, or a Lua error. Result: owner reported pass (2026-12-25)
- **TIP-38. Beside, prefer left (AD-92-MM).** Tooltip → General → **Tooltip side** → **Beside, prefer
  left**, the window mid-screen → a cell tooltip opens outside the window's LEFT edge, top level with
  the row. Drag the window against the screen's left edge → it flips to the right edge. Switch back
  to Beside the window → right again. Fail: the choice changes nothing, or a Lua error. Result: owner reported pass (2026-12-25)
- **TIP-39. An old profile's anchor moves to Beside (AD-92-MM, v26 to v27).** On a profile saved
  before this build with Tooltip anchor set to anything (Top, Bottom right, ...), log in → Tooltip →
  General → **Tooltip side** reads **Beside the window**, the X and Y offsets are what they were, and
  the tooltip opens beside the window as in TIP-23. An X offset kept from the old boxes may point back
  toward the window; it then does nothing on that side (TIP-29) and the tooltip stays 2 px off the
  edge. Fail: an empty dropdown, a reset offset, a tooltip over the rows, or a tooltip still at a
  corner of the cell. Result: owner reported pass (2026-12-25)
- **TIP-40. Window near the screen's edges, and a scaled window (AD-92-MM).** Set Frame → Scale to
  0.8, then 1.3, and Tooltip → General → Tooltip scale to 1.4; park the window against the top edge,
  then the bottom → every cell tooltip still opens beside the window, 2 px from its edge, slid up or
  down only as far as it must to stay on screen, never over the window. Fail: a gap that grows with
  the scale, a tooltip off screen, one over the rows, or a Lua error. Result: owner reported pass (2026-12-25)
- **TIP-41. Beside the window mid-pull (AD-92-MM).** In a real restricted pull (the Combat addon
  restriction active), hover a Damage cell and a name cell → each tooltip opens beside the window as in
  TIP-23. A tooltip that shows a secret amount may answer a secret size to this addon; the library's
  placer then writes nothing and the addon places it beside the window without its size, on the side
  with more room (amended by AD-92-MM review fixes). Fail: a tooltip over the rows (above the hovered
  row), at the pointer, at a corner of the cell, or a Lua error. Result: owner reported pass (2026-12-25)
- **TIP-42. A test-mode death never opens Blizzard's recap (TS-2, test-sim 2026-12-09).** `/mm test`,
  click a placeholder member's Deaths cell → the drill-down opens on that member's deaths (or, where the
  client cannot read recaps, its own breakdown), and chat prints *Blizzard’s death recap cannot open a
  test-mode death.* Click a death row in the drill-down → the same line, and no Blizzard death recap
  frame opens. `/mm test` off → a real death's row opens Blizzard's recap as before (TIP checks above).
  Fail: Blizzard's recap frame opening in test mode, an empty recap frame, or a Lua error. Result: pass (owner-marked 2026-12-10)
- **TIP-43. The Targets section in test mode and in a simulation (TS-5, test-sim 2026-12-09).**
  Windows → Tooltip → Contents → tick **Show targets**. `/mm test`, hover a placeholder damage dealer's Damage cell → the
  tooltip carries a Targets section listing *Arcanotron Custos*, *Seranel Sunlash* and *Gemellus*,
  biggest first. `/mm test` off, `/mm sim start dungeon`, and between the trash and the boss hover a
  damage dealer's Damage cell → a Targets section naming the trash; after the boss → the boss joins it on
  Overall. Untick **Show targets** → no section in either. Fail: no Targets section with the option on, a
  section with it off, or a Lua error. Result: pass (owner-marked 2026-12-10)
- **TIP-44. Death times read minutes ago in test mode and a simulation (TS-6, test-sim 2026-12-09).**
  Windows → Tooltip → Contents → Deaths → set **Death timestamps** to *ago*. `/mm test`, click a
  placeholder member's Deaths cell → every death row reads seconds or minutes ago, never more than an
  hour, the newest at the top. `/mm test` off, `/mm sim start dungeon`, and after the boss drill into the
  dead damage dealer's Deaths → the death reads seconds ago. Set the style back to the clock → today's
  time of day. Fail: a death reading thousands of minutes ago, a clock time in the future, or a Lua
  error. Result: pass (owner-marked 2026-12-10)
- **TIP-45. Inline tooltip icons cropped 0.08 (skinning-§11, IR-R-MultiMeters).** Hover a damage cell
  (spell lines), a Deaths cell (the skull on each death line) and a cell with Targets (the target icon
  line) → every inline icon shows no rough Blizzard border at its edges, a touch tighter than before
  (8..92 of 100 a side), and each still lines up with its line's text. Fail: a visible icon border, an
  icon off its line, or a Lua error. Result: owner reported pass (2026-12-25)
- **TIP-46. Show tooltips (SETTINGS D-1).** Windows → Tooltip → General → untick **Show tooltips** → the five rows
  below it gray out. Hover a cell, a name, and in a breakdown a spell and a death → nothing opens; the title bar
  buttons still say what they do. Tick it → the rows are live and every tooltip is back. Fail: an empty tooltip, a row
  still live, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **TIP-47. Maximum deaths (SETTINGS D-1).** `/mm sim start night` and let the pull finish, then hover the Deaths
  cell that reads 15 → 12 lines. Tooltip → Contents → **Maximum deaths (0 = all)** 3 → three lines, the newest. 0 →
  all 15. (Test mode's rows hold three deaths at most, so they cannot show the cap.) Fail: another number of lines,
  or a Lua error. Result: pass (the owner's word, 2027-01-01)

## EXPORT

Everything here works at a target dummy; the combat refusals are COMBAT-23 to COMBAT-26.

- **EXPORT-1. The modal opens over its window.** Out of combat after a pull, drag a window to a corner
  and click its export control → the modal opens centered on that window. Result: pass (owner-marked 2026-10-10)
- **EXPORT-2. The modal's title bar.** Its title reads **Multi Meters · Export** (MM-A-52), drags the modal, and ends in the
  collection's close icon (the one the window header draws), gray at rest and red under the pointer; a
  thin gray multiplication sign means LibKa0s was not told the addon folder or the art is missing.
  Result: pass (the owner's word, 2027-01-01)
- **EXPORT-3. The modal's layout (FU-MM-EXPORT, LibKa0s#163).** The modal is LibKa0s's export window now. Three selectors
  stacked, **Metric**, **Lines**, **Channel** (in that order, the owner's O1), each reading
  `Label: value`, with no Data set or Format row, then two buttons side by side, **Export to CSV** at the
  left and **Print to Chat** at the right, the same width. Fail: a Format row, Channel above Lines, or a
  Lua error.
  Result: owner reported pass (2026-12-25)
- **EXPORT-4. Action icons (FU-MM-EXPORT, LibKa0s#163).** A spreadsheet icon left of Export to CSV's label and a speech
  bubble left of Print to Chat's; the words stay, centered, in each half-width button. Each selector
  ends in this addon's chevron, not Blizzard's gold arrow.
  Result: owner reported pass (2026-12-25)
- **EXPORT-5. One modal, reused.** Open it from window 1, close it, open it from window 2 → it
  re-centers on window 2 and exports window 2's segment. Result: pass (owner-marked 2026-10-10)
- **EXPORT-6. Closing.** Esc closes it, and so does the close button. Result: pass (owner-marked 2026-10-10)
- **EXPORT-7. Esc with a menu open.** Open Metric, Channel or Lines, press Esc without picking → the
  modal and its dropped menu both close; no menu is left floating. Result: pass (owner-marked 2026-10-10)
- **EXPORT-8. The selector menu.** Click Metric → a flat dark menu drops directly under the button,
  left-aligned with it, with no gold title bar; the current row is gold and the rest light gray (like
  Bank Ledger's Data Set menu, not a Blizzard right-click menu). The same on Channel and Lines. Result: pass (owner-marked 2026-10-10)
- **EXPORT-9. A click outside lands.** With a menu open, left-click and then right-click on the modal
  behind it → the menu closes and the click takes effect in the same press. Result: pass (owner-marked 2026-10-10)
- **EXPORT-10. Picking repaints at once.** Pick a different entry in each selector → the menu closes
  and the button reads the new choice before the menu has finished closing. Result: pass (owner-marked 2026-10-10)
- **EXPORT-11. One menu at a time.** Open Metric, then click Channel without picking → Metric closes as
  Channel drops; never two menus. Result: pass (owner-marked 2026-10-10)
- **EXPORT-12. No leading glyphs.** No row in the three menus shows a box or stray character before its
  label. Result: pass (owner-marked 2026-10-10)
- **EXPORT-13. Metric follows the window.** Export from a window sorted by Healing → **Metric:
  Healing** before you touch anything; from another sorted by Interrupts → **Interrupts**. There is no
  "Match the window" entry. Result: pass (owner-marked 2026-10-10)
- **EXPORT-14. A pick holds until the next open.** Pick Deaths → the button reads Deaths and the chat
  dump ranks by Deaths. Close, re-open from a window sorted by Healing → **Healing** again. Result: pass (owner-marked 2026-10-10)
- **EXPORT-15. The whisper row (FU-MM-EXPORT, LibKa0s#163).** Walk Channel through every entry → a row, `Whisper to: ` in
  gold with an edit field in the same flat box, appears directly under **Channel** and only for
  **Whisper**; the modal grows by one row with the buttons moving down, nothing overlapping; back to
  **Self only** → the row goes and the modal shrinks.
  Result: owner reported pass (2026-12-25)
- **EXPORT-16. The name box shows its text (FU-MM-EXPORT, LibKa0s#163).** Type a full name → fully visible, on the caption's
  baseline.
  Result: owner reported pass (2026-12-25)
- **EXPORT-17. The name is stored without Enter (FU-MM-EXPORT, LibKa0s#163).** Type a name and press Enter → stored, focus
  leaves the box. Type a name and click away → stored anyway. Type a name and click **Print to Chat**
  straight away → it is whispered.
  Result: owner reported pass (2026-12-25)
- **EXPORT-18. Esc in the box (FU-MM-EXPORT, LibKa0s#163).** Esc → focus clears and the modal stays; a second Esc closes it.
  Result: owner reported pass (2026-12-25)
- **EXPORT-19. The name is kept (FU-MM-EXPORT, LibKa0s#163).** Switch to another channel and back to Whisper → your name is
  still there.
  Result: owner reported pass (2026-12-25)
- **EXPORT-20. A blank whisper is refused (FU-MM-EXPORT, LibKa0s#163).** Whisper with the box empty (or spaces), Print to
  Chat → one line *Enter a name to whisper to.*; nothing sent, no error.
  Result: owner reported pass (2026-12-25)
- **EXPORT-21. Cross-realm whispers (FU-MM-EXPORT, LibKa0s#163).** Channel **Whisper**, type a player from another realm in
  the box as `Name-Realm` (the form `/w` takes), **Print to Chat** → the lines reach that player.
  Result: owner reported pass (2026-12-25)
- **EXPORT-22. The CSV window.** With several players in the segment, **Export to CSV** → a wider
  window opens above the modal (the modal stays visible under it), centered on the meter window,
  titled **Multi Meters · Export — Ctrl+C, then Esc** (MM-A-52), ending in the same close icon, its text in
  the bundled JetBrains Mono with the digit columns lined up. Result:
- **EXPORT-23. Pre-selected, from the top.** The whole text is highlighted the moment it appears, with
  the view at the top of the file. Result: pass (owner-marked 2026-10-10)
- **EXPORT-24. Copying.** Ctrl+C, paste into a text editor → the whole CSV with its line breaks, not one
  line. Result: pass (owner-marked 2026-10-10)
- **EXPORT-25. Esc closes only the copy window.** With the copy window and the Export modal open,
  press Esc → only the copy window closes; the modal stays. Result: pass (owner-marked 2026-10-10)
- **EXPORT-26. One copy window.** Export again without closing it → it refills rather than stacking a
  second; after `/reload`, export again → still one window, still centered. Result: pass (owner-marked 2026-10-10)
- **EXPORT-27. It follows the meter window.** Drag the meter window elsewhere and export → the copy
  window centers on it there. Result: pass (owner-marked 2026-10-10)
- **EXPORT-28. The first open.** On the first export of a session, lines may wrap oddly while the scroll
  frame is unlaid (the 590px fallback) and not on the second → cosmetic; note it if seen. Result: pass (owner-marked 2026-10-10)
- **EXPORT-29. The file in a spreadsheet.** Paste the CSV into a spreadsheet → one header row and one
  row per player; the header row is byte-identical to the line quoted in LOC-1; every catalog
  statistic is present even from a window showing only Damage, with `_ps` on Damage and Healing only
  and one `_pct` per statistic; values are raw integers (`4821993`, not `4.8M`) and `_pct` a bare
  two-decimal number; `session` (the segment the window's header names) and `duration` repeat on
  every row; absent figures are empty cells, never `nil`; no trailing blank row; a raid over 40 stops
  at 40 data rows. Result: pass (owner-marked 2026-10-10)
- **EXPORT-30. A name with a space and a hyphen.** After a follower dungeon or delve, export → an NPC
  ally such as `Crenna Earth-Daughter` arrives whole, unquoted, in one cell. Result: pass (owner-marked 2026-10-10)
- **EXPORT-31. The CSV keeps the realm.** Group with someone from another realm and export → their
  `name` keeps `-Realm`. Result: pass (owner-marked 2026-10-10)
- **EXPORT-32. Commas and quotes.** A name containing a comma or a quote → that field is wrapped in
  double quotes with inner quotes doubled, and reads as one cell. Result: pass (owner-marked 2026-10-10)
- **EXPORT-33. Self only reaches nobody.** Do this before any other channel. Channel **Self only**,
  Metric Damage, Lines 5, Print to Chat → the lines appear in your frame, each with the `[MM]` banner
  and with no notice line before them, and a group member sees nothing (anything seen is a hard fail).
  Result: pass (owner-marked 2026-10-10)
- **EXPORT-34. The dump's shape.** A header line `Multi Meters — Damage — Current (2:14)` then ranked
  lines such as `1. Mockflame 4.8M (84.2K, 31.2%)`, abbreviated. Result: pass (owner-marked 2026-10-10)
- **EXPORT-35. Only meaningful parentheses.** Metric Deaths or Interrupts → no per-second figure
  (`1. Mockflame 3 (12.5%)`); never an empty `( )`. Result: pass (owner-marked 2026-10-10)
- **EXPORT-36. The ranking follows the metric.** Metric Healing → the top healers, not the damage
  ranking with healing beside it. Result: pass (owner-marked 2026-10-10)
- **EXPORT-37. The line cap.** Walk all five Lines choices; Lines 3 → four lines (header plus three);
  Lines 40 in a five-player group → six lines, not forty. Result: pass (owner-marked 2026-10-10)
- **EXPORT-38. The channels (FU-MM-EXPORT, LibKa0s#163).** The send is the library's now. Say reaches people nearby, Party
  and Raid the group, Instance a dungeon or LFR group, Guild the guild; each sends the same lines
  without the `[MM]` banner, and a group send ends with *Exported N rows to chat.* in your own chat. A
  Party export that only prints to you, after *This client has no way to send chat messages, so the
  export was printed to you instead.*, is the failure.
  Result: owner reported pass (2026-12-25)
- **EXPORT-39. The channel list (FU-MM-EXPORT, LibKa0s#163).** Channel offers Say, Party, Raid, Instance, Guild, Whisper,
  Whisper my target and Self only, in that order; there is no Automatic. A profile that stored the
  retired `AUTO` (`/mm set` refuses it; hand-edit the SavedVariables) opens on Self only.
  Result: owner reported pass (2026-12-25)
- **EXPORT-40. Say outdoors (FU-MM-EXPORT, LibKa0s#163).** In a city, Lines 20, Say → every line leaves inside the click,
  after a one-line warning that the server may drop some; only the header arriving is the failure.
  Result: owner reported pass (2026-12-25)
- **EXPORT-41. Say inside an instance (FU-MM-EXPORT, LibKa0s#163).** Lines 20, Say inside a dungeon or raid → staggered,
  about seven seconds, all twenty arrive.
  Result: owner reported pass (2026-12-25)
- **EXPORT-42. The pause every fifth line (FU-MM-EXPORT, LibKa0s#163).** Lines 20 to Party → five quick lines, a beat, five
  more.
  Result: owner reported pass (2026-12-25)
- **EXPORT-43. Whisper (FU-MM-EXPORT, LibKa0s#163).** With a name in the box → it reaches that character and nobody else.
  Result: owner reported pass (2026-12-25)
- **EXPORT-44. Whisper my target (FU-MM-EXPORT, LibKa0s#163).** The box is hidden. Target a group member → they get it; a
  cross-realm member → it still arrives. Nothing targeted → *You have no target to whisper to.*; a boss
  or NPC → *Your target is not a player.*; neither sends or prints the dump to you.
  Result: owner reported pass (2026-12-25)
- **EXPORT-45. The target is read at the click (FU-MM-EXPORT, LibKa0s#163).** Open the modal on one target, switch targets,
  send → it goes to the second.
  Result: owner reported pass (2026-12-25)
- **EXPORT-46. A whisper to nobody stops (FU-MM-EXPORT, LibKa0s#163).** Whisper a nonsense name, Lines 20 → after the game's
  "No player named ..." the addon says once *There is nobody called '...' to whisper to. The rest of
  the export was not sent.* and the other nineteen lines are dropped.
  Result: owner reported pass (2026-12-25)
- **EXPORT-47. No line is cut (FU-MM-EXPORT, LibKa0s#163).** A long NPC ally name on a line with a share → the line arrives
  whole (the library cuts only a line over 255 bytes, which no ranked line reaches).
  Result: owner reported pass (2026-12-25)
- **EXPORT-48. An empty segment.** Out of combat, click the header's reset control and accept (the
  window reads *No combat data yet*, WIN-17; a fresh login is no substitute, since the old
  fights survive it, INSTALL-5), open the export modal, Channel **Self only**, **Print to Chat**, then
  **Export to CSV** → each prints one line *There is nothing to export.*; nothing is sent, no copy
  window opens, no error. Result: pass (owner-marked 2026-10-10)
- **EXPORT-49. What is remembered (FU-MM-EXPORT, LibKa0s#163).** Set Metric Healing, Channel Party, Lines 20 and a whisper
  name; close; `/reload`; re-open → Channel, Lines and the name are as you left them for every window
  (they are addon-wide, the same `export.*` settings as before: nothing was migrated); Metric reads the
  opening window's sort column. With `/mm debug on`, re-open on the same window → no
  `[Set] export.metric` line.
  Result: owner reported pass (2026-12-25)
- **EXPORT-50. No Export group in the panel.** General shows no Export group; the modal is the only
  place these are set. Result: pass (owner-marked 2026-10-10)
- **EXPORT-51. The CLI reaches the export rows.** `/mm get export.channel` answers; with the modal
  closed, `/mm set export.lines 10`, re-open → `Lines: 10`. Result: pass (owner-marked 2026-10-10)
- **EXPORT-52. `/mm export` uses the active window.** With two windows, select the second in the band
  and pin it to a different segment, `/mm export`, Export to CSV → the `session` column names the
  second window's segment. With nothing ever selected, it opens for the first window. Result: pass (owner-marked 2026-10-10)
- **EXPORT-53. `/mm export <name>`.** `/mm export Multi Meters #1` → the modal for that window (name
  case and inner spaces kept). Result: pass (owner-marked 2026-10-10)
- **EXPORT-54. An unknown window.** `/mm export Nosuchwindow` → *No window named 'Nosuchwindow'.* and
  nothing opens. Result: pass (owner-marked 2026-10-10)
- **EXPORT-55. A window never drawn.** For a window that exists but has not been drawn this session
  (for example one a hide rule has kept hidden since login), `/mm export <its name>` → it exports (the
  verb hands over the config, not the live frame). Result: pass (owner-marked 2026-10-10)
- **EXPORT-56. The Export modal's title bar sits on its band (R5-WIN).** On Ka0s Default, open the
  Export modal (the export control on a meter's header) → its title bar runs flush inside the modal's
  edge with no strip of body color between them, and the *Export* caption and the close button sit on
  the bar's vertical middle. Pick WoW Midnight (its 2px edge) and WoW Default in turn → the same in
  each, the bar inside each skin's edge. Fail: a caption or close high or low on the bar, a gap above
  the bar, or a Lua error. Result: owner reported pass (2026-12-25)
- **EXPORT-57. The Export modal's title bar reads settings · close (AD-86-MM; LibKa0s
  `W.HeaderButtons`).** Open the Export modal → its title bar ends in two marks, a gear directly left
  of the close, 6 px apart and the close 6 px in from the corner, both on the bar's middle. Hover the
  gear → *Open settings* above it, the gear lighting in the skin's link color; hover the close →
  *Close*, the X red. Click the gear → the modal closes first and this addon's settings panel opens,
  not hidden under the modal. Reopen the modal, close it with the X → it closes. Pick Obsidian → the
  same. Fail: no gear, the panel opening under the modal, a mark with no tooltip, or a Lua error.
  Result: owner reported pass (2026-12-25)
  Superseded on 2026-11-24 by EXPORT-58: the modal is a companion and carries no gear.
- **EXPORT-58. The Export modal and its copy window carry the close alone; the meter window keeps
  the gear (FB-MM-01; standalone-windows, *Settings is on every window but a companion*, standard
  v2.119.0, S-T5).** Open the Export modal from a meter's export mark → its title bar ends in the close
  alone, 6 px in from the corner on the bar's middle, with no gear beside it; hover it → *Close*, the X
  red; click it → the modal closes. Reopen it and press the CSV button → the copy window's title bar
  carries the close alone too. `/mm export` → the same modal, the close alone. The meter window's own
  header still carries its gear beside the close, and the gear opens this addon's settings. Pick
  Obsidian → the same. Fail: a gear on the modal or the copy window, a meter window without its gear,
  or a Lua error.
  Result: owner reported pass (2026-12-25)
- **EXPORT-59. An export in test mode reaches nobody (TS-1, test-sim 2026-12-09;
  events-frames-taint-§11).** In a party, `/mm test`, open the Export modal, Channel **Party**, Print to
  Chat → each line prints in your own chat as `[test] PARTY: …`, and nobody in the group sees anything
  (ask them, or check a second account). Channel **Whisper** with a name → `[test] WHISPER -> <name>: …`
  lines, and the whisper never arrives. `/mm test` off, Print to Chat on Party → the lines reach the group
  again. Fail: a line that reached anyone in test mode, a missing `[test]` prefix, or a Lua error.
  Result: pass (owner-marked 2026-12-10)
- **EXPORT-60. The Export modal fades (FF-2, LibKa0s#98).** Open the Export modal from a window's export
  mark → it fades in; its close mark → it fades out. Close it and reopen it before the fade-out ends → it
  turns around and fades back in. Its copy window (Export CSV) fades in and out too. Escape closes the
  modal at once. Set General → Window → both durations to 0, or untick the fade → it opens and closes at
  once. Fail: a pop at the defaults, a blink on the quick reopen, a fade at 0 s or with the fade off, or a
  Lua error. Result: pass (owner-marked 2026-12-16)
- **EXPORT-61. Opening Export moves no meter window (PL-R-MultiMeters, perf audit W12).** With two meter
  windows, sort one by Healing, `/mm debug` on, and open its Export modal → the Metric button reads
  Healing, and neither meter window flickers or redraws as the modal opens; the console shows
  `[TIMING] Export (first): <ms> ms (seed ..., window ...)` without `(over the 50 ms budget)`. Fail:
  a window flicker on the open, a Metric that did not follow the sort, an over-budget mark, or a Lua
  error. Result: owner reported pass (2026-12-25)
- **EXPORT-62. The CSV is the library's serializer (LibKa0s#159, IR-R-MultiMeters).** Out of combat, open
  Export from a window with a fight in it and press **Export to CSV** → the copy window shows the same CSV
  as before: header `session,duration,name,class,spec,role` followed by the stat columns; one row per player,
  each line ending in a line break; a session name with a comma arrives quoted. Paste into a spreadsheet
  → columns line up. Print to Chat, its Metric, Channel and Lines choices and the Whisper-to row work as
  before. Fail: a changed header, a shifted column, a missing row, a chat export gone, or a Lua error.
  Result: owner reported pass (2026-12-25)
- **EXPORT-63. The Export title stays centered and unclipped (LibKa0s#140, IR-R-MultiMeters;
  FU-MM-EXPORT).** The title band is the library window's now. Open the Export modal under Ka0s Default
  and under one other skin → "Multi Meters · Export" (MM-A-52) sits centered in the title band, clear of the
  close mark, in one line. Fail: a title under the close mark, wrapped, or off center.
  Result:
- **EXPORT-64. A pull with the modal open grays it at once (FU-MM-EXPORT, LibKa0s#163).** Open the Export modal out of
  combat, then pull (or wait for the restriction) → the red status line *Export is not available while
  the game restricts combat data.* appears above the buttons, both buttons gray and the modal grows by
  the line; a click on either says the same sentence once in chat and sends nothing. After combat → the
  line goes and both buttons light again. Fail: a lit button mid-pull, a send mid-pull, or a Lua error.
  Result: owner reported pass (2026-12-25)
- **EXPORT-65. Test mode keeps the real pacing (FU-MM-EXPORT, LibKa0s#163).** `/mm test`, Channel **Party**, Lines 20, Print
  to Chat → the `[test] PARTY: …` lines arrive in your own chat at the real send's pace (five quick
  lines, a beat, five more), then *Exported 20 rows to chat.* after the first. Nobody else sees
  anything (EXPORT-59).
  Result: owner reported pass (2026-12-25)
- **EXPORT-66. The Export modal says its rows are samples (MM-171, LibKa0s#171).** `/mm test`, then open Export →
  an amber strip under the title says the rows are samples, and no row is covered, also with Channel set to
  Whisper. Turn test mode off with the modal open → the strip goes and the modal shrinks back. In a
  simulation (`/mm sim`) the strip is cyan. Fail: a row under the strip, a strip left behind, or a Lua error.
  Result: pass (owner-marked 2026-12-29)
- **EXPORT-67. So does the copy window (MM-171, LibKa0s#171).** Export to CSV while test mode is on → the copy
  window carries the same strip. Turn test mode off while it is open → its strip stays, because its text is
  still samples. The copied text holds no such line. Fail: a marker line in the CSV or in a chat line, or a Lua
  error. Result: pass (owner-marked 2026-12-29)

## INSIGHTS

The Insights window (issue #61): one finished segment explained, out of combat only. Run it after a
pull with a group, at a dummy, or in `/mm sim start dungeon`.

- **INSIGHTS-1. It opens from the segment menu.** Out of combat after a pull, open a window's segment
  control → the menu ends with a divider and **Insights**, with no tick. Click it → the Insights window
  opens in the middle of the screen, titled **Multi Meters · Insights** (MM-A-52), and its picker reads the
  segment that window shows. (Its gear is INSIGHTS-19's check.) Fail: no entry, a tick on it, a title
  without the addon's name, or a Lua error.
  Result:
- **INSIGHTS-2. `/mm insights`.** `/mm insights` → it opens on the segment of the window the settings
  panel points at; `/mm insights <name>` on that window's; `/mm insights Nowhere` → `No window named
  'Nowhere'.` in chat. With the addon disabled, `/mm insights` is refused with the disabled line.
  Result: pass (owner-marked 2026-12-16)
- **INSIGHTS-3. The cards add up.** On a finished segment, compare the cards with a meter window on the
  same segment showing every column → **Damage** is the column's group total, **Group DPS** is it over
  **Length**, **Group HPS** the healing over the length, and **Interrupts**, **Dispels**, **Deaths** and
  **Avoidable damage** are the column totals. Hover a card → what it counts. Fail: a figure that does
  not match the column, a blank card with data, or a Lua error.
  Result: pass (owner-marked 2026-12-16)
- **INSIGHTS-4. Overall beside a pull.** On Current or a stored segment → an **Overall** divider and
  four cards (DPS, HPS, Length, Deaths) for the whole run under the segment's cards. Pick **Overall** in
  the Insights picker → those four go and the cards are Overall's. The meter window's own segment does
  not move. Result: pass (owner-marked 2026-12-16)
- **INSIGHTS-5. The sections.** **Shares**: a stacked bar each for Damage, Healing and Interrupts, one
  segment per player in their class color, hover a segment → the player, the amount and their share.
  **Utility vs output**: everyone with an interrupt or a dispel, most first, each with "Damage rank N"
  under the name. **Avoidable damage**: by player, hover → their top spells; then the **Avoidable
  spells** list for the group. **Deaths**: one row per death, "Name, death N" with the killing blow's
  caster and spell, oldest first. Fail: a section with data missing, a wrong class color, or a Lua error.
  Result: pass (owner-marked 2026-12-16)
- **INSIGHTS-6. In combat it computes nothing.** Open Insights, then pull a dummy → the charts go and the
  window says **Available after combat**; no Lua error through the whole pull (`/mm debug on` shows no
  Insights line). Open it mid-pull from the segment menu or `/mm insights` → the same sentence. Leave
  combat → the charts come back by themselves, on the finished segment. Fail: any figure drawn
  mid-pull, a Lua error, or a window that stays on the sentence after combat.
  Result: pass (owner-marked 2026-12-16)
- **INSIGHTS-7. The picker and refreshes.** The picker lists the stored segments newest first, then
  Current and Overall. Pick an older segment → the cards and sections change to it. Finish another pull
  with Insights open on Current → it redraws on its own. Reset the meter → it redraws empty, *No data for
  this segment.* Result: pass (owner-marked 2026-12-16)
- **INSIGHTS-8. Test mode and the simulator.** `/mm test`, open Insights → the sample group's numbers,
  in the same sections. `/mm sim start dungeon`, play it through → its last step, *Open Insights on the
  boss*, opens Insights on the boss segment with the sample group and the dead damage dealer's killing
  blow under Deaths. Result: pass (owner-marked 2026-12-16)
- **INSIGHTS-9. Skins, Escape and the stand-down.** Switch the skin with Insights open → its frame,
  title bar, picker, cards and bars repaint. Escape closes it, and so does its close mark. Start a
  `/mm perf` capture with it open → it closes; `/mm insights` during the capture is refused with *Insights
  is not available while Multi Meters is turned off.* `/reload` → nothing was saved (no `insights` key in
  `MultiMetersDB`). Result: pass (owner-marked 2026-12-16)
- **INSIGHTS-10. One rebuild when a pull ends (MM-REV, the branch review).** In a group, open Insights on
  Current and pull a pack, so it says **Available after combat**. `/mm perf start` just before the last
  mob dies, `/mm perf finish` a few seconds after → the charts come back a moment (about a fifth of a
  second) after combat ends, in one redraw, with no visible hitch at the end of the pull. Close
  Insights, end another pull → nothing changes. Fail: the window flickering through several redraws as
  combat ends, a stall at the pull's end that is gone with Insights closed, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **INSIGHTS-11. The test and sim strips (TS-19, test-sim 2026-12-14).** `/mm test`, open Insights → an
  amber strip sits directly under its title bar, the picker and the cards below it, and the title reads
  just **Multi Meters · Insights** (MM-A-52), with no mode word. With it open, untick Settings → General →
  Master controls → **Test mode** → the strip goes, the picker moves back up and the window redraws on live data (or *No data for this segment.*).
  `/mm sim start dungeon` and play it to its last step → the Insights window it opens carries a cyan
  strip under its title bar; `/mm sim stop` → the strip goes. Fail: either mode's figures with no strip,
  a strip over the picker, a title word beside a strip, a placeholder figure left after test mode ends,
  or a Lua error. Result:
- **INSIGHTS-12. Test mode's Overall is a longer run (TS-26, test-sim 2026-12-14).** `/mm test`, open
  Insights on Current → the cards read a 3:32 length; the **Overall** cards under the divider read 10:36
  with the same **Group DPS** and **Group HPS** as the segment's. With two meter windows, one on Current
  and one on Overall → the same people in the same order, the Overall window's totals three times the
  Current window's and its per-second figures the same; the session line reads 10:36 on Overall and 3:32
  on Current. Fail: Overall's cards repeating the segment's length, a different DPS, a reordered grid, or
  a Lua error. Result: pass (owner-marked 2026-12-16)
- **INSIGHTS-13. The Insights window fades (FF-2, LibKa0s#98).** Open Insights from a window's title bar →
  it fades in; its close mark → it fades out, then is gone. Close it and open it again before the fade-out
  ends → it fades back in from where it was. Set General → Window → both durations to 0 → it opens and
  closes at once; untick the fade → at once too. Escape closes it at once (no fade). `/mm disable` with it
  open → it goes. Fail: a pop at the defaults, a blink on the quick reopen, a fade at 0 s or with the fade
  off, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **INSIGHTS-14. The first open draws the cards, then the sections (PL-R-MultiMeters, perf audit W9).**
  `/reload`, `/mm debug` on, play a pull with deaths, then open Insights from a meter window's segment
  menu → the cards show at once with a **Loading...** line under them, and the Shares, Utility,
  Avoidable damage and Deaths sections fill in on the next frame, the loading line gone. The console
  shows `[TIMING] Insights (first): <ms> ms (frame ..., model and draw ...)` and then
  `[TIMING] Insights sections (first): <ms> ms`, neither saying `(over the ... ms budget)`. Close and
  reopen it → it draws whole at once, no loading line. Fail: an empty window or a loading line that
  stays, sections that never fill, an over-budget mark, or a Lua error. Result: owner reported pass (2026-12-25)
- **INSIGHTS-15. A reopen, a pick and a new pull (PL-R-MultiMeters, the model cache).** With Insights open
  on Current after a pull, pick **Overall**, then **Current** again → each pick redraws at once and the
  console's `[TIMING] Insights pick` lines show no `(over the 16 ms budget)`. Close and reopen → the same
  figures, instantly. Pull again (a death or two) and open Insights after combat → the cards, the deaths
  count and the Deaths list show the NEW pull, not the old one. Reset the client's damage meter with
  Insights closed, then open it → *No data for this segment.* or the fresh
  figures. Open Insights after a pull with a hunter or warlock pet, close it, tick **Merge pets into
  their owner** in General > Behavior and reopen it → the pet's figures are in its owner's row, not a
  row of their own (and back when unticked). In a raid night with more than ten deaths, the Deaths list shows ten rows, each with its
  killing blow. Fail: a stale figure after a new pull or a reset, a death row with **unknown** where
  the killing blow was named before, an over-budget pick, or a Lua error. Result: owner reported pass (2026-12-25)
- **INSIGHTS-16. The Insights title stays centered and unclipped (LibKa0s#140, IR-R-MultiMeters; the longer title, MM-A-52).** Open
  Insights, then narrow it to its minimum width → the title stays centered while it fits; once it does
  not, it slides left and ends in an ellipsis, never under the close mark. Widen it → it is centered
  again. Fail: an overlap with the controls, a wrapped title, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **INSIGHTS-17. The cards look like the Farm Session boxes (LibKa0s v1.143.0).** Client: both. Open
  Insights with recorded fights (or test mode), Loot History's Farm Session panel beside it → every card,
  Overall's too, has its small gray label on top and its larger white figure under it, centered, on the
  same card; a figure with a color of its own keeps it; the cards are the size they were. Switch skins →
  they follow. Fail: a gold figure, a figure over its label, the two overlapping, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **INSIGHTS-18. The bars reach close to their names and numbers (LibKa0s v1.145.0).** Client: both. Open
  Insights with recorded fights (or test mode) → in every section the bars start a small gap after the longest
  name and end a small gap before the numbers, all bars of a section start and end level, and no name or number
  is cut that has room. With the window open, change the skin and the font → the bars are laid again at once.
  Fail: a wide empty strip beside the numbers, text over a bar, a name newly cut with "…", or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **INSIGHTS-19. The settings gear (MM-A-48).** Open Insights out of combat → its title bar ends with a gear
  and the close mark, in that order, and hovering the gear says *Open settings*. Click it → this addon's
  settings open and Insights fades out, so nothing covers them. Open Insights again, enter combat and click
  the gear → chat says the settings can't open in combat and Insights stays up. Hide every meter window with
  `/mm toggle` → Insights stays. Fail: no gear, Insights left over the settings, Insights gone in combat with
  no settings, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **INSIGHTS-20. Insights window scale (SETTINGS D-3).** Open Insights out of combat and drag it off center. General →
  Window → **Insights window scale** 1.50 → it grows at once, its top-left corner stays put and it stays on screen.
  The meter windows, the debug console and the export window keep their size. Close it, `/reload` and open it → still
  1.50. Set 1.00 → its first size. Fail: a jump, a window partly off screen, another window resized, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)

## COMBAT

Every check here needs a real pull (a Mythic+ pack or raid pull) with BugSack cleared, the window
locked, the default value sort (`/mm get window.data.sortMode` reads `value`) and the six default
columns, unless it says otherwise. Record the
dungeon and key level (or raid), group composition, number of packs and whether the error frame
stayed empty; "no errors" from a dummy is not evidence here.

- **COMBAT-1. No Lua error through a key.** Zone in (the window shows the whole group between packs),
  fight at least three packs and one boss without touching anything, check the error frame after each →
  empty. Watch for *attempt to compare two secret values*, *…arithmetic on a secret value*, *…use a
  secret value as a table index*, *…get length of a secret value* and `table.concat` errors. Result: pass (owner-marked 2026-10-10)
- **COMBAT-2. Bars move.** Every cell's bar fills and drains through the pull (none frozen at zero).
  Result: pass (owner-marked 2026-10-10)
- **COMBAT-3. Text renders mid-pull.** Damage reads like `188K`, never `188000` or `<secret>`, and looks
  the same as out of combat; with the shipped smart slot, Damage and Healing read as rates and the
  other four as counts and totals; set **Smart value (Absolute | Per Second)** for one pull → both
  figures on Damage and Healing and the absolute alone elsewhere. `<secret>` means the native formatter
  was unreachable. Result: pass (owner-marked 2026-10-10)
- **COMBAT-4. Names and class colors hold.** The name column renders in full at the height of a pull;
  if a name ever blanks, the class icon and bar still carry the row. Result: pass (owner-marked 2026-10-10)
- **COMBAT-5. The header renders.** "Current", the duration ticking as `m:ss` and the group total for
  the sort column, throughout. Result: pass (owner-marked 2026-10-10)
- **COMBAT-6. The grid is not empty.** Rows show all pull. *No combat data yet* with a live
  session means sources are being dropped (`/mm debug on`: `dropped=` equal to the group size). Result: pass (owner-marked 2026-10-10)
- **COMBAT-7. Percent slots go empty.** With Bars → Text content → **Left text** on **Percent**
  (`/mm set window.text.leftSlot percent`) → the slot empties on the pull and refills between packs
  (empty means unknowable, never zero). Result: pass (owner-marked 2026-10-10)
- **COMBAT-8. The refresh is smooth.** About four updates a second (`data.throttle = 0.25`) with no
  stutter or hitch at a big pull; capture one with DIAG-7 rather than guess. Result: pass (owner-marked 2026-10-10)
- **COMBAT-9. Between packs everything comes back.** On the first refresh after the pull → percentages
  return, blanked cells fill, pets fold per **Merge pets**, and the gray `restricted` note goes.
  Result: pass (owner-marked 2026-10-10)
- **COMBAT-10. `/reload` mid-pull.** `/reload` during a pull → the addon comes back with no error
  (`NS.State.restricted` is seeded from `Secrets.IsRestricted()` at enable). Result: pass (owner-marked 2026-10-10)
- **COMBAT-11. Live ranking.** Note the order between packs, pull → rows keep coming and re-rank live
  (someone overtaking moves up during the fight); the header says `restricted` in gray. Result: pass (owner-marked 2026-10-10)
- **COMBAT-12. Pets mid-pull.** Every row is present, with pets as their own rows whatever **Merge
  pets** says. Result: pass (owner-marked 2026-10-10)
- **COMBAT-13. Duplicate class and spec.** In a group with two players of the same class and spec →
  their Damage is right and their other columns are empty; the header reads `restricted — N of M share
  a class and spec` while under a quarter of the rows are affected, and `restricted — N of M blank:
  duplicate specs` from a quarter up, the whole sentence fitting the header at two-digit counts. Result: pass (owner-marked 2026-10-10)
  (Superseded by MKF-MM-03, 2026-11-23, owner ruling R4: mid-fight every other player's other columns
  are blank, duplicate or not, and the header reads `restricted — N of M blank till combat ends`.
  COMBAT-32 checks it; this pass stands for what it checked then.)
- **COMBAT-14. Sort modes mid-pull.** `/mm set window.data.sortMode roster` before one pull, then
  `/mm set window.data.sortMode provider` before the next → in combat each shows the engine's ranking,
  as COMBAT-11. Click a statistic's column header afterwards to return to value sorting. Result: pass (owner-marked 2026-10-10)
- **COMBAT-15. A stat header click mid-pull.** Click a stat header → the grid re-ranks by that stat and
  the arrow moves; click it again → reversed; nothing printed. Result: pass (owner-marked 2026-10-10)
- **COMBAT-16. The Player header mid-pull.** Click it → nothing moves and *Sorting is not possible while
  the game restricts combat data.* prints. Result: pass (owner-marked 2026-10-10)
- **COMBAT-17. The name sort in combat.** Out of combat, click the Player header (the arrow moves to
  it; `/mm get window.data.sortMode` reads `name`), then pull → the arrow leaves the Player header for
  the sort column. Result: pass (owner-marked 2026-10-10)
- **COMBAT-18. Tooltips and drill-down mid-pull.** Repeat TIP-1, TIP-4 to TIP-9, TIP-12 to TIP-17
  and TIP-20 during a pull → no Lua error and the same results; a present, correct *and N more* line;
  the spell list in the game's own order (never *invalid order function for sorting*); the tooltip
  never stays pinned under the cursor. Result: pass (owner-marked 2026-10-10)
- **COMBAT-19. Death lines mid-pull.** With both death-line switches on → a caster or spell the client
  hid is simply absent, never an error. Result: pass (owner-marked 2026-10-10)
- **COMBAT-20. Death bars mid-pull.** Hover a death row → the bars draw; the HP percentages may vanish
  (a division), but a Lua error means something computed the ratio in Lua. Result: pass (owner-marked 2026-10-10)
- **COMBAT-21. Tooltip placement mid-pull.** Hover cells → no Lua error naming this addon; a tooltip in
  the wrong box mid-pull and the right box out of combat is the `pcall` fallback working. Result: pass (owner-marked 2026-10-10)
- **COMBAT-22. Targets are absent mid-pull.** With Show targets on, hover a Damage cell → no Targets
  section at all (a list mid-pull is a hard fail) and no Lua error. Result: pass (owner-marked 2026-10-10)
- **COMBAT-23. Export actions refuse.** Open the modal between packs and leave it open; pull; click
  Export to CSV, then Print to Chat → nothing exported or sent; one line *Export is not available while
  the game restricts combat data.*; both buttons gray out and the same sentence appears in red on the
  modal. No Lua error. Result: pass (owner-marked 2026-10-10)
- **COMBAT-24. The glyph and the verb refuse.** Mid-pull, click a window's export control and run
  `/mm export` → nothing opens and the same sentence prints. The control does not gray and ungray
  through the fight. Result: pass (owner-marked 2026-10-10)
- **COMBAT-25. The modal recovers on its own.** Leave the modal open to the end of the pull → both
  buttons come back live and the warning clears without a click; an export then works. (On a degraded
  load with no AceEvent, close and re-open instead.) Result: pass (owner-marked 2026-10-10)
- **COMBAT-26. A modal opened after the pull.** Keep the modal closed through a pull, open it after →
  both buttons live. Result: pass (owner-marked 2026-10-10)
- **COMBAT-27. The pet fold at the edges.** With a hunter in the group, tick General → Behavior →
  **Merge pets into their owner** (it ships off), then pull → in combat the hunter's number is low by
  the pet's share, and it catches up when combat ends; no Lua error at either transition. Untick the
  option afterwards. Result: pass (owner-marked 2026-10-10)
- **COMBAT-28. Bar fills slide mid-pull.** With Animate bar fills on → the bars still slide and no
  Lua error. Record client build and whether it was a key or a raid. Result: pass (owner-marked 2026-10-10)
- **COMBAT-29. Diagnostics mid-pull.** `/mm diagnostics` → no Lua error; session figures, names and
  durations read `<secret>` where hidden, and every window's size and position still print. Record
  whether it was a key or a raid. Result: pass (owner-marked 2026-10-10)
- **COMBAT-30. Cell borders mid-pull.** Tick Bars → Border → **Bar border** (it ships off), untick
  **Use the skin's border** and pick a **Border style** other than None (an LSM edge, the backdrop
  path), then pull → the borders draw around the cells and no Lua error appears. (Amended by MM-05, 2026-10-29, the skinning rollout: the
  companion.) Result: pass (owner-marked 2026-10-30)
- **COMBAT-31. Mid-pull numbers follow the number format (MKF-MM-02, R3).** With BugSack cleared and
  `/mm debug on`, set the first window's Bars → Text → Content → **Number format** to each value in
  turn, one pull each: *Abbreviated (12.4M)* → mid-pull Damage reads like `24.3M` and a rate like
  `39`, never `39.714285714286` or `<secret>`; *Abbreviated, no decimals (12M)* → `24M`;
  *Abbreviated, two decimals (12.40M)* → `24.31M`; *Full (12400000)* → every digit of the whole
  number, like `24312345`, never a decimal tail. Each
  mode reads the same mid-pull as between packs, and no Lua error appears. If every mode reads alike
  mid-pull (Blizzard's own `24.3M` or a float), the debug console shows `abbreviate config refused;
  secret numbers keep the old path`: record that line and the client build, because the client
  refused the new route and the old display is the designed fallback. Result: pass (owner, 2026-11-24)
- **COMBAT-32. Only what is certain fills mid-fight (MKF-MM-03, R4).** In a five-player group with the
  six default columns sorted by Damage, pull → every row's Damage cell fills and re-ranks live; your
  own row fills every column (Healing, Interrupts, Dispels, Damage Taken, Deaths); every other
  player's other columns stay blank all pull, even a class nobody else plays; a group member with no
  damage (a healer early in a pull) has no row until combat ends. The header reads `restricted — 4 of
  5 blank till combat ends` (the count is the other players' rows), the whole sentence fitting the
  header. Sort by Healing for the next pull → the Healing column fills for everyone instead and
  Damage for you alone. When combat ends, on the first refresh every cell fills, the missing rows
  come back and the note returns to nothing. Repeat once in a raid and once with the window on
  Overall → the same rule, no other player's secondary number mid-fight. Result: pass (owner, 2026-11-24)
- **COMBAT-33. Deaths and tooltips follow the same rule (MKF-MM-03, R4).** In a group pull where
  another player dies: their Deaths cell stays blank and hovering it shows no death line (*No data
  yet*), while your own death, if you die, shows in your row with its recap hint and opens the recap
  as before. Sort by Deaths for one pull → each death is its own filled row in the Deaths column with
  nothing beside it but your own row's cells. Hover another player's name mid-pull → no line from a
  column other than what the game itself answers for that row. No Lua error. Result: pass (owner, 2026-11-24)

## DIAG

- **DIAG-1. The debug log.** `/mm debug on`, `/mm debug` to open the console, complete a pull → an
  `[Aggregator]` line whenever a pass differs from the one before, such as `window=1 segment=Overall cols=6 rows=5
  dropped=0 unfolded=0 sort=value/value reason=ok` (`sort=value/value` between packs, `value/provider`
  mid-pull, where the game's order stands in); a run of identical passes is folded into one line
  ending `(xN)` about every ten seconds, and `[Render] window N drew …` lines behave the same way. A
  roster build logs one `[Roster] built members=…` line and a visibility pass one `[Visibility]` line;
  nothing is logged per row or cell. A large `dropped=` out of combat means the owner map missed
  something; `unfolded=` in combat is expected. Result: pass (owner-marked 2026-10-10)
- **DIAG-2. Logging off.** `/mm debug off` → logging stops and the console stays open; after `/reload`
  neither the flag nor the console state has survived. Result: pass (owner-marked 2026-10-10)
- **DIAG-3. Console and flag are separate.** `/mm debug` toggles the console window; `/mm debug on|off`
  sets the flag; logging runs with the console closed. Result: pass (owner-marked 2026-10-10)
- **DIAG-4. The console's title icons.** Three icons, right to left: close, clear, copy, in the meter
  header's art, one size and pitch, gray at rest and gold under the pointer; words or a multiplication
  sign mean the art or `addonName` was lost. Result: pass (owner-marked 2026-10-10)
- **DIAG-5. No tooltips on copy and clear.** Hover each → it turns gold and nothing pops up. Result: pass (owner-marked 2026-10-10)
- **DIAG-6. Clear and copy work.** Clear → the log empties. Copy → the copy window opens with the same
  close icon; Ctrl+C then Esc work. Result: pass (owner-marked 2026-10-10)
- **DIAG-7. A perf capture.** `/mm perf help`, `/mm perf start`, `/mm perf measure a`, then a raid
  pull (a Mythic+ pack will do; a solo dummy records only your own casts). Still in combat in that A
  window, whisper a name nobody is playing (`/w Zzqxvw hi`): the server's *No player named …* reply
  is a system message, and no fight produces one on its own. After the pull, `/mm perf measure b`,
  fight another pack, `/mm perf finish` (chat shows *perf run FINISHED — saved; …* first and *addon
  RESUMED — restored* second, the windows come back and no report prints; the console has them the
  other way round, *addon RESUMED — events and frames restored* then *perf run FINISHED — saved;
  …*), then `/mm perf report` → during the B window the addon is inert without a `/reload` (no
  provider reads, timers stopped, every window refused) and nothing (combat, roster change, a
  settings write) brings a window back. The report, written to the console with the JSON line after
  it, has a `meterEvent`, a `spellEvent` and a `systemEvent` row, each with calls above zero and a
  total ms column (that column can read 0.00: `systemEvent` returns at once when no whisper export
  is pending, so read its `totalMs` from the JSON line if it matters. The brackets record only in
  window A's combat, and a bucket that recorded nothing has no row: `meterEvent` counts the
  `DAMAGE_METER_*` events, `spellEvent` every `UNIT_SPELLCAST_SUCCEEDED` from any unit,
  `systemEvent` each `CHAT_MSG_SYSTEM`.) It also names `refresh` with `aggregate` and `render` under
  it, `renderRow` under `render`, and `providerRead`, plus `tooltip` (and `targets` under it) only
  if a cell was hovered in window A, which is DIAG-10's run; every nested bucket reads **observed
  inside**, never *declares itself within X — not observed*. Hand the report and dump to
  `/dev-copilot:wow-perf-analysis`. Result: pass (owner-marked 2026-10-10)
- **DIAG-8. Captures carry the version.** Every capture record is stamped with the addon version, never
  `v?`. Result: pass (owner-marked 2026-10-10)
- **DIAG-9. Perf output ignores the debug flag.** With `/mm debug off`, run a capture → its output
  still appears. Result: pass (owner-marked 2026-10-10)
- **DIAG-10. A group capture with the tooltip path.** In a group of 15 or more with Tooltip → Show
  targets on, during the A window park the mouse on your Damage cell for several seconds, then on
  another player's → `tooltip` and `targets` record calls; the nesting note reports `providerRead
  observed inside more than one parent`; `renderRow` calls per pass match the rows on screen. Result: pass (owner-marked 2026-10-10)
- **DIAG-11. Perf labels and cancel.** `/mm perf start mylabel` → the started line reads *perf run
  STARTED — <date> <time> mylabel*; `/mm perf finish`, then `/mm perf report` → the report's
  `capture:` line names the same label. `/mm perf start` with no label → the started line carries the
  date and time alone; `/mm perf cancel` → *perf run CANCELED — nothing saved* (one L in CANCELED). No
  Lua error. Result: pass (owner-marked 2026-10-10)
- **DIAG-12. The perf panel's close control.** `/mm perf`, then `/mm debug` beside it → exactly one close
  control, in the panel's top-right corner, in the same art as the console's and the header's (a thin
  gray multiplication sign is the library's fallback; two stacked means a `decorate` hook came back);
  clicking it closes the panel and `/mm perf` reopens it. No Lua error. Result: pass (owner-marked 2026-10-10)
- **DIAG-13. The report while disabled.** `/mm disable`, then `/mm diagnostics`, `/mm debug diagnostics`,
  `/multimeters diagnostics` and `/multimeters debug diagnostics` → each writes the same full report,
  whose `state` section reads `stored enabled=false` and `stood down=true`. `/mm enable` after. Result: pass (owner-marked 2026-10-10)
- **DIAG-14. The report appends.** `/mm debug on`, change a setting or two, `/mm diagnostics` → the
  trace lines are still above `==== Ka0s Multi Meters diagnostics begin ====`. Result: pass (owner-marked 2026-10-10)
- **DIAG-15. The report copies clean.** After DIAG-14, **Copy** and paste → the trace, the begin marker
  and the end line `==== Ka0s Multi Meters diagnostics end: N line(s) ====`, with no `|c` escapes.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-16. The report is ungated.** `/mm debug off`, `/mm diagnostics` → the full report lands, begin
  to end marker, even though logging was off when it ran; it also turns logging on (DIAG-38), so the
  header now reads `Debug: ON`. Result: pass (owner-marked 2026-10-10)
- **DIAG-17. The buffer cap.** With `/mm debug on`, refresh through a few pulls or repeat
  `/mm diagnostics` until the console passes its cap → the counter reads `N / 3000 lines`, stops at
  3000, and nothing stalls as lines keep arriving; Copy opens without a hitch and holds the newest
  lines in order, the oldest dropped. Record where it settled. Result: pass (owner-marked 2026-10-10)
- **DIAG-18. The old name is gone.** `/mm debug diag` → toggles the console like any unknown word;
  `/mm diag` → `unknown command`. Neither runs the report. Result: pass (owner-marked 2026-10-10)
- **DIAG-19. The README's bug-report steps.** From a fresh `/reload` with the console closed, follow
  `## Reporting a bug` in the README word for word → every step works and the paste holds the trace
  and the whole report. Result: pass (owner-marked 2026-10-10)
- **DIAG-20. The export control's art in the report.** `/mm diagnostics` → its atlas probe lists
  `poi-scrollofresonance` and `UI-HUD-MicroMenu-Questlog-Up` with whether each resolves, and its header
  dump shows what the export control drew. Record which resolved (never yet seen on a live client).
  Result: pass (owner-marked 2026-10-10)
- **DIAG-21. Provider order.** After a pull, out of combat, `/mm diagnostics` → the `-- provider order
  --` section gives each stat `ranked, descending`, `NOT ranked, breaks at index N` or `nothing to
  check` (mid-pull every line reads `cannot be checked`); a `NOT ranked` goes to issue #14. Then in a
  full group: click the Damage header until the arrow points down (`/mm get window.data.sortColumn`
  reads it back), pick **Overall** from the segment menu, open Blizzard's meter on Damage done with the
  same scope, and compare the two lists by name; repeat for Healing and Interrupts, and once mid-pull →
  the orders match. On a mismatch, report the stat, instance, session type, both orders, in or out of
  combat, and whether the addon's order looks like any consistent order. Result: pass (owner-marked 2026-10-10)
- **DIAG-22. The identity capture.** In the largest group you can get (20 or more; a party proves
  nothing), `/mm debug on` before the pull; about ten seconds in, `/mm debug identity`; about fifteen
  seconds later, again; after combat, once more; then copy the console → no Lua error at any point
  (the probe walks a raw source row with `pairs`, a shape the mock only approximates); the standing
  line reads `identity rows=N keys=N collidedKeys=N collidedRows=N filled=F/P collided=N unmatched=N
  absent=N` with `filled + collided + unmatched + absent == P`, and the header's `N of M` equals
  `collidedRows`. Report `unmatched` above zero with its column, any `PARTIAL` line other than
  `specIconID`, any `ABSENT` line, any `WOULD widen the key` field (or `No usable candidates`), and
  whether a collided key's seats hold their order across both captures, with group size, the
  duplicated class+spec pairs, instance and difficulty, and all three captures in full. Typed before
  any pull with the flag on this session, the report says `no identity pass has been measured`; the
  after-combat capture instead shows the last pass under *the pull has ENDED*. Result: pass (owner-marked 2026-10-10)
- **DIAG-23. The feign verb refuses a typo.** On a fresh session, `/mm debug feign of` → one line
  ``unknown feign argument 'of' — `/mm debug feign on|off`, or `/mm debug feign` to print the recording.``
  (backticks included) and nothing else; `/mm debug feign` then still says `armed: false`. Result: pass (owner-marked 2026-10-10)
- **DIAG-24. The feign capture.** `/mm debug feign on` (answers `feign trace ON`), run a dungeon with a
  hunter who is not you, have them feign twice (and feign then really die), then `/mm debug feign` and
  copy the console → record it with the group size and composition: no `cast` line means
  `UNIT_SPELLCAST_SUCCEEDED` never arrived; `prune` lines read `state=noted` or `state=down`, never
  `<evicted>`; `unit=<not in group>` against a hunter still in the party is a roster fault; `N judge
  rows suppressed` with no `judge` lines means no cast line named the GUID. Note the Deaths count shown
  beside it. Result: pass (owner-marked 2026-10-10)
- **DIAG-25. Does a feign's recap differ?** Out of combat, a hunter feigns once without dying and
  another member really dies; `/mm debug recap` → compare what `HasRecapEvents`, `GetRecapEvents` and
  `GetRecapMaxHealth` answered for the hunter's newest row and the real death's. Both alike (events, a
  max health, the same shape) → issue #25 stays not fixable from this provider. The feign consistently
  different across three feigns → paste the dump into the issue. Result: pass (owner-marked 2026-10-10)
- **DIAG-26. Event trace: zoning.** `/mm debug on`, console open, zone into a dungeon (or take a
  portal) → `[Event] PLAYER_ENTERING_WORLD lockdown=false restricted=… login=false reload=false`, then
  `[Event] ZONE_CHANGED_NEW_AREA …` when the zone name changes without a loading screen. Result: pass (owner-marked 2026-10-10)
- **DIAG-27. Event trace: combat.** Pull a dummy, then leave combat → `[Event] PLAYER_REGEN_DISABLED …`
  at the pull and `[Event] PLAYER_REGEN_ENABLED …` when combat ends. Result: pass (owner-marked 2026-10-10)
- **DIAG-28. Event trace: roster.** Join or leave a group, or have someone join yours →
  `[Event] GROUP_ROSTER_UPDATE …`, once or a few times. Result: pass (owner-marked 2026-10-10)
- **DIAG-29. Event trace: the restriction.** A boss pull and kill (follower dungeon or LFR), or a key
  start and end → `[Event] ADDON_RESTRICTION_STATE_CHANGED lockdown=… restricted=… type=<n> state=<n>`
  at each edge, `restricted=true` while active. Note every `type=`/`state=` pair and when. Result: pass (owner-marked 2026-10-10)
- **DIAG-30. Event trace: quiet events.** Mount, dismount, shapeshift, die and release → no `[Event]`
  line for any of them, and the windows still hide and show by your visibility rules. Result: pass (owner-marked 2026-10-10)
- **DIAG-31. Rejected events.** On a current client, `/mm diagnostics` → the `-- events --` section,
  the last in the report, reads `rejected events: none`. Then `/reload` and `/mm debug on` → no
  `[Init] rejected events:` line in the console (a name refused at login is held by the console's
  at-enable queue and written the moment logging is turned on, so this is the load's own answer).
  `/mm disable`, `/mm enable` → still none. Any event named is a finding: the client no longer knows
  it. Result: pass (owner-marked 2026-10-10)
- **DIAG-32. The console resizes.** `/mm debug`, then drag the grip in the console's bottom-right
  corner → the console grows and shrinks on both axes from its 700 × 344 opening size; the log text,
  the scrollbar and the title bar follow, the three title icons stay in their corner, the scrollbar's
  thumb and the `N / 3000 lines` counter still match the buffer (no digit under the grip), and the
  buffer and scroll position are unchanged. Shrink it as far as it goes → it stops while the title and
  all three icons still fit side by side and the title bar, the status bar and a few lines still
  show. No Lua error. Result: pass (owner-marked 2026-10-10)
- **DIAG-33. The copy windows resize.** Console **Copy**, then drag its bottom-right grip → it resizes
  on both axes, the text box widens and narrows with it, and the scroll bar's down button sits above
  the grip and takes a click on its whole face; it stops shrinking at 240 × 140. Repeat on the
  **Export to CSV** window (EXPORT-22) → the same, and its size is its own: resizing one leaves the
  other at the size it had. No Lua error. Result: pass (owner-marked 2026-10-10)
- **DIAG-34. The perf panel resizes in width only.** `/mm perf`, then drag its bottom-right grip → the
  panel widens and every step row stretches with it; the height does not move; it never goes
  narrower than its opening width. No Lua error. Result: pass (owner-marked 2026-10-10)
- **DIAG-35. Sizes last the session, never a reload.** Resize the console, the console's copy window,
  the CSV window and the perf panel, close each and reopen it → each comes back at the size you
  left. Then `/reload` and reopen each → each is at its default again (the console 700 × 344, the
  panel its opening size, each copy window its own); do the same once with the console dragged
  elsewhere first, and the reload still restores the default size. Result: pass (owner-marked 2026-10-10)
- **DIAG-36. Another addon's console is unaffected.** With another Ka0s addon loaded, resize this
  addon's console, then open the other addon's debug console → it opens at 700 × 344; resize it →
  this addon's console keeps the size it had. Result: pass (owner-marked 2026-10-10)
- **DIAG-37. The Diagnostics link.** Bare `/mm debug` → in the title bar, top left, the word
  **Diagnostics** sits just right of the `Debug: ON` / `Debug: OFF` label with a small gap, drawn
  orange in the same plain text as that label: no button art, border or background. Hover it → it
  brightens; move off → orange again. Click it → the diagnostics report is written into the console,
  begin to end marker, with the one chat line giving its line count, exactly as `/mm diagnostics`
  writes it. Toggle the label between ON and OFF → the gap after it holds for either word. Drag the
  console in as far as it goes (DIAG-32) → the link still fits beside the label and the title.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-38. Diagnostics turns logging on for the session.** `/reload` → logging is off (DIAG-2).
  `/mm diagnostics` → chat prints the `debug logging ON` line, then the report's line-count line; the
  console holds `[Debug] logging enabled` and the `[Init]` summary ahead of the begin marker, the
  report's header reads `debug logging: on`, and the title-bar label reads `Debug: ON`. Change a
  setting → a `[Set]` line streams. `/reload` → logging is off again. Click the console's Diagnostics
  link (DIAG-37) → the same: logging on for the session. `/reload`, then `/mm debug on` and
  `/mm debug diagnostics` → the report appends with no second `logging enabled` line. `/mm debug off`
  → logging stops, and nothing turns it back on until the next report or `/mm debug on`. Result: pass (owner-marked 2026-10-10)
- **DIAG-39. A slash refusal shows in the console.** `/mm debug on`, then `/mm frobnicate` → chat
  prints the unknown-command line and the help, as before; the console holds one
  `[Cmd] refused frobnicate: unknown verb` line. `/mm disable`, then `/mm lock` → chat prints the
  disabled line; the console holds one `[Cmd] refused lock: disabled` line, and no second line for
  the same refusal. `/mm enable` after. Result: pass (owner-marked 2026-10-10)
- **DIAG-40. A Lifecycle edge shows in the console.** `/mm debug on`, `/mm disable` → the console
  holds one `[Lifecycle] stood down: added disabled (holds: disabled)` line and no `[Init] stood down`
  line. `/mm enable` → one `[Lifecycle] stood up: released disabled (holds: none)` line. Result: pass (owner-marked 2026-10-10)
- **DIAG-41. State written at login lands at enable, and Clear re-arms.** `/reload`, then
  `/mm debug on` → after the `[Init]` summary the console holds one `[Launcher] registered` line
  (written at login, while logging was off). `/mm debug off`, `/mm debug on` → no second
  `[Launcher] registered`. With a window drawing and nothing changing, press the console's Clear →
  within a second one `[Render] window 1 drew …` line comes back rather than an empty console until
  the next change. Result: pass (owner-marked 2026-10-10)
- **DIAG-42. A secret still prints as `<secret>`.** Mid-pull, run `/mm diagnostics` → the secret
  session names and durations, and the display-types tally, read `<secret>` exactly as before, and
  the plain fields beside them still print. No Lua error. The sentinel is now the library's
  `Core.SECRET` rather than the report's own copy (MultiMeters#58). Result: pass (owner-marked 2026-10-10)

- **DIAG-43. The diagnostics header names Charts.** `/mm diagnostics` → the library identity lines
  name `Charts` between `Toast` and `Media`, with a version, though this addon draws no chart. The
  rest of the report reads as before. No Lua error (LibKa0s v1.84.0, DebugLogDiagnostics minor 6). Result: owner reported pass (2026-12-25)
- **DIAG-44. `/mm window list` is a report (AD-79-MM; debug-logging-§15, LibKa0s#79).** `/reload`, so
  logging is off and the console is closed, then `/mm window list` → the console opens on its own and
  ends with a `/mm window list` header and one line per window (SLASH-11's columns); chat shows exactly
  one line, `window list: N lines written to the debug console. Use Copy to share it.`, N counting the
  header; logging is still off (`/mm debug` → the title bar reads Debug Off). A bare `/mm window` does the
  same. **Copy** → the lines paste with no color codes. Fail: the window lines in chat, more than one
  chat line, the console left closed, logging turned on, or a Lua error. Result: owner reported pass (2026-12-25)
- **DIAG-45. The three probes are reports (AD-79-MM).** `/reload` (logging off, console closed), then in
  turn `/mm debug recap`, `/mm debug identity` and `/mm debug feign` → each opens the console and writes
  a `/mm debug recap` (`identity`, `feign`) header then its probe, the same content DIAG-22, DIAG-24 and
  DIAG-25 read, and chat shows exactly one `debug recap: N lines written to the debug console. Use Copy
  to share it.` line (`debug identity: …`, `debug feign: …`) per run; logging stays off. Fail: probe lines
  in chat, a run that writes nothing to the console, a second chat line, or a Lua error. Result: owner reported pass (2026-12-25)
- **DIAG-46. A refusal inside a report verb stays in chat (AD-79-MM).** With the console closed,
  `/mm window explode` → the usage line in chat (`Usage: /mm window list, …`) and nothing else, the
  console stays closed; `/mm debug feign of` → DIAG-23's one refusal line, the console stays closed.
  `/mm debug feign on`, `/mm debug tooltip`, `/mm window new Raid`, `/mm version` and `/mm list` → each
  still answers in chat only. Fail: a usage or refusal written to the console, a pointer line, or a Lua
  error. Result: owner reported pass (2026-12-25)
- **DIAG-47. `/mm probe` is the probes' top-level verb (slash-commands-§2; audit MM-A-37).** `/mm help` →
  the index lists `probe` right after `version`, its row naming `recap`, `identity` and `feign`.
  `/mm probe recap` and `/mm probe identity` → each writes the same report DIAG-45's `/mm debug` form
  writes, with one chat pointer. `/mm probe feign on` → `feign trace ON …`; `/mm probe feign` → the
  recording in the console; `/mm probe feign off` → `feign trace off.`. A bare `/mm probe`, then
  `/mm probe wibble` → one chat line naming the probe words each, the console does not move. `/mm disable`,
  then `/mm probe recap` → the report, no refusal line; `/mm enable`. Fail: `probe` missing from the
  help, a report differing from its `/mm debug` alias, an unknown word toggling the console, a refusal
  while disabled, or a Lua error. Result: owner reported pass (2026-12-25)
- **DIAG-48. A perf capture names its client (RV-MM, LibKa0s v1.132.0 Perf minor 19, LibKa0s#136).**
  `/mm perf start`, wait a few seconds, `/mm perf finish` → the report's context block opens with a
  `client:` line reading *Retail (120107)* (the build's interface number), before the `who:` line, which
  still reads `Name-Realm`. Fail: no `client:` line, another client named, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **DIAG-49. The debug console folds to its title bar (RV133-MM, LibKa0s v1.133.0 DebugLogWindow minor 6,
  LibKa0s#139).** `/mm debug` to open the console → its title bar reads, right to left, close, settings, a
  minimize mark (*Minimize window*), Clear, Copy. Click the mark → the log, the scrollbar, the footer and the
  resize grip hide, the title bar stays where it was, and the mark turns to expand (*Expand window*); click
  again → the console comes back at the height it had, a size the grip set included. Fold it, close it, open
  it → still folded; `/reload` → it opens expanded. Fail: a mark missing or out of order, the title bar
  moving, a lost height, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **DIAG-50. The library's windows follow General → Window (FF-1/FF-2, LibKa0s v1.134.0).** At the
  defaults, `/mm debug` → the debug console fades in; its close → it fades out. Open the perf panel
  (`/mm perf help` names the verb) → it fades in; `/mm sim` → the sim step panel fades in, and its close
  fades it out. The console's Copy → the copy window fades in. Set General → Window → Fade-in duration (s)
  to 1 → each of them takes a second to appear; untick **Fade windows and displays** → each shows and hides
  at once. `/mm debug` twice fast → the second turns the console's fade-out around without a blink. Fail: a
  library window ignoring the setting, a blink, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **DIAG-51. The debug console and the perf panel read the bare name (WT-MM, owner ruling 2026-12-18).**
  `/mm debug` → the console's title bar reads **Multi Meters — Debug**. Open the perf panel (`/mm perf help`
  names the verb) → its title bar reads **Multi Meters — Perf Run**. Neither says "Ka0s"; Settings → AddOns,
  Options → Keybindings and the minimap button's tooltip still read **Ka0s Multi Meters**. Fail: "Ka0s" on
  either title bar, or the brand gone from the settings or key-binding lists. Result: pass (owner-marked 2026-12-19)
- **DIAG-52. The timing section and the long-frame watch (PL-R-MultiMeters, performance-§13).** After
  opening Insights, Export and a new window once each, `/mm diagnostics` → the report ends with a
  `timing` section naming `Insights`, `Insights sections`, `Export` and `Window build`, each with a
  count and its first, last and largest ms. With `/mm debug` on, nothing this addon does writes a
  `long frame:` line during normal use. Fail: no timing section, a missing label, a `long frame:` line
  whose last work is this addon's, or a Lua error. Result: owner reported pass (2026-12-25)
- **DIAG-53. A long probe report fills over a few frames (PL-R-MultiMeters, stepReports).** `/mm debug
  feign on`, run a dungeon with a hunter in the group (or any pull with 100+ casts), then `/mm debug
  feign` → the console shows the report's first lines at once and the rest within a second, in order,
  and the chat pointer line names the count; `/mm disable` while it is still filling → the console
  says `<n> report line(s) not written: stopped`. Fail: lines out of order, a report that stops short
  with no line saying so, a stall on the verb, or a Lua error. Result: owner reported pass (2026-12-25)
- **DIAG-54. `/mm diagnostics` fills a step a frame (LibKa0s#154, IR-R-MultiMeters).** `/mm diagnostics`
  → chat shows one line "Diagnostics: N lines written, M to come" (M above 0), the debug console opens and
  the report fills over a few frames from its begin marker to its end marker with no hitch, every line
  in order under its own tag. Run it again while it is still filling → the second report follows the
  first, never interleaved. Press Copy mid-fill → the copy window holds the whole report. Fail: a hitch,
  out-of-order or interleaved lines, a truncated copy, or a Lua error. Result: owner reported pass (2026-12-25)
- **DIAG-55. The log says what opened and why something is empty (debug coverage 2026-12-30, DC-2 to DC-5).**
  `/mm debug on`, console open. `/mm toggle` twice → `[Window] 1 hidden (toggled)`, then `[Window] 1 shown
  (toggled)`. Zone into a place where a visibility rule hides the window and back out → the hidden and the
  shown line each name the rule. Turn Blizzard's damage meter off in the game's options → one `[Render]
  window 1 drew nothing: meter unavailable (…)` line with the game's reason; turn it on again → a `drew`
  line follows. In combat, open Insights → `[Insights] segment=… notice: …`; after combat →
  `[Insights] segment=… players=N deaths=N`. Open a breakdown mid-pull and one out of combat → the `rows`
  line gives a count, or `n=0` with a reason in brackets, and `<secret>` appears nowhere in either. Fail:
  a missing line, a line that repeats while nothing changes, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)
- **DIAG-56. Refusals, a meter reset and the simulator in the log (debug coverage 2026-12-30, DC-6 to DC-9, DC-12, DC-13, DC-16).**
  `/mm debug on`, console open. `/mm toggle nope`, `/mm window delete` with the only window's name, and
  `/mm export` in combat → chat answers as before, and each leaves one `[Cmd] refused …` line with the same
  sentence. Open a breakdown, then reset Blizzard's damage meter → one `[Event] DAMAGE_METER_RESET …` line and
  `[DrillDown] exit all (1 view)`. `/mm sim`, then stop it → the library's `[Sim] stopped (…)` line once and
  `[Sim] sends: …, segments: …` beside it. Fail: a refusal said twice, a missing line, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)
- **DIAG-57. A quiet log over a dungeon, and the shorter report (debug coverage 2026-12-30, DC-10, DC-11, DC-15, DC-17).**
  `/mm debug on`, Insights open on Current, run a dungeon (with a hunter who feigns, if you have one) → every
  `[Aggregator]` line names its segment, a feigned death shows as `feigned=1`, and between two pulls with
  nothing happening the console adds no lines. `/mm diagnostics` → the `sessions` lines read `type=Overall` or
  `type=Current`, and the death recap is one line naming `/mm probe recap`; that command still writes the
  whole probe. Fail: two `window=insights` lines taking turns, a `type=` with a number, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)
- **DIAG-58. Refusals in the menu, by the key and on a settings page (debug coverage 2026-12-31, DC-1 and DC-2).**
  `/mm debug on`, console open, a key set for *Toggle meter windows*. `/mm disable`, press the key → one chat
  line, and one `[Launcher] refused: …` line with the same sentence. `/mm enable`; with one window left, press
  *Delete window…* on the Windows page → `[Cfg] refused: The last window cannot be deleted.` On Columns, untick
  blocks until one is left and untick that one → `[Cfg] refused: A window must keep at least one column.`
  Fail: a refusal said twice, a missing line, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)
- **DIAG-59. Copy with no source window picked (debug coverage 2026-12-31, second run, DC-1).** With two windows,
  `/mm debug on`, open Windows → General and press **Copy** before picking a *Source window* → chat says
  *Pick a source window first.* once, the log gets one `[Cfg] refused: Pick a source window first.`, and nothing is
  copied. Pick a source and press **Copy** → it copies, with no refusal line. Fail: a silent button, the line twice,
  or a Lua error.
  Result: pass (the owner's word, 2027-01-01)

## DEGRADED

Rename `libs/LibKa0s` to `libs/LibKa0s_off` (or delete it from a copy of the install), then `/reload`.

- **DEGRADED-1. The addon still runs.** → it loads and the window draws rows. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-2. One honest line.** → the first line the addon prints names the cause: *The LibKa0s
  library is missing from this installation of Ka0s Multi Meters (expected in libs/LibKa0s); running
  on reduced built-in fallbacks.* Each line after it that reports a missing piece repeats the cause
  with its own consequence, such as *…, so there is no minimap button and no broker plugin.* Result: pass (owner-marked 2026-10-10)
- **DEGRADED-3. What names the missing library.** `/mm config` and a bare `/mm` say the settings panel
  is unavailable; `/mm help` still prints the index (plainly); `/mm list`, `get`, `set` and `reset` each
  name the missing library; `/mm perf` says performance measurement is unavailable. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-4. The host verbs work.** `/mm lock`, `/mm test`, `/mm toggle`, `/mm window list`,
  `/mm reset-positions` → each works. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-12. A report streams to chat without the library (AD-79-MM; debug-logging-§15).** With
  LibKa0s absent, `/mm window list` and `/mm debug recap` → each prints its whole report in chat, with
  no header line and no `lines written to the debug console` pointer. Fail: nothing printed, a pointer at a console that is not there, or a Lua error. Result: owner reported pass (2026-12-25)
- **DEGRADED-5. Enable and disable work.** `/mm disable` → `enabled = false` and the windows go;
  `/mm enable` → `enabled = true` and they return; neither says anything is unavailable. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-6. `/mm resetall` works.** → the same popup; accepting resets the profile. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-7. No half-loaded schema.** No Lua error at load; `/mm list`'s absence message is
  expected, a partial settings surface is not. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-8. `/mm profile` names the library.** `/mm profile` and `/mm profile Default` → each prints
  `/mm profile is unavailable.` with the cause, and nothing switches. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-10. No grip without the library.** → the window draws with no bottom-right grip and no
  Lua error, and `/mm lock` then `/mm lock off` raise nothing (MultiMeters#58: the seam answers no
  grip rather than re-implementing the library's). Result: pass (owner-marked 2026-10-10)
- **DEGRADED-11. The pre-skin look without the library (MM-01 to MM-04).** → the meter window draws
  in the look it had before the skinning rollout: Friz Quadrata (or the face each window picked) and
  the Blizzard Raid Bar texture whatever its "Use the skin's ..." companions say, the gold headings,
  white values and gray hints in its tooltips and the red TEST MODE word; no picker opens, and no
  Lua error. The window chrome too: its fill, edge, title bar, title and control colors are the
  stored ones beside each *Skin* mode (black fill, Blizzard Tooltip edge, gold title, gray and gold
  controls on a window never changed), since there is no skin to follow. (Amended by MM-A1,
  2026-10-29, the skinning rollout: a chrome Skin mode falls back to its swatch without the
  library.) (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: every font flag now
  defaults to *From skin*, and without the library *From skin* draws OUTLINE, as the library's default
  mode, HUD text only, does for this text, so the title, the session line, the column labels, the cells and the tooltip lines
  are outlined where the pre-skin look drew the title, cells and tooltip plain; a flag set to *None*
  still draws plain. Fail: From skin text drawn plain without the library, or a Lua error.) (Amended by FS-MM-FLIP, 2026-11-01: a new profile's stored picks are now Ka0s Prototype and Ka0s Default, each resolving to the client's fallback if the library's media did not register. A stored shadow does not draw with the library absent, an accepted loss. Existing profiles keep their stored picks.) Result: Passed (owner, 2026-11-02)
- **DEGRADED-9. Restoring.** Rename the folder back, `/reload` → everything returns. Result: pass (owner-marked 2026-10-10)

## SIM

The `/mm sim` simulator (MultiMeters#60): a scripted fight through the real meter, solo and outside
an instance. Each check mirrors one of the run bundle's SM-MM-25 to SM-MM-36 checks, named in
brackets. Start each from a `/reload`, solo, in the open world, with test mode off.

- **SIM-1. The simulator opens and plays (SM-MM-25).** `/mm sim` → the step panel opens docked to a
  meter window. Start → the run plays at once, with no Run all button, and every Multi Meters window
  shows the SIM strip. Result: pass (owner-marked 2026-10-23)
- **SIM-2. The simulator refuses where it cannot run (SM-MM-26).** `/mm sim start dungeon` in a real
  group, inside an instance, in combat and with `/mm test` on → each refuses with its own line and no
  simulation starts. Result: pass (owner-marked 2026-10-23)
- **SIM-3. Real combat ends a simulation (SM-MM-27).** Mid-simulation, pull a training dummy → the
  simulation stops with *Simulation stopped: you entered combat.*, and the windows show live data
  again. Result: pass (owner-marked 2026-10-23)
- **SIM-4. A stop leaves nothing behind (SM-MM-28).** Note each window's segment and pin, run a
  simulation, then `/mm sim stop` → the windows show the same segments and pins as before the start,
  and `/mm test` works again. Result: pass (owner-marked 2026-10-23)
- **SIM-5. The dungeon scenario (SM-MM-29).** `/mm sim start dungeon` → the step panel enters
  *Magisters' Terrace*, the bars grow during each fight, the segment dropdown lists Trash then Arcanotron
  Custos, and the boss death shows in the Deaths column with a recap tooltip. (Amended by TS-3, test-sim
  2026-12-09: the zone and boss are now the current season's, so the 2026-10-23 pass is cleared.) Result: pass (owner-marked 2026-12-10)
- **SIM-6. The raid scenario (SM-MM-30).** `/mm sim start raid` → a 20-row grid, the pet's damage
  follows the Merge pets setting, and no duplicate player row. Result: pass (owner-marked 2026-10-23)
- **SIM-7. The wipe scenario (SM-MM-31).** `/mm sim start wipe` → everyone dies, Reset meter data
  clears the segments (Blizzard's own meter untouched afterwards), and the re-pull starts a fresh
  segment. Result: pass (owner-marked 2026-10-23)
- **SIM-8. The zone scenario (SM-MM-32).** `/mm sim start zone` → a window set to hide outside
  instances hides during the *Leave to Harandar (open world)* step and returns in Windrunner Spire.
  Before the hop, the *A mate leaves the group* step drops one mate: Current after the second Trash has
  four member rows, and Overall still shows the departed mate's named row from the first. (Amended by
  TS-3 and TS-16, test-sim 2026-12-09: the zones are now the current season's and a mate leaves, so the
  2026-10-23 pass is cleared.) Result: pass (owner-marked 2026-12-10)
- **SIM-9. An export during a simulation (SM-MM-33).** Mid-simulation, Export to Raid → `[sim]` lines
  print in chat and nothing is sent to the group. Result: pass (owner-marked 2026-10-23)
- **SIM-10. The sim strip on every window (SM-MM-34).** During a simulation every window shows the
  SIM strip under its title, in its own tint and distinct from the test strip; no expanded window's
  title carries a SIM word; a minimized window shows no strip and reads `SIM` in cyan after its name
  (SIM-23); the strip goes at the stop. (The header-hidden case is gone with TB-MM, 2026-12-14: no
  header can be hidden. Amended by TS-21, test-sim 2026-12-14: the minimized clause is new, so the
  2026-10-23 pass is cleared.) Result: pass (owner-marked 2026-12-16)
- **SIM-11. The diagnostics sim section (SM-MM-36).** Mid-simulation, `/mm diagnostics` → the report
  has a `-- sim --` section reading `active: yes scenario=<name>` and the current `step: N/M`; after
  `/mm sim stop`, run it again → `active: no` and `last stop: reason=<why>`. Result: pass (owner-marked 2026-10-23)
- **SIM-12. Pause, step and restart (OWNER_SCOPE A, LibKa0s v1.76.0's auto-run).** Start a scenario,
  then press Pause in the step panel → the run holds after the current step (a fight in progress
  finishes its ticks first). Click a later step row → the run steps up to that row and stays paused.
  Resume → it plays on by itself. Restart → it plays again from the first step without a second
  click. Result: pass (owner-marked 2026-10-23)
- **SIM-13. The Simulation step delay slider (R3-SIM-MM).** Settings → General → Behavior → under
  *Simulator*, set **Simulation step delay (seconds)** to 4, then `/mm sim start dungeon` → about four
  seconds pass between one step's row ticking and the next (a fight step still lasts its 10 s, SIM-14).
  Mid-run, set it to 1 → the step after next follows about a second later. The slider runs 0.5 to 10 in 0.5 steps and ships at 1. Result: not run
- **SIM-14. Every fight step lasts about 10 s (R4-MM1).** With the step delay at its default 1 s,
  `/mm sim start dungeon` → the step panel's rows read *Pull Trash (10 s)* and *Pull Arcanotron Custos
  (10 s)*; each fight runs about 10 seconds before the next row ticks, the bars and numbers grow about
  twice a second throughout, and a damage dealer dies about two thirds of the way into the boss. Run
  `raid`, `wipe` and `zone` too → every *Pull ...* row reads *(10 s)* and plays for about 10 seconds (the
  wipe's everyone-dead lands on its last tick). Result: pass (owner-marked 2026-12-10)
- **SIM-15. The Sim mode checkbox (R6-SIM; LibKa0s R6-SIM-L, OptionsCompose minor 19).** Settings → General →
  Master controls → **Sim mode** sits on its own line straight under *Minimap button* | *Test mode*. Tick it
  → the same as a bare `/mm sim`: the status line prints, the step panel opens and the box stays ticked
  (R7-SIM); Start a scenario → still ticked. Untick it → the simulation stops with its stop line, the step
  panel closes, the box is unticked and the windows show live data. With the page open, `/mm sim start
  dungeon` → the box ticks at once; `/mm sim stop` → it stays ticked while the step panel is open; close
  the panel → it unticks. Close the settings, start a sim with `/mm sim start dungeon`, then open Master
  controls → the box is ticked. Click the launcher's right-click *Sim mode* entry → the same panel as the
  box. With a sim running, pull a training dummy → the sim stops; the box stays ticked until you close the
  step panel. In combat, tick it → the step panel opens as `/mm sim` opens it there, and its Start refuses
  with *A simulation cannot start in combat.* With a sim running, Reset all settings → the sim stops and
  the step panel closes. `/reload` → the box is unticked. Fail: the box out of step with the step panel
  and the sim, a sim started on Reset all settings, or a Lua error. Result: owner reported pass (2026-12-25)
- **SIM-16. Sim mode follows the sim window (R7-SIM; LibKa0s R7-L1).** Open Settings → General → Master
  controls. `/mm sim` → the step panel opens idle and the box is ticked. Untick it → the panel closes and
  the box is unticked. Tick it → the panel opens and the box stays ticked. Close the panel with its close
  mark → the box unticks; `/mm sim` again, then Escape → it unticks. Start a run from the panel, then hide
  the panel with `/mm sim panel` while it runs (a running session's panel has no close mark and ignores
  Escape, SIM-26) → the box stays ticked until the run ends (`/mm sim stop`). With the panel open
  and idle, the minimap button's right-click menu shows *Sim mode* ticked; click it → the panel closes, and
  the next right-click shows it unticked. Fail: the box or the menu entry out of step with the panel, a
  tick that snaps back to unticked, or a Lua error. (Amended by TS-27, test-sim 2026-12-16: the mid-run
  close is `/mm sim panel` now; the 2026-11-04 pass is cleared.) Result: pass (owner-marked 2026-12-17)
- **SIM-17. Every start opens the step panel (FB2-MM-01; LibKa0s Sim minor 5, decision D2).** `/mm sim`,
  close the step panel with its close mark, then `/mm sim start dungeon` → the step panel opens with the
  run. Stop it, close the panel, `/mm sim start raid` → it opens again. With a run going, hide the
  panel with `/mm sim panel` (TS-27: no close mark mid-run), then reopen it with `/mm sim panel` and press
  Restart → the run starts over and the panel stays open; hide it again with `/mm sim panel` and type
  `/mm sim restart` → it opens. From the panel, Start and the picker's Start each
  start with the panel shown. General → Master controls → **Sim mode** and the launcher's *Sim mode* entry
  open the panel as SIM-15 and SIM-16 say. A refused start (`/mm test` on, then `/mm sim start dungeon`)
  opens nothing. Fail: any start that leaves the panel closed, a panel opened by a refused start, or a Lua
  error. Result: owner reported pass (2026-12-25)
- **SIM-18. The simulator's group is the library's sample crowd (FB2-MM-01; LibKa0s#104).** `/mm sim start
  dungeon` → the four mates beside you have `Sample…` or `Mock…` names (one word, such as *Samplefrost* or
  *Mockcopper*), a tank, a healer and two damage dealers, each in its class color, and at least one is a
  Hunter or a Warlock whose pet has its own row with a `Mock…` name (*Mockclaw*, *Mockimp* and the like),
  following the Merge pets setting. `/mm sim start raid` → every row but yours carries such a name, with no
  duplicate. None of the old invented names (*Aldrenna*, *Brakthar*, *Quorra* and the rest) appears. Your
  own row is your character, and your own pet (on a Hunter or Warlock) still reads *Wolf* or *Imp*. Fail: a
  name off the convention, a five-player group with no pet row, or a Lua error. (Amended by RV-MM,
  2026-12-13, LibKa0s#138: your own row now wears the sample name *Sampleself* in your class color, not
  your character's name; SIM-21 checks it.) Result: pass (owner-marked 2026-12-16)
- **SIM-19. The contexts scenario walks every visibility context (TS-7, test-sim 2026-12-09).** On one
  window, Windows → Visibility → untick **Arena** and **Delve**. `/mm sim start contexts` → seven steps,
  no fight: *Leave to Harandar (open world)*, *Enter Magisters' Terrace*, *Enter The Voidspire*, *Enter
  Cage of Carnage*, *Enter Slayer's Rise*, *Enter The Shadow Enclave*, *Enter Daggerspine Point*. The
  window hides on the Cage of Carnage and The Shadow Enclave steps and shows on the other five; a second
  window with every context ticked shows throughout. `/mm diagnostics` mid-run on the delve step → its
  `context:` line reads `resolved=delve`. Fail: the window shown in the arena or the delve, hidden
  elsewhere, a step that errors, or a Lua error. Result: pass (owner-marked 2026-12-10)
- **SIM-20. Every sample spell resolves on the live client (TS-14, test-sim 2026-12-09).** The 52
  spell ids test mode and the simulator draw were each found in wago.tools' `SpellName` at 12.0.5;
  this reads them in game. `/mm test`, hover every member's Damage and Healing cells and one Avoidable
  Damage cell, and drill into a Deaths cell → every spell line has a name and an icon. `/mm test` off,
  `/mm sim start raid`, and after the boss hover every class's Damage and Healing cells, a pet's Damage
  cell and a Damage Taken cell → the same. Fail: a `#<id>` caption, a question-mark icon or *Unknown
  spell* anywhere, or a Lua error. Result: pass (owner-marked 2026-12-10)
- **SIM-21. The simulator never shows your character's name (RV-MM, LibKa0s#138, Sim minor 9).**
  `/mm sim start dungeon` and play it through → your own row reads *Sampleself*, in your class color with
  your spec's icon, and sits where Always show yourself pins you; its tooltip, its drill-down and a
  death's recap line name *Sampleself* too. `/mm sim start raid` → the same in the raid grid. Mid-run
  export to chat → the printed `[sim]` lines name *Sampleself*, never your character. `/mm sim stop` →
  your live row reads your real name again. Fail: your character's name or realm anywhere in a sim
  window, tooltip, recap or export, another class color on your row, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SIM-22. A stop leaves Insights as it found it (TS-20, test-sim 2026-12-14).** With Insights closed,
  `/mm sim start dungeon` and play it through → its last step opens Insights on the boss segment;
  `/mm sim stop` → the window closes with the session. Open Insights with `/mm insights` and pick
  **Overall** in its picker, then `/mm sim start dungeon` again, play it through (the last step moves
  the picker to the boss) and stop → Insights stays open, back on **Overall**, showing live data. Fail:
  a window left open on a simulated segment, a window the player had open closed, its picker left on
  a segment that no longer exists, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SIM-23. A minimized window says SIM (TS-21, test-sim 2026-12-14).** `/mm sim start dungeon`, then
  minimize a meter window with its header mark mid-run → the window folds to its title bar, the strip
  goes with the body, and the title reads the window's name then `SIM` in cyan (the sim strip's color).
  Expand it → the word goes and the cyan strip is back under the title. Minimize it again and `/mm sim
  stop` → the word goes. Turn on `/mm test` and minimize → the `TEST MODE` word in the test strip's amber
  (FF-3: the fold's marker, which was red before). Switch the skin to Obsidian while minimized in a
  session → the word takes that skin's sim strip color. Fail: a
  minimized window with no word in a session, a word beside the strip, both words at once, a word left
  after the stop, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SIM-24. Insights in the raid and wipe scenarios (TS-22, TS-23, test-sim 2026-12-14).** `/mm sim
  start raid` → its last step, *Open Insights on the boss*, opens Insights with twenty players: the
  Shares bars hold many thin class-colored segments, and the Utility vs output list runs past the
  window's bottom and scrolls with the wheel. `/mm sim stop`, then `/mm sim start wipe` → its fourth
  step, *Open Insights on the wipe*, opens it on the wipe with five deaths listed under Deaths. Leave it
  open: *Reset meter data* empties it (*No data for this segment.*); the re-pull shows **Available after
  combat** for its whole 10 s, with no figure drawn; when the pull ends the window fills with the Trash
  segment on its own. Fail: figures mid-pull, a window that stays empty after the re-pull, a list that
  cannot be scrolled, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SIM-25. The ranks scenario (TS-24, test-sim 2026-12-14).** With the row animations at their defaults
  (*Slide rows to new ranks* and *Fade rows in and out* ticked), `/mm sim start ranks` → seven steps:
  *Form a 4-player group*, *Enter Magisters' Terrace*, *Pull Trash (10 s)*, *A mate joins the group*,
  *Pull Trash (10 s)*, *A mate leaves the group*, *Pull Trash (10 s)*. In the first pull the tank's row
  glides up past every damage dealer about two to four seconds in, then slides back down below at least
  one before the pull ends, with nobody dead. At the second pull a fifth row fades in at its slot among
  the four. At the third the newcomer's row fades out where it was and the rows below glide up. Hover
  the first *Pull* row in the step panel → its tip has a *Re-ranks* line. Fail: a row that jumps rather
  than glides, a death in the first pull, a newcomer or leaver that appears or vanishes instantly, or a
  Lua error. Result: pass (owner-marked 2026-12-16)
- **SIM-26. A running session pins the step panel (TS-27, test-sim 2026-12-16).** `/mm sim start
  dungeon` → the step panel has no close mark (settings takes the corner) and Escape leaves it up.
  `/mm toggle` closes every meter window → the panel still shows the run. `/mm sim panel` → it hides
  and the run plays on; `/mm sim panel` again → it shows. `/mm sim stop` → the close mark is back, and
  Escape closes the idle panel. Fail: a close mark or an Escape close mid-run, a close mark missing
  once idle, a run stopped by hiding the panel, or a Lua error. Result: pass (owner-marked 2026-12-17)
- **SIM-27. The delve scenario's companion and guardian (TS-32, test-sim 2026-12-30).** `/mm sim start
  delve` → three steps: *Enter The Shadow Enclave*, *Pull Trash (10 s)*, *Open Insights on the pull*. The
  grid shows your own row, *Valeera Sanguinar* in the rogue color with a rogue icon, and *Sample Guardian*
  with a Damage figure and nothing under Healing or Interrupts. (A Hunter or Warlock also sees their own
  pet.) Turn **Merge pets** on → the companion and the guardian keep their rows. Hover their Damage cells →
  named spells with icons. Hover the *Pull* row in the step panel → its tip has a *Beside you* line. Fail:
  either row missing, a `#<id>` caption, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **SIM-28. The raid night's billions and hours (TS-33, test-sim 2026-12-30).** `/mm sim start night` and
  let the pull finish → the top Damage totals read in billions and fit their column at its default width;
  the segment picker lists *Imperator Averzian (raid night)* with *4:12:00*; the last step's Insights cards
  show the billions and the length without cutting them off. Fail: a total cut off or drawn over
  its neighbor at the default number format, a wrong length, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **SIM-29. The raid night's fifteen deaths (TS-35, test-sim 2026-12-31).** `/mm sim start night` → hover the *Pull*
  row in the step panel → its tip says *15 deaths*. Once the pull ends, one damage dealer's Deaths cell reads 15 and
  their Damage still reads in billions. Click that cell → the breakdown lists 15 deaths, newest first, each about 12
  minutes from the next, and scrolls when the window is shorter than the list. Windows → Tooltip → Contents → Death timestamps
  on *ago* → they run from about 36m to about 204m ago. The last step's Insights deaths panel
  shows its first ten. Fail: two deaths with one time, a death on your own row, the mate's Damage stopped, or a Lua
  error. Result: pass (the owner's word, 2027-01-01)

## SKIN

The skin this addon wears (skinning-§1 to §7; the 2026-10-29 skinning rollout, Ka0sAddonsCommonTasks
`docs/2026-10-29-SKINNING_ROLLOUT/`, items MM-01 to MM-04 and MM-A1). Start from a **fresh client start** after
updating (the build ships new font and texture files), with a window showing a few rows (a target
dummy, or `/mm test`). Pick skins on `/mm config` → General → **Skin**. The skins are Ka0s Default,
Obsidian, Azeroth, Glass, High Contrast, Ember, WoW Default, WoW Midnight and WoW Forever. Every check
also fails on a Lua error or a taint warning.

What follows the skin, by surface family: the **meter window chrome** (its fill and its edge, the
title bar background, the title and the session line, the header controls at rest and under the
pointer, each while its color mode is *Skin* or, for the title bar, while **Use the skin's
background** is ticked; the notice and the empty state, the session
line's dim notes, the TEST MODE word, the test and sim strips); the **HUD** (the faces of the title, the column labels, the cell text and the
tooltip lines, and the bar texture and bar border style of the grid and the tooltip, each while its
"Use the skin's ..." companion is ticked); the **tooltip lines** this addon writes (the GameTooltip
frame stays Blizzard's); the **export modal** and its copy window; the **settings pages** (only with
Ignore settings panel off); and the **tool windows** (the debug console, the perf panel, the sim step
panel). What does not: every HUD color the player set (bar fill and background, border colors, text
colors, the column labels' colors, the class and per-statistic colors), any chrome color the player
set to *Class color* or *Custom color*, a font flag the player picked, the stored sizes, and
thicknesses (DECISIONS X4; the window chrome follows by the owner's ruling R-3, MM-A1). Since LibKa0s
v1.82.0 two things do follow: a font flags setting on **From skin** (every one, by default) draws the
Skin tab's **Font outline**, and a HUD face that follows the skin draws its size scaled by that skin,
so the text is as wide as under Ka0s Default (the stored size is never rewritten).

- **SKIN-1. Ka0s Default after the update: the HUD's and the window's visible change (MM-03, MM-A1;
  O2, R-3, DECISIONS X5).** On a profile that never touched its windows' fonts, textures or chrome
  colors, under **Ka0s Default** → every window's title, session line, column labels and cell text,
  and every cell and name tooltip, read in **Ka0s Oxanium SemiBold** (a squared, technical face)
  instead of Friz Quadrata, and every bar of the grid and of the tooltips wears the **Ka0s Default**
  bar (dim at the top, a highlight low on the bar and a short lip) instead of Blizzard Raid Bar. **The
  window itself changes too:** its fill is Ka0s Default's dark blue-black (a little more opaque than
  the old 75% black), its edge a flat 1px black line with Ka0s Default's gray inner rule where the
  2px Blizzard Tooltip edge was, and the title bar carries Ka0s Default's darker band (where it was
  50% black). The title stays gold and the controls gray, turning gold under the pointer: those are
  Ka0s Default's own colors. These changes are expected: they are the one-time resets the owner
  ruled (O2 for the HUD, R-3 for the window chrome) onto Ka0s Default's own face, bar and window
  look. Everything else looks exactly as before: the bar fills in class colors, the backgrounds, the
  gold column labels, no cell borders. Fail: a color, size, outline or spacing outside the list
  above that changed, a string still in Friz Quadrata while its companion is ticked, the old black
  fill or Blizzard Tooltip edge on a window whose modes read *Skin*, or text clipped or overlapping
  because the face is wider. (Amended by MM-A1, 2026-10-29, the skinning rollout: the window chrome follows the skin.) (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: Ka0s Default's face is **Ka0s Prototype** where it was Ka0s Oxanium SemiBold, and the HUD text is outlined by default (the Skin tab's Font outline, *All text*, with every flags setting on *From skin*): both are expected.) Result: Owner reported pass, 2026-10-31
- **SKIN-2. Ka0s Default elsewhere: its colors as before, its own faces (MM-02, MM-04).** Still on
  Ka0s Default, open the export modal and its copy window, the debug console, the perf panel, the sim
  step panel and the settings pages, turn test mode off on an empty segment, and hover a cell, a name
  and a Deaths cell → every color is as before the rollout: tooltip headings gold, values white, the
  *and N more* / *Click for details* / *No data yet* hints 60% gray; the restricted notes on the
  session line the same gray; the TEST MODE word (a minimized window in test mode) the same red (amber
  since FF-3, 2026-12-15: the fold's marker, WIN-65); the
  rows' white hover wash and stripe and the gold self edge; the column blocks' labels gold when shown
  and gray when not. The export modal moves a little, as DECISIONS D8 accepts: a darker band under
  its title, its buttons' fill a touch lighter, their icons a touch dimmer and a disabled button's
  label a touch lighter. **The faces change, and that is expected:** the export modal's title,
  caption, buttons, whisper caption, whisper box and refusal line, and the empty state's *No combat
  data yet* and its line under it, draw Ka0s Default's own **Ka0s Oxanium** (Bold for the titles,
  SemiBold for the rest) where they drew Friz Quadrata, as the library tool windows do. That is
  v1.79.0's Ka0s Default reaching every surface the skin paints, not a regression; with **Ignore
  fonts** ticked they keep Friz Quadrata. So, since LibKa0s v1.81.0, do the strings the library's own
  controls and tool windows draw: the rows of every dropdown menu (the export modal's selectors), the
  test and sim strips' line, the debug console's title-bar labels, the perf panel's step and command
  columns, and the sim step panel's row, command and button labels. The column blocks' labels keep Friz Quadrata (the tooltip
  lines' face is the HUD's, SKIN-1). Fail: a color that changed, a modal change beyond D8's, or one of the surfaces above
  still in Friz Quadrata with Ignore fonts unticked. (Amended by MM-02, 2026-10-30, the skin library follow-ups: the library's menus, strips and
  tool-window labels draw Oxanium too, LibKa0s D-13.) (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: Ka0s Default's own face is **Ka0s Prototype**, one weight, where the surfaces above drew Ka0s Oxanium Bold and SemiBold, and the window text is outlined under the default Font outline, *All text*.) (Amended by FS-MM-FIX, 2026-11-01: with the Scope cleared the column blocks' labels take the skin's body face too.) (Amended by AD-82-MM, 2026-11-18, LibKa0s#82 and #84's row floors: the rows' hover wash and stripe are brighter, white .15 and .08 where they were .10 and .05, SKIN-52; the rest of this check stands.) Result: Passed (owner, 2026-11-02)
- **SKIN-3. The Skin tab (MM-01).** Settings → General → the strip reads Master controls, Behavior,
  Statistic colors, **Skin**, Keybindings. **Skin** shows Skin source, the nine skins with their
  swatches under a **Look** heading, **Font and texture** (Font and Texture, both *Skin's default* on a
  new profile, each list showing its fonts in their own faces and its bars beside a swatch), the Scope (**Ignore settings panel** ticked, **Ignore fonts** unticked), **Copy to
  every Ka0s addon...** and the note that skins change every visual element. `/mm get skin.skin` →
  `ka0s`. The page's **Defaults** and **Reset all settings** put the skin back on Ka0s Default.
  (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: the Skin tab also shows **Reset font** and **Reset texture** under the two dropdowns, disabled while each is the skin's default, and **Font outline** on *HUD text only*; **Copy to every Ka0s addon...** sits under its own **Other Ka0s addons** heading.) Result: Owner reported pass, 2026-10-31
- **SKIN-4. Each skin, live, on the meter window (MM-02, MM-03, MM-A1).** With two windows open in
  test mode, pick each skin in turn and Ka0s Default last → with **no reload** each window repaints:
  **its chrome takes the skin's own look** (the window fill, the edge in the skin's style, thickness
  and color with its inner rule, the title bar's band, the title and session line in the skin's
  title color, the header controls in the skin's icon color at rest and its hover color under the
  pointer); its faces take the skin's own HUD face, every skin now having one (Obsidian Inter
  SemiBold, Azeroth Vollkorn Bold, Glass Nunito SemiBold, High Contrast Atkinson Bold, Ember Bitter
  Bold, WoW Midnight Philosopher Bold, WoW Forever Fira Sans SemiBold, WoW Default Friz Quadrata, Ka0s
  Default Oxanium SemiBold), its bars the skin's texture (and no divider, since R4-SEP), the test
  strip the skin's; the rows' hover wash, the alternating stripe (Rows → Alternating background), the
  gold "this row is you" edge and the white name of a classless row (a training dummy) take the
  skin's list hover, stripe, accent and highlight text; the bar colors and the column labels' colors
  stay as set. The header controls stay in their slots and stay clickable under every edge (a thick
  edge never covers them or the drag bar). Then on one window set Frame → Background and border →
  Background color mode and Border color mode to *Custom color* and pick another skin → that window
  keeps its own fill and Blizzard Tooltip edge while the other follows. Then minimize one window →
  the TEST MODE word in the skin's red. Turn test mode off on an empty segment → the empty state's two
  lines in the skin's heading and text colors. Fail: a surface that keeps the old skin until
  `/reload`, a row or cell left on the old texture or face (scroll a long grid to reach pooled rows),
  a chrome surface on *Skin* that does not follow, a Custom one that does, or a player color that
  moved. (Amended by MM-A1, 2026-10-29, the skinning rollout: the owner ruled the window chrome follows the skin, R-3, so the question this check
  put is answered and the chrome is now checked here.) (Amended by MM-02, 2026-10-30, the skin library follow-ups: every skin draws HUD text in a face
  of its own, where the eight non-Ka0s skins drew Friz Quadrata; the owner judges each face here,
  LibKa0s R-4.) (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: the HUD faces are now Obsidian **Expressway** (where it was Inter SemiBold), Ka0s Default **Prototype** (where it was Oxanium SemiBold) and WoW Forever Fira Sans SemiBold (titles and HUD; its body text is Fira Sans Medium), and in each skin the HUD text measures about as wide as under Ka0s Default, its size scaled by the skin, SKIN-27.) (Amended by MM-F01, 2026-10-31, the font pickers and skin faces run, LibKa0s v1.83.0: the HUD faces are now Azeroth **Open Sans Semibold**, Glass **Avant Garde**, High Contrast **Doris PP**, Ember **Emblem**, WoW Midnight **Segoe UI Semibold** and WoW Default **Ka0s Ubuntu** (R3-FRIZ, LibKa0s R3-L6; it was Ka0s Friz Quadrata TT), which differs from Ka0s Default's Prototype; Obsidian, WoW Forever and Ka0s Default keep theirs.) (Amended by FS-MM-FLIP and FS-MM-FIX, 2026-11-01: the column labels and numbers now follow the skin's HUD colors, and only the bar colors stay as set, these being class and meaning colors. The title takes the skin's alignment. SKIN-28 to SKIN-37 pin the detail.) Result: not run
- **SKIN-5. The HUD companions (MM-03).** Under **Obsidian**, untick Bars → Text → **Use the skin's
  font** → the cell text goes back to the window's own Font pick at once, while the title, the column
  labels and the tooltip keep the skin's face; tick it → the skin's again. Do the same with Bars → Bar
  → **Use the skin's texture** (the grid's bars only, the tooltip's keep the skin's) and **Use the
  skin's border** with Show border ticked (the cells' edge style; its thickness and color stay
  yours). While a companion is ticked its picker is grayed and shows the skin's value (Obsidian's face
  or bar), and the stored pick comes back when it is unticked; with Skin → **Ignore fonts** ticked a
  ticked font companion's grayed picker shows the stored pick instead, which is what the surface then
  draws (SKIN-8). Its tooltip says so. (Amended by MM-02, 2026-10-30, the skin library follow-ups: the picker's two states; the old text said it
  showed the stored pick, which the library never drew.) (Amended by FS-MM-FLIP, 2026-11-01: **Use the skin's border** now governs the thickness as well, which grays beside the style; the color has its own companion.) (Amended by FS-MM-GATE, 2026-11-01: under a skin whose border style is None, Obsidian among them, the style and thickness stay live and draw the stored picks with the companion on; only a skin with a real style, SKIN-40, grays them, Show border included.) Result: Passed (owner, 2026-11-02)
- **SKIN-6. A new window follows the skin (MM-03, MM-A1; DECISIONS X3).** Windows → **New window** →
  every companion on the new window is ticked, its five chrome color modes read *Skin*, and it draws
  the skin's face, bar and window look; **Duplicate window** and **Copy settings from** carry the
  companions and the modes as they are on the source. (Amended by MM-A1, 2026-10-29, the skinning
  rollout: the chrome modes.) Result: pass (owner-marked 2026-10-30)
- **SKIN-7. Font and texture overrides (MM-01; LibKa0s#63).** Skin → Font and texture → **Font** →
  pick *Morpheus* → every string whose companion is ticked (titles, labels, cells, tooltip lines) and
  the export modal take Morpheus live; a surface with its companion unticked keeps its own pick.
  **Texture** → a distinct bar → every grid and tooltip bar with *Use the skin's texture* ticked takes
  it. Set both back to *Skin's default* → the skin's face and bar return. (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: choosing another skin now puts both overrides back to *Skin's default*, LibKa0s D-10, so pick the override after the skin; Reset font and Reset texture do the same one half at a time.) Result: Owner reported pass, 2026-10-31
- **SKIN-8. Ignore fonts (MM-01).** With a font override set, tick **Ignore fonts** → every string the
  addon draws keeps its own face and size and the skin still colors it, **the HUD included**: the
  title, the session line, the column labels, the cells and the tooltip lines draw each window's own
  Font pick even with *Use the skin's font* ticked, live with no reload, and that companion's grayed
  picker shows the pick; the bars keep the skin's texture and border. The tool windows' labels and the
  library's menus and strips keep their template faces too. Untick → the skin's face (and the
  override) return everywhere, live. Fail: a HUD string still in the skin's face (or the override)
  while Ignore fonts is ticked, or a bar that changed. (Amended by MM-02, 2026-10-30, the skin library follow-ups: Ignore fonts reaches the HUD,
  LibKa0s R-1.) (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: Ignore fonts
  keeps each string's own face and stored size, but its flags still follow the Font outline, so text
  whose flag is *From skin* (the default on every font setting) stays outlined under All text and HUD
  text only while Ignore fonts is ticked, including the title, the cells and the tooltip lines that
  drew plain before; a flag set to *None* draws plain.) Result: Owner reported pass, 2026-10-31
- **SKIN-9. The settings pages (MM-04).** With a non-default skin and **Ignore settings panel**
  unticked, walk every page → the nav rail, tabs, headings, check boxes, sliders, dropdowns and edit
  boxes are skinned, and so are the Windows page's window-name box and its action dropdown, the
  Columns editor's blocks (labels in the skin's accent when shown and its disabled gray when not, the
  divider rule, the drag handle, the drop line and the carried copy while dragging a block, the
  handle's tooltip in the skin's tooltip colors) and every widget on the **Profiles** page. Open
  another addon's AceGUI page between them → that one stays stock every time. Tick Ignore settings
  panel → this addon's pages are stock again while its windows keep the skin, **the Columns editor
  whole**: its block labels gold and gray, the drop line, the carried copy (gold or gray text) and the
  glyph's tooltip white, as before skins. Under **Ka0s Default** with Ignore settings panel unticked,
  the settings strip's tabs and the page panel wear the Ka0s look (they kept the client's art
  before). Fail: one page mixing the two looks. (Amended by MM-02, 2026-10-30, the skin library follow-ups: the reorder list and this addon's own
  Columns colors obey the panel scope, LibKa0s R-5 and D-03; the stock look under Ka0s Default is
  retired, R-2.) Result: pass (owner-marked 2026-10-30)
- **SKIN-10. The tooltip lines (MM-04; DECISIONS X8).** Under **Azeroth** and **High Contrast**, hover
  a cell, a name and a Deaths cell → the section headings, the values and the hints take the skin's
  tooltip colors, the tooltip bars its texture and face; the class-colored names and the statistic
  colors stay theirs; the tooltip frame itself is Blizzard's. Then hover a bag item → stock, as in
  TIP-31. Result: pass (owner-marked 2026-10-30)
- **SKIN-11. The export modal (MM-02).** Under each of three skins (Obsidian, Azeroth, Glass) open
  the export modal → its window, title band, buttons, selectors and their menus, the whisper row and
  the refusal line (Export to Whisper with an empty name) wear the skin; Export to CSV's copy window
  too. (Amended by FS-MM-FIX, 2026-11-01: the title band is the skin's 30 px, every row 4 px lower, and the whisper name box is a skinned input with a focus edge.) Result: Passed (owner, 2026-11-02)
- **SKIN-12. The tool windows (MM-04).** Under a non-default skin open the debug console (`/mm debug
  on`), the perf panel (`/mm perf`) and the sim step panel (`/mm sim`) → each wears the skin, live
  when the skin changes with it open; the sim strip on every window takes the skin's sim tint; under a
  skin other than Ka0s Default and WoW Default each window's resize grip takes the skin's icon tint,
  and the sim panel's scenario and size dropdowns and their menus wear the skin. Tick **Ignore fonts**
  → their labels go back to the template faces, live; tick **Ignore settings panel** → they stay
  skinned (they are windows). (Amended by MM-02, 2026-10-30, the skin library follow-ups: the Scope reaches the tool windows, LibKa0s R-5 and D-01.)
  Result: pass (owner-marked 2026-10-30)
- **SKIN-13. Profiles (MM-01).** Give two profiles different skins, switch between them on the
  Profiles page, then reset one → the skin follows the profile each time with no reload, and each
  window keeps the companion states of its own profile. Result: pass (owner-marked 2026-10-30)
- **SKIN-14. A skin change mid-pull (R1: the cells hold secret values).** In a real pull, run `/mm
  set skin.skin obsidian`, then `/mm set skin.skin ka0s` → whatever the verb answers, no Lua error and
  no taint warning, and the cells keep updating. Result: pass (owner-marked 2026-10-30)
- **SKIN-15. The picker after the update (MM-04; O3).** On a character that ran the build before the
  rollout, log in → about two seconds after the world loads a small window titled **Choose a skin**
  opens (if another Ka0s addon's picker is up, it opens when that one closes): **Ka0s Multi Meters** on
  a line of its own, whole and never cut off, above a dropdown showing Ka0s Default, an eye button and
  a gear button, **Apply**, and a close mark. A zone
  change or a dungeon entrance never opens it. Close it → `/reload` → it does not come back on that
  profile. (Amended by MM-02, 2026-10-30, the skin library follow-ups: the title is "Choose a skin" and the addon's name has its own line, LibKa0s
  R-11.) Result: pass (owner-marked 2026-10-30)
- **SKIN-16. The picker previews and Apply saves (MM-04).** On a new profile (Profiles page → new),
  the picker opens. Pick **Obsidian** in its dropdown → the windows repaint in Obsidian at once and
  the picker stays open; `/mm get skin.skin` still prints `ka0s`. Press **Apply** → it closes, the
  skin stays Obsidian and `/mm get skin.skin` prints `obsidian`. Result: pass (owner-marked 2026-10-30)
- **SKIN-17. Closing the picker puts the stored skin back (MM-04).** On another new profile, preview
  **Azeroth**, then close the picker with its close mark (and on a third, with Escape) → the windows
  go back to Ka0s Default with no reload and nothing is saved; the picker does not open again on
  that profile. Result: pass (owner-marked 2026-10-30)
- **SKIN-18. The picker's eye (MM-04; DECISIONS X6).** With a preview pending, press the eye → every
  window goes into test mode (the test strip shows, sample rows in the previewed skin) and the picker
  stays above the windows, its controls clickable. (Amended by R6-PV, 2026-11-04: the eye now toggles test mode and the picker enters it itself when no window is on screen; SKIN-50.) Result: pass (owner-marked 2026-10-30)
- **SKIN-19. The picker's gear (MM-04).** On a new profile, preview **Obsidian** and press the gear →
  the settings panel opens on **General** with its **Skin** tab selected, showing Obsidian, and the
  picker closes; `/reload` → still Obsidian, no picker. Result: pass (owner-marked 2026-10-30)
- **SKIN-20. The picker waits for combat (MM-04).** On a new profile, `/reload` and pull a target
  dummy within two seconds of the world loading → no picker while in combat; leave combat → it opens
  then, once. Result: pass (owner-marked 2026-10-30)
- **SKIN-21. The picker and the addon switched off (MM-04).** With the picker open, `/mm disable` → it
  closes and any preview is put back; `/mm enable`, then `/reload` → it opens again, because the
  player never closed it. Switch to a profile that already closed it while it is open → it goes and
  the other profile's skin shows. Result: pass (owner-marked 2026-10-30)
- **SKIN-22. EllesmereUI on (MM-01; LibKa0s EllesmereUI provider).** With EllesmereUI loaded, its
  third-party skinning on and Ka0s Multi Meters ticked in its third-party list → Skin → **Skin
  source** offers **EllesmereUI**; choose it → the windows, the export modal and (Ignore settings
  panel off) the settings pages take the EllesmereUI look, live. Result: pass (owner-marked 2026-10-30)
- **SKIN-23. EllesmereUI off (MM-01).** Untick Ka0s Multi Meters in EllesmereUI's third-party list
  (or disable EllesmereUI) and `/reload` → the EllesmereUI choice is disabled, the failing condition
  is named on the Skin tab, and the addon wears its Ka0s skin. With EllesmereUI as the source, pick
  **Ka0s skins** → a reload is asked for; after it the Ka0s skin shows. Result: pass (owner-marked 2026-10-30)
- **SKIN-24. Copy to every Ka0s addon (MM-01).** With another Ka0s addon that uses skins loaded, pick
  **Ember** and press **Copy to every Ka0s addon...** → both addons wear Ember with no reload and each
  Skin tab shows it; `/reload` → both still Ember. (Amended by MM-01, 2026-10-30, the skin fonts run, LibKa0s v1.82.0: the copy also carries the Font outline: set it to *HUD text only* first and the other addon's Skin tab shows *HUD text only* too.) Result: Owner reported pass, 2026-10-31
- **SKIN-25. The Font outline (MM-01; LibKa0s Skin minor 9, ruling D-06).** Skin → **Font outline**
  reads *HUD text only* on a new profile (the default since LibKa0s v1.83.0, D-10): every window's
  title, session line, column labels, cells and tooltip lines are outlined (they are HUD text), and
  the export modal's and the settings pages' text is not. Pick *All text* → that text takes the
  outline too, live, and the meter stays as it was. Pick *Off* → no
  text the addon draws is outlined, live, with no reload; `/mm get skin.outline` prints `off`;
  `/reload` → still Off. `/mm set skin.outline all` applies at once; `/mm set skin.outline thick` is
  refused. Tick **Ignore fonts** → the Font outline dropdown grays out. Switch to another profile →
  that profile's own outline applies. Result: Owner reported pass, 2026-10-31
- **SKIN-26. Font flags From skin (MM-01; ruling D-07).** On a new window, Header → Text, Bars →
  Text, Columns → Column header → Text and Tooltip → Text each carry Font size, Font color with its
  color mode (Class color among them), Font outline and Text shadow, and each Font outline reads
  **From skin**, first in its list. With the Skin tab's Font outline on *Off*, set Bars → Text → Font
  outline to *Thick outline* → the cells draw a thick outline while the title and labels stay
  unoutlined; set the Skin tab's Font outline back to *HUD text only* → the cells keep *Thick outline* and
  the rest are outlined. Frame → Quick style → Font outline (all surfaces) → *From skin* puts all four
  back on it. Result: Owner reported pass, 2026-10-31
- **SKIN-27. Width parity of the meter window (MM-01; rulings D-08, D-09).** With a window in test
  mode showing names and numbers, and every *Use the skin's font* ticked, pick each skin in turn and
  Ka0s Default last → in every skin the title, the column labels, the cells and a cell tooltip's
  lines read about as wide as under Ka0s Default: a skin whose face runs narrow draws a little
  larger (Obsidian's text is a size or so bigger) and no label, name or number is clipped or runs
  into its neighbor; with Bars → Text → Maximum name length (0 = no limit) set, a name at the cap still fits its
  column. Untick Bars → Text → *Use the skin's font* → the cells draw the stored size again; tick
  **Ignore fonts** → every size is the stored one. `/mm get window.text.size` prints the same number
  throughout (the stored size is never rewritten). (Amended by MM-F01, 2026-10-31, the font pickers and skin faces run, LibKa0s v1.83.0: every new face is measured against Prototype too, so run this again; a font override with a Ka0s face also scales to Prototype's width, and a non-Ka0s media face stays unscaled. Report a clipped header control, name or number under any skin.) Result: Owner reported pass, 2026-10-31
- **SKIN-28. Ka0s Default keeps its pixels (FS-MM-FLIP).** On a new profile on Ka0s Default, compare a window with the last build → white numbers, gold column labels, the title's and cells' drop shadow, and a tooltip bar's faint backdrop all look as they did. The changes that are meant: a faint band behind the column labels, a border around each unit icon, a centered title, and the Ka0s Prototype picks. Fail: any other pixel moved. Result: Passed (owner, 2026-11-02)
- **SKIN-29. The colors follow the skin (D2, D4).** In test mode pick Obsidian, Azeroth and High Contrast in turn → with no reload the numbers and column labels change color with each skin, and a hovered cell's tooltip text does too. With Show border ticked the cell outline takes the skin's bar border color and thickness. Bar fills stay class colors. Every skin has its own `bar.bg` and `bar.border` now, so a tooltip bar's backdrop and edge change with each (amended by FS-MM-GATE, 2026-11-01). Back on Ka0s Default they return. Fail: a color that stays, or needs a `/reload`. Result: Passed (owner, 2026-11-02)
- **SKIN-30. The shadow follows the skin (D6).** Under Azeroth the title, labels, cells and tooltip text show the skin's shadow, under High Contrast a heavier one, and under Ka0s Default the title and cells keep theirs while the labels and tooltip have none. Tick **Ignore fonts** under Azeroth → each surface's stored shadow decides. Hover a unit in the world after a cell tooltip → that tooltip's lines carry no leftover shadow. Fail: no visible shadow under a skin that sets one, which would mean the font object did not take. Result: Passed (owner, 2026-11-02)
- **SKIN-31. The companions (D2, D4, D6).** Bars → Text shows **Use the skin's color** and **Use the skin's shadow**, as do Columns → Column header → Text and Tooltip → Text; Bars → Border, Tooltip → Bar → Background and Tooltip → Bar → Border show **Use the skin's color**. Untick one → the stored swatch draws at once; the swatch is never grayed. Set a color mode to Class or Per-statistic with the companion on → the class or statistic color wins, whatever the companion says. Fail: a swatch grayed, or a companion beating a mode. Result: Passed (owner, 2026-11-02)
- **SKIN-32. The one step on an existing profile (v23).** Before updating, give a window its own colors, a shadow off and THICKOUTLINE flags. Update and log in → it follows the skin, flags From skin. Untick each companion → your color and shadow come back. `/reload`, swap profiles and back, and press every page's Defaults on another window → your unticked companions stay unticked. Class and per-statistic modes never moved. Fail: a stored color lost, or a companion turned back on. Result: Passed (owner, 2026-11-02)
- **SKIN-33. Gloss (A3).** Pick Glass → grid bars and tooltip bars show a soft shine on their top half that ends where the fill ends, at any fill. Any other skin, and Glass with the bar's **Use the skin's texture** unticked → none. Mid-pull (cells holding secrets) the shine still tracks the fill and no Lua error appears. Fail: a shine past the fill, one that stays after a switch, or an error. Result: Passed (owner, 2026-11-02)
- **SKIN-34. The header band and icon border (A1).** Each skin → the column strip wears the skin's list header band, and the unit icon its icon border; a row with no icon draws no empty border. Untick Columns → Background → **Use the skin's color** → the swatch, transparent as shipped. Untick Bars → Icons → **Use the skin's icon border** → no border. Untick Bars → Icons → **Show icons** → the border goes with the icon, with no empty box. Under **WoW Default**, whose icon border is art, run a real pull with a boss or a dummy and hover and resize the window mid-pull → no Lua error, because the border's holder takes a backdrop on a cell that holds a secret. Fail: an empty border on a follower, or a border mid-pull that errors. (Amended by R3-FIX, 2026-11-03, after R3-L3: the icon border is a flat 1 px outline in the skin's icon border color under every skin, WoW Default included, with no backdrop and no Blizzard tooltip edge, and a spec icon's own rim does not show inside it; the mid-pull run still applies, under any skin, since the outline's holder sits on a cell that holds a secret. Fail also: a 2 px or tooltip-art icon edge under any skin.) Result: Failed (owner, 2026-11-02): re-opened as R3-L3
- **SKIN-35. The segment picker (A2).** Out of combat click the segment control under two skins → the menu wears the skin, opens under the title `Segment` with a divider above Current and Overall, and marks the window's own entry; a pick pins it and Current clears the pin. Pull a target and click it mid-pull → the client's menu opens and works, with no Lua error. Hide the window with the menu open (`/mm toggle` or a visibility rule) → the menu goes too. Fail: an error, or an orphaned menu. Result: Passed (owner, 2026-11-02)
- **SKIN-36. The small misses (L4, L6, L8).** With **Ignore settings panel** unticked, Columns → each block's tick and cross are Ka0s marks, green and red in the skin's own good and bad colors, and its label wears the skin's body face, and a block dragged carries the same mark in the same color; ticked → the client's art and GameFontNormal again, on the dragged copy too. Under a skin that tints the grip, the window's resize grip takes the tint. A sort arrow takes the skin's arrow color while its label follows the skin. The meter-unavailable notice follows Font outline. A death recap's time and caster columns take the tooltip's text color. Fail: any of those stock with the Scope cleared. Result: Passed (owner, 2026-11-02)
- **SKIN-37. Title bars (L9).** Under each skin → the title sits where the skin puts it, with no overlap of the fight name on a window at its minimum width; untick **Use the skin's alignment** → Text alignment decides. The Export modal's title band is as tall as the debug console's. Fail: a title under the session line, or a band of another height. Result: Passed (owner, 2026-11-02)
- **SKIN-38. The title's face (L8).** Under Azeroth and WoW Midnight the title and fight name wear the skin's bold title face, and the cells its HUD face. Untick Header → Text → **Use the skin's font** → the picked face. Tick **Ignore fonts** on the Skin tab → the picked face under any skin. Fail: the HUD face on the title, or a skin's face under Ignore fonts. Result: Passed (owner, 2026-11-02)
- **SKIN-40. A skin's border style (owner's ruling, 2026-11-01).** Tick Bars → Border → Show border, pick a Border style and thickness 3, keep **Use the skin's border** ticked. Under Ka0s Default and Obsidian (None) → your style and thickness draw, the rows stay live. Under Azeroth, High Contrast, WoW Default and WoW Midnight (a real style) → the skin's style and thickness draw, the rows gray with Show border, and with Show border unticked first the cells still wear that edge. (Amended by SF-MM-2, 2026-11-02: Show border alone decides, so with it unticked no skin draws a cell edge; the sentence above about a real style under Show border off no longer holds.) Each skin's bar background, bar border and icon border are its own, Ka0s Default's as they were. Tooltip → Bar → Border the same, it having no Show toggle. Fail: a real style lost to Show border, or None hiding your border. Result: Passed (owner, 2026-11-02)
- **SKIN-41. The smoke feedback of 2026-11-02 (SF-MM-1 to SF-MM-5).** (1) A new window's title sits LEFT under every skin; tick **Use the skin's alignment** and it follows the skin. (2) With Show border unticked (the default) no skin draws a cell edge; the window, header, tooltip and icon borders stay. (3) A new profile's Bar background opacity reads 15%, and switching skins leaves it at 15%. (4) Drag the window's resize grip narrower and wider → the bars never draw past the window's edge during the drag. (5) The header's export button is the chat-text glyph. Fail: any of the five. Result: Passed (owner, 2026-11-02)
- **SKIN-42. A stored window left-aligns (SF-FIX, not run).** On an account that kept titles centered by the skin, log in: every existing window's title sits LEFT; ticking **Use the skin's alignment** still follows the skin. Show border off draws no cell outline in any skin. Result: Passed (owner, 2026-11-02)
- **SKIN-39. The row stripe and marker (D4).** On Ka0s Default with Alternating background and Highlight yourself off → no stripe and no marker, as the last build. Pick Obsidian with no reload → every other row wears the skin's stripe and your row its accent edge. Frame → Rows → untick **Use the skin's row marker** and **Use the skin's row stripe** → both go. Tick Alternating background and Highlight yourself → both are back. Fail: a stripe under Ka0s Default, or a look that stays after its boxes are off. Result: Passed (owner, 2026-11-02)
- **SKIN-43. A stored pick of the deleted Friz lands on Ka0s Ubuntu (R3-FRIZ, schema v25).** Before updating, set a window's Text font (or the Skin tab's Font) to *Ka0s Friz Quadrata TT* in two profiles and log out. Update and fully restart the client (a new font file) → the rows draw in Ubuntu and the Font row reads *Ka0s Ubuntu*; switch to the other profile → the same. A font set to Blizzard's own *Friz Quadrata TT* keeps it. Fail: the rows on the game's default face, or a row still naming Ka0s Friz Quadrata TT. Result: not run
- **SKIN-44. The dark gold title band, and no line under the console title (R4-RV2; LibKa0s R4-L2, R4-SEP; darker since R5-RV, LibKa0s R5-L1).** On Ka0s Default with Header → Title bar → **Use the skin's background** ticked, `/mm test` → the meter window's title strip is the dark olive-gold gradient, opaque, lighter at the top, darker than round 4, and never near-black (a gradient since R5-MM1, WIN-57). Open the Export modal and `/mm debug` → each title band is the dark gold gradient, lighter at the top, and the debug console and its copy window draw no line under the title. Pick Obsidian and back → the strip follows each skin. With LibKa0s absent (DEGRADED) the strip draws the stored swatch, the pre-skin look (DEGRADED-11). Fail: a near-black strip under Ka0s Default, a line under the console's title, or a Lua error. Result:
- **SKIN-45. No native icon edge inside the unit icon's outline (R4-ZOOM).** With Bars → Icons → Show icons and **Use the skin's icon border** ticked, `/mm test`, then a real pull with a training dummy → every row's unit icon (a spec icon, and the class icon of a row whose spec is not known yet) fills its 1 px outline with no Blizzard rounded or beveled art edge showing inside it; open a breakdown (click a row) → each spell icon the same. The class icon is the client's round class art, now cropped 0.08 of its cell per side through the library (0.07 until IR-R-MultiMeters retired it for R10; SKIN-60 checks the same crop): report if its round shape still reads as a native edge. Fail: an art edge or a transparent corner between the art and the outline on a spec or spell icon, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-46. The unit icon keeps its black HUD edge (R4-HUD; LibKa0s R4-L4).** On Ka0s Default with Bars → Icons → Show icons and **Use the skin's icon border** ticked, `/mm test` → every row's unit icon wears a black 1 px edge, as before round 4, not the gray #4D4D57 outline the windows' icons (DpsRace's Results, the Skin Tester's samples) draw. Pick Glass, Ember, WoW Midnight and WoW Forever in turn → the edge is each skin's HUD icon border, never its window outline; back to Ka0s Default → black again. Fail: a gray or lighter edge on a row icon under Ka0s Default, an edge that stays gray after a skin flip, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-47. A press outside the open skin list closes it (R5-RV; LibKa0s R5-L4).** `/mm skin` (or Settings → Ka0s Multi Meters → Skin → the picker) and open the skin list, then press the picker window's empty body → the list closes. Open it again and press the game world → it closes. Open it again and press the **Font** dropdown → the list closes and the Font pull-out opens. Open it again and press the eye or the gear → the list closes and that button's own action still runs. A press on a row of the open list still picks that skin. Escape still closes the whole window. No Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-48. The library's own windows wear the band, their header centered on it (R5-RV; LibKa0s R5-L2, R5-L3).** On Ka0s Default, open `/mm debug` (and its copy window), `/mm perf` and its panel, `/mm sim` and the skin picker → each window's title band runs flush inside its edge, darker than round 4, with no strip of body color between the edge and the band, and its title, close button and every other header button sit on the band's vertical center. Pick WoW Midnight (the 2 px edge) and repeat → the same, the band 1 px lower to clear the edge. Fail: a header child sitting high or low on the band, a band missing, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-49. The picker of LibKa0s v1.85.0's round 6 re-cut loads (R6-RV; LibKa0s R6-L1, OptionsSkinPicker minor 11).** With every Ka0s addon updated, `/reload`, then `/mm skin` → the picker opens over the meter windows with its eye and gear in the header, the skin list, Apply, Apply to all and the close control work as before, and the skin list still closes on an outside press (SKIN-47). The eye's own behavior is SKIN-50. Fail: a Lua error, a missing eye, or a close that leaves the window up. Result: owner reported pass (2026-12-25)
- **SKIN-50. The picker's preview is test mode, toggled by the eye, put back at every close (R6-PV; LibKa0s R6-L1).** Out of combat, with no meter window on screen (close them with `/mm toggle`, and on a second run set General → Visibility to *Only in combat* instead) and test mode off, `/mm skin` → test mode turns on: every meter window shows the TEST MODE strip and sample rows, the picker sits above them, and the eye is lit. Press the eye → test mode turns off, the windows go away again and the eye dims; press it again → back on, lit. Its tooltip reads per state (test mode on / off). Close the picker by each route in turn, reopening with `/mm skin` between them (the close mark, Escape, Apply, Apply to all, the gear) → test mode turns off and no meter window stays on screen (the gear's settings panel opens as before). On the *Only in combat* run, after a close, change zone or tick any setting on the General page → the windows stay hidden (the close left no forced show). Now with the windows on screen (`/mm toggle`) and test mode off, `/mm skin` → test mode stays off and the eye is dimmed; press the eye → on; close → off, and the windows stay on screen. With test mode already on (`/mm test`), `/mm skin` → it stays on; press the eye → off; close → back on. With the windows on screen, start a pull at a training dummy and press the eye → *Cannot start test mode during combat* and test mode stays off; close → nothing changes. The General page's Test mode box and the launcher's Test mode entry follow every switch. Fail: test mode left on after a close the picker or eye turned it on, a window left on screen that was closed when the picker opened, a window closed that was on screen, a test mode the player had on left off, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-51. A new profile wears the client's default skin (AD-DS-MM; skinning-§2, LibKa0s Skin `DefaultSkin()`).** On Retail, Settings → Profiles → create a new profile, or Settings → General → **Reset all settings** → the windows and the settings pages draw Ka0s Default, `/mm get skin.skin` prints `ka0s` and the Skin tab marks Ka0s Default. A profile that stored another skin keeps it after `/reload`. Fail: a new profile on another skin, a stored skin rewritten, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-52. The rows' hover and stripe show on Ka0s Default (AD-82-MM; LibKa0s#82 and #84, the row floors).** On Ka0s Default, Frame → Rows → tick **Alternating background** and **Highlight on mouseover**, `/mm test` → every other row wears a white stripe plainly visible against the window (white .08, was .05), and the row under the pointer a white wash (.15, was .10) that stands out from a striped and a plain row alike. Pick Obsidian with no reload → both take the skin's own list stripe and hover, as before. Fail: a stripe that runs into the window, a hover that reads as one more stripe, a gold wash on Ka0s Default, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-53. The segment picker is the skinned menu mid-pull (U-21, the owner's ruling of 2026-11-20, narrowed; LibKa0s v1.108.0 WidgetsDropdown minor 3).** After two or three pulls, start a pull at a training dummy and click a window's segment control mid-pull → the skinned Ka0s menu opens (not the client's plain one), titled `Segment`, the stored fights listed with their durations, a divider, then Current and Overall, the window's own entry ticked, the menu at least the session line's width. A long fight name is cut on its row, not widened past it. Pick a stored fight mid-pull → it pins as out of combat. Out of combat the menu is unchanged (SKIN-35). Fail: the client's menu mid-pull, a Lua error (a secret label measured), an empty or zero-width menu, or a pick that does nothing. Result: pass (owner, 2026-11-24)
- **SKIN-54. Bar color Custom and its background follow the skin (R-2, SD-SK-MM.2 and .4).** On a fresh profile, Bars → Bar → Fill: Bar color mode **Custom color** → every bar takes the skin's bar fill (Ka0s Default's gold accent; pick Obsidian, then Glass, with no reload → each skin's own fill); **Use the skin's color** sits beside the swatch, ticked. Untick it → the swatch's blue comes back, and a color picked there draws. Under Background, set the mode to **Custom color** → the tint behind each bar takes the skin's bar background color at the Bar background opacity (15%; drag the slider → the opacity moves, a skin switch does not move it); untick its **Use the skin's color** → the swatch's black. Fail: a Custom fill or background that keeps the swatch with the companion ticked, a skin's opacity over the slider's, a grayed swatch, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-55. A row with no class is filled from the skin (SD-SK-MM.3).** With Bar color mode **Class color** (the default), pull a dummy or join a follower dungeon so a pet, an NPC or an enemy appears in the grid → its bar under Ka0s Default is the same slate gray as before; pick Obsidian with no reload → it takes Obsidian's bar fill, while every player row keeps its class color. Fail: a classless bar that never changes with the skin, a class color moved by a skin, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-56. The tooltip's spell bars and lines for a row with no class follow the skin (SD-SK-MM.5, .6).** Hover a classless row (an NPC, an enemy, a pet) on Ka0s Default → its spell bars draw Ka0s Default's bar fill (no longer the flat gray), its name line is white as before; pick Obsidian → the bars take Obsidian's fill and the name line Obsidian's tooltip value color. A player's row still draws its class color. Tooltip → Bar → Fill: untick **Use the skin's color** → the swatch's gray comes back for the classless row and under Custom. On the name tooltip of a row (Show all statistics on name hover), a statistic with no color of its own reads in the tooltip's value color, or the hint gray when it is not a column. Fail: a classless bar or name line that ignores the skin, a class color overridden, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-57. An old profile keeps a picked Custom color (the v27 step; R-2).** Before updating, on a profile with Bar color mode Custom and a color you picked (not the shipped blue), note it; update and `/reload` → the bars still draw your color and that Fill's **Use the skin's color** is unticked; a second profile whose swatches were never touched shows the companions ticked and the skin's colors under Custom. Tick and untick on either, `/reload` → the choice is kept (the step runs once). Fail: a picked color replaced by the skin's, a companion that turns itself back on after a reload, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-58. A menu's selected row reads apart in every skin (FB2-MM-01; LibKa0s WidgetsDropdown minor 4, decision D3).** Under Ka0s Default, click a meter window's segment control → the entry the window shows (Current, Overall or a pinned fight) is ticked and its text is gold, plainly apart from the white rows around it. Open the Export modal and its Metric and Channel dropdowns → the stored entry reads the same gold. Pick Azeroth, then Obsidian, then Glass, then WoW Forever, each with no reload → the selected row in each of the three is Ka0s Default's gold in every skin, never the skin's accent, still plainly apart from a plain row. On WoW Forever the same holds under the default WoW Forever skin: the selected row is gold, not its tan accent. Hovering a row never makes the selected one read like the rest. Fail: a selected row whose text matches the plain rows', a skin's accent (WoW Forever's tan included) on a selected row, or a Lua error. (Amended by FB2-MM-02, 2026-11-24, the owner's ruling on round 2, LibKa0s v1.113.0 re-cut: a selected row is gold in every skin, where round 2 kept a skin's accent and only Azeroth went gold.) Result: owner reported pass (2026-12-25)
- **SKIN-59. The pickers' faces load in the idle slot; the first-run picker waits a frame after combat
  (PL-R-MultiMeters, performance-§13).** `/reload` and wait ten seconds out of combat, then open Settings
  → General's font picker and the Skin tab's picker → each opens without a hitch and every face draws.
  On a profile that never closed the first-run picker, `/reload` at a target dummy and stay in combat
  past two seconds → the picker shows just after combat ends, once. Fail: a hitch on the pickers' first
  open, a face drawn in the default font, the picker showing in combat or twice, or a Lua error. Result: owner reported pass (2026-12-25)
- **SKIN-60. Unit icons cropped 0.08 through the library (skinning-§11, IR-R-MultiMeters).** With Bars →
  Icons → Show icons on, `/mm test` → every row's spec icon, a class icon on a row with no spec (an NPC
  or pet), and a breakdown row's spell icon (click a row) show no rough Blizzard edge inside the
  outline, a touch tighter than before (0.08 a side), the class icon cut from its own cell of the class
  sheet and never showing a neighbor. Fail: a visible native edge, a neighboring class showing, or a
  Lua error. Result: owner reported pass (2026-12-25)

## Non-English client

- **LOC-1. The CSV header does not translate.** On a non-English client (German, for example), export
  a CSV and compare its header line with this one → byte-identical:
  `session,duration,name,class,spec,role,damage_done,damage_done_ps,damage_done_pct,healing_done,healing_done_ps,healing_done_pct,absorbs,absorbs_pct,interrupts,interrupts_pct,dispels,dispels_pct,damage_taken,damage_taken_pct,avoidable_damage_taken,avoidable_damage_taken_pct,deaths,deaths_pct`
  (snake_case from the stat keys, never localized, so a file opens with the same formulas anywhere).
  Result: pass (owner-marked 2026-10-10)

## Pending sign-off

On 2026-10-10 the owner marked every check in this file as passed, recorded on its
`Result:` line as `pass (owner-marked 2026-10-10)`; a check that already carried a dated owner pass
keeps it. A check added or rewritten after that date is listed here until its `Result:` line records
a pass. On 2026-10-24 the owner reported that every check of the keybindings, settings-layout and
frame-layering run passed (INSTALL-3, INSTALL-9, INSTALL-12 to INSTALL-14, WIN-52 to WIN-54,
PANEL-49 to PANEL-57, GRID-34 and SLASH-30 to SLASH-32), recorded on each `Result:` line as
`pass (owner-marked 2026-10-24)`.

On 2026-10-30 the owner reported that every check of the skinning rollout (Ka0sAddonsCommonTasks
`docs/2026-10-29-SKINNING_ROLLOUT/`, MM-RV to MM-05 and MM-A1) and the skin library follow-ups
(`docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, MM-RV to MM-02, LibKa0s v1.81.0) passed: INSTALL-3,
INSTALL-12 to INSTALL-16, PANEL-13, PANEL-22, PANEL-23, PANEL-53 to PANEL-57, WIN-7, WIN-18 to WIN-20,
WIN-22, WIN-49, TIP-25, TIP-27, TIP-28, COMBAT-30, DEGRADED-11 and SKIN-1 to SKIN-24, each recorded on
its `Result:` line as `pass (owner-marked 2026-10-30)`.

On 2026-10-31 the owner reported that every check of the skin fonts run (Ka0sAddonsCommonTasks
`docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, MM-01, LibKa0s v1.82.0) and the font pickers and skin faces
run (`docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`, MM-F01, LibKa0s v1.83.0) passed: new INSTALL-17,
SLASH-33 and SKIN-25 to SKIN-27, and re-opened INSTALL-3, INSTALL-12 to INSTALL-16, WIN-49, DEGRADED-11,
SKIN-1 to SKIN-4, SKIN-7, SKIN-8 and SKIN-24, each recorded on its `Result:` line as
`Owner reported pass, 2026-10-31`.

Pending from the findings remediation (`docs/2026-10-31-FINDINGS_REMEDIATION/`): new INSTALL-18,
WIN-55 and DIAG-43, each with an empty `Result:`.

Owed: SKIN-28 to SKIN-42 (FS-MM-FLIP, FS-MM-FIX, FS-MM-GATE, 2026-11-01), and re-opened WIN-1, WIN-49, PANEL-54, GRID-25, DEGRADED-11, SKIN-2, SKIN-4, SKIN-5 and SKIN-11, whose expected results moved.

Owed: SKIN-43 (R3-FRIZ, 2026-11-02, the owner's third smoke round); the HUD faces row now names Ka0s Ubuntu for WoW Default and is still not run.

On 2026-11-02 the owner reported that every check on the smoke lists of the full skinning run and its smoke feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/` and `docs/2026-11-01-SMOKE_FEEDBACK/`) passed, apart from DpsRace's clock font, the skinned look of the AceGUI Dropdown and the Ka0sMedia_Font and Ka0sMedia_Statusbar pickers, FadeNineSlice and IconBorder (`docs/2026-11-02-SMOKE_ROUND3/`, R3-SMOKE). Passed, recorded on each `Result:` line as `Passed (owner, 2026-11-02)`: DEGRADED-11, GRID-25, PANEL-54, SKIN-2, SKIN-5, SKIN-11, SKIN-28, SKIN-29, SKIN-30, SKIN-31, SKIN-32, SKIN-33, SKIN-35, SKIN-36, SKIN-37, SKIN-38, SKIN-39, SKIN-40, SKIN-41, SKIN-42, WIN-1 and WIN-49. Failed, re-opened as R3-L3 (IconBorder's 1 px outline and zoom) and recorded as `Failed (owner, 2026-11-02): re-opened as R3-L3`: SKIN-34. Still owed: SKIN-4, whose expected result the third smoke round itself changed after the owner's run.

Owed: PANEL-59 (R4-RV), SKIN-44 (R4-RV2), WIN-56 (R4-SEP), SKIN-45 (R4-ZOOM) and SKIN-46 (R4-HUD), the owner's fourth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/`), each with an empty `Result:`.

Owed: SKIN-44 (re-opened, darker since R5-RV and a gradient since R5-MM1), SKIN-47 and SKIN-48 (R5-RV), WIN-57 (R5-MM1, R5-WIN), EXPORT-56 (R5-WIN), TIP-37 (R5-ICON), the owner's fifth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`), each with an empty `Result:`.

Owed: SKIN-49 (R6-RV), SKIN-50 (R6-PV), SIM-15 (R6-SIM) and WIN-58 (R6-MM2), the owner's sixth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`), each with an empty `Result:`. SKIN-18 keeps its 2026-10-30 pass for what it checked then; its R6-PV amendment is checked by SKIN-50.

Owed: SKIN-51 (AD-DS-MM), WIN-59 (AD-88-MM) and WIN-40 (re-opened by the AD-88-MM review), the LibKa0s v1.105.0 adoption wave A (Ka0sAddonsCommonTasks `docs/2026-11-17-LIBKA0S_V1_105_ADOPTION/`), each with an empty `Result:`.

Owed: TIP-23 (rewritten), TIP-29 and PANEL-41 (re-opened, their expected results moved), TIP-38 to TIP-41 (AD-92-MM, LibKa0s#92, tooltip placement), the LibKa0s v1.105.0 adoption wave C (Ka0sAddonsCommonTasks `docs/2026-11-17-LIBKA0S_V1_105_ADOPTION/`), each with an empty `Result:`.

Owed: DIAG-44 to DIAG-46 and DEGRADED-12 (AD-79-MM, LibKa0s#79, the report verbs on `D:Report`), and SLASH-11 (re-opened, its listing now in the console), the LibKa0s v1.105.0 adoption wave D (Ka0sAddonsCommonTasks `docs/2026-11-17-LIBKA0S_V1_105_ADOPTION/`), each with an empty `Result:`.

Owed: STATE-9 (re-opened by AD-87-MM, test mode's people are the shared sample characters), the LibKa0s v1.105.0 adoption wave D, with an empty `Result:`.

Owed: SKIN-52 (AD-82-MM, the rows' hover wash and stripe raised to LibKa0s#82 and #84's row floors), the LibKa0s v1.105.0 adoption wave D, with an empty `Result:`.

Owed: SKIN-53 to SKIN-57 (SD-SK-MM: the segment picker mid-pull, U-21; the swatches and the classless fill and tooltip lines on the skin, R-2; the v27 step), the LibKa0s #94, #97, #99, #100 run (Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`), each with an empty `Result:`. GRID-25 and SKIN-35 keep their passes for what they checked then; the mid-pull half of each is now SKIN-53.

Amended by the owner on 2026-11-23 (Ka0sAddonsCommonTasks `docs/2026-11-23-R2_RESTORE_AND_PROBE_FIXES/`, R2P-MM): SKIN-54 to SKIN-57 are superseded wherever they
expect a swatch companion on by default. Each starts off and draws the skin's only once ticked.

Owed: INSTALL-19 (MKF-MM-01, Retail only), COMBAT-31 (MKF-MM-02, R3), COMBAT-32 and COMBAT-33
(MKF-MM-03, R4), the MultiMeters and KickCD Forever port (Ka0sAddonsCommonTasks
`docs/2026-11-23-MULTIMETERS_KICKCD_FOREVER_PORT/`), each with an empty `Result:`. COMBAT-13 keeps its
pass for what it checked then; its mid-fight half is now COMBAT-32.

Owed: EXPORT-58 (FB-MM-01, the Export modal and its copy window are companions and carry the close alone;
LibKa0s v1.112.0), the owner's 2026-11-24 feedback batch (Ka0sAddonsCommonTasks
`docs/2026-11-24-FEEDBACK_BATCH/`), with an empty `Result:`. EXPORT-57, still unsigned, is
superseded by EXPORT-58.

Owed: STATE-12, SIM-17, SIM-18 and SKIN-58 (FB2-MM-01: test mode's and the simulator's people from the
library's sample crowd, LibKa0s#104; every sim start opening the step panel; a menu's selected row
apart; LibKa0s v1.113.0), round 2 of the owner's 2026-11-24 feedback batch (Ka0sAddonsCommonTasks
`docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md`), each with an empty `Result:`. STATE-9, still
unsigned, is superseded by STATE-12 for its last five names.

Passed: SKIN-53 (the skin-defaults run, Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`),
INSTALL-19, COMBAT-31, COMBAT-32 and COMBAT-33 (the MultiMeters and KickCD Forever port, Ka0sAddonsCommonTasks
`docs/2026-11-23-MULTIMETERS_KICKCD_FOREVER_PORT/`), reported by the owner on 2026-11-24 from their smoke
sheet (a copy of `Ka0sPendingSmoke-2026-11-23.csv`, the port's rows reported in chat) and recorded on the
owner's word on each `Result:` line as `pass (owner, 2026-11-24)`. R2P-MM-1, the owner's 2026-11-23
amendment, passed the same day and is recorded in `docs/2026-11-23-R2_RESTORE_AND_PROBE_FIXES/`.

Owed: PANEL-60 (RV124A-MM, the Columns glyph tooltip through LibKa0s-Tooltip-1.0 minor 2's
`ShowLines` and `HideFor`; Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`), with an empty
`Result:`.

Owed: PANEL-61 (RV-MultiMeters, the Columns explanatory line and the Statistic colors note at one row gap,
LibKa0s#127; Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`), with an empty `Result:`.

Owed: PANEL-62 (SR, the 2026-12-09 settings rework: the new headings, tab names and unit labels, and
the General Defaults tooltip measured against the press; `docs/settings-rework/2026-12-09/`), with an
empty `Result:`. PANEL-53 to PANEL-57 and PANEL-52 keep their sign-offs for what they checked then.

Owed (TS, the 2026-12-09 test and sim re-look, `docs/test-sim/2026-12-09/`): EXPORT-59, TIP-42 to
TIP-44, SIM-19, SIM-20, GRID-36 to GRID-38 and WIN-61, each with an empty `Result:`; SIM-5 and SIM-8 re-opened by TS-3, their zones and boss now the current
season's (SIM-8 also by TS-16, a mate leaving), with their passes cleared.

Owed: PANEL-63 (LG, the Delete window and Reset all settings confirmations refused at the accept in
combat through LibKa0s v1.130.0's `O.RefuseInCombat`; `docs/revendor/2026-12-09-v1.130.0/`), with an
empty `Result:`.

Owed (RV-MM, the LibKa0s v1.132.0 re-vendor, `docs/revendor/2026-12-13-v1.132.0/`): SIM-21 (the sample
"you", LibKa0s#138), PANEL-64 (the Header rows' title bar tails, LibKa0s#135 MM-RV130-1) and DIAG-48
(the perf capture's client line), each with an empty `Result:`; SIM-18 amended for your own row's name.

Owed (MM-137, the minimize mark and the collapse on LibKa0s' `W.Fold`, LibKa0s#137,
Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`): WIN-62, with an empty `Result:`.

Owed (MM-62, the row animations, issue #62, Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`):
GRID-39 to GRID-44, each with an empty `Result:`.

Owed (MM-61, the Insights window, issue #61, Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`):
INSIGHTS-1 to INSIGHTS-9, each with an empty `Result:`.

Owed (MM-REV, the branch's independent review, Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`):
INSIGHTS-10 (the end-of-pull burst coalesced into one Insights rebuild), with an empty `Result:`.

Owed (RV133-MM, the LibKa0s v1.133.0 re-vendor, `docs/revendor/2026-12-14-v1.133.0/`): DIAG-49 (the
debug console's minimize mark and fold, LibKa0s#139), with an empty `Result:`.

Owed (TB-MM, the title bar can no longer be hidden, the owner's ruling D3, Ka0sAddonsCommonTasks
`docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`): WIN-63 and PANEL-65, each with an empty `Result:`;
PANEL-64 withdrawn, WIN-41, SIM-10, PANEL-54 and the Header line of the settings tree check annotated.

Owed (the 2026-12-14 test and sim re-look, `docs/test-sim/2026-12-14/`, TS-19 to TS-26): INSIGHTS-11,
INSIGHTS-12, SIM-22, SIM-23, SIM-24 and SIM-25, each with an empty `Result:`; SIM-10 re-opened (its minimized clause is new);
GRID-39, GRID-41 and GRID-43 (still unsigned) now name `/mm sim start ranks`, and GRID-42 (unsigned) checks
the three row tooltips name it.

Owed (FF-1 and FF-2, the LibKa0s v1.134.0 re-vendor and the window fade, LibKa0s#98, Ka0sAddonsCommonTasks
`docs/2026-12-15-FADE_AND_FOLDED_MARKER/`): PANEL-66, WIN-64, INSIGHTS-13, EXPORT-60 and DIAG-50, each with an
empty `Result:`; PANEL-62's quoted Defaults tooltip amended.

Owed (FF-3, the folded mode marker on the library's fold, plan call C6): WIN-65, with an empty `Result:`;
WIN-48, WIN-62, SIM-23 and SKIN-2 amended for the amber word.

Owed (R8B-RV1 and R8B-GRIP, the LibKa0s v1.135.0 re-vendor and the lock-aware resize grip, Ka0sAddonsCommonTasks
`docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`): WIN-66, with an empty `Result:`.

Owed (TS-28, the 2026-12-16 test and sim re-look, `docs/test-sim/2026-12-16/`): WIN-67, with an empty
`Result:`.

Owed (TS-27, the 2026-12-16 test and sim re-look, `docs/test-sim/2026-12-16/`): SIM-26, with an empty
`Result:`; SIM-16 re-opened (its mid-run close is `/mm sim panel` now) and SIM-17 (unsigned) reworded the
same way.

Owed (WT-MM, the window titles ruling, Ka0sAddonsCommonTasks `docs/2026-12-18-WINDOW_TITLES/`): DIAG-51,
with an empty `Result:`.

Owed (PL-R-MultiMeters, the perf and window-open run, Ka0sAddonsCommonTasks
`docs/2026-12-19-PERF_LOADS_WINDOWS/`): INSIGHTS-14, INSIGHTS-15, WIN-68, EXPORT-61, DIAG-52, DIAG-53 and
SKIN-59, each with an empty `Result:`.

Owed (IR-R-MultiMeters, the LibKa0s v1.138.0 run, Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`):
PANEL-67, PANEL-68, WIN-69, TIP-45, EXPORT-62, EXPORT-63, INSIGHTS-16, DIAG-54 and SKIN-60, each with an
empty `Result:`.

Owed (FU-MM-EXPORT, the export modal moved onto LibKa0s-Export-1.0's window, LibKa0s#163, the IR
follow-ups run, Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`): EXPORT-3, EXPORT-4, EXPORT-15 to
EXPORT-21, EXPORT-38 to EXPORT-47, EXPORT-49 and EXPORT-63 re-opened and reworded, and EXPORT-64 and
EXPORT-65 new, each with an empty `Result:`.

Owed (the LibKa0s v1.143.0 re-vendor, 2026-12-27): INSIGHTS-17, with an empty `Result:`.

Owed (the LibKa0s v1.145.0 re-vendor, 2026-12-27): INSIGHTS-18, with an empty `Result:`.

Owed (RV-MM, the LibKa0s v1.148.0 re-vendor, Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`): PANEL-69 and
PANEL-70, each with an empty `Result:`.

Owed (MM-171, sample exports marked, Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`): EXPORT-66 and EXPORT-67,
each with an empty `Result:`.

Owed (R2-MM, the LibKa0s v1.149.0 re-vendor, Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`): PANEL-71,
with an empty `Result:`.

Owed (TS-32 and TS-33, the 2026-12-30 test and sim re-look, `docs/test-sim/2026-12-30/`): SIM-27 and SIM-28,
each with an empty `Result:`.

Owed (TS-35, the 2026-12-31 test and sim re-look, `docs/test-sim/2026-12-31/`): SIM-29, with an empty `Result:`;
TIP-47, not run yet, now uses the raid night.

Owed (the fixes from the 2026-12-31 standards audit, `docs/audits/2026-12-31/`): STATE-13 and
INSIGHTS-19, each with an empty `Result:`; STATE-5 amended for the new line and INSIGHTS-1 for the gear.

Owed (MM-A-50, the second 2026-12-31 standards audit, `docs/audits/2026-12-31-2/`): STATE-14, with an
empty `Result:`.

Owed (MM-A-53, the third 2026-12-31 standards audit, `docs/audits/2026-12-31-3/`): STATE-15, with an
empty `Result:`.

Owed (MM-A-52, the same audit: the addon's name in two windows' titles): INSIGHTS-1, INSIGHTS-16, EXPORT-2,
EXPORT-22 and EXPORT-63 re-opened, the earlier passes dropped because the titles changed, each with an
empty `Result:`.

Owed (TS-37, the 2027-01-01 test and sim re-look, `docs/test-sim/2027-01-01/`): INSIGHTS-11 re-opened for the
same new title, with an empty `Result:`.

Owed (the 2026-12-30 settings review, `docs/settings/2026-12-30/`): PANEL-73 to PANEL-91, TIP-46, TIP-47 and
INSIGHTS-20, each with an empty `Result:`. PANEL-54 is superseded in part, as its own note says.

Owed (the 2026-12-30 debug coverage check, `docs/debug-coverage/2026-12-30/`): DIAG-55 to
DIAG-57, each with an empty `Result:`.

Owed (the 2026-12-31 debug coverage check, `docs/debug-coverage/2026-12-31/`): DIAG-58, with an empty `Result:`.

Owed (the second 2026-12-31 debug coverage check, `docs/debug-coverage/2026-12-31-2/`): DIAG-59, with an empty
`Result:`.
