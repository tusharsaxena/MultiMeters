# Debug coverage 2026-12-31, third run: fix list

Nothing to fix. The one finding of the second run, `DEBUG:missing:settings/Windows.lua:doCopy`, is gone: it was built.

## For LibKa0s

Nothing new.

## Side findings

- MM-A-53 of `docs/audits/2026-12-31-3/` is open and is the audit's: turning the addon back on during a fight can bring test
  mode back. It is a behavior bug, not a missing line, and it was not asked again here.
- `core/Diagnostics_DeathRecap.lua` still ends its probe by pointing at issue #1, which is closed. Issue #57 is open for it.
- The Sim mode checkbox on the General page shares the menu entry's function, so its refusal carries the `[Launcher]` tag.
  `docs/debug.md` says so.
