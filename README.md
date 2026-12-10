# Multi Meters (Retail)

![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.5-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1690082)
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-2753%2F2753_passing-green)

Most damage meter addons show you one statistic at a time. Multi Meters puts all of them in one grid: who kicked, who dispelled, who stood in the fire, who died. Every player gets a row and every statistic gets a column.

The numbers are Blizzard's. Multi Meters asks the built-in meter for them and arranges them. It never touches the combat log, so it adds no work on top of what the game is already doing.

Retail only. On WoW Forever the built-in meter hides each player's specialization as well as their name during a fight, so a mid-fight number cannot be tied to the right player, and Multi Meters is not shipped there.

## Screenshots

**_Main window_**

![Main window](https://media.forgecdn.net/attachments/1937/48/multimeters-screenshot-01-png.png)

**_Summary tooltip_**

![Summary tooltip](https://media.forgecdn.net/attachments/1937/49/multimeters-screenshot-02-png.png)

**_Spell breakdown tooltip (in the main window)_**

![Spell breakdown tooltip (in the main window)](https://media.forgecdn.net/attachments/1937/50/multimeters-screenshot-03-png.png)

**_Spell breakdown_**

![Spell breakdown](https://media.forgecdn.net/attachments/1937/51/multimeters-screenshot-04-png.png)

**_Death recap_**

![Death recap](https://media.forgecdn.net/attachments/1937/52/multimeters-screenshot-05-png.png)

## Usage

The first time you run it after installing, you get a default window, already unlocked. Drag it by the title bar and pull the bottom-right corner to size it. Placing an empty meter between pulls is a pain, so `/mm test`, or **Test mode** on General → Master controls, fills every window with a sample group while you work. A yellow strip under each title bar says the numbers are not yours, and a minimized window, which hides the strip, says TEST MODE in its title instead. The sample group is built to show off your settings: your own row comes last, so you can see it pinned when the window holds fewer rows, a Hunter has a pet for Merge pets to fold in, and one player is from another realm. Print to Chat only prints to you while test mode is on, and the segment control offers just Current and Overall. Test mode switches itself off the moment you pull, and `/mm lock` freezes everything once you're happy with the layout.

Setting a window up comes down to four things, mostly on the Windows page, where the Active window dropdown at the top picks the window you're working on and the list down the left side takes you through the rest.

- Pick your columns. The Column list tab, under the Columns entry, shows every statistic the game offers, and the ticked ones are the columns this window shows. A new window starts with Damage, Healing, Interrupts, Dispels, Avoidable Damage and Deaths. Click a block to show or hide it and drag it by its handle to reorder. Columns only change out of combat.
- Decide when it shows. On Visibility you tell the window which content it belongs in (dungeons and raids and nothing else, say) and which situations it should get out of the way for. There are ten hide rules: solo, mounted, dead, on a flight path, and six more. Set it once and you can stop thinking about it.
- Choose your header controls. The title bar has room for seven, reading left to right export, reset, segment, lock, minimize, settings and close, and the Header entry's Controls tab picks which ones this window draws. The segment control is the three horizontal lines, and it's the one people miss. It picks which fight the window shows, and your pick sticks through a reload.
- Dig into the numbers. Hover a cell to see the spells behind it, or hover a name to see everything tracked for that player. Click either one to drill in. Clicking a Deaths cell opens the recap instead, which is usually the more interesting trip. The tooltip opens beside the window, on the right if there's room and on the left if not, so it never covers the rows you're comparing. Tooltip → General → Tooltip side can try the left first. On Tooltip → Contents, **Show targets** adds the enemies each player hit, and **Death timestamps** picks whether each death shows the time of day it happened or how long ago.

For a second window, click **New window** beside the window picker at the top of the Windows page, or run `/mm window new`, then use Copy settings from instead of building it twice. `/mm toggle` shows or hides every window, or one by name. The minimap button opens the settings on a left-click. A right-click gives you five switches (Enabled, Locked, Test mode, Sim mode and Show window), plus Open settings and Open skin selector. A key can show and hide the windows too: *Toggle meter windows*, under Options → Keybindings → Ka0s Multi Meters, or on General → Keybindings in this addon's settings. Both places set the same key, and no key is set for you.

To watch the meter work without a group, type `/mm sim` or tick **Sim mode** next to Test mode. That opens the simulator's step panel, where you pick a scenario and play it. It only starts when you're solo and outside an instance. There are five scenarios: a dungeon pull and boss, a 20-player raid boss, a wipe and reset, a zone change between fights with one of the group leaving on the way, and a walk through every place a window can be told to show or hide in (the open world, a dungeon, a raid, an arena, a battleground, a delve and a scenario). Every window shows a SIM strip while it plays. You can pause it and step through it one step at a time, and **Simulation step delay** on General → Behavior sets the pace. The group, the fights and the numbers are made up. Nothing is saved, nothing is sent to chat, and your real segments come back when it stops.

Multi Meters wears one of the nine Ka0s skins, and a small picker asks you to choose one the first time you log in on a profile. `/mm skin` opens that picker again whenever you want it: hover or select a skin to preview it on the windows, and press Apply to keep it, or close it to put everything back. The eye in the picker's header turns test mode on or off so the preview has rows to paint. The skin also lives on General → Skin, which changes it with no reload and holds the font, the bar texture, where text gets an outline (**Font outline**), **Ignore fonts** to keep every font your own, a button to copy your choice to your other Ka0s addons, and EllesmereUI's look if you have it installed. Each window font, bar texture and border follows the skin while its **Use the skin's** box is ticked, and unticking one brings your own pick back.

Everything else is on the addon's page under Settings → AddOns, and `/mm` (or `/multimeters`) on its own opens it. `/mm help` prints the full command list.

## How it works

Blizzard's meter already tracks all of these and exposes them through an in-game API. Multi Meters asks it for the figures and lays them out as a grid, so what you read here is what the built-in meter would have told you. Nothing chews through the combat log a second time. The simulator behind `/mm sim` runs that same engine: it stands in for the game's answers with an invented group and invented numbers, and everything after that is the code a real pull runs.

That design is also where the one odd behavior comes from. In Midnight, addons get combat numbers as secret values: an addon can draw a bar for a number without being able to read it. The tag that says which row a number belongs to is sealed the same way. So Multi Meters builds the grid in two different ways. Out of combat, it matches rows by identity. In combat, the rows come from the game's own live ranking of the sort column, and every other column is matched onto them by class and spec. If two players share both, there's no telling them apart, so their cells stay empty and the header says so in gray.

## FAQ

| Question | Answer |
|----------|--------|
| Do I need Details or Skada? | No. It isn't a plugin for another meter and doesn't read one. The only thing it depends on is Blizzard's meter, which has to be switched on. |
| Does it replace my damage meter? | It can. Add the Damage and Healing columns and the usual numbers sit right next to the ones you'd otherwise switch windows to see. Plenty of people run both anyway. |
| Why is a cell empty mid-fight, and why is the header gray? | For the length of a fight, Midnight hides the tag the game normally gives addons for each row. The rows still follow the live ranking of the column you sort by, and that column is filled for everyone. The other columns can only be matched to a player by class and spec, and that match can be wrong (two of a class, someone who left, a stranger nearby), so only your own row gets them. Everyone else's other cells fill in when the fight ends. The header keeps a running count, in the form `restricted — 17 of 18 blank till combat ends`. |
| Can nothing be done about that? | Not from an addon. Three ways around it were tried and measured, and none work. The game refuses to look a row up by the sealed tag it just handed over, no other field it sends mid-fight separates two players of one spec, and the columns disagree about which of a duplicate pair they're reporting on. A blank cell is the honest result. |
| Can I look back at an earlier fight? | Yes. The three horizontal lines in the header list every fight the game still holds, by name and length, with Current and Overall at the bottom. Your pick sticks across reloads. If the game drops that fight, the window quietly falls back to Current. |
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
| Unreleased | Unreleased | - Skins: nine Ka0s looks for the windows, tooltips, export window and debug console. A picker asks the first time you log in on a profile, and `/mm skin`, the minimap button's Open skin selector or the new Skin tab on the General page change it any time, with no reload<br>- The Skin tab also swaps the font and bar texture, picks where text gets an outline, keeps your own fonts if you'd rather, takes EllesmereUI's look and copies your choice to your other Ka0s addons. Each window font, bar texture and border follows the skin until you untick its **Use the skin's** box<br>- Sim mode: `/mm sim`, the Sim mode box next to Test mode or the minimap menu plays a scripted fight with a made-up group through the meter, solo and outside an instance. Five scenarios, from a dungeon pull to a 20-player raid boss and a walk through every place a window can show or hide in, with a step panel to pause and step through it. Simulation step delay on General → Behavior sets the pace<br>- Test mode marks every window with a yellow strip under the title bar, or TEST MODE in a minimized window's title. The sample group now ends with your own row, so the pin shows, and has a Hunter's pet for Merge pets, a player from another realm, enemies for the Targets section and deaths from a few minutes ago<br>- In test mode, Print to Chat prints to you instead of posting sample numbers to your group, a death row no longer opens Blizzard's recap, and the segment control offers only Current and Overall<br>- A key can show and hide the windows: *Toggle meter windows*, under Options → Keybindings or on General → Keybindings. No key is set for you<br>- Tooltips open beside the window, on the right if there's room and on the left if not, so they never cover the rows. Tooltip anchor is now **Tooltip side** and picks which side to try first<br>- A taller title bar with the title on the left and its controls in one order: export, reset, segment, lock, minimize, settings and close. The line under the title bar and its settings are gone<br>- Mid-fight, only the column you sort by and your own row fill in, because a class-and-spec match can put a number on the wrong player. Everything else fills in when the fight ends, and the hidden numbers follow the window's number format<br>- Settings moved: Death timestamps is under Windows → Tooltip → Contents, Merge pets and Refresh interval sit under a Meter data heading on General → Behavior, the Columns entry's list tab is **Column list** and the Header entry's text tab is **Text**<br>- Settings renamed: Scale and Opacity are **Window scale** and **Window opacity**, Show segment is **Show fight name**, Summarize on the name is **Show all statistics on name hover**, Name the killing blow is **Name the killing spell**, Max name length is **Maximum name length (characters)**, Horizontal and Vertical offset are **X offset (px)** and **Y offset (px)**, and the other sizes end in "(px)"<br>- The minimap button's right-click menu adds Sim mode and Open skin selector<br>- `/mm probe` runs the death recap and identity probes, which `/mm debug recap` and `/mm debug identity` still run too<br>- The Reset all settings and Delete window confirmations can no longer be accepted in combat<br>- Resizing a window no longer draws the grid past its edge<br>- Updated for game patch 12.1.5<br>- No longer loads on WoW Forever, since it's built for Retail only |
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

