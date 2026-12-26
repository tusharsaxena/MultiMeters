# MultiMeters: owed before the release, 2026-12-26

## The owner, a decision

- The version to confirm: 2.1.1 (patch), see 03_VERSION.md (owner's go-ahead given, 2026-12-26).
- W1: 13 older smoke checks not cleared (01_CHECKLIST.md).
- W2: 8 open enhancements, no lesser bugs.
- W3: screenshots (2026-12-13) older than visual commits since the tag.

## A command

- W3: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B4 (battery), B12 (version everywhere), B15 (test and sim re-look): `/dev-copilot:bump-version 2.1.1`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then re-run `/dev-copilot:wow-pre-release-check commit`.
