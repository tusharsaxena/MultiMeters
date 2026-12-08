# Smoke tests — Ka0s Multi Meters review of 2026-12-08

In-client checks to run after the changes in `02_PROPOSED_CHANGES.md` land. Everything headless (lint, the suite, `tests/perf.lua`, complexity) was measured in `01_FINDINGS.md` and is not repeated here as a manual step.

## Pre-flight

1. Headless, once, from the repo root:
   - `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` → `0 warnings / 0 errors`
   - `lua tests/run.lua` → `0 failed`, and the total equals `docs/test-cases.md`'s `**Total**` and the README `Tests-` badge
   - `ka0s-bounded lua5.1 tests/perf.lua` → exit 0, and `refresh20x7` bytes/iter **not above 297216.1** (C-02 must not add allocation to the refresh path)
   - `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` → `0 warnings`
2. Client: Retail, `## Interface: 120105`. MultiMeters is Retail-only (TOC gating lines), so there is no Forever pass.
3. `/console scriptErrors 1`. Optional `/etrace` for the event checks.
4. A character with a pet class (hunter or warlock) for the tooltip and bar checks. A target dummy.

## Per-change tests

### C-01 — `Disabled 6` asserts each fire reached a handler

- **Change covered:** C-01 (F-001). Test-only change.
- **Setup:** none in client. This change is fully verified headless.
- **Steps:** 1. Run `lua tests/run.lua`. 2. In a scratch copy, plant a survivor (an `OnCombatChanged` that writes `NS.db.profile.frame = 1` while disabled), then run again.
- **Expected:** step 1 shows `PASS  Disabled 6: …`. Step 2 shows that case **FAIL** with a write named.
- **Pass / Fail:** Pass if both hold.

### C-02 — Six peels under CCN 15

- **Change covered:** C-02 (F-002). Pure moves on the tooltip placement, tooltip line style, bar color, minimize and header controls.
- **Setup:** one meter window with Damage, Healing and Deaths columns. Tooltip side set to each of its two choices in turn (Windows → Tooltip).
- **Steps:**
  1. Hover a player row out of combat with the window at the screen's left edge, then at the right edge. Repeat with the tooltip side at its other choice.
  2. Hover a row mid-pull at a target dummy. This is the path where the tooltip's own size can read secret and the blind placement runs.
  3. Bars → color mode: cycle **class**, **role**, **stat**, **custom** (with and without *Use skin color* ticked). Watch the bar fill each time.
  4. Click the title bar's minimize control, then expand. Do it once with the header shown and once with it hidden.
  5. Toggle each header control on and off in the Header page and watch the strip close the gap.
- **Expected:** 1. The tooltip opens beside the window on the preferred side, or on the other side when the preferred one lacks room, never over the rows, with no Lua error. 2. The same, mid-pull. 3. Each mode paints as before the change: class color, role color, per-stat palette, the swatch or the skin fill. An unknown class falls back to the skin's neutral. 4. The collapsed window is exactly the title band plus its edges, and expanding restores the size the player chose (`/reload` and confirm it held). 5. The controls pack right with no hole.
- **Pass / Fail:** Pass if every step matches with no error popup.

### C-03 — Re-derived restricted ceiling

- **Change covered:** C-03 (F-003). Offline runner and doc only.
- **Setup / Steps:** none in client. Pre-flight's `tests/perf.lua` run covers it.
- **Expected:** exit 0, with the new `RESTRICTED_BYTES_CEILING` within 3.5% of the run's `refresh20x7Restricted`.
- **Pass / Fail:** Pass on exit 0 with that headroom.

### C-04 — One brand constant

- **Change covered:** C-04 (F-004).
- **Setup:** a broker display (e.g. Titan Panel) if available, the minimap button shown.
- **Steps:** 1. Options → Keybindings: find the section. 2. Hover the minimap button. 3. Right-click it. 4. `/mm debug` (opens the console). 5. Settings → AddOns: find the addon's tree. 6. `/mm perf help`.
- **Expected:** every surface reads exactly `Ka0s Multi Meters`: the Keybindings section title, the tooltip's first line, the menu title, the console title, the settings parent, the perf title, and the broker row.
- **Pass / Fail:** Pass if all seven agree.

### C-05 — Routed slash verb descriptions

- **Change covered:** C-05 (F-005).
- **Steps:** `/mm help`.
- **Expected:** the same 22 lines as before, word for word, in enUS.
- **Pass / Fail:** Pass if the help index is unchanged.

### C-06 — Comment corrections

- **Change covered:** C-06 (F-006). Comments only. No in-client check. Pre-flight's suite run covers it.

## Regression suite

1. `/reload` cleanly. No error popup.
2. Fresh SavedVariables (move `WTF/Account/<acct>/SavedVariables/MultiMeters.lua` aside): login, and the default window and settings populate. The first-run skin picker appears about 2 s in.
3. Login → enter world → zone. No errors. Windows obey Visibility rules (solo, instance type).
4. Combat enter and leave at a dummy. The grid keeps drawing mid-pull, the header note reads `restricted — N of M blank till combat ends`, and cells fill once combat ends.
5. `/mm disable`. Enter combat, mount and dismount, zone. Nothing shows, nothing prints. `/mm config` and the bare `/mm` still answer. `/mm enable` restores the windows from current settings.
6. Profile switch (`/mm profile <name>`) out of combat. Windows rebuild for that profile.
7. Open the settings panel and toggle at least one option on each page.
8. `/mm sim` (out of group and instance): the step panel appears, the window plays the scripted fight, and `/mm sim stop` restores the live meter.

## Taint / localization / performance spot-checks

- **Taint:** no taint findings this cycle. Regression item 4 and C-02 step 2 cover the secret paths touched.
- **Localization:** C-05 changes enUS routing only. No non-enUS locale ships, so no locale switch is needed.
- **Performance:** C-02 must not raise the refresh path's allocation, and the offline pre-flight check covers that. No in-client `/mm perf` capture is required for these changes. If one is taken, record it with `/dev-copilot:wow-perf-analysis` and read the bucket figures, not the frame-time delta.

## Cross-addon (in-client half)

With several roster addons loaded together: type each one's slash root and confirm it reaches its own addon (MultiMeters: `/mm`, `/multimeters`). Then open Settings → AddOns and confirm each addon appears exactly once, and each multi-page addon's pages appear once each. Source-level token distinctness (40 roots, no collision; 01) is not the same claim as the client's dispatch table.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-01 | | | |
| C-02 | | | |
| C-03 | | | |
| C-04 | | | |
| C-05 | | | |
| C-06 | | | |
| Regression | | | |
| Cross-addon | | | |
