# Multi Meters (Retail)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1690082)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-2952%2F2952_passing-green)](docs/automated-tests/RESULTS.md)

![Multi Meters: Every stat for every player, in one grid](https://media.forgecdn.net/attachments/2505/406/multimeters-showcase-webp.webp)

Most damage meter addons show you one statistic at a time. Multi Meters puts all of them in one grid: who kicked, who dispelled, who stood in the fire, who died. Every player gets a row and every statistic gets a column.

The numbers are Blizzard's. Multi Meters asks the built-in meter for them and arranges them. It never touches the combat log, so it adds no work on top of what the game is already doing.

Retail only. On WoW Forever the built-in meter hides each player's specialization as well as their name during a fight, so a mid-fight number cannot be tied to the right player, and Multi Meters is not shipped there.

## Screenshots

**_One grid, every stat_**

![One grid, every stat](https://media.forgecdn.net/attachments/2505/407/multimeters-showcase-01-jpg.jpg)

**_Read the whole group at once_**

![Read the whole group at once](https://media.forgecdn.net/attachments/2505/408/multimeters-showcase-02-jpg.jpg)

**_The spells behind a number_**

![The spells behind a number](https://media.forgecdn.net/attachments/2505/409/multimeters-showcase-03-jpg.jpg)

**_What killed them, and when_**

![What killed them, and when](https://media.forgecdn.net/attachments/2505/410/multimeters-showcase-04-jpg.jpg)

**_Pick your columns_**

![Pick your columns](https://media.forgecdn.net/attachments/2505/411/multimeters-showcase-05-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/412/multimeters-showcase-06-jpg.jpg)

## Usage

### Getting started

A new install gives you one window, already unlocked. Drag it by the title bar and pull the bottom-right corner to size it. An empty meter is hard to place, so `/mm test`, or **Test mode** on General → Master controls, fills every window with a sample group under a yellow strip (a minimized window says TEST MODE in its title instead). The sample puts your own row last, so you can see it pinned in a short window, and gives a Hunter a pet for Merge pets to fold in. While it's on, Print to Chat prints only to you. Test mode switches itself off the moment you pull, and `/mm lock` freezes everything once the layout is right (run it again to unlock). `/mm reset-positions` moves every window back to the center of the screen.

The minimap button opens the settings on a left-click; a right-click gives you Enabled, Locked, Test mode, Sim mode and Show window, plus Open settings and Open skin selector. `/mm toggle` shows or hides every window, or one by name. You can also bind a key to *Toggle meter windows* under Options → Keybindings → Ka0s Multi Meters (or General → Keybindings here); none is set for you. `/mm disable` turns the addon off without unloading it, and `/mm enable` turns it back on.

### Meter windows

Setting a window up comes down to four things, mostly on the Windows page, where the Active window dropdown at the top picks which one you're editing.

- Pick your columns. The Column list tab, under the Columns entry, shows every statistic the game offers, and the ticked ones are the columns this window shows. A new window starts with Damage, Healing, Interrupts, Dispels, Avoidable Damage and Deaths. Click a block to show or hide it, and drag its handle to reorder. Columns only change out of combat. Click a column's header to sort by it, and click again to flip the order.
- Decide when it shows. On Visibility you tell the window which content it belongs in (dungeons and raids only, say) and when to hide: ten rules, such as solo, mounted, dead or on a flight path.
- Choose your header controls. The title bar has room for seven (export, reset, segment, lock, minimize, settings and close), and Header → Controls picks which ones this window draws. The segment control, the three horizontal lines, is the one people miss: it picks which fight the window shows, and the pick sticks through a reload.
- Dig into the numbers. Hover a cell to see the spells behind it, or hover a name to see everything tracked for that player. Click either one to drill in, and right-click to come back. A Deaths cell opens the death recap instead. The tooltip opens beside the window, never over its rows, on the right if there's room; Tooltip → General → Tooltip side can try the left first. On Tooltip → Contents, **Show targets** adds the enemies each player hit, and **Death timestamps** picks whether each death shows the time of day it happened or how long ago.

### Extra windows and profiles

For a second window, click **New window** beside the window picker at the top of the Windows page, or run `/mm window new`, then use Copy settings from instead of building it twice. From chat, `/mm window list` lists your windows, `/mm window copy` copies one window's settings onto another and `/mm window delete` removes one. Profiles live on the settings' Profiles page, and `/mm profile` lists them or switches to one by name.

### Sim mode

To watch the meter work without a group, type `/mm sim` or tick **Sim mode** next to Test mode. That opens the simulator's step panel, where you pick one of eight scenarios: a dungeon pull and boss, a 20-player raid boss, a wipe and reset, a zone change with someone leaving the group, rows changing rank as someone surges, joins and leaves, a tour of every place a window can be told to show or hide in, a delve with a companion, and a raid night with totals in the billions. It only starts when you're solo and outside an instance. Every window shows a SIM strip while it plays; you can pause and step through it, and **Simulation step delay (seconds)** on General → Behavior sets the pace. The group and its numbers are made up, nothing is saved or sent to chat, and your real segments come back when it stops.

### Skins and motion

Multi Meters wears one of nine skins, and a picker asks you to choose one the first time you log in on a profile. `/mm skin` opens that picker again: hover or select a skin to preview it on the windows, press **Apply** to keep it, or close it to put everything back. The eye in its header turns test mode on or off so the preview has rows to paint. General → Skin holds the same choice plus the font, bar texture, **Font outline**, **Ignore fonts** (keep every font your own), a button to copy your skin to your other Ka0s addons, and EllesmereUI's look if you have it. Each window font, bar texture and border follows the skin while its **Use the skin's** box is ticked; untick it to bring your own pick back.

Windows fade in when they open and out when they close: the meters, Insights, the Export window and the debug console. General → Window sets how long each fade takes, from 0 to 1 second, or turns fading off. **Tool window scale** on the same tab resizes the export window, the skin picker, the simulator panel and the debug windows.

Rows slide to their new place when the order changes, and fade in and out as players join and leave the list. Windows → Bars → Bar has a switch for each, next to the one for the bar fill slide, and **Flash changed values** (off to start with) briefly lights a cell whose number changed. That one works out of combat only, because in combat the game hides the numbers from addons.

### Insights and export

To see why a fight went the way it did, open a window's segment control and pick **Insights** at the bottom, or type `/mm insights`. A window opens on that segment with the group's DPS and HPS, the fight's length, interrupts, dispels, deaths and avoidable damage, each player's share of the damage, healing and interrupts, who kicked and dispelled next to where they placed on damage, the avoidable spells that hurt most, and what killed each player. Its own picker switches between fights without moving the meter. The game hides combat numbers from addons until the fight ends, so in combat it just says *Available after combat* and fills in when you drop out. Nothing is saved.

The export control in the header, or `/mm export`, turns a window's segment into a CSV of every statistic for a spreadsheet, or a short ranked list for **Print to Chat**, which sends to your own chat frame only until you pick a channel. It's unavailable in combat, because the game hides the numbers until the fight ends.

Everything else is on the addon's page under Settings → AddOns, which `/mm` (or `/mm config`, or `/multimeters`) opens, and `/mm help` (or `/multimeters help`) prints the full command list.

## How the grid works

Blizzard's meter already tracks all of these and exposes them through an in-game API. Multi Meters asks it for the figures and lays them out as a grid, so what you read here is what the built-in meter would have told you. Nothing chews through the combat log a second time. The simulator behind `/mm sim` runs that same engine: it stands in for the game's answers with an invented group and invented numbers, and everything after that is the code a real pull runs.

That design is also where the one odd behavior comes from. In Midnight, addons get combat numbers as secret values they can draw but not read, and the tag that says which player a number belongs to is sealed the same way. So Multi Meters builds the grid two ways. Out of combat, it matches rows by identity. In combat, the rows come from the game's own live ranking of the sort column. The other columns could only be matched onto them by class and spec, which can pick the wrong player, so they fill in for your own row alone and wait for the end of the fight for everyone else, with a gray note in the header saying so.

## FAQ

| Question | Answer |
|----------|--------|
| Do I need Details or Skada? | No. It isn't a plugin for another meter and doesn't read one. The only thing it depends on is Blizzard's meter, which has to be switched on. |
| Does it replace my damage meter? | It can. Add the Damage and Healing columns and the usual numbers sit right next to the ones you'd otherwise switch windows to see. Plenty of people run both anyway. |
| Why is a cell empty mid-fight, and why is the header gray? | For the length of a fight, Midnight hides the tag that says which player a number belongs to. The rows follow the live ranking of the column you sort by, which is filled for everyone. The other columns can only be matched by class and spec, and that match can be wrong, so only your own row gets them; everyone else's fill in when the fight ends. The header keeps a running count, in the form `restricted — 17 of 18 blank till combat ends`. |
| Can nothing be done about that? | Not from an addon. Three ways around it were tried and measured, and none work. The game refuses to look a row up by the sealed tag it just handed over, no other field it sends mid-fight separates two players of one spec, and the columns disagree about which of a duplicate pair they're reporting on. A blank cell is the honest result. |
| Can I look back at an earlier fight? | Yes. The three horizontal lines in the header list every fight the game still holds, by name and length, with Current and Overall below them. Your pick sticks across reloads. If the game drops that fight, the window quietly falls back to Current. |
| Can I have one window for damage and another for utility? | Yes. Make a second one on the Windows page and give it different columns. Almost every setting is per window. |
| Does it work in raids and PvP? | Yes. Visibility is per window, so you can have one that only appears in dungeons and another that only appears in arenas. |

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| The window says the damage meter is unavailable | Blizzard's meter is off, or it isn't available where you're standing. The window prints whatever reason the game gave. Switch the built-in meter on. |
| The window is empty and says *No combat data yet* | Nothing has happened yet in the session you're looking at, which is normal between pulls. Pick Overall or an older fight from the segment control. There's no setting for this, because the header already has the control. |
| The window only shows placeholder rows | Test mode is on. Turn it off with `/mm test` or the **Test mode** box on General → Master controls. Starting a fight turns it off too. Unlocking has nothing to do with it; the lock only controls dragging. |
| I cannot open the settings while fighting | That's on purpose. Blizzard protects the settings machinery in combat, and the panel would rather refuse than risk your action bars. It opens the second you drop out. |
| A pet has its own row and I wanted it folded into its owner | Pets get separate rows by default because that's exact both in and out of combat. **Merge pets into their owner**, on General → Behavior, folds them in, with one catch, and the catch is exactly why it isn't the default. Merging means adding, and the game won't let an addon add two combat numbers together mid-fight, so a merged pet's damage goes missing until the pull ends. |
| I cannot find the window | `/mm reset-positions`. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. If a tooltip is involved, type `/mm debug tooltip` before you reproduce it. That channel is off by default because a tooltip redraws on every mouse-over, and within seconds its lines bury everything else in the buffer. If you're asked for a probe, `/mm probe` lists them, and each one writes to the same window. |

## Reporting a bug

- Type `/mm debug on` and reproduce the bug.
- Type `/mm diagnostics`.
- If the debug window isn't open, open it with `/mm debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs and feature requests are tracked at [github.com/tusharsaxena/MultiMeters/issues](https://github.com/tusharsaxena/MultiMeters/issues). Please file them there rather than in comments, because that's where the to-do list lives.

## Version History

| Version | Date | Highlights |
|---|---|---|
| 2.3.0 | 2027-01-02 | - Added Show tooltips, which can switch off a window's tooltips, and Maximum deaths, which sets how many deaths the Deaths tooltip lists (0 lists them all)<br>- Added Column spacing for the gap between columns, and Insights window scale and Tool window scale on General > Window<br>- The Insights window has a settings button, and the Insights and Export title bars now say Multi Meters<br>- The export window says when its rows are test mode samples or come from a simulation<br>- Turning the addon off now closes the export and simulator windows, and turning it back on during a fight no longer brings back test mode's made-up players |
| 2.2.0 | 2026-12-26 | - The export window is now the shared Ka0s export window, with Metric, Lines, Channel and the Whisper-to box in that order, and it still remembers your choices<br>- Logging in builds your first meter window at once and the others one per frame, so a login or /reload with several windows no longer stalls<br>- The Insights window opens faster: the cards draw first and the sections a frame later, and the deaths panel reads killing blows only for the ten deaths it shows<br>- The Columns editor marks where the shown columns stop with a thin line in the skin's divider color, and spell, class and spec icons are trimmed like the other Ka0s addons' |
| 2.1.0 | 2026-12-17 | - Added an Insights window, opened from a meter window's segment menu or `/mm insights`. After combat it explains a finished segment: group DPS and HPS, each player's share of every stat, avoidable damage by spell, and every death with its killing blow<br>- Rows now slide to their new rank and fade in and out as players arrive and leave, and a changed cell can pulse. Each has its own switch on Windows > Bars > Bar<br>- Windows fade in and out, set on a new General > Window tab that also covers Insights, the export window and the debug console<br>- The title bar is always shown, and the Show title bar setting is gone. A window you had hidden it on gets it back<br>- Sim mode no longer puts your character's real name on its rows, tooltips and exports |
| 2.0.0 | 2026-12-13 | - Added nine Ka0s skins for the windows, tooltips, export window and debug console. A picker asks on first login, and `/mm skin`, the minimap menu or the new Skin tab change it later with no reload. The Skin tab also sets the font, bar texture and text outline<br>- Added Sim mode: `/mm sim`, the Sim mode box or the minimap menu plays one of five scripted fights through the meter, from a dungeon pull to a 20-player raid boss, with a step panel to pause and step through it<br>- Test mode marks each window with a yellow strip, and its sample group now includes your own row, a Hunter's pet, a cross-realm player, enemies and recent deaths. It no longer posts sample numbers to your group or opens Blizzard's death recap<br>- Tooltips open beside the window instead of over the rows, the title bar is taller with its controls in one order, and a key can show and hide the windows. Several settings moved or were renamed, for example Scale is now Window scale and Show segment is Show fight name<br>- Mid-fight, only the sort column and your own row fill in, and the rest fills in when the fight ends. Updated for patch 12.1.7, and the addon no longer loads on WoW Forever because it's built for Retail only |
| 1.2.0 | 2026-10-09 | - `/mm profile` lists your profiles with the current one marked, and `/mm profile name` switches to one. It refuses a name that doesn't exist and won't switch in combat<br>- With Merge pets on, a pet that out-damages its owner now adds to the owner's total, rate, percent and exports instead of being lost<br>- Training dummies that report a class no longer show up as group members. Delve companions such as Valeera still do<br>- The resize grip is bigger, shows when it's pressed and only answers the left mouse button<br>- Renaming a window to a different case of its own name, say "Raid" to "raid", keeps that name instead of adding " 2" |
| 1.1.0 | 2026-09-27 | - Settings are easier to find your way around: three pages (General, Windows and Profiles), and the Windows page has an Active window picker and a side list with its own Defaults button<br>- New minimap button: left-click opens settings, right-click switches Enabled, Locked, Test mode and Show window, and hovering shows the version and status<br>- Bars slide to their new length instead of snapping on every refresh<br>- Test mode ends when combat starts and won't start mid-fight. A bare `/mm` opens settings, `/mm enable` and `/mm disable` turn the addon on and off, and `/mm resetall` asks first<br>- Fixed "Always show yourself" dropping you off the window when you rank below the visible rows, and `/mm diagnostics` now prints a full report to attach to bug reports<br>- The minimap button's slash-command setting has a new name, so update any macro that uses the old one: `/mm set minimap.hide true` is now `/mm set global.minimap.shown true` (`true` still shows the button) |
| 1.0.1 | 2026-09-11 | - Re-published 1.0.0 unchanged (a rebuild trigger); the TOC still read 1.0.0 |
| 1.0.0 | 2026-09-10 | - First published release — Multi Meters is now on CurseForge<br>- Fixed test mode drawing breakdown bars with no numbers on them<br>- Roster rows now carry spec identity<br>- Updated for game patch 12.1.0 |
| 0.1.0 | 2026-08-09 | - First release. Multi-column single-frame group meter sourced from Blizzard's damage meter: Damage, Healing, Interrupts, Dispels, Avoidable Damage and Deaths; current/overall sessions; multiple independently configured windows with copy-settings-from; tooltips, cell drill-down and death recap; per-window visibility. |

## Credits

The header controls, the column sort arrows, the Export window, the debug console, the simulator's
step panel, the first-run skin picker and the small marks beside skinned controls
draw icons from [Open Iconic](https://github.com/iconic/open-iconic) by Waybury (MIT). Only the icons this addon
draws ship, with their license text beside them. The chat mark on the header comes from [Phosphor Icons](https://github.com/phosphor-icons/core) (MIT) and ships the same way.

