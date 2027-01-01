# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20270101-125651`](20270101-125651/) | `8b78e60` | clean | 2.2.0 → 2.3.0 | 0/0 | 212 | 2952/1/2953 | pass (budgets 56/56) | 64675 | 7071 | 8.3 | 2.5 | 15 | 0 | **green** |
| [`20270101-103345`](20270101-103345/) | `24ffbaf` | clean | 2.2.0 → 2.3.0 | 0/0 | 212 | 2952/1/2953 | fail (budgets 55/56) | 64675 | 7071 | 8.3 | 2.5 | 15 | 0 | **amber** |
| [`20261226-134104`](20261226-134104/) | `6bdc384` | clean | 2.1.1 → 2.2.0 | 0/0 | 210 | 2847/1/2848 | pass (budgets 56/56) | 62631 | 6844 | 8.3 | 2.5 | 15 | 0 | **green** |
| [`20261226-111525`](20261226-111525/) | `e2f4027` | clean | 2.1.0 → 2.1.1 | 0/0 | 210 | 2847/1/2848 | pass (budgets 56/56) | 62631 | 6844 | 8.3 | 2.5 | 15 | 0 | **green** |
| [`20261217-222709`](20261217-222709/) | `80ea5ee` | clean | 2.0.0 → 2.1.0 | 0/0 | 209 | 2834/1/2835 | pass | 62177 | 6749 | 8.4 | 2.5 | 15 | 0 | **green** |
| [`20261210-233553`](20261210-233553/) | `74ed759` | clean | 1.2.0 → 2.0.0 | 0/0 | 202 | 2753/1/2754 | pass | 59049 | 6420 | 8.4 | 2.5 | 15 | 0 | **green** |
| [`20261209-220754`](20261209-220754/) | `80a1623` | clean | 1.2.0 | 0/0 | 202 | 2746/1/2747 | pass | 58904 | 6405 | 8.4 | 2.5 | 15 | 0 | **green** |
| [`20261209-190445`](20261209-190445/) | `defc707` | clean | 1.2.0 | 0/0 | 202 | 2746/1/2747 | pass | 58893 | 6401 | 8.4 | 2.5 | 18 | 3 | **green** |
| [`20261104-042118`](20261104-042118/) | `8f63e8a` | clean | 1.2.0 | 0/0 | 190 | 2579/1/2580 | pass | 55482 | 6039 | 8.3 | 2.5 | 16 | 2 | **green** |
| [`20261103-023822`](20261103-023822/) | `786a008` | clean | 1.2.0 | 0/0 | 187 | 2547/1/2548 | pass | 54661 | 5942 | 8.3 | 2.5 | 15 | 0 | **green** |
| [`20261102-115408`](20261102-115408/) | `a09f3f0` | clean | 1.2.0 | 0/0 | 187 | 2541/1/2542 | pass | 54519 | 5929 | 8.3 | 2.5 | 15 | 0 | **green** |
| [`20261102-004456`](20261102-004456/) | `a50d696` | clean | 1.2.0 | 0/0 | 186 | 2537/1/2538 | pass | 54437 | 5912 | 8.3 | 2.5 | 15 | 0 | **green** |
| [`20261101-210026`](20261101-210026/) | `93c42e1` | clean | 1.2.0 | 0/0 | 186 | 2533/1/2534 | pass | 54411 | 5907 | 8.3 | 2.5 | 15 | 0 | **green** |
| [`20261101-202709`](20261101-202709/) | `a5de38b` | clean | 1.2.0 | 0/0 | 186 | 2532/1/2533 | pass | 54400 | 5906 | 8.3 | 2.5 | 15 | 0 | **green** |
| [`20261101-145605`](20261101-145605/) | `f950fcd` | clean | 1.2.0 | 0/0 | 185 | 2484/1/2485 | pass | 53825 | 5819 | 8.4 | 2.5 | 15 | 0 | **green** |
| [`20261101-025831`](20261101-025831/) | `c9c4ab1` | clean | 1.2.0 | 0/0 | 183 | 2450/1/2451 | pass | 52838 | 5718 | 8.4 | 2.5 | 15 | 0 | **green** |
| [`20261101-000911`](20261101-000911/) | `ee356f1` | clean | 1.2.0 | 0/0 | 183 | 2449/1/2450 | pass | 52831 | 5719 | 8.4 | 2.5 | 15 | 0 | **green** |
| [`20261031-213738`](20261031-213738/) | `a309925` | clean | 1.2.0 | 0/0 | 183 | 2449/1/2450 | pass | 52828 | 5719 | 8.4 | 2.5 | 15 | 0 | **green** |
| [`20261031-202021`](20261031-202021/) | `0d603a4` | clean | 1.2.0 | 0/0 | 178 | 2449/1/2450 | pass | 52646 | 5713 | 8.4 | 2.5 | 15 | 0 | **green** |
| [`20261009-191721`](20261009-191721/) | `b3c8b4f` | clean | 1.1.0 → 1.2.0 | 0/0 | 146 | 2196/1/2197 | pass | 45504 | 4913 | 8.4 | 2.5 | 15 | 0 | **green** |
| [`20260927-030445`](20260927-030445/) | `abbb29e` | clean | 1.0.1 → 1.1.0 | 0/0 | 144 | 2092/0/2092 | pass | 43863 | 4462 | 8.2 | 2.4 | 15 | 0 | **green** |
| [`20260926-193124`](20260926-193124/) | `f53ca7a` | clean | 1.0.1 | 0/0 | 144 | 2092/0/2092 | pass | 43863 | 4462 | 8.2 | 2.4 | 15 | 0 | **green** |
| [`20260926-160431`](20260926-160431/) | `c125001` | clean | 1.0.1 | 0/0 | 141 | 2092/0/2092 | pass | 43815 | 4459 | 8.2 | 2.4 | 15 | 0 | **green** |
| [`20260924-163600`](20260924-163600/) | `a77688a` | clean | 1.0.0 | 0/0 | 137 | 2035/0/2035 | pass | 42513 | 4319 | 8.2 | 2.4 | 15 | 0 | **green** |
| [`20260924-143604`](20260924-143604/) | `ace15be` | clean | 1.0.0 | 0/0 | 132 | 2030/0/2030 | pass | 42299 | 4307 | 8.2 | 2.4 | 15 | 0 | **green** |
| [`20260916-184449`](20260916-184449/) | unknown | unknown | 1.0.0 | 0/0 | 123 | 1884/0/1884 | pass | 39769 | 4040 | 8.2 | 2.4 | 19 | 1 | **green** |
| [`20260916-094247`](20260916-094247/) | unknown | unknown | 1.0.0 | 0/0 | 123 | 1848/0/1848 | pass | 39238 | 3984 | 8.2 | 2.4 | 15 | 0 | **green** |
| [`20260910-234511`](20260910-234511/) | unknown | unknown | 0.1.0 → 1.0.0 | 0/0 | 122 | 1748/0/1748 | pass | 37079 | 3777 | 8.1 | 2.4 | 15 | 0 | **green** |
| [`20260909-120608`](20260909-120608/) | unknown | unknown | 0.1.0 | 0/0 | 122 | 1728/0/1728 | pass | 36689 | 3752 | 8.1 | 2.4 | 15 | 0 | **green** |
| [`20260908-181355`](20260908-181355/) | unknown | unknown | 0.1.0 | 0/0 | 93 | 1530/0/1530 | pass | 32913 | 3337 | 8.2 | 2.6 | 34 | 23 | **green** |
| [`20260825-103437`](20260825-103437/) | unknown | unknown | 0.1.0 | 0/0 | 47 | 1257/1257 | fail | 26531 | 2884 | 7.7 | 2.5 | 31 | 19 | **amber** |
| [`20260825-021705`](20260825-021705/) | unknown | unknown | 0.1.0 | 0/0 | 46 | 1246/1246 | fail | 26457 | 2867 | 7.7 | 2.5 | 31 | 19 | **amber** |
| [`20260809-195454`](20260809-195454/) | unknown | unknown | 0.1.0 | 0/0 | 40 | 676/676 | pass | 15173 | 1677 | 7.3 | 2.4 | 15 | 0 | **green** |
| [`20260809-194203`](20260809-194203/) | unknown | unknown | 0.1.0 | 0/0 | 40 | 676/676 | pass | 15005 | 1627 | 7.4 | 2.4 | 41 | 13 | **green** |

