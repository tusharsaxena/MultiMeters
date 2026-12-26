# MultiMeters: pre-release check, 2026-12-26

- Standard: v2.142.0
- HEAD: ebe7260 on master ("Release 2.2.0", pushed; 0 ahead, 0 behind origin/master)
- Last tag: 2.1.0-release (2026-12-17), 65 commits since (52 without merges)
- Run as: `/dev-copilot:wow-pre-release-check MultiMeters interface=120107 commit` (releasing-§4 step 7, the re-run
  after the 2.2.0 re-version, its push and the CurseForge apply), `interface=120107` (owner-confirmed)

Verdict: ready

Proposed version: 2.2.0 (minor; the owner ruled 2.2.0 for every addon, and the bump wrote it, TOC 2.1.1 -> 2.2.0
in ebe7260; see 03_VERSION.md). The owner confirms it.

Next: the tag `2.2.0-release` on the default branch's head, on the owner's ask (releasing-§4 step 8), then
pushing it (step 9).

Blockers: 13 passed / 0 blocking / 0 owed / 3 n/a (B7, B10, B11 owner-waived) / 0 not evaluated. Warnings
raised: 3 (W1, W2, W3).

This run rewrites the day's record for the current HEAD. The earlier version of this folder (b263c9d, 6bdc384)
recorded the 2.1.1 release at 7732df3; since then the owner ruled every addon to 2.2.0, ebe7260 re-versioned it
with the release bundle docs/automated-tests/20261226-134104/, it was pushed, and the lead synced the CurseForge
page again (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/CF_SYNC.md, *Second pass*). facts.json is the helper's
output at ebe7260.
