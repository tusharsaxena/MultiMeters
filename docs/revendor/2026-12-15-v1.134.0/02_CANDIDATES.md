# 02 — Candidates (MultiMeters, LibKa0s v1.133.0 -> v1.134.0)

Sources: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`; the tag's `CHANGELOG.md` block
`## v1.134.0 — 2026-12-15`; `docs/api/Widgets/version-32.4.7.19.3.8.8.9.6.2.3.1.1-docs.md` and
`docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2-docs.md`; the run's host
brief (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/plan-data/api-brief.md`).

## Class A — reached the addon on the re-vendor alone (delivered, not offered)

| Item | What arrives |
|---|---|
| LK-FADE, the library windows | The debug console, the copy window, the export copy window, the perf panel and the sim step panel fade in and out; the skin picker and icon browser fade in. With the defaults until the host registers its config (class B). |

## Class B — host change required

| Item | What the host does |
|---|---|
| LK-FADE, the Window tab (C1, C2) | `W.RegisterFade("MultiMeters", ...)`, `O.FadeRows{ base = "general" }` on a General > Window tab, defaults in `defaults/` |
| LK-FADE, the host's own frames (C3-C5, C8) | Every meter window, the Insights window and the Export modal shown and hidden through the fader; a toggle reads the logical state; the meter window states its opacity as the resting alpha |
| LK-FOLD, the folded marker (C6) | The hand-built TEST MODE / SIM title suffix on a minimized window replaced by `W.Fold`'s `spec.marker` |

## Class C — whole-module adoption

**None.** No major is new.