## Test suite

**2953 cases** — 2952 passed, 0 failed, 1 skipped. The generated inventory
[`20270101-125651/test-cases.md`](20270101-125651/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Unchanged from the previous run at 2953 cases.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 212 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 5 path(s) from it — `libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `_dev/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**20 scenarios** from `tests/perf.lua`; the measurements are in
[`20270101-125651/perf.json`](20270101-125651/perf.json).

| `scenario` | `iters` | `ms/iter` | `api/iter` | `bytes/iter` |
|---|---|---|---|---|
| `refresh20x7` | 300 | 0.83308 | 8.00 | 297226.3 |
| `refresh20x7Restricted` | 300 | 1.05890 | 8.00 | 360212.1 |
| `throttleBurst` | 1 | 18.05300 | 8.00 | 316764.0 |
| `throttleIdle` | 300 | 0.00062 | 0.00 | 0.0 |
| `drillOpenClose` | 300 | 0.02821 | 1.00 | 12746.2 |
| `refreshWhileDrilled` | 300 | 0.06686 | 1.00 | 16172.3 |
| `rosterRebuild` | 300 | 0.74927 | 8.00 | 315142.4 |
| `rosterBurst` | 300 | 0.72986 | 8.00 | 315140.4 |
| `rosterCached` | 300 | 0.68681 | 8.00 | 297218.2 |
| `rosterPartial` | 300 | 0.72795 | 8.00 | 314372.8 |
| `applyConfig` | 300 | 0.71877 | 0.00 | 26804.0 |
| `probeOverheadOff` | 300 | 0.61023 | 8.00 | 297218.2 |
| `probeOverheadOn` | 300 | 0.65351 | 8.00 | 297223.0 |
| `suspended` | 300 | 0.00012 | 0.00 | 0.0 |
| `feignTraceAbsent` | 300 | 0.16928 | 2.00 | 65352.0 |
| `feignTraceOff` | 300 | 0.17438 | 2.00 | 65346.2 |
| `spellEventOff` | 300 | 0.00020 | 0.00 | 0.0 |
| `spellEventOn` | 300 | 0.00037 | 0.00 | 0.7 |
| `rerank20` | 300 | 0.72139 | 8.00 | 304578.2 |
| `rerank20NoAnim` | 300 | 0.68623 | 8.00 | 304578.2 |

**Frame budgets: 56 of 56 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `meterWindowFirstBuild` | open | ok | `ms=21.256/100 bytes=2514907/2563900 api=3373/3428 columns=8/9 frames=127/130 widgets=0/0` |
| `meterRepaint40` | repaint | ok | `ms=2.257/32 bytes=703904/718000 api=1454/1473 columns=7/8 frames=0/0 widgets=0/0` |
| `drillEnter` | transition | ok | `ms=0.577/32 bytes=32987/33700 api=37/38 columns=0/0 frames=0/0 widgets=0/0` |
| `drillExit` | transition | ok | `ms=2.270/32 bytes=702320/716400 api=1454/1473 columns=7/8 frames=0/0 widgets=0/0` |
| `sortClick` | repaint | ok | `ms=5.897/32 bytes=754101/769000 api=1878/1906 columns=7/8 frames=0/0 widgets=0/0` |
| `segmentPick` | transition | ok | `ms=3.412/32 bytes=748093/763000 api=1870/1898 columns=7/8 frames=0/0 widgets=0/0` |
| `foldToggle` | transition | ok | `ms=4.691/32 bytes=747117/766600 api=1882/1910 columns=7/8 frames=0/0 widgets=0/0` |
| `lockToggle` | transition | ok | `ms=5.256/32 bytes=747392/762300 api=1932/1961 columns=7/8 frames=0/0 widgets=0/0` |
| `reskin` | repaint | ok | `ms=3.906/32 bytes=744485/759400 api=1864/1892 columns=7/8 frames=0/0 widgets=0/0` |
| `tooltipCell` | frame | ok | `ms=1.037/32 bytes=317838/323900 api=270/276 columns=0/0 frames=21/22 widgets=0/0` |
| `tooltipName` | frame | ok | `ms=0.481/32 bytes=53225/54300 api=46/47 columns=0/0 frames=0/0 widgets=0/0` |
| `tooltipDeaths` | frame | ok | `ms=0.402/32 bytes=24091/24600 api=121/124 columns=0/0 frames=0/0 recaps=3/4 widgets=0/0` |
| `insightsFirstOpen` | open | ok | `ms=4.500/100 bytes=1721407/1770000 api=4198/4269 columns=8/9 frames=39/39 recaps=10/10 widgets=0/0` |
| `insightsFirstSections` | frame | ok | `ms=7.530/32 bytes=2507189/2528100 api=2431/2480 columns=0/0 frames=134/137 recaps=0/0 widgets=0/0` |
| `insightsRefresh` | repaint | ok | `ms=0.019/32 bytes=384/400 api=3/4 columns=0/0 frames=0/0 recaps=0/0 widgets=0/0` |
| `insightsRebuild` | repaint | ok | `ms=9.105/32 bytes=1472260/1479100 api=4935/5034 columns=8/9 frames=0/0 recaps=0/0 widgets=0/0` |
| `insightsPick` | transition | ok | `ms=7.291/32 bytes=1488510/1493900 api=5047/5148 columns=8/9 frames=0/0 recaps=10/10 widgets=0/0` |
| `insightsReopen` | frame | ok | `ms=4.722/32 bytes=276274/281800 api=1122/1145 columns=0/0 frames=0/0 recaps=0/0 widgets=0/0` |
| `exportFirstOpen` | open | ok | `ms=1.315/100 bytes=350733/354900 api=121/124 applies=0/0 columns=0/0 frames=25/25 widgets=0/0` |
| `exportReopen` | frame | ok | `ms=0.184/32 bytes=14532/14900 api=8/9 columns=0/0 frames=0/0 widgets=0/0` |
| `exportCsv` | frame | ok | `ms=5.438/32 bytes=896127/914100 api=2572/2624 rows=40/41 columns=8/9 frames=0/0 widgets=0/0` |
| `exportCopyFirstOpen` | open | ok | `ms=3.196/100 bytes=963520/984800 api=2610/2663 columns=8/9 frames=9/10 widgets=0/0` |
| `windowsPageFirstOpen` | open | ok | `ms=1.337/100 bytes=572641/583600 api=125/128 frames=14/15 widgets=22/23` |
| `windowsEntry_frame` | transition | ok | `ms=1.306/32 bytes=451420/456800 api=130/133 frames=3/4 widgets=29/30` |
| `windowsTab_frame2` | transition | ok | `ms=0.899/32 bytes=254307/259400 api=63/65 frames=1/2 widgets=15/16` |
| `windowsTab_frame3` | transition | ok | `ms=0.973/32 bytes=259689/271200 api=64/66 frames=1/2 widgets=18/19` |
| `windowsTab_frame4` | transition | ok | `ms=1.614/32 bytes=351548/358600 api=85/87 frames=1/2 widgets=29/30` |
| `windowsEntry_header` | transition | ok | `ms=1.041/32 bytes=227750/232400 api=95/97 frames=0/0 widgets=9/10` |
| `windowsTab_header2` | transition | ok | `ms=1.194/32 bytes=270649/272400 api=68/70 frames=0/0 widgets=20/21` |
| `windowsTab_header3` | transition | ok | `ms=1.650/32 bytes=480509/502000 api=96/98 frames=0/0 widgets=43/44` |
| `windowsEntry_bars` | transition | ok | `ms=2.081/32 bytes=771958/779400 api=188/190 frames=0/0 widgets=57/59` |
| `windowsTab_bars2` | transition | ok | `ms=1.241/32 bytes=494279/504200 api=86/88 frames=0/0 widgets=34/35` |
| `windowsTab_bars3` | transition | ok | `ms=0.849/32 bytes=129832/132500 api=44/45 frames=0/0 widgets=8/9` |
| `windowsEntry_columns` | transition | ok | `ms=2.807/32 bytes=629105/660900 api=232/241 frames=30/31 widgets=5/12` |
| `windowsTab_columns2` | transition | ok | `ms=1.747/32 bytes=457220/466400 api=127/130 frames=0/0 widgets=34/35` |
| `windowsEntry_tooltip` | transition | ok | `ms=1.454/32 bytes=234197/238900 api=114/117 frames=0/0 widgets=14/15` |
| `windowsTab_tooltip2` | transition | ok | `ms=1.384/32 bytes=306542/312700 api=77/79 frames=0/0 widgets=25/26` |
| `windowsTab_tooltip3` | transition | ok | `ms=1.585/32 bytes=507817/512500 api=116/119 frames=0/0 widgets=44/45` |
| `windowsTab_tooltip4` | transition | ok | `ms=1.048/32 bytes=268858/437800 api=74/76 frames=0/0 widgets=19/20` |
| `windowsEntry_visibility` | transition | ok | `ms=1.888/32 bytes=740622/751300 api=144/147 frames=0/0 widgets=46/47` |
| `windowsEntry_windows` | transition | ok | `ms=1.921/32 bytes=254388/259400 api=102/105 frames=0/0 widgets=20/21` |
| `columnsRepaint` | transition | ok | `ms=1.679/32 bytes=114524/116900 api=182/186 binds=7/7 built=0/0 frames=0/0 widgets=5/5` |
| `generalPageFirstOpen` | open | ok | `ms=1.410/100 bytes=533729/540400 api=116/119 frames=9/10 widgets=25/26` |
| `generalTab2` | transition | ok | `ms=1.158/32 bytes=207142/208800 api=74/76 frames=1/2 widgets=13/14` |
| `generalTab3` | transition | ok | `ms=1.176/32 bytes=254662/258000 api=85/87 frames=1/2 widgets=17/18` |
| `generalTab4` | transition | ok | `ms=1.345/32 bytes=191852/195700 api=74/76 frames=1/2 widgets=11/12` |
| `generalTab5` | transition | ok | `ms=2.191/32 bytes=617770/629700 api=192/196 frames=1/2 widgets=48/49` |
| `generalTab6` | transition | ok | `ms=1.187/32 bytes=92153/93500 api=61/63 frames=1/2 widgets=1/2` |
| `profilesPageFirstOpen` | open | ok | `ms=0.039/100 bytes=944/1000 api=2/3 frames=0/0 widgets=0/0` |
| `reportDiagnostics` | frame | ok | `ms=3.465/32 bytes=850628/1829400 api=1283/2238 frames=1/1 lines=141/224 widgets=0/0` |
| `reportWindowList` | frame | ok | `ms=0.525/32 bytes=3111/3200 api=2/3 frames=0/0 lines=3/4 widgets=0/0` |
| `reportList` | frame | ok | `ms=1.945/32 bytes=143697/144000 api=0/0 frames=0/0 lines=240/240 widgets=0/0` |
| `testModeStart` | transition | ok | `ms=1.434/32 bytes=118796/120400 api=352/360 columns=7/8 frames=1/1 widgets=0/0` |
| `simStart` | transition | ok | `ms=2.707/32 bytes=683130/698900 api=315/322 columns=7/8 frames=38/38 widgets=0/0` |
| `loginInit` | frame | ok | `ms=1.702/32 bytes=46735/47400 api=417/426 columns=0/0 frames=0/0 widgets=0/0` |
| `loginWindowSteps` | step | ok | `ms=1.534/10 bytes=1029253/1038900 api=799/800 steps=3/=3 columns=0/0 frames=82/84 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20270101-125651`](20270101-125651/) — **this run's measurement, not its diff.** Max CCN **15** across 7071
functions, **0** of them warned on; 31 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/Database_Migrations.lua` | 1180 | **On notice, newly crossed by growth.** 973 → 1050 with the v23 step (FS-MM-FLIP). One ladder, with a natural peel at the skin steps (v20 onward) if it grows again. |
| 1000–1500 (on notice) | `core/Diagnostics.lua` | 1038 | **On notice, newly crossed by growth.** 998 → 1033 with AD-79-MM (5cab14d), when the window list and the three debug probes moved onto `D:Report`. The per-issue probes are already peeled into `Diagnostics_*` files, which is the seam if it grows again. Re-check at 1300. |
| 1000–1500 (on notice) | `locales/enUS.lua` | 1399 | **On notice, crossed by growth, and it is a flat table rather than code.** 990 lines when first ruled, 1039 when it crossed, 1056 at `20260926-193124`: the 2026-09-23 remediation routed every user-facing slash line through `NS.L` with a plural (MM-22), named unknown windows and empty renames (MM-06), the chat-sender refusal (MM-04) and the enable/disable wording (MM-15). One `L[...]` key per line and no control flow, so its size is the addon's string count, not tangle; `layout-§1` still binds it. The seam, if it needs one, is a second locale file for the diagnostics and debug-console strings, which no player-facing path reads. Re-check at 1300. **Past its 1300 re-check at the 2.1.0 release run [`20261217-222709`](20261217-222709/)** (1311 → 1386: Insights, row animations, the fade, the title-bar ruling and the TS strings). Still a flat table; the diagnostics-strings split this cell names is owed before the next release. Reads 1399 at the 2.3.0 release run [`20270101-103345`](20270101-103345/) (1387 → 1399: new and reworded setting strings); the split is still owed. |
| 1000–1500 (on notice) | `modules/Aggregator.lua` | 1366 | **On notice, peeled in MM-ATS-03 (the 2026-09-26 automated-tests sweep, ATS-12).** 2122 → 1331 on 2026-09-09 (identity mode and the correlation rectangle left for `Aggregator_Identity.lua` / `_Preview.lua`), grown back to 1432, then 1432 → 1230: the orderings (`reverseRows`, `orderByProvider`, `orderByValue`, `orderByName`, `orderByRoster`) and the row cap (`ApplyRowLimit`, `SelfPinIndex`) moved to `modules/Aggregator_Order.lua` (275 lines), a pure move over the `Aggregator._order` seam, which carries only `UNRANKED` out. None of them reads a pass table, so the pipeline was not cut inside: the ladder that picks an ordering (`applySortMode`) and Build stayed. Re-check at 1400; the source-admission helpers (`owningMember` to `rowForSource`, about 310 lines) are the next seam. |
| 1000–1500 (on notice) | `modules/HeaderControls.lua` | 1052 | **On notice, newly crossed by growth.** 804 → 1007, mostly AD-86-MM (b42307c, 7de981e: both title bars on `W.HeaderButtons`) and the SR-MM title-bar tooltips (5fc0442). Feature growth, not tangle. Re-check at 1300. 1007 → 1054 at the 2.1.0 release run [`20261217-222709`](20261217-222709/) (MM-137's fold mark, TB-MM); under its 1300 re-check. |
| 1000–1500 (on notice) | `modules/Provider.lua` | 1107 | **On notice, crossed by growth rather than by a peel.** 924 lines when first ruled, 1056 when it crossed, 1084 at `20260926-193124` — the roster/spec identity work. With `core/Database.lua` and `locales/enUS.lua` it is one of three band entries that arrived by growth; the rest are post-peel residue settling, and a module getting bigger is the direction that matters. Its suite, one file exactly on the 1500 cap when this was first ruled, is now three: `tests/test_provider.lua` (773), `tests/test_provider_fields.lua` (305) and `tests/test_provider_recap.lua` (456). Re-check at 1200. |
| 1000–1500 (on notice) | `modules/Row.lua` | 1342 | **On notice, peeled in MM-ATS-02 (the 2026-09-26 automated-tests sweep, ATS-12).** 1446 → 1226: the cell outline (`BORDER_SIDES`/`BORDER_ANCHOR`, `cellBorderColor`, `borderThickness`, the flat and art paths, `Cell:ApplyBorder` and `Cell:ApplyEntryBorderColor`) moved to `modules/Row_Border.lua` (256 lines), a pure move that reaches back only for `Cell`, `RGBA`, `ClassRGB` and `borderEdge` through `NS.RowInternals`. The outline was taken rather than the value cell this cell used to name, because the value cell (`barInterpolation`, `fillBar`, `Cell:SetValue`, `Cell:Clear`, about 157 lines) would have left the parent near 1290, over the item's 1250 target, and it is the secret-handling hot path the header's rules are written around. Still on the refresh path and still where identity, spec-icon and pet-fold changes land. Re-check at 1400; the value cell is the next seam. |
| 1000–1500 (on notice) | `modules/Tooltip.lua` | 1312 | **On notice, post-peel residue.** 2774 → 1167; the four builders and the line drawing left for `Tooltip_Builders.lua` / `Tooltip_Lines.lua`. What remains is the secret-safe primitives, which is the half that must not be touched casually — 333 lines of headroom is ample for a file nothing routinely adds to. Re-check at 1400. |
| 1000–1500 (on notice) | `modules/Tooltip_Builders.lua` | 1050 | **On notice at birth**, which a peel makes ordinary: it landed at 1030 because the seam was drawn for what a reader can hold, not at a line count, and reads 1033 at `20260926-193124`. It is the half a feature adds to, so it is the likelier of the pair to grow. Re-check at 1400. |
| 1000–1500 (on notice) | `modules/Window_Header.lua` | 1461 | **On notice at birth.** 1184 from the peel, 1227 at `20260926-193124`. It has an obvious further seam if it ever needs one — the column-header buttons and the sort-arrow ladder are a coherent ~500 lines — so this file has an answer ready rather than a problem. Re-check at 1400. **Past that re-check and 24 lines under the cap at `20261104-042118`** (1457 → 1476 with R5-MM1's band paint): the column-header seam is owed before anything else lands here. Reads 1461 at the 2.1.0 release run [`20261217-222709`](20261217-222709/) (1459 → 1461), 39 under the cap; the column-header seam is still owed. |
| 1000–1500 (on notice) | `settings/Schema.lua` | 1122 | **On notice, peeled 2026-10-31 (FX-MM-SIZE).** 1473 → 1101 at the page boundary this cell named: the Visibility, Columns and General pages, the generated palette and the two passes moved to `settings/Schema_General.lua` (397), and a dump of `NS.Schema` is identical before and after. Re-check at 1400. |
| 1000–1500 (on notice) | `settings/Schema_Compose.lua` | 1488 | **On notice, peeled 2026-10-31 (FX-MM-SIZE).** 1470 → 1308: the dropdown vocabularies moved to `settings/Schema_Vocab.lua` (248), a cleaner cut than the `dress()` table this cell used to name, because they read only the locale and the constants. It still grows with new *kinds* of control rather than with new settings. Re-check at 1400. **Past its 1400 re-check at the 2.1.0 release run [`20261217-222709`](20261217-222709/)** (1391 → 1407: MM-62's animation rows, TB-MM, TS-25). 93 lines under the cap; the next peel is owed before it takes another control kind. **12 lines under the cap at the 2.3.0 release run [`20270101-103345`](20270101-103345/)** (1407 → 1488: the 2026-12-30 settings review, mostly graying the border rows in D-7 and D-12). The peel is still owed, before this file takes another line. |
| 1000–1500 (on notice) | `settings/Slash.lua` | 1040 | **Newly crossed at the 2.1.0 release run [`20261217-222709`](20261217-222709/).** 987 → 1018 with MM-61's `/mm insights` verb (+31). One handler per verb, so the size is verb breadth rather than tangle. The seam, if it grows, is a per-family file (window verbs, sim and test verbs). Re-check at 1300. |
| 1000–1500 (on notice) | `tests/perf.lua` | 1065 | **Newly crossed at the 2.1.0 release run [`20261217-222709`](20261217-222709/).** 942 → 1044 with MM-62's rerank20 / rerank20NoAnim scenario (+99) and MM-137's applyConfig mark check (+3). Not a suite but the scenario list; each scenario is self-contained, so the seam is a `tests/perf_*.lua` split by subject. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_aggregator.lua` | 1437 | **On notice.** 1840 → 1255 behind its module's peel, 1279 at `20260926-193124`; MM-ATS-03's `modules/Aggregator_Order.lua` peel moved no cases out of it. It was in the band before the peel too. Re-check at 1450. |
| 1000–1500 (on notice) | `tests/test_database_migrations.lua` | 1120 | **On notice, newly crossed by growth.** 981 → 1000 with the case count unchanged at 48: MM-A1's v21 reset widened existing cases. One coherent subject, the migration walk in `core/Database_Migrations.lua`, so the size is case count rather than tangle. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_disabled.lua` | 1387 | **On notice, newly crossed by growth.** 940 → 1125: MM-1, MM-2's per-event Disabled 6 proof (d31b14d) and the O.SkinNoticeArm adoption cases (f11e8f2, 35941c2). Case count rather than tangle; one subject, the disabled and stood-down addon. Re-check at 1300. **Past its 1300 re-check at the 2.3.0 release run [`20270101-103345`](20270101-103345/)** (1148 → 1387: MM-A-44, MM-A-45, MM-A-46, MM-A-50 and MM-A-53). Still case count on one subject. The seam is the stand-down and stand-up cases, for a sibling file. Re-check at 1450. |
| 1000–1500 (on notice) | `tests/test_export_modal.lua` | 1028 | **Newly crossed at the 2.3.0 release run [`20270101-103345`](20270101-103345/).** 945 → 1028 with MM-171's sample-export mark (+83). Case count, one subject (the export window), not tangle; it drives `modules/Export.lua` (993). The sample-mark cases are the seam for a sibling file if it grows again. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_headercontrols.lua` | 1327 | **On notice, and never peeled** — 1159 when first ruled, 1177 at `20260926-193124`. It mirrors `modules/HeaderControls.lua` (1007 at `20261209-220754`), which is under the cap. Named here so the band reads as measured rather than as a list of things the peels produced. Re-check at 1400. |
| 1000–1500 (on notice) | `tests/test_launchersetup.lua` | 1118 | **On notice, newly crossed by growth.** 922 → 1074, 50 → 56 cases: MM-02's Show window binding cases (+127) and MM-KB's section. It pins `core/LauncherSetup.lua` (364) through the real slash verbs, so the size is case count rather than tangle. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_roster.lua` | 1015 | **On notice, newly crossed by growth.** 904 at the 1.1.0 release run, 1014 here: MM-03 added the partial-roster cases (+78 net) and DL-MM-02 the debug-coverage cases (+32). It mirrors `modules/Roster.lua` (764), which is nowhere near the cap, so the size is case count rather than tangle. The seam, if it needs one, is the partial-rebuild block leaving for a `tests/test_roster_partial.lua` sibling. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_row.lua` | 1242 | **On notice, peeled.** 1490 → 1223 in `f382f23`: the mouse hand-off and inside-a-breakdown cases (15) moved to `tests/test_row_mouse.lua` (324 lines), mirroring `modules/Row.lua`'s mouse-handler section; a pure move, case names unchanged. 1223 → 1229 in MM-ATS-02, when the static R3 getter scan widened to `modules/Row_Border.lua` so the outline's peel did not carry it out of the gate (same case, same name). 271 lines of headroom. It no longer has to peel in lockstep with `modules/Row.lua` (1226). Re-check at 1400. |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1484 | **On notice.** 1573 → 1098 behind the path-machinery peel, grown back to 1354 at `20260926-193124`, 46 lines short of its re-check. Re-check at 1400. **Past its 1400 re-check** (1466 → 1472 at the 2.1.0 release run [`20261217-222709`](20261217-222709/), 28 lines under the cap). A peel along the page boundary `settings/Schema.lua` was cut on is owed before the next release. **16 lines under the cap at the 2.3.0 release run [`20270101-103345`](20270101-103345/)** (1472 → 1484: the new settings of the 2026-12-30 review). The peel is still owed, before another case lands here. |
| 1000–1500 (on notice) | `tests/test_schema_paths.lua` | 1038 | **On notice, newly crossed by growth.** 991 → 1001 as the settings seam moved onto `LibKa0s-Schema-1.0` minor 2 (MM-14, issue #52) and the minimap row's CLI path was renamed (MM-16). It mirrors `settings/Schema_Paths.lua`, which went *down* (982 → 863) in the same work, because the machinery the suite used to pin is the library's now. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_tooltip_deaths.lua` | 1466 | **On notice at birth.** 1391, the largest of the four files `tests/test_tooltip.lua` became, and deliberately so: the death-event block is one coherent subject (issue #1) and splitting it further would stop mirroring the module. Re-check at 1470. |
| 1000–1500 (on notice) | `tests/test_tooltip_lines.lua` | 1012 | **On notice, newly crossed by growth.** It carries the spell-line cases of its module; the run's skin cases took it past 1000 (FS-MM-FIX). Re-check at 1200, with the same seam by builder its sibling files were cut along. |
| 1000–1500 (on notice) | `tests/test_visibility.lua` | 1054 | **On notice, newly crossed by growth.** 986 → 1054 with PF-MM-01 (8fb7196, c6d11e9): three cases pinning the forced-show override suffix on `Evaluate`'s debug line. Flat case list mirroring `modules/Visibility.lua`; the forced-show cases are the seam for a `tests/test_visibility_forced.lua` sibling if it grows again. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_window.lua` | 1174 | **On notice, peeled 2026-10-31 (FX-MM-SIZE).** 1472 → 1132: the BuildLayout and throttle-clamp cases moved to `tests/test_window_layout.lua` (413); a pure move, case names unchanged. Re-check at 1400. |
| 1000–1500 (on notice) | `tests/test_window_header.lua` | 1487 | **On notice, peeled.** 1494 → 1177 in `f382f23`, along the seam this cell named: the sort cases and the sort-arrow ladder (16) moved to `tests/test_window_header_sort.lua` (410 lines); a pure move, case names unchanged. What is left is the header band proper. Re-check at 1400. **Past its 1400 re-check and 13 lines under the cap at the 2.1.0 release run [`20261217-222709`](20261217-222709/)** (1385 → 1487: MM-137, MM-61, TB-MM, FF-3, TS2-3). The fold and marker cases are the seam; peel them before anything else lands here. |
| 1000–1500 (on notice) | `tests/test_window_placement.lua` | 1121 | **Newly crossed at the 2.1.0 release run [`20261217-222709`](20261217-222709/).** 993 → 1121 with R8B-GRIP's lock-and-grip cases (+128 net). Case count, one subject (placement, the fold and the grip). The grip and fold cases are the seam for a sibling file if it grows again. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/wow_mock.lua` | 1426 | **On notice, 107 lines of headroom.** 2270 → 1466 with the secret simulator and the frame model out to `mock_secrets.lua` / `mock_frame.lua`, 1393 at `20260926-193124`. It is not a suite; every `tests/test_*.lua` suite runs against it, so it is also the file where a mistake is a whole-repo red. The peel left it as the builder the kit's README describes, and the next thing added to it should probably go to a third sibling instead. Re-check at 1480. |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

