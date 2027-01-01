# 04 — Technical design (Ka0s Multi Meters, 2026-12-31, third run)

## MM-A-53 — end test mode at a stand-up in combat

**Today:** a stand-up during a fight brings test mode back with the windows.

**After:** the windows come back on live data, and chat says `Test mode off — combat started` once.

1. `core/LifecycleSetup.lua`, `standUp`: before `WindowManager:Resume`, when the player is in combat, call
   `WindowManager:EndTestModeForCombat()`. It does nothing when test mode is off. Ask through the check that already
   refuses a start (`fighting()` in `modules/WindowManager.lua`), so the two cannot disagree.
2. Do not end test mode at the stand-down: `preview-mode` lists what ends it, and turning the addon off is not there.
3. Tests first, in `tests/test_disabled.lua`: test mode on, down, combat, up, for both holds, each asserting that test
   mode is off and the strip is hidden; and one out of combat asserting that test mode is still on.
4. One line in `docs/disabled-state.md`, and one smoke row with a blank Result.

## MM-A-52 — name the addon in the Insights and Export title bars

**Today:** the title bars read `Insights`, `Export` and `Export — Ctrl+C, then Esc`.

**After:** `Multi Meters · Insights`, `Multi Meters · Export` and `Multi Meters · Export — Ctrl+C, then Esc`.

1. `modules/Insights_View.lua`: the caption becomes `NS.Constants.BRAND_SHORT`, a middle dot with a space either side,
   and `L["Insights"]`.
2. `modules/Export.lua`: the same for `title` in `windowStrings()` and for `copyTitle`. **Leave `VIEW.title` alone:** the
   library keys the remembered dataset by it (`state.lastDataset[tostring(view.title)]`, `ExportWindow.lua:449`).
3. No new locale key: the menu entries and the settings tab keep `L["Insights"]` and `L["Export"]`.
4. Tests: change `tests/test_insights.lua:358` and `tests/test_skin_fix.lua:624`, and add both windows to
   `tests/test_window_titles.lua`, as the rule's *Verification* asks.
5. Smoke: INSIGHTS-1's title words change, so it needs a fresh reading; add a row for the export title. Both blank.

**Risk:** the Insights title is longer. At the window's minimum width it must still not run under the marks, which
INSIGHTS-16 checks.

**Alternative:** keep the short titles, with a register row. The menu that opens each window already names it.

## MM-A-49 — the event count in comments

Change "twenty-one" to "twenty-two" in the five comments, and move the comment numbered 7 down to `standDownVisibility`.

MM-A-06, 42 and 26 need no design.
