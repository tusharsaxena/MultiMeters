Delta: LibKa0s v1.130.1 -> v1.131.0

# 01 — Delta (MultiMeters)

Written 2026-12-10 on branch `feat/2026-12-10-perf-findings` (item PF-RV-MM of Ka0sAddonsCommonTasks
`docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`), following `/dev-copilot:wow-revendor-libka0s` (dev-copilot
2.14.0). Library tag v1.131.0 (commit `1eb4f011`), a **local** tag: it is cut on the run branch and pushed
only at finalize (`git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints nothing). Extracted with
`git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools`, never from the working tree. Written before the
copy.

The run brief pre-decides the scope: the delta is PF-LK-01 (Perf report line), PF-LK-02 (TooltipBlock
parent) and PF-LK-04 (skin picker close default). Nothing else is adopted.

## Step 0 — pre-flight

Run for this addon. Its newest single-tag bundle, `2026-12-10-v1.130.1/`, states base v1.130.0, and the
provenance line before its re-vendor `0fd20cf` named v1.130.0. **ok**, no correction owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 62:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1 (MIT).
diff -rq --strip-trailing-cr <v1.130.1>/LibKa0s libs/LibKa0s   # only the pruned icons and media/sounds/callout
diff -rq --strip-trailing-cr <v1.130.1>/testkit tests/_kit     # clean
```

The payload is v1.130.1's. **Base: v1.130.1.** `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` lists 8
commits (`86dfe54f` the v1.130.1 merge, `247cee3e` PF-LK-01, `075790de` PF-LK-02, `75db4188` PF-LK-04,
`889da520` and `7b1687f1` review fixes, `034cfdcb` and `1eb4f011` PF-LK-03). Under the two payload folders
`git -C ../LibKa0s diff --stat v1.130.1 v1.131.0 -- LibKa0s testkit` moves four files:
`OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua`, `TooltipBlock.lua`. The kit does not move.

## 3b — actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches v1.130.1 file
for file (the 3a payload diff is clean). Line and bytes agree.

## 3c — per-file minor delta

The spec's loop over the tag's `LibKa0s.xml`; every file not listed here is unchanged.

| File | old | new |
|---|---|---|
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 12` | `PICKER_MINOR = 13` |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 2` | `QUEUE_MINOR = 3` |
| `Perf.lua` | `"LibKa0s-Perf-1.0", 17` | `"LibKa0s-Perf-1.0", 18` |
| `TooltipBlock.lua` | `"LibKa0s-TooltipBlock-1.0", 2` | `"LibKa0s-TooltipBlock-1.0", 3` |

No file is new or removed. No cross-major skew, no `NEEDS_*` floor rises.

## 3d — both diffs, before the copy

Content and bytes against the tag differ only in the four files above, the icons this addon does not
declare (`Only in <tag>/LibKa0s/media/icons`) and `media/sounds/callout` (no `LibKa0s sounds:` line, so
none, by the kit's rule). The kit: clean both ways. No fork.

## 3e — consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`:
this addon looks up 28 majors, including `LibKa0s-Options-1.0` (the skin picker, `core/SkinSetup.lua`) and
`LibKa0s-Perf-1.0` (`core/PerfSetup.lua`). It does **not** look up `LibKa0s-TooltipBlock-1.0` (no
`TooltipBlock` reference outside `libs/` and `tests/_kit/`).

## 3f — kit revision

`Kit.VERSION = 74` in both the tag and `tests/_kit/framework.lua`. The kit does not move; both payloads
still travel in one commit.

## 3g — contract delta

Majors that moved and that this addon consumes: Options (OptionsSkinPicker 13, OptionsSkinPickerQueue 3)
and Perf (18). TooltipBlock moved but is not consumed.

- **Perf 18** (`docs/api/Perf/version-18.1.1.14-docs.md`): `P.FormatReport` adds `(no bucket fired)` under
  an empty bucket table. No member, argument or record field moves. No test here pins an empty report's
  line count (`grep -rn 'no bucket fired' tests` finds nothing outside the kit).
- **OptionsSkinPicker 13 / Queue 3** (`docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`):
  every player close settles a store whose `spec.get` answers no skin on `Skin:DefaultSkin()`, through
  `spec.set`; `O.HideSkinPicker()` marks the close quiet and settles nothing. Host-supplied members on this
  seam: `get = NS.SkinChoice`, `set = NS.WriteSkinChoice`, `onClose`, `preview` (`core/SkinSetup.lua`
  `NS.SkinPickerSpec`). `NS.SkinChoice` answers `stored("skin.skin") or NS.DEFAULT_SKIN`, and
  `NS.DEFAULT_SKIN` is `Skin:DefaultSkin()` (`core/SkinSetup.lua:126`, pinned by `tests/test_skinsetup.lua`).
  So `get` never answers no skin; the settle is a no-op here and the close already wears the client default.
  `NS.WriteSkinChoice(source, skin)` matches the settle's call shape. `NS.HideSkinPicker` (the host's own
  close) goes through `O.HideSkinPicker`, which now marks it quiet: consistent with this addon's `quietClose`.

**Blockers: none.**

## 3h — tags vendored and never recorded

The spec's listing (vendored versus recorded since the store's horizon) prints nothing. No span bundle.

## 3i — the icon declaration

Kept unchanged, directly under the provenance line:
`LibKa0s icons: chat, ph:chat-text, chevron-down, chevron-up, clear, close, confirm, copy, expand, export, eye, info, lock, minimise, move, reset, segment, settings, sort-down, sort-up, spreadsheet, unlock, volume-high.`
No candidate draws a new name. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`,
WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j — tests that assume the whole icon folder

`tests/test_mediasetup.lua` and `tests/test_options_panel.lua:889` open declared icons only; they passed on
v1.130.1 with the same declaration. Not a blocker.
