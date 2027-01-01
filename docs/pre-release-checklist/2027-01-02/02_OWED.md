# MultiMeters: owed before the release, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

## The owner, a decision

- Confirm version 2.3.0 (03_VERSION.md).
- Warnings to read: 17 older smoke rows not cleared (W1), one of them recorded as failed (SKIN-34, docs/smoke-tests.md:2991);
  8 open enhancements (W2); screenshots older than the look (W3); one small gap in the log (W7: DC-1, recorded with the
  advice to leave it for a later release). Lists in 01_CHECKLIST.md.

## A command

- For W3, if wanted: `/dev-copilot:wow-screenshot-showcase`. For W7, if wanted: `/dev-copilot:wow-debug-coverage fix`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`
