# Test and sim mode re-look, 2026-12-31, third run: coverage and the standards check

Marks as in `docs/test-sim/2026-12-31/02_COVERAGE.md`. Retail only. Rows not listed keep the mark the earlier
matrices gave them, because neither the data nor what draws it has changed.

| Row | T | S | K | M |
|---|---|---|---|---|
| N9 test mode still on when the addon comes back mid-fight | n/a (a) | n/a (a) | — | — |
| N10 Copy refused | n/a (b) | n/a (b) | K:test_trace_coverage "Trace: Copy with no source window picked..." | DIAG-59 |

(a) A state that must not exist is nothing for a mode to show. It needs a case and a smoke row, which come with its fix.
(b) A settings page button; no meter window draws it.

**Totals of these rows:** 2 n/a in both modes; one has a case and a smoke row, one has neither.

## Event-driven features with no scenario step

None is new. The declines of 2026-12-09 stand.

## The standards check (v2.154.0)

| Rule | Finding |
|---|---|
| preview-mode, test mode ends when combat starts and is refused during it | **Not met in one order of steps: TS-36.** The audit of the same day found it as MM-A-53 |
| preview-mode, every other rule the last re-look listed | Compliant, unchanged |
| preview-mode, *Kept current*: Coverage | No new state that a mode could show |
| *Kept current*: Currency | Current at 12.1.7.71586 |
| *Kept current*: Fidelity | Every scenario plays to its end headless, stepped and by run |
