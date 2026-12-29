# Decisions

Decided by Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/` (`03_SPEC.md` section 4), so nothing was asked again and
no decline is filed.

| Candidate | Decision |
|---|---|
| Scale tooltip | Adopted now |
| `debugEnabled` | Not used here: no verdict host |
| Charts `valueW` | Not used here: no bar shows a long sum of gold |
| ForeverDB reads | Not used here: `LibKa0s forever: no.` |

## The windows Tool window scale names

The library windows that take the scale are the ones that call `W.ApplyToolScale`. Which of them this addon opens:

| Key | Here | Evidence |
|---|---|---|
| `debugConsole` | yes | `core/DebugLogSetup.lua:400` builds it, `settings/Slash.lua:918` toggles it (`/mm debug`) |
| `copy` | yes | The console's own Copy button (`libs/LibKa0s/DebugLog.lua`, `EnsureCopyWindow`) |
| `export` | yes | `modules/Export.lua:887` builds the library's window, `settings/Slash.lua:142` opens it (`/mm export`), and a window's export icon |
| `simulator` | yes | `modules/Sim.lua:392` hands the step panel to `LibKa0s-Sim-1.0`; `/mm sim` (`settings/Slash.lua:151`) shows it |
| `performance` | yes | `core/PerfSetup.lua:73` builds it, `settings/Slash.lua:964` opens it (`/mm perf`) |
| `skinPicker` | yes | `core/SkinSetup.lua:711` (`/mm skin`), and the first run |
| `icon` | no | No `LibKa0s-IconBrowser-1.0` in `core`, `modules` or `settings` |

`masterScale = true`: Master controls compose a row labelled "Master scale" (path `master.scale`), read from the running schema.
