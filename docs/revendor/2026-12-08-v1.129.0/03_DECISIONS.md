# 03 — Decisions (MultiMeters, LibKa0s v1.129.0)

No owner interview: this is a cross-repo run whose plan pre-decides the adoptions. The source is
Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` (`00_PLAN.md` owner rulings "Re-vendor adoptions:
the lead decides" and "Declines: no GitHub issue"; `01_SPEC.md` §6 mandates). The lead's standing rule:
adopt a candidate that retires host code or a deviation, carries no behavior regression and is testable
headlessly. Every decline is a row in the run register, `plan-data/declines/MultiMeters.md`, collated into
`DECLINES.md` for the owner's review; none is a GitHub issue.

| # | Decision | Basis |
|---|---|---|
| B1 SkinNoticeArm | **adopt** | mandated (`01_SPEC.md` §6, LIB-PCS-25) |
| B2 TextRow gapBelow | **adopt** | mandated (#127 sites) |
| B3 Sim onShown | **adopt** | lead: retires the ShowPanel wrapper and frame hook, no behavior change, headless proof |
| B4 unchangedSuffix | decline (register) | output semantics differ |
| B5 Skin.Escape | decline (register) | different shape, nothing retired |
| B6 isPerfHeld | decline (register) | no workaround; behavior change |
| B7 panel.close = false | decline (register) | would remove a player control |
| B8 PixelStop / pixelStopAt | decline (register) | no foreign-frame chrome |
| B9 place.width | decline (register) | not a place host |
| B10 Section gapAbove | decline (register) | no site |
| B11 function tooltip | decline (register) | static descriptions |
| B12 CreateMediaPicker | decline (register) | no picker outside a row |
| B13 SetTint | decline (register) | RGB color modes, host-painted |
| B14 kit hook recorder | decline (register) | nothing to replace |
| C1 Export-1.0 | decline (register) | owner's #122 scope |
| C2 Recipes-1.0 | decline (register) | Forever data |
