# 03 — Decisions (MultiMeters, LibKa0s v1.129.0 -> v1.130.0)

No owner sat this interview. The run lead of Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/` decided
it in advance: adopt every candidate the run's `GAPS.md` names for MultiMeters in a consumer list, plus any
other whose value clearly beats its cost, and decline the rest with a reason. This run makes no GitHub
writes. A decline worth tracking goes as a row in
`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/MultiMeters.md` instead of an
issue. Decisions are listed in interview order: live defect first, then recorded gap, then new capability.

| # | Candidate | Decision | Reason | Recorded |
|---|---|---|---|---|
| B1 | `O.RefuseInCombat` on the Reset all and Delete window confirmations (LG-07, G-37) | **adopt** | A live defect: a popup opened before a pull and accepted during it resets the profile or deletes a window mid-combat. options-ui-§2 makes the refusal a MUST from this tag (anti-pattern #132), and G-37 names every addon with a settings-page StaticPopup | Step 7 |
| B2 | Drop `defaults.testMode` (LG-03, G-11) | **adopt** | G-11 names MultiMeters. The override's comment now says something false about the composer | Step 7 |
| B3 | `needs` on composed rows (LG-04, G-29) | **not now** | A SHOULD. The Header page's dependent rows (title text, height, background, alignment, the Controls tab) all lack the tail. A composed-only adoption would leave hand rows beside it without one, so it belongs in one Header-page wording pass | side-findings row `MM-RV130-1` (severity low) |
| B4 | Sim `panel.close = "session"` (LG-02, G-21) | **never** | Sim mode is the step panel's shown state (R7-SIM). Closing the panel is how a player leaves it, so a pin removes the exit | bundle only; a settled structural decline, not worth a tracking row |
| B5 | `O.PageHeader{ layout }`, `O.Section{ parent }` (LG-06, LG-08) | **never** | Nothing in this addon for either to replace | bundle only |
| B6 | Kit secret installers (LG-12, G-22) | **never** | The runner's own `tests/mock_secrets.lua` simulator has no workaround for them to retire | bundle only |

Class A items (LG-01, LG-05, LG-09, LG-13, LG-REL) were delivered by the copy and not offered. For LG-13,
G-23's host half (the Documentation map names `docs/test-sim/` and `docs/settings-rework/` as frozen,
out-of-scope stores) already holds at `docs/ARCHITECTURE.md:342-345`.

No candidate went unreached.
