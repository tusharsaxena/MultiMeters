# Settings rework 2026-12-09: lead approval

**Decision: approve-amended.**

Reviewed by the run lead's delegate on the owner's behalf (owner ruling in
`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`). I read [02_PROPOSAL.md](02_PROPOSAL.md)
and [01_INVENTORY.md](01_INVENTORY.md), checked the cited rows against `settings/Schema.lua`,
`settings/Schema_General.lua`, `settings/Schema_Compose.lua`, `settings/Columns.lua` and
`settings/OptionsSetup.lua`, and checked the standards claims against options-ui-§7, options-ui-§13,
options-ui-§15, options-ui-§16 and options-ui-§21 at v2.128.0.

## Why approve

- **Easier to find.** The proposal leaves item 020's layout alone and fixes the places where a
  player actually gets lost. Those are the two unheaded rows over *Simulator* (D-1, confirmed at
  `settings/Schema_General.lua:242-266`), the *Columns > Columns* breadcrumb (D-4,
  `settings/Columns.lua:305`), and the companions that sit apart from their switches (D-6, D-7, D-8).
  C-2 is the most valuable change in the bundle. The General page's Defaults button currently
  unlocks every window without warning, and the tooltip will now say so.
- **Every schema path is kept.** Only `group`/`subgroup` labels, declaration order, `startsLine`,
  tooltip words and one bespoke tab label change. No path, default, range or value set changes, no
  row moves to another page, and so no Defaults reset set changes. Nothing migrates.
- **No standard broken.** C-3 takes options-ui-§16's MUST (*A tab styling a surface's text is named
  Text*); the Header tab is still `L["Title text"]` today (`settings/Schema.lua:553`,
  `settings/Schema_Compose.lua:832`). C-5 and C-5b follow options-ui-§7's one-row merge SHOULD. C-4
  follows options-ui-§13's tab names under a rail. Master controls, Keybindings, Profiles and the
  tab counts are untouched.
- **Not churn.** Each change maps to a diagnosed defect or a standard clause. The proposal kept
  Quick style and the Frame > Rows tab where they are rather than relitigating MUL-L03/L04/L05.
  That restraint is right.
- **Muscle memory.** Every tab stays on its page and rail entry. The renames are small and the
  reorders stay within a subsection, so a returning player finds every row where it was, give or
  take one line.

## Rulings on the open decisions

| # | Ruling | Reason |
|---|---|---|
| Q1 | **(a) take C-10.** | Size, Position and Layer are options-ui-§16's own *Size and position* names, and *Font* is §16's block-order word for the font block. It is words only, in files the rework already touches. |
| Q2 | **(c) name it in both tooltips (C-2), leave the behavior, and record the behavior question as a follow-up.** | Whether a page reset should keep window locks is a behavior change with its own test, outside a layout rework. |
| Q3 | **(a) fold S-1 and S-2 into Phase 2b.** | Both are MUST findings (options-ui-§21 *Units*, options-ui-§16 *The canonical labels bind*). They are label words on rows the rework already re-pins, so the label pins move once. |
| Q4 | **(a) merge *Player name* into *Breakdown*.** | The label already says "on name hover", so the heading adds nothing (options-ui-§7). |

## Amendments

1. **The Q2 follow-up is recorded, not implemented.** Phase 2b changes no `applyDefault` behavior
   (`settings/OptionsSetup.lua:94-96`, `:170-173`). Record the "page Defaults unlocks every window"
   question as an issue-store candidate in the run's gap file
   (`plan-data/gaps/MultiMeters.md`), next to the two upstream gaps already recorded there. The run
   files it as a GitHub issue at its issue step.
2. **Keep *Layer* as a one-row subsection (C-10).** options-ui-§16 names *Layer* specifically for
   *Frame strata*, and the more specific clause wins over options-ui-§7's general merge SHOULD. Do
   not fold *Frame strata* into *Position*: strata is not position. The upstream gap stays recorded
   as written.
3. **S-1 scope.** Apply units to exactly the labels S-1 lists. *Maximum spells* takes `(0 = all)` as
   proposed; that is a meaning, not a unit, and it is accepted for clarity. Do not add units to any
   label whose composer already supplies the canonical form. For the three `BorderGroup` calls, drop
   the `borderSize` override (S-2) instead of re-adding `(px)` by hand. The two redundant `BarGroup`
   `labels` overrides at `settings/Schema_Compose.lua:881-883` and `:1077-1079` may be dropped in the
   same commit.
4. **Locale removals are grep-gated.** Remove each retired key (*Title text*, *Player name*,
   *Geometry*, *Placement*, *Style*, and the old *Size* subgroup use) only after a grep of `settings/`,
   `modules/`, `locales/` and `tests/` shows no other reader. A key still read elsewhere stays.
5. **The C-2 tooltip is checked against measured behavior.** The test that pins the General Defaults
   tooltip text also asserts, headlessly, the effects the tooltip names: every window unlocked, Test
   mode and Sim mode ended, the minimap row kept. That way the words cannot drift from the act
   again.

Everything else is approved as written, including the single Phase 2b commit, the gate
(`luacheck` 0/0, `lua tests/run.lua` green, plus `KA0S_KIT_CLIENT=forever`), the doc ripple listed in
02 section 3, and the smoke-test layout row rewritten with a fresh sign-off owed.
