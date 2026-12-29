# Candidates: LibKa0s v1.145.0 -> v1.148.0

Read from the library's `CHANGELOG.md` blocks v1.146.0 to v1.148.0 and the API documents of the moved majors.

## Delivered by the copy alone

- A composed row's tooltip says its default at the hover (LibKa0s#168).
- The complexity suite counts a loop whose header spans lines (kit revision 83, LibKa0s#170).

## Candidates

| Surface | What it is | Files here | Kind |
|---|---|---|---|
| `FadeRows{ toolScale = true }` (LibKa0s#167) | Tool window scale: one size for the debug console, copy, export, simulator, perf panel and skin picker windows | `settings/Schema_General.lua`, `defaults/Profile.lua` | Additive |
| Export `marker`, `win:Refresh()` (LibKa0s#171) | A strip that says exported rows are samples | `modules/Export.lua` | Additive |
| Export `scale` (LibKa0s#167) | A host scale combined with Tool window scale | none | The export dialog has never taken Master scale here |
| Charts `ctx:renderHeatmap` (LibKa0s#169) | Weekday by hour cells | none | Insights shows one session, with no week to map |
| `Stepper.Index`, `ForeverDB.UseIndexStore`, `DescribeSources`, `GatherKind` | Shared indexes and ForeverDB rules | none | No ForeverDB here |
| Verdict `questItems` (DropWatcher#26) | A kind for a quest item that can be traded | none | Major not looked up |
