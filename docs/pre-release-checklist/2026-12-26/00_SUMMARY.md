# MultiMeters: pre-release check, 2026-12-26

- Standard: v2.142.0
- HEAD: 6182e7a on master
- Last tag: 2.1.0-release (2026-12-17), 60 commits since
- Run as: `/dev-copilot:bump-version` Step 0b (B4 owed to Step 2, B12 to Step 4, B15 to Step 1b, B14 after the bump), `interface=120107` (owner-confirmed)

Verdict: ready

Proposed version: 2.1.1 (patch; the owner confirms it)

Next: `/dev-copilot:bump-version 2.1.1` (releasing-§4 step 4), then the merge and push of the bump on the owner's ask,
then `/dev-copilot:wow-update-curseforge-project apply` (clears B14) and a re-run of this check.

Blockers: 9 passed / 0 blocking / 4 owed / 3 n/a / 0 not evaluated. Warnings raised: 3 (W1, W2, W3).

Afterwards: the bump's Step 2 battery refused its first run on `bindRow` (settings/ColumnBlocks.lua, CCN 19);
e2f4027 "REL: complexity: split bindRow (CCN 19) for the 2.1.1 gate" cleared it, and the release bundle
docs/automated-tests/20261226-111525/ measured e2f4027. facts.json is the helper's output at 6182e7a.
