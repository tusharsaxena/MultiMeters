# Test and sim mode re-look, 2026-12-31, second run: coverage and the standards check

Marks as in `docs/test-sim/2026-12-31/02_COVERAGE.md`. Retail only. Rows not listed keep the mark the earlier
matrices gave them, because neither the data nor what draws it has changed.

| Row | T | S | K | M |
|---|---|---|---|---|
| N8 the windows close with the addon | n/a (a) | n/a (a) | K:test_disabled "Disabled 5b", "5c", "5d" | STATE-14 |

(a) Turning the addon off ends both modes, so neither can show what is left on screen afterwards.

**Totals of this row:** 1 n/a in both modes, with a case and a smoke row. Not covered: 0.

## Event-driven features with no scenario step

None is new. The declines of 2026-12-09 stand.

## The standards check (v2.154.0)

| Rule | Finding |
|---|---|
| preview-mode, every rule the last re-look listed | Compliant, unchanged: neither the section nor the code it covers has moved |
| slash-commands-§7, an open simulator window when the addon is turned off | Closed by MM-A-50 (`3fdc715`). The last re-look had left it to the audit |
| preview-mode, *Kept current*: Coverage | No new state that a mode could show |
| *Kept current*: Currency | Current at 12.1.7.71586 |
| *Kept current*: Fidelity | Every scenario plays to its end headless, stepped and by run |
