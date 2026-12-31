# Debug coverage 2026-12-31, second run: fix list

1 finding, missing. It does not block a release. It applies to Retail, and the newest audit does not list it. The two
findings of the first bundle of 2026-12-31 are gone: both were built.

## DC-1: Copy is pressed on the Windows page with no source window picked

- **Id:** `DEBUG:missing:settings/Windows.lua:doCopy`
- **Kind:** missing. **Blocks a release:** no
- **Where:** `settings/Windows.lua:366`
- **Rule:** debug-logging-§8, Refusals
- **Before:** Nothing. Measured: with two windows and no *Source window* picked, *Copy* wrote no chat line and no log line.
  The picker starts empty, so this is what a player gets by pressing the button first.
- **After:** `Pick a source window first.` in chat, and `[Cfg] refused: Pick a source window first.` in the log. The chat line is
  new behavior and a new text, so it needs the owner's word like any other.
- **How often:** Once per such press; 0 in a normal session
- **Test:** `tests/test_trace_coverage.lua`: one chat line and one log line per press, no log line with logging off
- **Recommendation:** Build. A button that does nothing looks broken. It can also wait for a later release.

## For LibKa0s

Nothing new. The simulator's `size nil` wording was answered on 2026-12-31 and is marked done.

## Side findings

- `core/Diagnostics_DeathRecap.lua` still ends its probe by pointing at issue #1, which is closed. Issue #57 is open for it.
- The Sim mode checkbox on the General page shares the menu entry's function, so its refusal carries the `[Launcher]` tag.
  `docs/debug.md` says so.
