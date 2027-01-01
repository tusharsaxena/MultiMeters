# Debug coverage 2027-01-01: fix list

1 finding, missing. It does not block a release. It applies to Retail, and the newest audit does not list it.

## DC-1: test mode ends at a stand-up in a fight, and the log does not say that there was a fight

- **Id:** `DEBUG:missing:modules/WindowManager.lua:EndTestModeIfFighting`
- **Kind:** missing. **Blocks a release:** no. The end itself has its line, `[Test] off`; only the reason is left out.
- **Where:** `modules/WindowManager.lua:823`; the line comes from `core/State.lua:113`
- **Rule:** debug-logging-§8, Diagnosis
- **Before:** `[Lifecycle] stood up: released disabled (holds: none)`, then `[Test] off`. In an ordinary pull the
  `[Event] PLAYER_REGEN_DISABLED` line above `[Test] off` gives the reason. Here the addon was down when that event came.
- **After:** one line before it, `[Test] ending: in combat at stand-up`
- **How often:** once per such stand-up; 0 in a normal session
- **Test:** `tests/test_disabled.lua`, section 13: one line per stand-up in a fight, none without a fight or with logging off
- **Recommendation:** leave it for a later release. Chat names the reason, and the case is rare.

It was not put to the owner as a question: it blocks nothing and a player would not notice it.

## For LibKa0s

Nothing new.

## Side findings

- MM-A-53, a side finding of the last run, is fixed.
- `core/Diagnostics_DeathRecap.lua` still ends its probe by pointing at issue #1, which is closed. Issue #57 is open for it.
- The Sim mode checkbox on the General page shares the menu entry's function, so its refusal carries the `[Launcher]` tag.
  `docs/debug.md` says so.
