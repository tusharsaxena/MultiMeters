# Report — 20261210-130818

The client's own output, copied out of the debug-log window after `/mm perf finish`. Nothing here is
edited, reordered or recomputed; the `HH:MM:SS | [Tag]` prefixes are the client's. The JSON record
the summary was built from is beside it in [`dump.json`](dump.json).

## The report

```
13:08:18 | [Perf] capture: 2026-12-10 13:04  (MultiMeters, schema 2, v1.2.0)
13:08:18 | [Perf] who:       Trâxex-Frostmourne, level 90 Beast Mastery Hunter
13:08:18 | [Perf] where:     Silvermoon City — Falconwing Square
13:08:18 | [Perf] group:     solo
13:08:18 | [Perf] active:       80.4s   10336 frames   128.5 fps    7.78 ms/frame
13:08:18 | [Perf] suspended:    94.8s   12118 frames   127.9 fps    7.82 ms/frame
13:08:18 | [Perf] delta:                                                   -0.04 ms/frame
13:08:18 | [Perf]
13:08:18 | [Perf] bucket            calls   total ms       ms/s    max ms
13:08:18 | [Perf] meterEvent         2812      14.44      0.180     0.051
13:08:18 | [Perf] spellEvent          104       0.38      0.005     0.005
13:08:18 | [Perf] systemEvent           1       0.00      0.000     0.003
13:08:18 | [Perf] refresh             317     130.22      1.619     1.059
13:08:18 | [Perf] providerRead       2536      22.73      0.282     0.145
13:08:18 | [Perf]   aggregate         317      70.42      0.875     0.780
13:08:18 | [Perf]   render            317      43.55      0.541     0.257
13:08:18 | [Perf]     renderRow       317      35.18      0.437     0.230
13:08:18 | [Perf] (buckets nest: providerRead observed inside aggregate, aggregate observed inside refresh, render observed inside refresh, renderRow observed inside render — do not sum)
```

## The run log

The capture's provenance. These lines are how a later reader confirms both arms were combat-gated,
that arm B really was suspended, and that no `/reload` landed between the arms. They are every line
of the paste that is neither the report above nor the dump, in the order the client printed them,
including the `[Event]`, `[Visibility]`, `[Aggregator]`, `[Lifecycle]`, `[Window]` and `[Provider]`
lines (debug logging was on during the run). A trailing `(xN)` is the debug log's own
repeat-coalescing, not an edit.

```
13:04:53 | [Perf] run started — 2026-12-10 13:04
13:04:53 | [Perf] who:       Trâxex-Frostmourne, level 90 Beast Mastery Hunter
13:04:53 | [Perf] where:     Silvermoon City — Falconwing Square
13:04:53 | [Perf] group:     solo
13:04:53 | [Perf] perf run STARTED — 2026-12-10 13:04
13:05:01 | [Perf] experiment A armed (addon active) — waiting for combat
13:05:05 | [Event] PLAYER_REGEN_DISABLED lockdown=false restricted=false
13:05:05 | [Visibility] #1=hide(world)
13:05:05 | [Event] ADDON_RESTRICTION_STATE_CHANGED lockdown=false restricted=false type=0 state=1
13:05:05 | [Perf] Experiment A RECORDING — combat started
13:05:05 | [Aggregator] identity rows=1 keys=1 collidedKeys=0 collidedRows=0 filled=2/7 withheld=0 collided=0 unmatched=0 absent=5
13:05:05 | [Aggregator] window=1 cols=8 rows=1 dropped=0 unfolded=0 sort=value/value reason=ok (x3)
13:05:05 | [Aggregator] window=1 cols=8 rows=1 dropped=0 unfolded=0 sort=value/provider reason=ok
13:06:25 | [Event] ADDON_RESTRICTION_STATE_CHANGED lockdown=false restricted=false type=0 state=0
13:06:25 | [Event] PLAYER_REGEN_ENABLED lockdown=false restricted=false
13:06:25 | [Perf] Experiment A ENDED — 80.4s, 10336 frames, 128.5 fps
13:06:25 | [Aggregator] window=1 cols=8 rows=1 dropped=0 unfolded=0 sort=value/provider reason=ok (x317)
13:06:25 | [Aggregator] window=1 cols=8 rows=1 dropped=0 unfolded=0 sort=value/value reason=ok
13:06:29 | [Perf] addon SUSPENDED — inert
13:06:29 | [Lifecycle] stood down: added perf (holds: perf)
13:06:29 | [Window] 1 hidden (suspended)
13:06:29 | [Provider] suspended
13:06:29 | [Perf] experiment B armed (addon SUSPENDED) — waiting for combat
13:06:38 | [Perf] Experiment B RECORDING — combat started
13:08:12 | [Perf] Experiment B ENDED — 94.8s, 12118 frames, 127.9 fps
13:08:16 | [Perf] run finished — A 80.4s / 10336 frames, B 94.8s / 12118 frames
13:08:16 | [Lifecycle] stood up: released perf (holds: none)
13:08:16 | [Provider] resumed
13:08:16 | [Perf] addon RESUMED — events and frames restored
13:08:16 | [Perf] perf run FINISHED — saved; `Report` or `Dump` in the panel to read it, `/reload` to flush it to SavedVariables
```

## The dump line

```
13:08:18 | [Perf] {"addon":"MultiMeters","buckets":{"aggregate":{"calls":317,"maxMs":0.7801,"observedWithin":"refresh","totalMs":70.4241,"within":"refresh"},"meterEvent":{"calls":2812,"maxMs":0.0508,"totalMs":14.4412},"providerRead":{"calls":2536,"maxMs":0.1451,"observedWithin":"aggregate","totalMs":22.7251},"refresh":{"calls":317,"maxMs":1.0587,"totalMs":130.2211},"render":{"calls":317,"maxMs":0.2570,"observedWithin":"refresh","totalMs":43.5482,"within":"refresh"},"renderRow":{"calls":317,"maxMs":0.2302,"observedWithin":"render","totalMs":35.1792,"within":"render"},"spellEvent":{"calls":104,"maxMs":0.0052,"totalMs":0.3823},"systemEvent":{"calls":1,"maxMs":0.0027,"totalMs":0.0027}},"context":{"character":"Trâxex","class":"Hunter","group":"solo","level":90,"realm":"Frostmourne","spec":"Beast Mastery","subZone":"Falconwing Square","zone":"Silvermoon City"},"fps":{"active":{"avgFps":128.4821,"frames":10336,"msPerFrame":7.7832,"seconds":80.4470},"deltaMsPerFrame":-0.0366,"suspended":{"avgFps":127.8810,"frames":12118,"msPerFrame":7.8198,"seconds":94.7600}},"interface":120107,"label":"2026-12-10 13:04","schema":2,"source":"ingame","timestamp":1796888298,"version":"1.2.0"}
```
