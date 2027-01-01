# MultiMeters: owed before the release, 2027-01-01

## The owner, in game

Smoke rows (B8), each blank:

- [ ] PANEL-71 (docs/smoke-tests.md:778), blank, new since the tag: Tool window scale names this addon's windows
- [ ] PANEL-73 (docs/smoke-tests.md:783), blank, new since the tag: Column spacing
- [ ] PANEL-74 (docs/smoke-tests.md:787), blank, new since the tag: Delete window…
- [ ] PANEL-75 (docs/smoke-tests.md:789), blank, new since the tag: Frame > Size and position, the words
- [ ] PANEL-76 (docs/smoke-tests.md:793), blank, new since the tag: Frame > Background and border, the words
- [ ] PANEL-77 (docs/smoke-tests.md:798), blank, new since the tag: Frame > Rows, the words
- [ ] PANEL-78 (docs/smoke-tests.md:801), blank, new since the tag: Header > Title bar, the words
- [ ] PANEL-79 (docs/smoke-tests.md:805), blank, new since the tag: Header > Text, the words
- [ ] PANEL-80 (docs/smoke-tests.md:808), blank, new since the tag: Header > Controls, the words
- [ ] PANEL-81 (docs/smoke-tests.md:812), blank, new since the tag: Bars > Bar, the words
- [ ] PANEL-82 (docs/smoke-tests.md:817), blank, new since the tag: Bars > Text, the words
- [ ] PANEL-83 (docs/smoke-tests.md:821), blank, new since the tag: Bars > Icons, the words
- [ ] PANEL-84 (docs/smoke-tests.md:824), blank, new since the tag: Tooltip > General, the words
- [ ] PANEL-85 (docs/smoke-tests.md:827), blank, new since the tag: Tooltip > Contents, the words
- [ ] PANEL-86 (docs/smoke-tests.md:830), blank, new since the tag: Tooltip > Bar, the words
- [ ] PANEL-87 (docs/smoke-tests.md:833), blank, new since the tag: Tooltip > Text, the words
- [ ] PANEL-88 (docs/smoke-tests.md:835), blank, new since the tag: Visibility > Rules, the words
- [ ] PANEL-89 (docs/smoke-tests.md:838), blank, new since the tag: Columns > Column header, the words
- [ ] PANEL-90 (docs/smoke-tests.md:841), blank, new since the tag: Master controls, the minimap button
- [ ] PANEL-91 (docs/smoke-tests.md:843), blank, new since the tag: General > Behavior, the words
- [ ] STATE-13 (docs/smoke-tests.md:971), blank, new since the tag: A perf capture refuses every feature command with one line
- [ ] STATE-14 (docs/smoke-tests.md:980), blank, new since the tag: The export and simulator windows close with the addon
- [ ] STATE-15 (docs/smoke-tests.md:988), blank, new since the tag: Turning the addon back on in a fight ends Test mode
- [ ] TIP-46 (docs/smoke-tests.md:1730), blank, new since the tag: Show tooltips
- [ ] TIP-47 (docs/smoke-tests.md:1734), blank, new since the tag: Maximum deaths
- [ ] EXPORT-2 (docs/smoke-tests.md:1745), blank, its opening line changed since the tag: The modal's title bar
- [ ] INSIGHTS-16 (docs/smoke-tests.md:2078), blank, its opening line changed since the tag: The Insights title stays centered and unclipped
- [ ] INSIGHTS-17 (docs/smoke-tests.md:2082), blank, new since the tag: The cards look like the Farm Session boxes
- [ ] INSIGHTS-18 (docs/smoke-tests.md:2087), blank, new since the tag: The bars reach close to their names and numbers
- [ ] INSIGHTS-19 (docs/smoke-tests.md:2092), blank, new since the tag: The settings gear
- [ ] INSIGHTS-20 (docs/smoke-tests.md:2098), blank, new since the tag: Insights window scale
- [ ] DIAG-55 (docs/smoke-tests.md:2488), blank, new since the tag: The log says what opened and why something is empty
- [ ] DIAG-56 (docs/smoke-tests.md:2498), blank, new since the tag: Refusals, a meter reset and the simulator in the log
- [ ] DIAG-57 (docs/smoke-tests.md:2505), blank, new since the tag: A quiet log over a dungeon, and the shorter report
- [ ] DIAG-58 (docs/smoke-tests.md:2512), blank, new since the tag: Refusals in the menu, by the key and on a settings page
- [ ] DIAG-59 (docs/smoke-tests.md:2519), blank, new since the tag: Copy with no source window picked
- [ ] SIM-27 (docs/smoke-tests.md:2733), blank, new since the tag: The delve scenario's companion and guardian
- [ ] SIM-28 (docs/smoke-tests.md:2740), blank, new since the tag: The raid night's billions and hours
- [ ] SIM-29 (docs/smoke-tests.md:2745), blank, new since the tag: The raid night's fifteen deaths

A capture (B11):

- [ ] An in-game capture by performance-§7 in a group fight, recorded with `/dev-copilot:wow-perf-analysis`. Hover cells,
  names and a Deaths cell during it. It covers the tooltip fill (modules/Tooltip.lua:718,
  modules/Tooltip_Builders.lua:517) and the windows' refresh pass (modules/Window_Render.lua:335, modules/Aggregator.lua).
  Or waive B11, with a reason.

## The owner, a decision

- `PERF:ceiling:windowsTab_frame2` **blocks** (tests/perf_budgets.lua:87): May the byte ceiling of the windowsTab_frame2 performance check go up by about 2%? The recorded release run fails on it every time, by 107 bytes, while a trial run passes. Recommendation: Yes. The addon does no more work than the trial shows; only the way the check is started moves the figure. No time budget changes.
- Confirm version 2.3.0 (03_VERSION.md).
- Warnings to read: 17 older smoke rows not cleared (W1), 8 open enhancements (W2), screenshots older than the look (W3),
  one small gap in the log (W7). Lists in 01_CHECKLIST.md.

## A command

- After a yes to the question above: `/dev-copilot:wow-pre-release MultiMeters`, which raises the ceiling
  (`/dev-copilot:wow-apply-fixes`) and runs the battery again (`/dev-copilot:wow-automated-tests release=2.3.0 commit`) for B4.
- For W3, if wanted: `/dev-copilot:wow-screenshot-showcase`. For W7, if wanted: `/dev-copilot:wow-debug-coverage fix`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`
