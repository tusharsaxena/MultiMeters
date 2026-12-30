# Dependencies — Ka0s Multi Meters

What you need installed to build, run, test or release this addon. Commands are for
**WSL2 / Ubuntu** (the collection's development environment). How to *verify* the addon once you are
set up is `docs/testing.md`; this file only covers *what to install*.

Every entry says what needs it and how that is known. Anything only plausibly required is marked as
such rather than listed as a requirement.

## Runtime (in-game) — what a player needs

- **World of Warcraft (Retail), patch 12.0 or later.** Single `## Interface: 120107` line in
  `MultiMeters.toc` — Retail only.

  The version floor is a real requirement, not the usual boilerplate: this addon reads
  `C_DamageMeter`, which does not exist before 12.0. On an older client
  `NS.Compat.IsDamageMeterAvailable()` returns false and the window renders its "meter unavailable"
  prompt instead of rows — it degrades rather than erroring, but it shows nothing useful.

- **Blizzard's built-in damage meter, enabled.** Evidence:
  `C_DamageMeter.IsDamageMeterAvailable()` at `core/Compat.lua`, consumed by
  `modules/Provider.lua`. Every statistic comes from it; this addon does not read the combat log.
  When it is unavailable the addon surfaces Blizzard's own `failureReason` in the window.

- **Large data: none** (performance-§14). No LoadOnDemand data addon (no ForeverDB), no embedded data
  file past the step budget (the largest Lua file is `locales/enUS.lua`, 97 KB) and no SavedVariables
  table that is walked or indexed as play grows. `docs/performance.md`, *Large data*, says so too.

- **Nothing else.** Every library is vendored under `libs/` and committed (library-stack), so the
  player installs no separate library addon. `## OptionalDeps:` names the vendored libs for load
  ordering, not as things to download.
  Ace3: WoWUIDev/Ace3@ac3d1225 (untagged master; LibKa0s#76).

## Development — the contributor toolchain

| Tool | Version | Needed for | Evidence |
|---|---|---|---|
| `lua5.1` (+ `luac`) | **5.1 exactly** | the headless suite, `lua tests/run.lua` | `tests/_kit/loader.lua` uses `setfenv` |
| `luacheck` | any recent | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`, the other half of the green gate | `.luacheckrc` at the repo root |
| `ka0s-bounded` | the dev-copilot plugin's | `~/.claude/dev-copilot/bin/ka0s-bounded`, the bounded runner `luacheck` goes through, because `luacheck` loads no kit and so bounds nothing itself | testing-§15; the dev-copilot plugin installs it |
| `lizard` | any recent (verified with 1.24.0) | the `complexity` suite of `tests/_kit/run-automated-tests.sh` | `tests/_kit/run-automated-tests.sh` invokes `lizard` over the sighted shadow `tests/_kit/lizard_sighted.lua` builds and checks function-count parity, because `lizard` alone is blind in Lua (automated-tests-§3) |
| `git` | any recent | the headless suite itself, vendoring, `diff -r` against the LibKa0s repo, and the runner's own provenance stamp | `lua tests/run.lua` shells out to `git ls-files` (`tests/test_doc_structure.lua`'s `trackedMarkdown`, `tests/test_lintconfig.lua`'s `trackedLua`, `tests/test_texture_paths.lua`'s `trackedAuthoredLua`), so the green gate needs it; library-stack-§7; `tests/_kit/run-automated-tests.sh` calls `git describe` / `git rev-parse` / `git status --porcelain` |
| `bash` | **4.x or later** | `tests/_kit/run-automated-tests.sh` — the whole automated-test bundle | its shebang is `#!/usr/bin/env bash`, and it declares an associative array (`declare -A ST DUR NOTE`), which `dash`/POSIX `sh` has no syntax for |

**Lua 5.1 is a requirement, not a preference.** The harness sandboxes each source file with
`setfenv`, which was removed in 5.2 — "5.2 will probably work" is false and costs an hour to
disprove.

**`bash` is a requirement too, for the same kind of reason.** The runner keeps its four suites'
status, duration and note in associative arrays; running it under `sh` fails at `declare -A` before
a single suite starts. `lua tests/run.lua` and `ka0s-bounded luacheck .` — the green commit gate — need no shell
beyond the one you typed them into, apart from the POSIX `sh` the kit's `os.execute` and `io.popen`
reach on every run (the `git ls-files` scans above and the bounding guard go through it). `--jobs`
also starts its shards through it, and `--jobs auto` reads `nproc` and `/proc/meminfo`
(`tests/_kit/framework.lua`). Ubuntu's base install has both `sh` and `nproc`.

```sh
# Lua 5.1 and luacheck
sudo apt-get update
sudo apt-get install -y lua5.1 luarocks
sudo luarocks install luacheck

# lizard — via pipx, NOT pip. Ubuntu 24.04 marks its Python EXTERNALLY-MANAGED (PEP 668),
# so `pip install lizard` fails; pipx installs it into its own venv and puts it on PATH.
sudo apt-get install -y pipx
pipx ensurepath          # then open a new shell, or: source ~/.bashrc
pipx install lizard

# verify — each of these must print a version
lua5.1 -v                # Lua 5.1.5 …   (if `lua` is not 5.1, use lua5.1 explicitly)
luacheck --version
lizard --version
git --version
bash --version         # GNU bash, version 4.x or 5.x — Ubuntu ships one by default
```

Versions are named only where a version matters: `lua5.1` is hard, and `lizard` and `luacheck` are
"any recent", where pinning would be false precision. `lizard` stays "any recent" even though its
Lua reader is blind in known places, because the kit's sighted complexity suite checks
function-count parity on every run: a `lizard` that reads differently shows up as a parity failure
(a blind file), not as a quiet pass, so no pin is needed to catch it (documentation-§7,
automated-tests-§3).

## Release / assets

**Nothing.** There is no packaging step here that needs a tool, and no asset in this repo is
generated at build time.

The header-control icons and the monospace face used to need a graphics stack -- Python, Pillow,
numpy and `gh`, for `tools/artwork/icon_cleaner.py`. **Both the art and the tool moved into LibKa0s**
(v1.9.1, `LibKa0s-Media-1.0`), so this addon carries them as part of the vendored payload and
regenerating them is that repo's job and that repo's toolchain -- see
[LibKa0s' own DEPENDENCIES.md](https://github.com/tusharsaxena/LibKa0s/blob/master/DEPENDENCIES.md).
Nothing here reads a PNG or writes a TGA any more. The payload carries only the icons this addon
declares on the CLAUDE.md `LibKa0s icons:` line, not the library's whole catalog: the re-vendor
prunes `libs/LibKa0s/media/icons/` to that line with the library's own `tools/prune-icons.lua`.

Two directories of assets are still in this repo and neither needs a tool.
`media/logos/multimeters.logo.tga` is what `Constants.LOGO` points the settings landing page at,
and `media/logos/multimeters.logo.128.tga` is `Constants.LOGO_128` — the icon the TOC's
`## IconTexture`, the minimap button and any broker display all draw, all three from that one path
(`launcher-§4`). Both are cut from the .png and .jpg masters beside them, which are excluded from
the package by `.pkgmeta`.
`media/screenshots/` holds the CurseForge showcase: `showcase.json` (the shot list and slide copy),
the in-game captures and their cleaned and cropped cuts under `captures/`, and the rendered deck
under `showcase/` (six slides, the deck as an animated WebP and GIF, each regular and hi-res, and the
social preview). The dev-copilot plugin's `/dev-copilot:wow-screenshot-showcase` builds the deck with
its own toolchain, so nothing in this repo needs one, and the README embeds the slides and the WebP from
CurseForge's own CDN rather than from this repo.

## Am I set up correctly?

```sh
lua tests/run.lua                                                       # the suite — must be green
lua tests/run.lua --jobs auto                                           # the same, sharded — must be green
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .                       # must be 0 warnings / 0 errors
bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle   # the complexity report (release-time)
```

See `docs/testing.md` for what those commands mean and when each is run.
