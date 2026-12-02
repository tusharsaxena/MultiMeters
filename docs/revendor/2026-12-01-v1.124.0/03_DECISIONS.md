# 03 Decisions

No interview. The run's plan (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`) settles this
addon's candidates through two rulings:

- **Owner ruling, Clear-win adoptions (2026-12-01):** the lead adopts every candidate both discovery passes rated
  `adopt`. For Multi Meters that is `showlines-glyph` alone.
- **Owner rulings on the themed items (DragHandle place spec, TooltipBlock, icon chooser, header mark badges, Skin
  Tester samples):** none names Multi Meters. The TooltipBlock full port is ItemSearch and LootHistory only.
- **Lead, declines:** recorded in `plan-data/declined.tsv` and here. No issues are filed (owner rulings of 2026-11-06
  and 2026-12-01).

| Id | Decision | Reason |
|---|---|---|
| showlines-glyph | **Adopted**, RV124A-MM | Both passes rated it adopt. Re-verified: the glyph's tooltip was the exact wrapper Tooltip minor 2 replaces, and HideFor closes a real gap (leaving the glyph hid a tooltip another frame had taken over). |
| tooltipblock | Declined | Skeptic skip; not in the owner's TooltipBlock ruling. LineFont cannot carry the player's face, flags or shadow, and a partial swap would reopen the shared-tooltip leak class. |
| placeor-meter | Declined | Skeptic skip. PlaceOr would drop the player's X/Y offset from the fallback and add a PlaceAttached step the meter never had. |
| header-mark-state | Declined | Skeptic skip. The marks are host-placed (`place = false`) and host-painted, with no badge state; nothing to retire. |

The adoption keeps one degraded path, without LibKa0s-Tooltip-1.0 minor 2: `SetOwner(ANCHOR_NONE)`, the line, `Show`
and the attach-above point, and a plain `Hide` on leave. The vendored copy is minor 2 and LibStub keeps the highest
minor, so the old `Own` / `PlaceBeside` branch was retired rather than kept for an older copy.
