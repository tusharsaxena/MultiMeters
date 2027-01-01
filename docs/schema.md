# Saved variables and the settings schema

Two saved-variables are declared in `MultiMeters.toc`:

| Global | Owner | What it holds |
|---|---|---|
| `MultiMetersDB` | AceDB-3.0, assembled in `core/Database.lua` | every setting — the window registry, the id counter, the minimap table, and the account-wide schema version |
| `MultiMetersPerfDB` | `LibKa0s-Perf-1.0`, wired in `core/PerfSetup.lua` | `/mm perf` A/B capture records |

`MultiMetersPerfDB` sits **outside** the profile tree on purpose, and it is not merely "a second
table for tidiness". A capture record is diagnostics, not configuration: it describes one measured
session on one machine, and it means nothing under a different profile. Folding it into
`db.profile` would make a profile switch appear to delete captures and a profile copy appear to
duplicate them, and it would put library-owned bytes inside the tree `NS.ValidateSchema` and the
Defaults sweep both walk. Nothing in this addon reads or writes it directly — the library owns its
shape, and deleting it loses captures and nothing else.

Everything below is about `MultiMetersDB`.

---

## `db.global` — account-wide

```lua
db.global = {
    schemaVersion = 30,    -- as stored; the runner's target, NS.SCHEMA_VERSION (the default is 0)
    roster = { byGuid = {}, pets = {} },   -- the remembered roster; learned data (+ count, stored)
    minimap = { hide = false },            -- LibDBIcon-1.0 owns this table's shape
    skinNotice = nil,      -- written on first use only; no AceDB default (named non-setting state)
}
```

**`skinNotice` is named non-setting state** (`architecture-§5`: recorded data), so it carries no row
and no register row. It is a number, the one-time skin notice version this account has seen
(LibKa0s `O.SkinNotice`, OptionsSkinPicker minor 9): its one owner is `core/SkinSetup.lua`, and its
only writer is that file's `noticeStore.set`, which LibKa0s's `O.SkinNotice` calls when this addon
shows the notice and when it records another addon's claim, the stood-down record path included
(`NS.MaybeShowSkinNotice`). It has **no AceDB default**, so an account that never saw a notice stores
nothing. It is account-wide so a profile switch never shows the notice twice.

**`roster` is named non-setting state** (`architecture-§5`: learned data), so it carries no row and
no register row. It is the map of everyone the live group build has seen since the last meter reset,
and every pet-owner link, kept so a player who has left the group stays on a meter that still holds
their numbers. The player authors none of it. Its one owner is `modules/Roster.lua`: `build()` and its
`linkPetOf` record into it on the lazy rebuild after a roster invalidation, and `Roster.Forget`
clears it on `METER_RESET` with one traced line (`debug-logging-§8`). `remembered()` only creates the
empty containers on first read, and the AceDB defaults ship them. It is account-wide because it
describes the client's meter data, which no one profile owns.

**It is bounded** (MultiMeters-R-08). `count` is the number of remembered members, kept beside
`byGuid` so the bound never walks the map or applies `#` to a hash; when a COMPLETE build leaves it
above `4 * Const.MAX_ROWS` (160), the build drops every member not in the live group and every pet
link to one of them, and recounts. `count` is deliberately not in the AceDB defaults: a declared `0`
would be backfilled over a populated legacy map, so `remembered()` counts a map stored without one
once, by walk. The bound is a prune rather than a forget at login because the meter's data survives a
full logout (INSTALL-5 in [smoke-tests.md](smoke-tests.md#install)).

The version is **addon-wide rather than per-profile** (`savedvariables-§1`), so a migration runs
once per account instead of once per profile. `NS:RunMigrations()` walks it forward one step at a
time out of the `migrations` table in `core/Database_Migrations.lua`, and is called from `NS:InitDB()` and
again from every AceDB profile callback (changed / copied / reset).

**The runner owns the stamp** (`savedvariables-§1`). The defaults declare `schemaVersion = 0`,
meaning unstamped, and never the current version: AceDB's logout strip removes a stored value equal
to its default, and its defaults merge backfills a declared default onto a legacy account that stored
none, so a current-version default would erase the stamp at every logout and make a legacy account
read as migrated. An account reading 0 is a fresh install or a legacy one, and walks from v1, which is
safe because every step is idempotent against a fresh default profile. A step never writes the stamp;
the runner advances it to N+1 only after `migrations[N]` returned, so a step that raises leaves the
stamp where it was and the next load retries it. `tests/test_migrations.lua` pins all of this.

**Twenty-nine steps are wired today**, `migrations[1]` through `migrations[29]`, walking an account from
the shipped v1 shape to v30. Each is one line of the header block at the top of
`core/Database.lua`, the version's home, and each is named where the key it moved is documented below:

| Step | What it does |
|---|---|
| v1 → v2 | every column becomes one uniform width |
| v2 → v3 | the three row-icon toggles collapse into one |
| v3 → v4 | the export channel `AUTO` is retired |
| v4 → v5 | `mergePets` and `throttle` lift from per-window to addon-wide |
| v5 → v6 | the two row-background keys nothing ever read are pruned |
| v6 → v7 | four class-color booleans become three-way color modes |
| v7 → v8 | the four header keys that restated what was on screen are pruned |
| v8 → v9 | the color mode comes off the title bar's background |
| v9 → v10 | the `CURSOR` tooltip anchor is retired |
| v10 → v11 | the color mode comes off the title bar's text |
| v11 → v12 | the column array stops being a chosen subset and becomes the full catalog, ticked |
| v12 → v13 | the old title-bar toggle `frame.titleBar` is pruned (it moved onto `header.show` until v29 → v30 retired that key), and the two control color booleans become modes |
| v13 → v14 | the addon-wide `master.locked` is carried onto every window's own `frame.locked` (a stored `true` locks every window) and pruned from every profile; see [`master`](#master--the-addon-wide-master-controls) |
| v14 → v15 | LibDBIcon's `minimap` table moves from the profile to the global store, carrying `hide` **and** `minimapPos` so an adopted button keeps the angle the player dragged it to; the profile key is pruned. See [`minimap`](#minimap--and-it-lives-under-global) |
| v15 → v16 | every window of every profile moves its two collapse keys onto the US spelling, `frame.minimized` and `frame.showMinimize`; a US key already stored wins, and the old keys are pruned |
| v16 → v17 | every window of every profile still holding the header's old shipped values moves onto the Ka0s DPS Race match: `header.outline = "OUTLINE"` with `shadow = false` (as a pair) → `"NONE"` / `true`; a `"custom"`-mode white `frame.controlColor` → 0.7/0.7/0.72; `frame.hoverReveal = true` → `false`; `frame.controlSize = 16` → 18. Any other value is left alone. See [`header`](#header--the-strip-above-the-rows) |
| v17 → v18 | every window of every profile still on the old shipped `header.height = 18` (a 22px bar to the divider) moves to 26, Ka0s DPS Race's 30px title bar. Any other height is left alone. A step of its own because v17 had already run on accounts that tried the first header-match build. See [`header`](#header--the-strip-above-the-rows) |
| v18 → v19 | every window of every profile still on the old shipped `frame.height = 220` (nine rows under the 30px bar) moves to 228, which fits ten again. Any other height is left alone. See [`frame`](#frame--the-standalone-window) |
| v19 → v20 | the one-time HUD reset onto the skin (skinning-§6, the owner's ruling O2): every window of every profile has its eight "Use the skin's ..." companions (`header`, `columnHeader`, `text`, `tooltip` `.fontFromSkin`; `bars.textureFromSkin`, `tooltip.barTextureFromSkin`; `bars.borderStyleFromSkin`, `tooltip.barBorderStyleFromSkin`) set on through LibKa0s-Skin-1.0's `ResetToSkin`, one call per window; the list names each companion, so `ResetToSkin` (Skin minor 8) sets an absent one with no seeding first. The picks themselves are kept, and no color, size, outline or thickness is touched. It runs once: a companion turned off afterwards stays off |
| v20 → v21 | the one-time chrome reset onto the skin (the skinning rollout's MM-A1, the owner's ruling R-3): every window of every profile has its five chrome color modes (`frame.backdropColorMode`, `frame.borderColorMode`, `header.colorMode`, `frame.controlColorMode`, `frame.controlHoverColorMode`) set to `skin`, whatever they were, and `header.bgColorFromSkin` set on. The stored colors, `frame.borderStyle` and `frame.borderSize` are kept, so a mode set back to Custom draws them again. A group absent from a stored window is left to `EnsureWindowShape`, whose template ships the same values. It runs once: a mode changed afterwards stays changed |
| v21 → v22 | the font flags onto From skin (LibKa0s v1.82.0, ruling D-07; the skin fonts run's Addendum 01): every window of every profile has each flag still at the default it shipped (`header.outline`, `text.outline`, `tooltip.fontOutline` and the all-surfaces `fontOutline` at `"NONE"`, `columnHeader.outline` at `"OUTLINE"`) moved to `"@skin"`, which the Skin tab's Font outline answers. A flag the player changed stays. It runs once: a `NONE` picked afterwards is kept. See [The four text surfaces](#the-four-text-surfaces-and-their-color-modes) |
| v22 → v23 | the HUD's colors, borders and shadows onto the skin (FS-MM-FLIP, the owner's rulings of 2026-11-01): every window of every profile has every companion in `Database.FOLLOW_ONCE_KEYS` set and its five font flags From skin, once per profile, recorded in `skin.fullSkinReset`. `Skin.FollowOnce` is the gate, handed no keys, and each window takes `Skin.ResetToSkin` itself, because the dotted walk cannot enter the numeric `windows` array. The runner calls the gate for the active profile on every pass, so a profile made after the stamp takes it too. Stored picks and colors stay, for a player who turns a companion off. |
| v23 → v24 | the title's alignment off the skin (SF-MM-1): every stored window's `header.alignFromSkin` is set false, so titles left-align. |
| v24 → v25 | the deleted Friz becomes Ka0s Ubuntu (R3-FRIZ): LibKa0s v1.85.0 deleted `Ka0s Friz Quadrata TT` (R3-L7) and WoW Default draws `Ka0s Ubuntu` in its place (R3-L6). `Database.RetireFonts` moves every stored string naming the deleted face, at any depth (a window's fonts, the skin's Font override), to `Ka0s Ubuntu` in every profile. Blizzard's own `Friz Quadrata TT` stays. |
| v25 → v26 | no line under the title (R4-SEP, the owner's 2026-11-03 sign-off): the title bar divider and its four settings are gone, so every stored window of every profile has `header.divider`, `dividerThickness`, `dividerColorMode` and `dividerColor` (`Database.DIVIDER_KEYS`) pruned, whatever they held. |
| v26 → v27 | the tooltip opens beside the window (AD-92-MM, the owner's ruling of 2026-11-17, option A): `tooltip.anchor` offers only `BESIDE` and `BESIDE_LEFT`, so every stored window of every profile has its anchor, whatever it held (the eight 3×3 boxes, a `CURSOR` that escaped v10, junk), set to `BESIDE`. The offsets are kept. See [`tooltip`](#tooltip) |
| v27 → v28 | retired (the owner, 2026-11-23): the stamp alone climbs. From 2026-11-20 until then, never released, it put the cell and tooltip swatches on the skin and recorded `skin.swatchesFollow`. |
| v28 → v29 | what that step wrote goes back, in every profile carrying the record: `bars.customColorFromSkin`, `bars.bgColorFromSkin` and `tooltip.barColorFromSkin` go off where on beside a shipped swatch (on beside a pick stays), and the record is cleared. |
| v29 → v30 | the title bar always draws (TB-MM, the owner's ruling D3 of 2026-12-14: "I never want the title bar to be hidden"): Show title bar is gone, so every stored window of every profile has `header.show` pruned, whatever it held, and a window stored with it off comes back shown. The rest of the header block stays. See [`header`](#header--the-strip-above-the-rows) |

Adding a v31 is two edits and no bootstrap change:

```lua
migrations[30] = function(db) ... end       -- core/Database_Migrations.lua; the runner stamps the version
local CURRENT_DB_VERSION = 31               -- core/Database.lua
```

**Bump the version only for a non-additive change** — a rename, a restructure, a type change.
Adding a new leaf setting or a new window config group needs no bump: AceDB's defaults merge
absorbs the profile-level ones and `Database.EnsureWindowShape` absorbs the per-window ones.

### Why normalization is shape-driven and not version-gated

`Database.SeedWindows` runs **unconditionally**, after the version walk, on every Init and every
profile swap. It does not ask "is this account older than v2"; it asks "is this key missing".

That is not belt-and-braces, it is the only question with a reliable answer. AceDB's defaults merge
backfills the declared `db.global.schemaVersion` default onto an account that stored none, so the
version says only "unstamped" and nothing about which keys a stored window already has; and a window
also arrives from a copy, a reset or a hand edit whatever the stamp claims. A version-gated fill would
be skipped, silently, on exactly the window that needed it.

---

## `db.profile` — the profile tree

The whole thing:

```lua
db.profile = {
    enabled      = true,      -- master enable. Off = no window drawn, no provider read.
    windows      = { },       -- an ARRAY of window config tables, in picker order
    nextWindowId = 1,         -- monotonic id source; ids are never reused
    master       = {                   -- options-ui-§15's Master controls tab
        visibility = "always",         -- always | inCombat | outOfCombat | never
        scale      = 1.0,              -- MULTIPLIED into every window's own scale
        alpha      = 1.0,              -- MULTIPLIED into every window's own alpha
                                       -- no `locked`: Lock frame is a view over the
                                       -- windows' own `frame.locked` (v14)
    },
    data         = {                   -- how the meter is read, addon-wide
        mergePets = false,             -- a pet's own row, or added to its owner's
        throttle  = 0.25,              -- seconds between refreshes
    },
    sim          = { stepDelay = 1 },  -- seconds between two simulator steps
    general      = {                   -- the window fade and the library windows' scale
        fade      = true,
        fadeIn    = 0.2,               -- seconds; 0 is no fade
        fadeOut   = 0.2,
        toolScale = 1,
    },
    insights     = { scale = 1 },      -- the Insights window's own scale
    export       = {                   -- how the player last exported a segment
        metric    = "DamageDone",      -- a Constants.STATS key (the first one); reseeded
                                       -- from the exporting window's sort column on open
        channel   = "SELF",            -- a Constants.EXPORT_CHANNELS key
        whisperTo = "",                -- meaningful only while channel is WHISPER
        lines     = 5,                 -- ranked lines per chat export, 1..MAX_ROWS
    },
    skin         = {                   -- the skin this addon wears (skinning-§2), per profile
        source      = "ka0s",          -- ka0s (the Ka0s skins) | eui (EllesmereUI's)
        skin        = NS.DEFAULT_SKIN, -- which Ka0s skin: Skin:DefaultSkin(), "ka0s" (Ka0s Default) on Retail
        ignorePanel = true,            -- the Scope: leave the settings panel the client's
        ignoreFonts = false,           -- the Scope: leave every font the client's (the HUD: each window's pick)
        font        = "",              -- an LSM font key overriding the skin's face; "" = the skin's default
        texture     = "",              -- an LSM statusbar key overriding the skin's bar; "" = the skin's default
        outline     = "hud",           -- the Font outline: hud | all | off
        pickerSeen  = false,           -- the first-run skin picker was closed on this profile
        fullSkinReset = false,         -- the v23 step's record; no row
    },
    -- statColors.* (the per-statistic palette) is stored here too; see its section
}
```

Eleven keys, and that is the design working rather than the profile being thin. A window is an
**instance, not a singleton** (design §6): there are no global display settings, so `frame`,
`header`, `rows`, `bars`, `text`, `icons`, `tooltip`, `visibility`, `columns` and `data` all live
inside one window's config. What is left at profile level is the handful of things that cannot
sensibly differ between windows.

### `skin` — the skin this addon wears

Eight addon-wide keys (`core/SkinSetup.lua`; the 2026-10-29 skinning rollout's MM-01, and
`outline` from the 2026-10-30 skin fonts run's MM-01), each a
`skipRender` row in `settings/Schema_Skin.lua` on the General page, so the defaults resolve, every
reset reaches them (the page's Defaults and Reset all settings put the skin back on Ka0s Default) and
`/mm get|set skin.skin` validates against the registered skins. The library's Skin tab draws
every one but `pickerSeen`, which nothing draws. `outline` is the Font outline (LibKa0s v1.82.0, Skin
minor 9, ruling D-06): `hud` text only (the default since v1.83.0, D-10), `all` text, or `off`, applied with
`Skin:SetOutline` with the stored pair; the write seam stores it from `media.outline`. They are written only through `NS.SetByPath`, by the tab, the
picker and another Ka0s addon's "Copy to every Ka0s addon", and each row's `onChange` applies only
its own half. **New keys with defaults, so no migration was owed**: AceDB merges them into every
stored profile. `pickerSeen` is false on every profile, old and new (owner ruling O3), and is set by
the player's close of the first-run picker only. `fullSkinReset`, default false, is the v23 step's
per-profile record: true once the profile has moved. It has **no row**, so no Defaults button walks it.
The three swatch companions (`bars.customColorFromSkin`, `bars.bgColorFromSkin`,
`tooltip.barColorFromSkin`) default off (the owner, 2026-11-23, over R-2).

### `windows` is an array, and it is empty in the defaults

`defaults/Profile.lua` ships `windows = {}` and `core/Database.lua` seeds exactly one window into
it. The seed **cannot** be a default: AceDB's defaults merge would fold a default window back into
a profile the user had deleted their last window from, resurrecting it on every login with no way
to refuse it. So the seed lives in `Database.SeedWindows`, which detects "brand new" by an **empty
registry** rather than by a version — the same shape-driven rule as above.

`Database.GetWindows()` is the one traversal seam; every consumer that reads the registry goes
through it, and every consumer that *mutates* it at runtime goes through
`modules/WindowManager.lua`, which is the sole sender of `WINDOWS_CHANGED`. The one other writer is
the load pass: `Database.SeedWindows` above, reached only through `NS:RunMigrations` at
initialization (`NS:OnInitialize` and `NS:InitDB`) and from AceDB's profile callbacks.
[ARCHITECTURE.md](ARCHITECTURE.md#settings-schema) names both, as `architecture-§5` requires.

### The window registry and its writer

`architecture-§5` separates a write to a schema-row path, which goes through `NS.SetByPath`, from the
membership of a **structural registry**: a collection the player creates and deletes members of,
which no row path can name. The windows are this addon's one registry.

- **Storage keys.** `db.profile.windows` is an array whose position is the display order. Each entry
  carries its `id` and its `name`, a lookup key that is unique case-insensitively. The monotonic id
  counter is `db.profile.nextWindowId`. `Database.GetWindows()` creates an empty array on first
  read, which changes no membership.
- **Writer.** `modules/WindowManager.lua` owns every runtime change: `Create`, `Delete`,
  `Duplicate`, and `Rename`'s uniqueness check. `Database.NextWindowId` (the counter's only writer)
  and `Database.EnsureWindowShape` (the template backfill) are its helpers. The panel
  (`settings/Windows.lua`) and the slash verbs (`settings/Slash.lua`) call it, and neither touches
  the array itself.
- **Load pass.** `Database.SeedWindows` runs at the end of `NS:RunMigrations`, whose only callers
  are initialization (`NS:InitDB`, then `NS:OnInitialize` again directly as an idempotent repeat)
  and `Database:OnProfileChanged` (AceDB's changed, copied and reset callbacks). It seeds one
  window into an empty registry, mints a missing id and backfills the template. It never applies a
  player's choice. "Reset all settings" (`db:ResetProfile()`) and
  AceDB's swap and copy replace the store whole, and this pass re-seeds after them.

**Naming the writer covers membership and bookkeeping only.** A member field a row addresses is a
schema-row write and belongs to `NS.SetByPath`, even when `WindowManager` is the caller. The seam's
optional window id is what makes that possible: `NS.SetByPath(path, value, windowId)` resolves a
`window.*` path against the window the id names. It never substitutes the active window, and an id
that names no window is refused. `NS.State.activeWindowId` does not move.

- `WindowManager:Rename` keeps the uniqueness check and writes `window.name` through the seam for
  the window it renames.
- `WindowManager:CopyFrom` reads each copied row off the source with `NS.GetSetting(path, sourceId)`
  and writes them onto the target as one `NS.SetByPaths` batch. Every entry is validated before any
  is stored, and the copy logs one `[Set] copy from '<source>' to '<target>': N rows` line, N the
  rows whose stored value moved, and sends one `CONFIG_CHANGED`. A value the row
  refuses stops the copy and names the row. `window.columns` goes as one whole-array entry. The
  window's sort and session type are rows now (issue #50) and travel in the batch with the rest of
  the `data` group, and so does the pinned segment, `data.sessionID`. `frame.position` is never
  copied.
- `WindowProto:SortByColumn` (a column-header click) writes the sort rows as one batch for the
  window clicked. `WindowProto:SetSessionType` (the segment menu's Current / Overall) writes
  `window.data.sessionType` and clears the pin as one batch the same way, and
  `WindowProto:SetSegment` (a stored segment) writes `window.data.sessionID` alone.
- `WindowManager:SetLocked` writes `window.frame.locked` through the seam once per window, each
  announcement tagged with that window's id. `/mm lock` calls it, and so does the Lock frame box on
  General → Master controls, whose `set` is this function.
- `WindowProto:SaveSize` writes `window.frame.width` and `window.frame.height` as one batch for the
  window that was dragged. It runs on the library grip's `onResizeStop` only (`Core.MakeResizable`,
  Core minor 10), once per mouse-up that ends a resize; `OnSizeChanged` just remembers the size, so a
  drag costs one write however many frames it lasts.
- `frame.position` has no row (see [`frame`](#frame--the-standalone-window) below). It is named
  non-setting state, owned by `WindowProto`, and needs no register row; its writers are listed in
  `docs/ARCHITECTURE.md` → Settings schema.

### `frame.position` is named non-setting state

`architecture-§5` lets geometry that only a drag or a resize determines be written outside the
helper, with no register row, once `docs/ARCHITECTURE.md` → Settings schema names its storage key,
its one owner and every writer. `frame.position` qualifies: no control chooses it and no row
addresses it. That naming is the compliance; this is the detail behind it.

- **Storage key.** `frame.position` (`{ point, relativePoint, x, y }`) inside each
  `db.profile.windows` entry.
- **Owner.** `WindowProto`, in `modules/Window_Placement.lua`, which also reads it
  (`ApplyPosition`).
- **Writers, and the act that reaches each.**
  - `WindowProto:SavePosition` — the title bar's drag-stop (`modules/Window_Frame.lua`). It reads
    `GetPoint` off the anchor frame that never holds a value (rule R3).
  - `WindowManager:ResetPosition` — the *Reset position* button on General → Master controls, for
    the window the picker is pointed at. It puts back the shipped center, which chooses nothing.
  - `WindowManager:ResetPositions` — `/mm reset-positions`, every window back to the center.
  - `WindowManager:Create` — a new window is written whole by `NS.DefaultWindow`, the template's
    position included.
  - `WindowManager:Duplicate` — the copy lands 24 px right of and below its source. The offset is
    derived from the source and chooses nothing.
  - `Database.EnsureWindowShape` — the template backfill writes a missing `frame.position` when
    `Create`, `Duplicate` or `CopyFrom` calls it at runtime. The load pass (`Database.SeedWindows`)
    calls it too, and the load pass is not a writer the naming has to list.

`WindowManager:CopyFrom` is not a writer. Its rows go through the seam as one batch (#49), its leaf
copy skips `frame.position` by name (`UNCOPIED`), and nothing puts a position back afterwards,
because nothing took one away. `frame.width` and `frame.height` are **rows**, the Frame entry's
sliders, so they are not named state: the resize drag writes them through the seam by window id
(`WindowProto:SaveSize`). A profile reset and AceDB's swap and copy replace positions with the rest
of the profile.

### `nextWindowId` — ids are minted, never reused

`Database.NextWindowId()` hands out the next integer and advances the counter. Reuse would let a
deleted window's id be handed to a new one, which would then silently inherit the settings panel's
active-window pointer and every window-relative schema path aimed at it. A window with no `id` (a
hand-edited SavedVariables, a build that predates the counter) is **given** one rather than dropped:
losing a configured window is worse than renumbering it.

### `minimap` — and it lives under `global`

`{ hide = false }` is all this addon declares, and since **schemaVersion 15** it declares it in
`db.global` rather than in the profile. `LibDBIcon-1.0` is registered against this table and treats
it as its own — it reads `hide` and **writes** `minimapPos` (and a lock / free-position pair if the
player drags the button off the minimap). The addon must never enumerate the table or normalize keys
out of it, or a dragged button snaps back on the next login.

**The scope is `launcher-§3`'s decision, not an accident of where the neighbors live.** A minimap
button belongs to the INSTALLATION: a profile is how a player configures what the addon *draws*,
while the ring of buttons around the minimap is furniture they arranged once, and profile-scoped it
would appear and vanish on a switch made for an unrelated reason. `core/Database_Migrations.lua`'s v15 step
carries `hide` and `minimapPos` across from every profile that had them and prunes the profile key.

**Surviving a reset is a separate PROPERTY, and the scope is not the argument for it.** Whether the
button is shown is a per-installation display preference, in the same class as the angle the player
dragged it to; `launcher-§3` (standard v2.54.0) states that rather than deriving it, because the
derivation — *Reset all settings is a profile reset, the table is global, therefore it cannot be
reached* — only ever spoke about **one** of this addon's two resets. Both are covered now, and they
were not in the same state:

| Reset | Reached `global.minimap.shown`? | Why |
|---|---|---|
| **Reset all settings** (`Helpers.RestoreAllDefaults`) | **No**, and never did | The library narrows its row walk to `sessionOnly` rows and `skipRestoreAll` vetoes this one besides; the act itself is `db:ResetProfile()`, and AceDB leaves `db.global` alone. `schemaVersion` is global too, so the migration runner that follows a reset is a no-op and cannot carry a fresh profile's table back over the global one |
| **Defaults** on General | **Yes, until this change** | The row is a Master-controls row on General, and `LibKa0s-Options-1.0`'s `RestoreDefaults` walks every row of the page it is handed — it consults no veto at all, by design, because a page button resets its page. A player who hid the button and later pressed Defaults on General to reset something else got the button back, at the library's default angle |

The exemption is **one clause**, on the *options* descriptor's `applyDefault`
(`settings/OptionsSetup.lua`) — the single seam both library walks put a default through, so it
covers the page button, the global reset and whatever reset the library grows next.
`/mm reset global.minimap.shown` is deliberately **not** affected: it reaches `NS.ApplyDefault`
through the *slash* descriptor, and a player naming this one row is the opposite of a sweep that
reached it on the way past.

**`minimapPos` is named non-setting state** (`architecture-§5`: a vendored library's own writes). Its
owner is `core/LauncherSetup.lua`, whose descriptor hands `LibKa0s-Launcher-1.0` a **closure**
answering the live table rather than the table itself — `db.global.minimap` does not exist when
core/ loads, and a table captured then is one AceDB replaces. The one writer is LibDBIcon, on a drag
of the button. The addon's only write into the table is the `global.minimap.shown` row, through the
row's own [get/set pair](#the-minimap-row--exactly-one-inverted-row).

### `master` — the addon-wide master controls

| Path | Type | Default | Control |
|---|---|---|---|
| `master.visibility` | string | `"always"` | dropdown on `general` → Master controls |
| `master.scale` | number | `1.0` | slider, 0.5 .. 2.0 |
| `master.alpha` | number | `1.0` | slider, 0 .. 1 |
| `master.locked` | bool, `sessionOnly` | `false` | checkbox. **Stores nothing**: a view over every window's `frame.locked` |

`options-ui-§15` fixes this set and its order across every Ka0s addon. `master.visibility`,
`master.scale` and `master.alpha` are **addon-wide**, and none of them is a promoted per-window row: a
window here is an instance, so its own `frame.scale` and `frame.alpha` stay under Windows > Frame where
the banner says which window they mean. `modules/Window_Frame.lua` **multiplies** each pair rather than
choosing between them, so one control can shrink a whole layout without erasing the differences a
player set between its windows. `master.visibility` is read by `core/MultiMeters.lua`'s show ladder,
below test mode, and `never` is unforceable.

**`master.locked` is not stored, and that is a ratified deviation** from `options-ui-§15`'s
per-instance clause ([ARCHITECTURE.md → Documented deviations](ARCHITECTURE.md#documented-deviations)).
Lock frame is a `sessionOnly` view over every window's own `frame.locked`: its `get` is
`WindowManager:IsLocked()`, so it reads ticked only while every window is locked, and its `set` is
`WindowManager:SetLocked(v)`, which writes each window's `frame.locked` through the seam, the same as
`/mm lock on` and `/mm lock off`. A window is locked exactly when its own `frame.locked` is on. It
used to be a stored boolean ORed over every window's lock, and after `/mm lock` that left the box
unable to unlock anything. The v13 → v14 step carried a stored `true` onto every window's
`frame.locked` and pruned the key from every profile. The row's default, `false`, is what the General
page's Defaults and Reset all settings write, so both unlock every window.

`NS.MasterSetting` (`defaults/Profile.lua`) is the **one reader** of the three stored keys, shaped exactly like
`NS.DataSetting` below and for the same reason; `modules/Window_Frame.lua` clamps what it answers to the
bounds of the sliders that write it, because these paths are also reachable from `/mm set` and from a
hand-edited SavedVariables.

**NEW rather than migrated.** This addon never shipped an addon-wide *show only in combat* checkbox —
the per-window Visibility entry has its own combat pair and keeps it — so there is no stored boolean to
lift and no `schemaVersion` step. AceDB's defaults merge supplies the subtree on first login.

### `data` — how the meter is read, addon-wide

| Path | Type | Default | Control |
|---|---|---|---|
| `data.mergePets` | bool | `false` | checkbox on `general` |
| `data.throttle` | number | `0.25` | slider, `THROTTLE_MIN` 0.05 .. `THROTTLE_MAX` 2.0 |

Both were `window.data.*` until `schemaVersion` 5 and neither described a window — see
[the window template's `data` group](#data) for the lift and the one-time migration. `NS.DataSetting`
(`defaults/Profile.lua`) is the **one reader**: three modules want these two values
(`modules/Aggregator.lua` and `modules/Export.lua` want `mergePets`, `modules/Window.lua` wants
`throttle`), and each reaching into `NS.db` for itself would be three chances to disagree about what
a missing db means. Its fallback is the defaults tree rather than a literal, so a second copy of
`0.25` cannot drift from the schema row that claims to set it.

### `sim` — the simulator's pace

| Path | Type | Default | Control |
|---|---|---|---|
| `sim.stepDelay` | number | `1` | slider on `general` > Behavior > Simulator, `Host.STEP_DELAY_MIN` 0.5 .. `Host.STEP_DELAY_MAX` 10, step 0.5 |

The Simulation step delay (R3-SIM-MM, the owner's 2026-11-02 ruling), the same setting the other sims
carry: the seconds `/mm sim` waits between two steps as it plays. `NS.SimHost.StepDelay`
(`modules/Sim.lua`) reads it at each step, so a change lands on the next, and falls back to the default
when the stored value is not one the slider can make (`NS.SimHost.ValidStepDelay`, the row's validator).
New with a default, so AceDB's merge supplies it and no `schemaVersion` step is owed.

### `general` — the fade (General > Window)

| Path | Type | Default | Control |
|---|---|---|---|
| `general.fade` | bool | `true` | checkbox on `general` > Window, *Fade windows and displays* |
| `general.fadeIn` | number | `0.2` | slider on `general` > Window, *Fade-in duration (s)*, 0 .. 1, step 0.05; disabled while the fade is off |
| `general.fadeOut` | number | `0.2` | slider on `general` > Window, *Fade-out duration (s)*, 0 .. 1, step 0.05; disabled while the fade is off |
| `general.toolScale` | number | `1` | slider on `general` > Window, *Tool window scale*, 0.5 .. 2, step 0.05; never disabled |

LibKa0s#98 (LibKa0s v1.134.0); `toolScale` is LibKa0s#167 (v1.148.0), which sizes the library's own windows, not
the meter or Insights windows. The four rows are the library's (`LibKa0s-Options-1.0`'s `FadeRows`,
declared in `settings/Schema_General.lua` and stamped `composed`, so a load without the library declares
none), over this addon's paths; the words are passed back through `L`. `NS.RegisterFade`
(`core/Namespace.lua`) points `LibKa0s-Widgets-1.0`'s fader at `db.profile.general`, read at every show and
hide, so a write or a profile switch takes at once. 0 s is no fade. Every meter window, the Insights
window and the Export modal fade in on show and out on hide; the library's own windows (the debug
console, the copy windows, the perf and sim panels) follow the same three keys. New with defaults, so
AceDB's merge supplies them and no `schemaVersion` step is owed.

### `insights` — the Insights window's scale

| Path | Type | Default | Control |
|---|---|---|---|
| `insights.scale` | number | `1` | slider on `general` > Window, *Insights window scale*, 0.5 .. 2, step 0.05 |

`InsightsView.ApplyScale` (`modules/Insights_View.lua`) reads it when the window opens, when the row is
written and when the profile changes. The window follows neither `master.scale` nor `general.toolScale`.
New with a default, so AceDB's merge supplies it and no `schemaVersion` step is owed.

### `export` — the remembered export choices

| Path | Type | Default | Control |
|---|---|---|---|
| `export.metric` | string | the first `STATS` key | `hidden` row; drawn in the export modal, and `Export.Open` reseeds it from the invoking window |
| `export.channel` | string | `"SELF"` | `hidden` row; drawn in the export modal |
| `export.whisperTo` | string | `""` | `hidden` row; drawn in the export modal |
| `export.lines` | number | `5` | `hidden` row; drawn in the export modal |

The four rows are filed on page `general` and all marked **`hidden`**, so the panel draws none of
them: the modal's own three controls are the ones a player uses, and a second copy on a settings page
restated a control met only in the dialog — with a standing chance of the two disagreeing about what
is selected.

**Hidden rather than deleted**, and the difference is which seam writes them. The modal writes them
through `NS.SetByPath` (the library window's `memory`, `modules/Export.lua`), which **refuses a path
with no row**, and `writeExport` stores nothing around a refusal. `export.metric` shows what an absent row cost: with none, every pick in the modal's Metric
dropdown and every seed from `Export.Open` was refused and fell through to a raw profile write. The
dropdown chooses the value, so under `architecture-§5` it is a preference, and it has a hidden row
again.

All are **absolute** paths — there is no `window.` prefix to resolve. They are the **one group in the profile that is not a property of
anything on screen**: every other setting here answers "how should this look", and these answer
"how did you last export", which is an action rather than an appearance.

That is why they are addon-wide despite an export always being started *from* a window. A player who
prints the top five to party does it from whichever window is nearest, and making them restate the
habit per window would be the settings tree being tidy at the player's expense. The segment is the
one thing an export does inherit from its invoking window, and it is inherited live rather than
stored — it is already `window.data`'s.

`channel` ships as `SELF`, which prints through `NS.Print` and reaches nobody else, and that default
is a safety property rather than a taste: the export surface is a glyph in a title bar, and a
misclick must not be able to put someone's numbers in front of a raid.

`metric` and `channel` are both dropdowns **derived from a catalog** rather than written out —
`Constants.STATS` and `Constants.EXPORT_CHANNELS` — so the panel, the CLI's `values` constraint and
the modal's own menu all offer exactly the keys that exist, and a stat or a channel removed from a
catalog cannot linger as an option that resolves to nothing. Localization happens at the use site in
`settings/Schema_Vocab.lua`, which holds both vocabularies, rather than in the catalog, because
`core/Constants.lua` may load before `locales/enUS.lua`.

`whisperTo` carries no non-empty check, unlike the window-name row it otherwise copies: `""` is both
its shipped default and a legal value, because it is what every channel but Whisper means. Its
validator refuses a table typed in from a hand-edited SavedVariables and nothing more — whether a
name resolves to a character is the server's answer to give, not this seam's — and a whisper with
nobody named falls back to printing to yourself rather than erroring at the send site. The modal
catches the empty box before that fallback can swallow it silently ("Enter a name to whisper to."),
and `Export.NoteSystemMessage` catches the server's *"no player named …"* answer to a name that is
filled in but wrong, canceling the rest of the dump so one mistyped name is one message rather than
one per line.

The catalog carries **two whisper rows**, and they are two channels rather than one channel with a
mode: `WHISPER` takes its recipient from `export.whisperTo`, and `TARGET` reads it off whoever the
player has targeted at the moment the button is pressed. Nothing about the target is stored — a
remembered one is a name that was true when the modal opened.

`schemaVersion` 4 retires the channel `AUTO`, which used to resolve its own destination at send time
and was removed as ambiguous: choosing to print is choosing an audience, and a row that picks the
audience leaves the one fact the player needs unstated. A stored `AUTO` folds to `SELF`.

`lines` is clamped to `Constants.MAX_ROWS` rather than to a literal, because the aggregator truncates
an export there anyway and a slider offering 60 would be offering a number the send could not honor.

The modal writes every choice back through `NS.SetByPath`, so the modal and
`/mm set export.*` are two routes to one preference rather than two preferences that drift.

### What is deliberately *not* in the profile

The session-only flags in `core/State.lua`: `debug`, `restricted`, `testMode`, `activeWindowId`, and
`State.cache`. A flag that survives a `/reload` is a setting; these are not. Persisting
`activeWindowId` in particular would make a deleted window's id outlive the window.

---

## The window config template

Written once as a private literal in `defaults/Profile.lua` and **deep-copied per window** by
`NS.DefaultWindow(id, name)`. It is never handed out by reference: two windows sharing one
sub-table is the classic profile-aliasing bug, where editing window 2's bar color silently edits
window 1's. The template is published as `NS.WINDOW_TEMPLATE` for the merge, the tests and the
schema validator.

```lua
{
    id   = <number>,     -- stamped by NS.DefaultWindow / Database.SeedWindows
    name = "Multi Meters #1",  -- Database.WindowName(n); shown in the picker and, optionally, in the header
    frame = {...}, header = {...}, columnHeader = {...}, rows = {...}, bars = {...}, text = {...},
    icons = {...}, tooltip = {...}, visibility = {...}, columns = {...}, data = {...},
}
```

**Following the skin** (skinning-§6). Every HUD media pick in the template has a "Use the skin's
..." companion beside it, `<key>FromSkin`, **true** in the template (DECISIONS X3) but for four named below: `header`,
`columnHeader`, `text` and `tooltip` `.fontFromSkin` (the skin's `hud.font`, `font.title` for `header`), `bars.textureFromSkin`
and `tooltip.barTextureFromSkin` (`bar.texture`), and `bars.borderStyleFromSkin` and
`tooltip.barBorderStyleFromSkin` (`bar.borderStyle`). While a companion is on, the pick beside it is
kept but not read (`NS.SkinMediaKey`), so turning it off brings the pick back. Each border's companion
governs its thickness too (`bar.borderSize`). Since FS-MM-FLIP the colors and shadows have companions
of their own, each read behind a class or per-statistic mode and each **true** in the template too:
`text.colorFromSkin` (`hud.text`), `columnHeader.colorFromSkin` (`hud.label`),
`tooltip.textColorFromSkin` (`hud.text`), `bars.borderColorFromSkin` and
`tooltip.barBorderColorFromSkin` (`bar.border`), `tooltip.barBgColorFromSkin` (`mm.tipBarBg`, color and
opacity), `header`, `columnHeader` and `text` `.shadowFromSkin` and `tooltip.fontShadowFromSkin`
(`hud.shadow`; `mm.hudShadow` keeps the title's and the cells' under Ka0s Default). Since FS-MM-FIX,
`columnHeader.bgColorFromSkin` (`list.header.bg`), `icons.borderFromSkin` (the skin's icon border) and
`header.alignFromSkin` (`title.align`). **Four ship `false`:** `header.alignFromSkin`, so the title sits
left, and the three swatch companions `bars.customColorFromSkin`, `bars.bgColorFromSkin` and
`tooltip.barColorFromSkin` (the owner, 2026-11-23; a [documented
deviation](ARCHITECTURE.md#documented-deviations)). Font sizes stay the player's; the window's own edge,
`frame.borderStyle`, is chrome and has none. Two more, `window.barTextureFromSkin` and
`window.fontFromSkin`, are meta rows (below). The v23 step put every stored window on the ones that existed then, once.

Those group names, all but `columnHeader`, are also `modules/WindowManager.lua`'s `COPY_GROUPS` and the settings panel's
"Settings to copy" dropdown — one list, three jobs. **A group added to the template and not to
`COPY_GROUPS` simply never copies**, and `columnHeader` is one: the column header strip's look stays the
target window's own, under *Everything* too.

### The four meta rows

(Six since the skinning rollout: the two companion broadcasts are described at the end of this
section.)

`window.colorMode`, `window.barTexture`, `window.font` and `window.fontOutline` (which ships as
`@skin`, From skin, like every surface's own flags since LibKa0s v1.82.0) are rows on the
**Frame** page that set the others rather than being read by anything. Each fans out to the surfaces
that have a setting of its kind: the color mode to six, the bar texture to two (the grid and the
tooltip), and the font and its outline to four each (the cells, both header strips and the tooltip).
The tooltip's keys carry a `font` prefix of their own — `fontOutline`, not `outline` — which is why
each fan-out is a list of **paths** rather than a group list and a suffix assumed to be shared.

`window.colorMode` sets six others rather than being read by anything: `bars.colorMode`,
`bars.bgColorMode`, `columnHeader.colorMode`, `columnHeader.bgColorMode`, `tooltip.barColorMode`
and `tooltip.barBgColorMode` — `COLOR_MODE_PATHS` in `settings/Schema_Compose.lua`. Fifteen surface
modes exist in the window altogether; the broadcast reaches these six because they are the **fills**, and
one control for all of them is right when a player wants them to agree, which is the usual case.

**The two text surfaces are deliberately left out** — `text.colorMode`, the numbers in the grid, and
`tooltip.colorMode`, the tooltip's own text. Both are drawn *on top of* a surface this list does
broadcast to, so sending "per statistic" everywhere painted the Damage number in the Damage color
over a Damage-colored bar. Foreground text has to contrast with the broadcast, not match it, so it
stays an explicit choice. `header.colorMode` is out for its own reason — the title bar is one strip
spanning the whole window, so per-statistic there could only ever mean the sort column's color.

All four behave the same way, so what follows about the color mode is true of every one of them.

**It stores what was last broadcast and nothing reads it back.** A player who then changes one
surface individually has changed one surface; the meta does not fight them for it and does not claim
to describe them afterwards. Deriving it instead — showing "mixed" when the six disagree — would make
a control that cannot be set to the value it is displaying, which is worse than a shortcut that goes
stale.

The fan-out writes **through `NS.SetByPath`, one at a time**, so each target gets its own validation,
its own debug line and its own `CONFIG_CHANGED`: a broadcast is indistinguishable from the player
having set all six by hand. Writing the config tree directly would be a second write seam, and the
windows would not repaint.

**It does not fire during a reset.** `NS.ApplyDefault` raises `NS.__restoring` around its write,
because the Frame entry's Defaults button walks every row of that page — and a meta row that
broadcast from there would make that button silently reset six settings on three other pages, which
is the one thing a per-page reset must not do.

**The companion pair.** `window.barTextureFromSkin` and `window.fontFromSkin` (both shipped `true`)
make the same bargain over the "Use the skin's ..." companions: the texture one sets
`bars.textureFromSkin` and `tooltip.barTextureFromSkin`, the font one the four `.fontFromSkin`
companions, each through the seam, and nothing reads either back (DECISIONS D11). The two bar
border companions have no broadcast, as the bar border style has none.

### The four text controls

Four groups draw text — `text` (the cells), `header` (the title bar), `columnHeader` (the label
strip) and `tooltip` — and each of them offers the **same five controls**: an LSM **font** picker, an
**outline** dropdown over one shared value set, a **shadow** checkbox, a **color** picker and a
**`colorMode`** dropdown. They did not always: only `text` had a shadow, none had a class color, and
a player styling a window had to discover which surface had grown which control.
`tests/test_schema.lua`'s *every text surface offers face, outline, shadow and color* is the
contract — a fifth surface, or a sixth control, is a row added to that table and then made to pass.

**`class` means a different class on different surfaces, and the difference is not an
inconsistency.** A cell is about the player whose row it is, so `text.colorMode = "class"` takes
**that row's** — the same reading the Player column has always had and the same one
`bars.colorMode = "class"` has. A tooltip is about the player you are hovering, so it takes **that**
player's. The two header strips are about the **window** rather than about any row, so they take the
**local player's** — the only class those surfaces can sensibly mean. One reader answers all four:
`NS.ClassRGB(classFilename)` and `NS.PlayerClassRGB()` in `core/Namespace.lua`, so the header and a
row of the grid can never disagree about what a warlock looks like.

`stat` is resolved the same way — see [the table above](#the-four-text-surfaces-and-their-color-modes)
— and `modules/Window_Frame.lua`'s `NS.SurfaceColor` is the one reader for both header strips and both of
their backgrounds.

The configured **alpha survives** every mode on every surface but `skin`, which is the skin's color whole (the window chrome's, MM-A1). `RAID_CLASS_COLORS` carries none, and
`NS.StatColor` deliberately answers three numbers rather than four even though a stored
`statColors.*` swatch has an alpha of its own — so taking one from either would make a color mode
silently cancel Text opacity, which is one setting overruling another. A class or statistic that cannot be read keeps the
configured color rather than falling back to a hue invented for the occasion.

**Text opacity is folded INTO that alpha**, in `modules/Row.lua`'s `textAlpha`, rather than living
only on `FontString:SetAlpha`. The per-row color passes write their own alpha through
`SetTextColor` after the style pass has run, and in the client the numbers came back to full opacity
while the names stayed faded — one setting working on half the grid. Folding it in means every color
write carries the opacity and a later write cannot undo it.

Every one of the new keys shipped **off**: `columnHeader.shadow` and
`tooltip.fontShadow` are `false` (`header.shadow` was too, until it became `true` with the header's
DPS Race match on 2026-10-24 — see `header` below), and all six `colorMode` / `bgColorMode` keys shipped `"custom"` (`header.colorMode` ships `"skin"` since the skinning rollout's MM-A1, the skin's title color, which is the same gold under Ka0s Default). A setting added to a shipped window
must not change how that window already looks, and a shadow under an outlined face is heavier than
either alone. `text.shadow` keeps its long-standing `true`.

### `frame` — the standalone window

| Key | Default | Notes |
|---|---|---|
| `width` | `694` | slider 160–1400. Derived from the grid: name column + six default columns at `COLUMN_WIDTH` + seams + padding. |
| `height` | `228` | slider 60–900. Fits ten rows under the shipped chrome with 5px to spare, the slack 220 had before the bar grew: 228 − 2 × 6 padding − 26 title − 16 column labels = 174, and ⌊(174 + 1) / 17⌋ = 10. Shipped 220 until 2026-10-24, which fitted nine once the bar grew to 30px; `migrations[18]` (v18 → v19) moves a stored 220 to 228 in every window of every profile and leaves any other height alone |
| `scale` | `1.0` | 0.5–2.0. Applied to the anchor **and** the visible frame. Scaling only the frame left the box its original size and shrank its contents, because the frame is pinned TOPLEFT/BOTTOMRIGHT to the anchor and inherits its screen rect. |
| `alpha` | `1.0` | 0–1, rendered as a percentage |
| `strata` | `"MEDIUM"` | `LOW` `MEDIUM` `HIGH` `DIALOG` |
| `backdropColor` | `{ r=0, g=0, b=0, a=0.75 }` | |
| `backdropColorMode` | `"skin"` | `skin` \| `class` \| `custom`. options-ui-§17's companion, added in the settings-revamp-v2 pass. `skin` (shipped since MM-A1; v21 moved every stored window onto it) is the skin's `win.bg`, alpha included. `class` is the LOCAL player's — a window is not about any one row — and keeps the swatch's alpha; there is no `stat`, for the reason the title bar has none. |
| `borderStyle` | `"Blizzard Tooltip"` | LSM `border` key, read only while `borderColorMode` is `class` or `custom` |
| `borderStyle` = `"None"` (or `""`, or unset) | | means **no edge**, answered by `borderPath` itself. That resolver distinguishes a CHOICE from a FAILURE: "None" is nil, while a name it cannot fetch — a media pack that is no longer installed — still falls back to the library's own edge. Conflating the two handed a player who picked "None" the Ka0s edge they had just turned off. Same rule and same order as `modules/Tooltip.lua`'s `mediaPath`, the addon's other LSM resolver |
| `borderSize` | `2` | `0` drops `edgeFile` with it — a zero edge size with a texture still present is drawn as a hard 1px line. With no edge, the skin's 1px `frame.innerBorder` child is hidden too: it is not part of the backdrop `ApplyBorder` rewrites, so it used to be the whole visible border on a window whose border was switched off |
| `borderColor` | `{ r=0, g=0, b=0, a=1 }` | |
| `borderColorMode` | `"skin"` | `skin` \| `class` \| `custom`, the companion beside it. `skin` (shipped since MM-A1) hands the **whole edge** to the skin's Shell — `win.borderStyle`, `win.borderSize`, `win.border` and its inner rule `win.inner`, drawn on the Shell's edge holder — so `borderStyle` and `borderSize` are read only under the other two, which keep the reading of `backdropColorMode`. |
| `padding` | `6` | frame edge to rows |
| `locked` | `false` | **not** coupled to Test mode — `WindowManager:SetLocked` used to also switch it on, which made unlocking a window fill it with placeholder rows and made unchecking Test mode a no-op while any window was unlocked. Locking is now about movement and nothing else; ask for a grid to aim at with `/mm test`. This is the window's only lock: General → Master controls' Lock frame reads and writes it for every window at once rather than adding a second one (v14 folded the old `master.locked` into it) |
| `clampToScreen` | `true` | |
| `closeButton` | `true` | a **header control**, grouped with the `show*` keys on the panel |
| `minimized` | `false` | a **hidden** schema row: writable through `NS.SetByPath` and listed by `/mm list`, but drawn as no control. It is per-window state the header's own minimize button writes, not a preference. The window's LibKa0s fold (`W.Fold`, MM-137) reads it and lays the collapse from it on every `ApplyConfig` |
| `position` | `{ point="CENTER", relativePoint="CENTER", x=0, y=0 }` | **not a schema row** — named non-setting state, see below |

The chrome itself is the skin's: `LibKa0s-Core-1.0`'s `ApplySkin` builds it and, since the
2026-10-29 skinning rollout, the owner's `S.Shell` (no top bar) paints it in this addon's skin. No
line is drawn under the title (R4-SEP): the window builds no `frame.divider`. With `borderColorMode = "skin"` the Shell also draws the edge; under
`class` or `custom` it draws none and `ApplyBorder` lays the player's LSM edge over it, the inner rule
shown with that edge taking the skin's `win.inner`. Either way the fill is set last, from its own
mode, and the whole is laid again after every skin change (`WindowManager:Reskin`).

**`frame.position` is not a schema row, and it is named non-setting state** (`architecture-§5`):
geometry only a drag determines. It is four values behind one concept, no control chooses it (the
Reset position button and `/mm reset-positions` put back the shipped center, which chooses nothing),
and its owner is `WindowProto`. The naming, with every writer and the act that reaches each, is in
`docs/ARCHITECTURE.md` → Settings schema; it is what makes the write outside the helper compliant,
and it is why the deviation register carries no row for it. It
is also the one piece of window state that must never be *read back* off the live frame (rule R3).
`modules/Window_Frame.lua` builds an empty, invisible `anchor` frame that never receives a value, and
`modules/Window_Placement.lua`'s `SavePosition` reads `GetPoint` off **that**; the visible window is anchored to it. Because positions have no row,
`NS.ApplyDefault` never reaches them. A global reset reaches them anyway, because "Reset all
settings" is a **profile reset** and a position lives in the profile. (`NS.ResetPositions` used to
exist for exactly this and was removed with its last caller; `/mm reset-positions` is the targeted
verb and goes straight to `modules/WindowManager.lua`, which owns re-anchoring a live frame.)

### `header` — the strip above the rows

`font = "Ka0s Prototype"` · `fontFromSkin = true` · `size = 12` ·
`outline = "@skin"` · `shadow = true` · `color = { r=1, g=0.82, b=0, a=1 }` · `colorMode = "skin"` ·
`align = "LEFT"` · `height = 26` · `bgColor = { r=0, g=0, b=0, a=0.5 }` · `bgColorFromSkin = true`.

**The title and the title bar follow the skin** (the skinning rollout's MM-A1). `colorMode` is `skin` \|
`class` \| `custom`, shipped `skin` (the skin's `title.text`, gold under Ka0s Default), and governs the
title and the session line beside it. `bgColor` has no mode (a [documented
deviation](ARCHITECTURE.md#documented-deviations)) but has the companion `bgColorFromSkin`, "Use the
skin's background", shipped on: the skin's `title.bg` while on (clear for a skin that draws no title
band), the swatch, kept and never disabled, while off. `migrations[20]` (v20 → v21) moved every stored
window onto both, once.

**The size and shadow are `GameFontNormal`'s spelled out** — 12px, a 1/-1 drop shadow, and since
LibKa0s v1.82.0 the flags From skin (the Skin tab's Font outline, HUD text only by default; Off is the
old unoutlined look) —
because that is what Ka0s DPS Race's title bar draws (`Style.FONT.TITLE`) and the two headers sit side
by side. Until 2026-10-24 the header shipped `outline = "OUTLINE"` with `shadow = false`; the size was
already 12, and the outline, which rings every glyph in a pixel of black, is what made this title read
larger than DPS Race's. **A changed default alone would reach only windows created afterwards.** AceDB's
defaults cannot reach inside the `windows` array, and `EnsureWindowShape` copies the whole template
into every stored window, so each existing window holds the old values verbatim. `migrations[16]`
(v16 → v17) therefore rewrites, in every window of every profile, exactly the values that equal the
old shipped ones — the outline and shadow as a pair, the white control color in `"custom"` mode,
`hoverReveal = true` and `controlSize = 16` — and leaves any other value alone. A stored old value
cannot be told apart from a deliberate choice of it; the step takes it for the shipped default, so a
player who had picked exactly those values sets them again on the Header tab.

**`height = 26` makes the bar Ka0s DPS Race's 30px.** The title band is `padding` (6) + `height` (26) −
`BAR_INSET` (2) = 30 tall, DPS Race's `Style.TITLE_BAR_H` and LootHistory's bar, laid flush inside the
window's edge (since R5-MM1; until then the tinted strip hung at the padding, 6 px in, and the 30 px ran
from the frame's top edge). It shipped 18 (a 22px bar) until 2026-10-24. `migrations[17]` (v17 → v18) moves a
stored 18 to 26 in every window of every profile, by the same rule as v17: a stored old default is
taken for the default, and any other height is the player's. The taller bar comes out of the rows, not
the window: the 220px window it shipped beside fitted nine rows where it had fitted ten (the window
now ships 228px and fits ten again, v19; see `frame` above), and the resize floor rises
from 62 to 70. That floor (the title bar, the column labels and one row) also holds the DRAWN height:
`ApplyConfig` draws the window at `max(frame.height, layout floor)`, so a stored `frame.height` below
it (the Height slider still goes down to 60) is drawn at the floor while the stored value is left as
it is. A Height of 60 to 69 therefore looks the same as 70 with the shipped header.

**The title bar always draws; there is no `show` key** (TB-MM, the owner's ruling D3 of 2026-12-14:
"I never want the title bar to be hidden"). Show title bar lived on `window.frame.titleBar` until
`schemaVersion` 12 → 13 moved it here as `window.header.show`; `migrations[29]` (v29 → v30) prunes that
key from every stored window, so a window saved with it off opens with its title bar. `migrations[12]`
now only prunes the old `frame.titleBar`. Nothing reads either key, and `/mm set window.header.show` is
refused like any path that is not a setting.

**Four keys lived here and are gone**, and each of them said something already on screen: `title`
(a second name for a window that has one), `showSessionName` ("Overall" beside a window the player
called Overall), `showDuration` (the length of a segment the header's own picker names) and
`showTotals` (a group total over a column holding the same figure per player). The header draws
`window.name` now, so renaming a window renames its header and the two cannot disagree.

`schemaVersion` 8 prunes them — and **rescues a typed `title` into `window.name`**, where the window
has not been named itself. That is what the box was being used for: naming the window, in the only
field that changed what the header said. Dropping it would silently rename their windows back.

What the right-hand header line still says is **state rather than preference**: the drill-down title,
which says whose breakdown you are looking at, and the restricted notice, which says why a cell can be
empty mid-pull. The one preference on it is the fight's name (**Show fight name**,
`frame.showSegmentText`, on by default), last on the line.

**`bgColor` paints the TITLE BAR and stops there.** It used to cover both header rows, on the reading
that "the header" is the whole block a player points at — which meant `columnHeader.bgColor` was
drawn underneath it and could not be seen, and a color picked for the title bar restyled the grid's
column labels too. Two strips, two settings, two rectangles.

`height`, `bgColor` and `bgColorFromSkin` are edited under Windows > Header's **Title bar** tab — the strip's
own shape; `font`, `size`, `outline`, `shadow`, `color` and, since item 020, `align` (*Text
alignment*, a property of the text) are the **Text** tab (*Title text* until the 2026-12-09 settings rework) — the face drawn on it. The two used to be one group ("Header text" and "Header background" before that, which put
`align` and `height` — both properties of the text — under a heading that said background); splitting
shape from face is what makes each tab's rows a single answerable question rather than a mix of two.

### The four text surfaces and their color modes

`text`, `header`, `columnHeader` and `tooltip` each carry the same five controls — face, outline,
shadow, color, and a **`colorMode`** of `class` / `stat` / `custom`, except `header`, whose three are
`skin` / `class` / `custom` (shipped `skin`, MM-A1) with no `stat`. The COLUMN strip carries a `bgColorMode` over the same three; the
title bar's background deliberately does not, because it is one strip over the whole window and "per
statistic" could only paint it the sort column's color — a fact on screen twice already. `schemaVersion` 7 migrates the `classColor` boolean each of them
used to have: `true` → `"class"`, `false` → `"custom"`, which is exactly what it meant, and the dead
key is pruned.

**Every one is the minimum font set** (ruling D-07): a size, a color with a class-color option (the
`colorMode` beside the swatch), flags and a shadow. The flags lead with **From skin** (`"@skin"`, the
composer's `flagsFromSkin`), the default, drawn through `NS.SkinFontFlags` → `S.FontFlags`: the Skin
tab's Font outline answers it (All text and HUD text only: OUTLINE; Off: none; Ignore fonts:
OUTLINE). A picked flag wins, and `NONE` stays this addon's word for none. While a surface's face
follows the skin (`fontFromSkin`), its size draws at `S.HudFontSize(stored, true)` (D-09,
`NS.SkinHudFontSize`): the skin's HUD scale, so the text is as wide in every skin; its own face and
Ignore fonts draw the stored size, and the stored size is never rewritten.

**`stat` means a different statistic per surface, and that is the point** — it is one question ("which
statistic is this text about?") answered by whichever statistic the surface actually describes:

| Surface | What `class` is | What `stat` is |
|---|---|---|
| `text` (cells) | the class of the row being drawn | the column the cell sits in |
| `header` (title bar) | **yours** — a header is about the window, not a row | not offered: the title bar is one strip over the whole window, so it could only mean the sort column |
| `columnHeader` | yours, for the same reason | **each label's own column** — the one surface where it is literally per column |
| `tooltip` | the class of the player being hovered | **the hovered column** — a cell tooltip is the breakdown of one statistic. The name tooltip and the death recap, which are about no single one, fall back to the sort column |

`none` is deliberately **not** offered. It is a legal answer for a tint drawn behind something and
never for the writing itself, and a text surface set to "no color" is one nobody can read.

The configured **alpha survives every mode**: neither `RAID_CLASS_COLORS` nor `Constants.STAT_COLORS`
carries one, and a mode that silently reset transparency would be one setting canceling another.
That matters most for the two backgrounds, where the alpha is what makes a color a tint rather than
a slab. A color that cannot be resolved — an unknown class, a stat with no palette entry — falls
back to the configured one.

`columnHeader.bgColorMode == "stat"` is the only mode that paints **per column**: it puts a texture
behind each label rather than one across the strip, because a class is not a property of a column and
every other mode has exactly one color to draw.

### `columnHeader` — the "Player | Damage | Healing" strip

`font = "Ka0s Prototype"` · `fontFromSkin = true` · `size = 11` · `outline = "@skin"` ·
`shadow = false` · `shadowFromSkin = true` ·
`color = { r=1, g=0.82, b=0, a=1 }` · `colorFromSkin = true` · `colorMode = "custom"` ·
`bgColor = { r=0, g=0, b=0, a=0 }` · `bgColorFromSkin = true` · `bgColorMode = "custom"`.

**Separate from both neighbors, and it was not before.** The strip used to take its font path and
size from `text` and its outline and color from `header`, so changing the cell font silently
restyled the headers and no setting could make the strip differ from the numbers beneath it. Every
default above is the value that arrangement already resolved to, so an existing window is
pixel-identical after the upgrade — what changed is that the settings exist and are independent.

`bgColor` is new capability rather than a moved one: the strip has never had a backdrop, which is why
it defaults fully transparent.

**Edited under Windows > Columns, not the Header entry.** These twelve rows carry `page = "columns"` —
the **Column header** tab, beside the bespoke block editor, with a *Font* subsection (`font`, `size`,
`outline`, `shadow`, `color`, `colorMode` and the three `FromSkin` companions) and a *Background*
subsection (`bgColor`, `bgColorMode`, `bgColorFromSkin`).
They were two tabs, Header text and Header background, until item 020. They
moved off Header because Columns is the page that labels the strip they style; the storage paths are
untouched (`window.columnHeader.*`), so a row's page is where it is edited and its path is where it
is stored, same as `frame`/`header` above.

### `rows` — one per group member

Edited under **Windows > Frame > Rows**, in two subsections: *Grid* (how tall a row is, the gaps, how
many there are and which way they grow) and *Highlighting* (the row decorations). The Rows page is
gone; the paths did not move with it.

`maxRows = 0` (0 means "as many as fit the frame"; a positive value caps it, hard-ceilinged at
`Constants.MAX_ROWS = 40`) · `height = 16` · `spacing = 1` · `columnSpacing = 2` · `growthDirection = "DOWN"` ·
`alwaysShowSelf = true` · `highlightSelf = **false**` · `highlightSelfFromSkin = true` ·
`alternatingBackground = **false**` · `alternatingBackgroundFromSkin = true` ·
`mouseoverHighlight = true`.

`columnSpacing` is the gap between two columns, 0 to 10 pixels. The window keeps its width, so a wider
gap makes the columns narrower and raises the smallest width the window can be dragged to.
`Constants.COLUMN_GAP` keeps the shipped 2 for a window that stores none and for the width migration,
which ran before the setting existed.

`alwaysShowSelf` spends the last visible slot on the local player rather than growing the list, so
the row count stays exactly at the cap (`Aggregator.ApplyRowLimit`). The slot that reaches the screen
is the window's: `WindowProto:Render` asks `Aggregator.SelfPinIndex` about the rows it actually
draws (`layout.maxRows` of them from the scroll offset), so the pin holds on the shipped
`maxRows = 0`, where the height decides, and stands down once scrolling brings your own row into view.

**The two row decorations ship OFF, and the other two on that tab ship ON**, which is one
distinction rather than four decisions. A meter's job is telling rows apart by their numbers;
`highlightSelf` and `alternatingBackground` shade rows for reasons that are not the numbers, so they
are the player's to ask for under Ka0s Default. Every other skin draws its own stripe and edge with
both off while `alternatingBackgroundFromSkin` and `highlightSelfFromSkin` are on (cause D4, the rule
`bars.borderStyleFromSkin` follows for a border); Ka0s Default's tokens for them are clear. `alwaysShowSelf` changes *which* rows are on screen rather than how they
are painted, and `mouseoverHighlight` answers the *cursor* — it appears where the player is pointing
and leaves with them. Changing a default does not change a stored value: an existing profile that had
either switched on keeps it, and only a profile that never touched the key follows the new default.

**`alternatingBackground` is edited under Windows > Frame > Rows**, in *Highlighting*, while
`bars.bgColorMode`, the other setting that decides what color sits behind a row, is on Windows > Bars >
Bar. It is a row-level key because it is a row-level fact: `RowProto:Update` draws it, not the
cells.

**`classBackground` and `classBackgroundAlpha` are gone, and they were doing nothing before they
went.** The row tint is painted per CELL from `bars.bgColorMode` and `bars.bgAlpha` — it moved there
when tinting the row itself turned out to tint the two-pixel seams between the columns and lose the
separators the grid is read by — and those two keys were left behind with no reader at all. Two
settings-panel controls answering a question that was already answered one page over, into a void.

### `bars` — the StatusBar in every cell

`texture = "Ka0s Default"` (LSM `statusbar`) · `textureFromSkin = true` · `colorMode = "class"` · `customColor =
{ r=0.35, g=0.55, b=0.85, a=1 }` · `customColorFromSkin = false` · `bgColor = { r=0, g=0, b=0, a=1 }` ·
`bgColorFromSkin = false` · `bgColorMode = "class"` · `bgAlpha = 0.15` · `border = false` · `borderStyle = "None"` · `borderStyleFromSkin = true` · `borderThickness = 1` ·
`borderColor = { r=0, g=0, b=0, a=1 }` · `borderColorMode = "custom"` · `alpha = 1.0` ·
`fillDirection = "LEFT"` · `animate = true` · `animateRank = true` · `animateFade = true` ·
`animatePulse = false`.

**The two swatches can follow the skin under Custom** (LibKa0s v1.108.0's composer emits each "Use the
skin's color" row). Both companions ship off, so the swatch draws (the owner, 2026-11-23, over R-2): while `customColorFromSkin` is on a Custom fill is
the skin's bar fill (`S.BarFillColor`), and while `bgColorFromSkin` is on a Custom background is
`bar.bg`'s color at `bgAlpha` (SF-MM-3: a skin never moves the opacity). Each swatch stays live and
keeps its value. A row with no class to mean (an NPC, an enemy, an unknown role, a statistic with no
palette entry) is filled with the owner token `mm.barNeutral`, the old slate gray under Ka0s Default
and the skin's bar fill under every other skin; a class or per-statistic color still comes first.

**`animate` slides each fill to its new length between refreshes instead of snapping** (issue #23).
The slide is the client's. Patch 12.0 gave `StatusBar:SetValue` and `:SetMinMaxValues` an optional
trailing `Enum.StatusBarInterpolation`, and `modules/Row.lua`'s `Cell:SetValue` passes
`ExponentialEaseOut` (through `Compat.BarInterpolation`) to **both** setters, so the max moves with
the value. Blizzard's API docs mark the argument `NeverSecret` and keep both setters
`AllowedWhenTainted` with a secret value, so the bar animates toward a secret target in combat
without this addon holding two values or stepping between them. An addon-side interpolation
would be arithmetic on a secret, which is illegal mid-pull, exactly when the animation matters. Off,
or on a client without the enum, the argument is omitted, which is `Immediate`: the snap. Text, sort
order and export read nothing from the animation.

**`animateRank`, `animateFade` and `animatePulse` are the row animations** (issue #62,
`modules/Row_Anim.lua`), one switch each beside `animate`. A row SLIDES from its old rank to its new
one, a row that joins the list FADES IN and one that leaves FADES OUT, and (off by default) a cell whose
figure changed PULSES. All three are insecure visuals on the row frames: a Translation or Alpha
AnimationGroup built once on the pooled row (the pool owns it), nothing read back off a frame (R3), and
every one shorter than a refresh, so the next pass finds it finished. The movement comes from slot
numbers in the order the aggregator handed over, never from a comparison of values. A row is keyed on
its GUID out of combat and on its plain `identityKey` (class, spec icon, is-it-me) mid-pull; a key
drawn twice in one pass animates for neither copy. A pass animates only against a compatible
predecessor (same key kind, scroll offset, layout and preview flag, never a breakdown), so entering
combat or scrolling draws no animation at all. The pulse is the one comparison of two meter values
outside a sort, made by `Secrets.Changed`, which answers "no change" for a secret: it fires out of combat
only. HideAll and Suspend stop every group in the pool.

`borderColorMode` is options-ui-§17's companion beside the outline's swatch, added in the
settings-revamp-v2 pass. Two values, `class` and `custom`, and `class` is **the row's player's** —
an outline around a cell belongs to whoever the cell belongs to, exactly as the fill inside it does,
and not to the local player, which is what the window's own edge means one page away. It is applied
per row by `Cell:ApplyEntryBorderColor`, for the same reason `text.colorMode`'s class mode is: the
layout pass has no entry in hand. With the shipped `custom` it is two table reads and a return.

**`alpha` fades the FILL TEXTURE, not the cell.** It used to be `bar:SetAlpha`, and the StatusBar is
the cell — it parents the fill, the backdrop, both text slots and the name column's icon — so
dropping "Bar opacity" to 10% faded the whole grid. Three settings paint three surfaces (`alpha` the
fill, `bgAlpha` the backdrop, `text.alpha` the two FontStrings) and none can cancel another.

`borderThickness` and `borderColor` were constants until they were settings: one pixel, in the
library skin's own edge color, which no setting could reach. The skin's edge is still the fallback
for the color, so a window that never touched either keeps the border it had.

`colorMode` is `class` / `stat` / `custom`. **`class` is the default because `classFilename` is
`NeverSecret`** — a class-colored bar is still correct at the height of a pull, when every number on
the row is an opaque handle. `fillDirection` names where the fill *starts*, so `"LEFT"` means the
bar grows rightward (`SetReverseFill(false)`).

### The header's controls

The whole title row — name, session line and controls — is centered on one line: the title band,
`Window.headerBand`, an invisible frame laid flush inside the window's edge (`Window:HeaderInset`, the
edge's own inset) and `Window:TitleBandHeight` (padding + height − 2, 30 shipped) tall. The tinted strip
fills it and the drag strip covers it. Each item is anchored by its **middle** — the title `LEFT`/`RIGHT`,
the session line and every control `RIGHT` — to the band at y 0 (`Window:TitleRowMid`), the round 5 rule
for every Ka0s window (R5-WIN); a FontString is as tall as its font's line rather than its point size, so
a top anchor centered a box the text never filled. There is no per-size nudge: an odd box sits on the
band's geometric middle. A box taller than the band and its edges hangs from the frame's top edge
instead. The x offsets are still the frame's (the title 8 px in, the controls the padding in), less the
band's inset. Nothing in the title bar is anchored to a hand-picked offset any more.

**No divider.** The hairline between the title bar and the column labels, and its four keys
(`divider`, `dividerThickness`, `dividerColorMode`, `dividerColor`), are gone (R4-SEP, the owner's
2026-11-03 sign-off: no window of any Ka0s addon draws a line under its header, like the Ka0s Skin
Tester's showroom). `migrations[25]` (v25 → v26) prunes them from every stored window.

`showMinimize` · `showLock` · `showSettings` · `showSegment` · `showReset` · `showExport` — all
`true`. Six of the seven controls; `closeButton` is the seventh and deliberately keeps its older
name, because renaming it to `showClose` for symmetry would migrate every stored profile in exchange
for a consistency nobody can see. All seven sit under Windows > Header, on one tab —
**Controls** — window-acting first (close, minimize, lock, settings), then meter-acting (segment
picker, reset, export). Their colors, size and hover reveal sit on the same tab, under its
*Color* and *Size and opacity* headings.

**There is no `resizeGrip` key.** There was, and it was read once while the frame was being built —
so unticking it did nothing until a reload. The grip follows the **lock**: drawn while the window is
unlocked, hidden while it is locked, which is the same question the lock already answers. Locking a
window is how you put its grip away. The grip itself is LibKa0s-Core's (`MakeResizable`, Core minor
10): it sizes the window's anchor and is drawn on the window frame. Since LibKa0s v1.135.0 (Core 22, the
owner's ruling of 2026-12-16) the window hands the library its lock (`isLocked`), so the library hides
the grip while the window is locked, refuses a press on its corner, keeps it hidden when a locked window
is expanded or shown again, and the window's lock pass (`ApplyLock`) re-syncs it on every lock route. A
degraded install (no `libs/LibKa0s`) has no grip.

`hoverReveal = false` (it shipped `true` until 2026-10-24; Ka0s DPS Race's title-bar controls sit at
full strength, and a strip faded to 25% read as a dimmer color beside it). On, it fades every control except the one under the pointer — the reveal is per
control, not per strip, so it *is* the "which one am I about to click" feedback rather than a
separate highlight drawn behind it. `controlAlpha = 0.25` · `controlHoverAlpha = 1.0` are the two
ends of that fade and were literals in `restAlpha` until they were rows, so a window that touches
neither is drawn exactly as before. **`controlAlpha` is read only while the reveal is on** — with
fading off there is no faded state, and every control sits at the hover value, which is what a
player who has just switched fading off means by "how visible are these". Its slider is gray on the
panel in that state and says what it needs (the owner's ruling of 2026-12-31, `docs/settings/2026-12-30/`
D-11). Both are clamped to 0..1 on read: they come from a file a player can hand-edit, and an
out-of-range alpha is not an error, it is a control drawn at the nearest legal value, which reads as
the setting not working. `minimized = false`
collapses the window to that bar — the stored `frame.height` is untouched, so expanding restores it
exactly. `controlColor = { r=0.7, g=0.7, b=0.72, a=1 }` (white until 2026-10-24; now the collection's
control gray — LibKa0s-Core's close control at rest and Ka0s DPS Race's `Style.REST`) and `controlHoverColor = { r=1, g=0.82, b=0, a=1 }` — two
colors, because hover is the only feedback a control gives, each now paired with its own
**`controlColorMode`** / **`controlHoverColorMode`** dropdown (`skin` / `class` / `custom`, both default
`"skin"` since MM-A1: the skin's `icon.tint` at rest and `text.link` under the pointer since SR-MM
(`btn.hover` before it), gray and orange under Ka0s Default; v21 moved every stored window onto them) rather than the `controlClassColor` / `controlHoverClassColor` booleans they replaced at
`schemaVersion` 12 → 13. Two modes rather than one, because rest and hover are two independent
answers: a player who wants their class color under the pointer has not asked for the whole strip in
it, and a shared mode would make hover and rest the same color for anyone who chose class — the one
thing a hover color must never be. `migrations[12]` reads each stored boolean and writes `"class"` or
`"custom"` in its place. The art ships white and is tinted by a
**multiply**, so the shipped `controlColor` is exactly the gray the icons are drawn in: they read as
chrome, and the pointer turns exactly one of them the gold the rest of the header uses. Both are
pickers rather than a "match the header text" switch — one of the two states being unconfigurable was
the complaint that produced them. (The tint had never run at all before: `HeaderControls.Style` read
`NS.HeaderStyle`, which nothing published, so it fell through to a white fallback every time.
`modules/Window_Header.lua` publishes it now, and the controls take the header's **font** from it
while carrying their own colors.)

`controlSize = 18` is the *slot* each control occupies — its click target and the strip's layout
pitch (18 + the library's 6px `HEADER.GAP` = 24 since AD-86-MM, every Ka0s title bar's pitch; it was the
4px gap, Ka0s DPS Race's 22px `CONTROL_PITCH`, before). The strip sits `HEADER.PAD` (6) in from the title
band's right corner and reads, left to right, export, reset, segment, lock, minimize, settings, close. The art is drawn centered inside that
slot at 72% of it, floored, so a 64px icon lands at 12px — DPS Race's icon size and the title's own
height — on a whole-pixel inset of 3, one 12px box with the title on one midline (both are placed by
`TitleRowMid`). It shipped 16 until 2026-10-24, which drew an 11px icon 2.5px into its slot, half a
pixel off the title's center line; a glyph that reaches its own edges reads much heavier than the
header text beside it when it fills the slot outright.

**A collapsed window does not poll.** That is a real clause in `ShouldPoll`, not an emergent
property of hiding: `OnUpdate` is installed on the frame, and the frame stays shown while collapsed
— only the body hides.

### `text` — the FontString in every cell

`leftSlot = "smart"` · `rightSlot = "none"` — **both take the same six values**, `none` / `smart` /
`combined` / `total` / `rate` / `percent`, in either position. They used to take different
three-value sets overlapping on two, which made "the total on the right" unexpressible for no reason
anyone could state.

**Every value is literal and nothing falls back.** `none` renders nothing, `rate` renders nothing on
a stat with no per-second figure, and a cell whose slots both come back empty stays empty — a bar
with no text is a legitimate thing to want. The old code substituted the total whenever a cell would
otherwise have been blank, which meant setting both slots to None appeared to do nothing at all. A
lone right-slot figure likewise stays on the right rather than sliding into the empty left slot.

`smart` and `combined` are the two values whose meaning depends on the column, and both branch on
the same flag (`Constants.STATS[].isRate` — Damage and Healing). `smart` **picks**: the per-second
figure where the stat has one, the absolute figure everywhere else — one setting saying "the figure
this column is about" across a grid that mixes both kinds, and what the left slot ships as.
`combined` **shows both**, `12.4M | 53.5K`, and falls back to the absolute alone on a counting stat,
where "9 | 3 per second" is a sentence no meter should write. The join goes through `string.format`
and never `..`: both halves came out of the native formatter with a secret inside them.

`numberFormat = "abbreviated"` — four values, three of them one ladder at three fraction divisors
(`abbreviated` 12.4M · `abbreviatedWhole` 12M · `abbreviatedTwo` 12.40M) and `full` (12400000), which
is the other formatter entirely. **There is no thousands-separated form and there cannot be one**:
grouping digits means reading them, and `BreakUpLargeNumbers` raises on a handle. Each abbreviating
mode gets its own cache slot in `modules/Format.lua`, so two windows on two decimal counts do not
rebuild each other's formatter every refresh, and each is **probed against its own expected string**
— a client that accepts `SetBreakpoints` and keeps its own rules is detected rather than assumed.

`deathTimeFormat = "clock"` (`clock` / `ago`) · `maxNameLength = 15` (0 = no
cap) · `font = "Ka0s Prototype"` · `fontFromSkin = true` · `size = 11` · `outline = "@skin"` ·
`shadow = true` · `color = { r=1, g=1, b=1, a=1 }` · `alpha = 1.0`.

`text.alpha` is applied to the two **FontStrings**, never to the cell's StatusBar. The FontStrings
are children of that bar, so folding this setting into the bar's own alpha faded the fill, the
backdrop, the borders and the name column's icons along with the writing — fading the whole grid is
`bars.alpha`'s job. The compounding still happens in the one direction that is correct: a child's
alpha applies on top of its parent's, so a bar at 50% carrying text at 50% renders that text at 25%,
and never the reverse.

`maxNameLength` counts **characters, not bytes** — a byte slice can land inside a multi-byte
character and emit half a code point, and the names most likely to need truncating are exactly the
accented ones. It sits above WoW's 12-character player-name limit because a group meter also lists
NPCs, which are not bound by it — but not far above it: it shipped at 20, which is wider than any
name in a full group of players and spent that width on the columns beside it. The realm is stripped
regardless of the number.

The name column's own width is computed from this cap (`modules/Window.lua`'s `nameColumnWidth`), and
`Constants.NAME_CHAR_RATIO` / `NAME_COLUMN_PAD` are calibrated so a **20**-character cap at 11pt with
the icon on lands on exactly `NAME_COLUMN_WIDTH`, a measured value. The shipped cap computes
narrower, which is the point of the setting; `tests/test_window_layout.lua` pins the calibration.

Both the strip and the cap are **gated on the concat probe**: `string.match` and `string.sub` read
the characters of a value, and doing that to a secret is what rule R1 forbids, so a `ConditionalSecret`
name reaches the widget untouched and uncapped.

`deathTimeFormat` labels a death in the Deaths tooltip and the death drill-down — the time of day,
or how long ago. It is stored here, under `window.text.*`, and **edited on Windows > Tooltip >
Contents > Deaths** since item 020: no cell reads it, so its row carries `page = "tooltip"` (Tooltip's
Defaults resets it, `/mm list` lists it under tooltip) while Copy settings from still carries it with
the bar text, because a copy follows the stored group. A third value, "time into the fight", was built and removed: nothing on the client
can date a past death against the run it happened in, and the captures that establish that are on
[issue #18](https://github.com/tusharsaxena/MultiMeters/issues/18). Both surviving values read the
recap's own newest event timestamp, which is absolute epoch and always present.

**Nothing here divides anything.** `numberFormat` picks which `NumericRuleFormatter` instance
`modules/Format.lua` hands the value to; the formatter does the division natively, which is the only
legal way to render "12.4M" from a secret. `percent` is the one slot that goes quiet in combat —
`modules/Aggregator.lua` only produces it when both operands were accessible, and empty means
"cannot be known right now", never "zero percent". That is why neither shipped slot is `percent`.

A `rate` slot renders only for stats whose catalog row sets `isRate` — `DamageDone` and
`HealingDone`. Counting stats leave it empty rather than announcing "0.42 interrupts per second";
that is a property of the **stat**, not of the slot, which is why both slots offer `rate` and both
drop it on the same columns. A cell whose slots both come back empty stays empty, as above.

### `icons` — the marks in the name column

`showIcon = true` · `size = 14` · `position = "LEFT"`.

**ONE SLOT, ONE TOGGLE.** There were three flags, one per icon kind, and a player who turned them all
on got three textures competing with the name for a column that has to hold a name. The slot picks
its own icon per row, in this order: a **breakdown row is a spell**, so it draws the spell's icon and
stops; otherwise the **spec** where `specIconID` is known, because that separates the three druids in
a raid where a class icon cannot; otherwise the **class**; and a **role never** — three roles across
a whole raid identifies nobody, and it was the icon most likely to be on screen when the name column
ran out of room.

`schemaVersion` 3 migrates the old flags: `showIcon` is on if *any* of the three was, since somebody
running the role icon alone had asked for an icon, and the three dead keys are removed rather than
left to rot in every saved profile.

`classFilename` and `specIconID` are both `NeverSecret`, so this column renders in full even when
every number to its right is opaque.

### `tooltip`

`show = true` · `anchor = "BESIDE"` · `offsetX = 0` · `offsetY = 0` · `showSpells = true` · `maxSpells = 10` · `maxDeaths = 12` ·
`showAllStatsOnName = true` · `hideInCombat = false`.

Its own appearance, kept separate from `bars` and `text` on purpose — a 14px spell line and a 90px
cell are different surfaces, and a texture or a size that reads across one often does not across the
other: `barTexture = "Ka0s Default"` · `barTextureFromSkin = true` · `barSpacing = 1` · `scale = 1.0` · `barColorMode = "class"` · `barColorFromSkin = false` (on, the skin's bar fill under Custom and for a row with no class) · `barAlpha = 0.85` · `barBgColorMode = "custom"` ·
`barBgAlpha = 0.1` · `barBorderStyle = "None"` · `barBorderStyleFromSkin = true` ·
`barBorderSize = 1` · `barBorderColor = { r = 0, g = 0, b = 0, a = 1 }` ·
`barBorderColorMode = "custom"` ·
`font = "Ka0s Prototype"` · `fontFromSkin = true` · `fontSize = 12` · `fontOutline = "@skin"` ·
`textColor = { r = 1, g = 1, b = 1, a = 1 }`. One color for **both** number slots: the amount used
to be hardcoded gold and the share hardcoded white, which read as two kinds of number when they are
one line's two figures.

`barBorderColorMode` is options-ui-§17's companion beside the outline's swatch, added in the
settings-revamp-v2 pass. Two values, `class` and `custom`, and `class` is **the hovered player's** —
the same class the fill it surrounds takes, because a tooltip is opened over one row and is about
that row.

The Targets section: `showTargets = false` · `maxTargets = 3`.

The death-line section: `showDeathCaster = true` · `showDeathSpell = false`. Each line of a Deaths
cell's tooltip names what ended that death — `Death 3 | Ragnaros`, or `Death 3 | Ragnaros | Sulfuras
Smash` with both on — read off the recap's **newest** event, which is the killing blow (the array
arrives newest first, the same fact the timestamp is taken from). Two switches rather than one
because they answer different questions: who killed me is a positioning question and what killed me
is a cooldown question.

**The caster ships on and the spell ships off.** `Death 3` alone says nothing the reader did not
already know — the count is in the cell they hovered to get here — and one name closes that. The
second name is what makes the line long: a spell name is the longest thing on it, it is the half most
often absent, and it answers a question a reader has *after* clicking into the recap rather than while
scanning the list.

Both halves go quiet on their own terms and neither absence is a failure — an environmental death
sets `hideCaster`, a melee swing has no spell name (and is named "Melee", as Blizzard's own recap
does), and a restricted pull can hand either back **secret**. Everything leaves
`modules/Tooltip_Lines.lua`'s `killingBlowOf` through `plainWord`, so what cannot be read plainly is simply
not drawn: the label is built with `..` and every piece of it is a plain string by construction.

`anchor` takes two values, and both open the tooltip **beside the window**, outside its outer edge,
never over its rows (WowAddonStandards standalone-windows, *Tooltip placement*; AD-92-MM). A meter
row is a body element, and a tooltip beside the hovered cell covers the very rows the player is
comparing it with. `BESIDE` ("Beside the window", the default) tries the right first and flips left
when there is no room; `BESIDE_LEFT` ("Beside, prefer left") tries the left first. The choice is
`LibKa0s-Tooltip-1.0`'s `prefer`. The owner kept a choice of two over a fixed rule on 2026-11-17
(option A). `schemaVersion` 27 moves every stored value to `BESIDE`, and an unrecognized value is
placed like `BESIDE` for the same reason.

**The eight 3×3 boxes and "at cursor" are gone.** "At cursor" landed wherever the pointer was inside
a cell, and the boxes, which replaced it in v10, sat over the cell's neighbors.

**The placement is applied after `GameTooltip:Show()`**, because the placer needs the tooltip's real
size. The tooltip is owned at `ANCHOR_NONE` (`Tip.Own`), filled and shown, and `applyPlacement` calls
`PlaceBeside` with the window's clean `anchor` frame as the group and the hovered cell's row as the
element. Its top is level with the row's top. The point is one absolute point on UIParent, so nothing
is anchored to a cell that has held a meter value (rule R3). `offsetX` and `offsetY` nudge it: the
measured rects move by the pair before the point is computed, so the result is still clamped on
screen and nothing reads a point back off the tooltip. `offsetX` widens the group on the side it
points to instead of moving it, so it can push the tooltip further out on that side but never back
over the window. When only the tooltip's own size is unreadable (secret mid-pull), it is still placed
beside the window, on the side with more room. When the window or the row cannot be read either, or
the library is absent, the tooltip attaches centered above the row (`BOTTOM` on its `TOP`, 2 px, a
negative `offsetY` not applied), `pcall`'d. It never follows the cursor.

`maxSpells = 0` means "every spell the breakdown collected", which is the collector's own ceiling of
64 rather than literally unbounded — the "and N more" line stays honest about anything past it.

`show = false` opens no tooltip over the window's cells, names, breakdown rows and deaths:
`modules/Tooltip.lua`'s `openTooltip` refuses before it claims `GameTooltip`. The title bar's buttons keep
theirs. `maxDeaths` caps the list a Deaths cell shows, 0 for every death.

`showTargets` is off by default for two separate reasons: it costs one provider call per enemy on a
hover to build (cached per session afterwards), and it is a **summation**, so it is absent for the whole of a pull rather
than approximated ([data-flow.md §9](data-flow.md)).

`hideInCombat` is a **preference, not a guard**: a tooltip's numbers go through the formatter like
every other, so nothing about it is unsafe mid-pull — it is simply in the way. The combat test
behind it is `UnitAffectingCombat("player")`, not `InCombatLockdown()`; the setting is a statement
about the player, not about whether secure writes are currently legal.

### `visibility`

All seventeen are on one tab, **Rules**, under three subsection headings (item 020).

**Show in** — every context `true`: `dungeon` · `raid` · `arena` ·
`battleground` · `delve` · `scenario` · `world`.

**Hide when** — every rule `false`: `hideWhenSolo` · `hideInVehicle` ·
`hideWhenMounted` · `hideWhenSkyriding` · `hideOnTaxi` · `hideInHousing` · `hideInPetBattle` ·
`hideWhenDead`.

**Combat** — `hideInCombat = false` · `hideOutOfCombat = false`.

**Show everywhere, hide nowhere.** A fresh profile draws the meter wherever the player stands and
nothing takes it away until they ask for it. This reverses 0.1.0, which shipped the open world off
and four rules on. That version was deciding on the player's behalf that a meter in the open world
is noise, and the cost of being wrong is this feature's worst failure: a window that never appears,
with seventeen checkboxes to read before you can tell which one did it. A default that only ever
shows has no such failure mode.

Refused **at the source** (`performance-§6`): a hidden window does not merely skip its draw, it
stops asking the provider for data. `modules/Visibility.lua` maps Blizzard's `instanceType` to these
keys, and anything it has never heard of resolves to `world`. Note what that means now `world` ships `true`:
an instance type a future patch invents **shows** rather than hides — the opposite of 0.1.0's
deny-by-default fallthrough, and the deliberate trade. A context nobody has taught this addon about
draws a meter the player can switch off, rather than silently withholding one they cannot find the
switch for.

**Delves resolve before the instance-type table**, because Blizzard has no delve instance type: a
delve reports `"scenario"`, the same token an ordinary scenario and a follower dungeon report.
`Compat.IsInDelve` owns the three-signal ladder that separates them — `C_PartyInfo.IsDelveInProgress`,
scenario difficulty `208`, `C_DelvesUI.HasActiveDelve` — and takes ANY of them as authoritative,
because outdoor delves do not light all three up together.

**Every rule after the context block is hide-shaped**, and that is load-bearing rather than a naming
habit. A key missing from a stored window has to read as "nothing objects"; a show-shaped key is
`false` when absent, so a profile written before the rule existed would have every window hidden by
a setting its owner never touched. `Database.EnsureWindowShape` backfills the shape, but on a
schedule `modules/Visibility.lua` cannot see and must not depend on. `hideInCombat` and
`hideOutOfCombat` are therefore two independent rules rather than one tri-state; ticking both is a
window that never shows, and `/mm diagnostics` still names the side of the pull that decided.

The order of evaluation is context first, then every veto, then combat. Running it the other way
round would report `solo` as the reason a window is hidden in the open world, when the real reason
is that the player switched the open world off.

### `columns` — the ordered stat list

An **array, and it is the whole catalog** — one entry per statistic in `Constants.STATS`, each
carrying `enabled`. Filled by `NS.DefaultWindow` rather than written out in the template, so the
catalog in `core/Constants.lua` stays the single source of truth for which statistics exist;
`Constants.DEFAULT_STAT_KEYS` chooses which of them ship **ticked**.

```lua
columns = {
    { stat = "DamageDone",           enabled = true  },
    { stat = "HealingDone",          enabled = true  },
    { stat = "Interrupts",           enabled = true  },
    { stat = "Dispels",              enabled = true  },
    { stat = "AvoidableDamageTaken", enabled = true  },
    { stat = "Deaths",               enabled = true  },
    { stat = "Absorbs",              enabled = false },
    { stat = "DamageTaken",          enabled = false },
}
```

**Enabled entries always come before disabled ones**, and that ordering is a stored invariant rather
than something the page maintains — `/mm set window.columns ...` and a hand-edited SavedVariables
reach the seam without ever drawing a block. The enabled prefix, in order, is what the window draws
left to right.

It was a SUBSET the player assembled until schemaVersion 12. It is the catalog now because the
Columns entry is a fixed list of blocks you tick and drag rather than a list you add to and remove
from — and a page with no add button needs every statistic already present to tick.
`width` and `showBar` went with that change: width had been dead since the window began auto-sizing
(`BuildLayout` divides the frame width evenly across the visible columns and never read `col.width`),
and the bar is unconditional.

`EnemyDamageTaken` is not offered as a column at all — it is read, never cataloged (issue #2) — and
a stored column naming it is now **dropped** by the normalizer rather than listed, because there is
no longer a remove button to act on it with. `Dps` and `Hps` are absent from the catalog entirely and
never queried: `amountPerSecond` ships on the same source row as `totalAmount`, so one `DamageDone`
read fills both halves of the column.

### `data`

`sessionType = Const.SESSION_TYPE.Overall` · `sessionID = Const.NO_SEGMENT` · `sortMode = "value"` ·
`sortColumn = "DamageDone"` · `sortAscending = false`.

**All five are hidden schema rows** (issue #50), filed under Windows > Header beside `frame.minimized`.
Every one of them is chosen by a control on the window itself: the header's segment menu picks
`sessionType` or pins a stored segment in `sessionID`, and one click on a column header writes the three sort fields
(`modules/Window_Header.lua`'s `SortByColumn`). `architecture-§5` reads a control that chooses a
value as setting it, so they are preferences rather than a remembered view, and a preference goes
through the helper. The controls write them through `NS.SetByPath` / `NS.SetByPaths` with the
window's own id, so a click on one window never writes the window the settings panel is pointed at.
`/mm set window.data.sortColumn HealingDone` takes the same path and the same validation: a stat
outside the catalog, a sort mode the aggregator does not know or a session type the menu never
offers is refused. The three sort rows' `onChange` drops the frozen order, so a sort written from
the CLI takes effect exactly as a click does.

They were rows once, on a Data page, and were deleted because the click wrote around the seam and a
CLI path beside it was a second writer onto the same fields. With the click on the seam there is one
writer again. They stay hidden because a panel copy of a control three inches from where the player
is looking would be a second place for the two to disagree.

**`mergePets` and `throttle` used to live here** and are addon-wide from `schemaVersion` 5, at
`profile.data`. Neither described a window: one says what a pet's damage *is*, the other is a refresh
rate, and two windows disagreeing about either is two answers to one question. The migration lifts
the **first** window's pair per profile and removes the keys from every window — there is no merge
rule that is right for a player who set two windows differently, and the first window is the one at
the top of their own picker. Note that the `== nil` rule that governs `EnsureWindowShape` deliberately
does **not** apply to that step: AceDB's defaults merge runs before any migration, so `profile.data`
is already filled with the shipped values and "the player set this" cannot be told from "the merge
just wrote it" — the window's value is the only one carrying intent.

`sortMode` is `value` / `name` / `provider` / `roster` — `name` is what the **Player** column header
sorts by — and it governs the **unrestricted** build only. While
the Combat restriction is active the rows are the engine's own ranking of the sort column, because
`sourceGUID` is secret and there is nothing of ours left to sort; see `docs/data-flow.md`.
`sortColumn` and `sortAscending` **do** still reach a restricted grid — picking a stat re-ranks it to
the engine's ordering for that stat, and the direction is applied as a reversal — so the two of them
are live in both states while `sortMode` is not.

**`sessionID` is the fifth hidden row, and its "none" is a number.** The segment menu chooses it, so
by `architecture-§5`'s own test it is a preference, and a preference goes through the helper. Its
unpinned state used to be `nil`, which no row default can state, so it is now
`Constants.NO_SEGMENT` (`0`): the row's default, the value its validator accepts beside a positive
integer session id, and what `Database.PinnedSegment` answers as "no pin" for every reader. The
client's session ids are positive, so the sentinel names none of them; a
[smoke test, GRID-32,](smoke-tests.md#grid) confirms that on a live client.
`SetSegment` writes it through `NS.SetByPath` for its own window. `SetSessionType` clears it in the
same `NS.SetByPaths` batch as the type. `DropStaleSegment` clears a stale one through the seam too,
because a row wins. `WindowManager:CopyFrom` carries it in its batch like the other four. An account
saved before the row existed has no key, and `Database.EnsureWindowShape`'s backfill fills in the
sentinel.

When it *does* pin one it **overrides `sessionType`**, and every read path honors it — the aggregator's
column reads, the header's duration, the tooltip's spell breakdown and the drill-down's. A pinned id
the client no longer holds is dropped back to `NO_SEGMENT` by `WindowProto:DropStaleSegment` at the top of
the next refresh, because a stale id does not error, it silently reads an empty session.

---

## The window-relative path model

This is the part of the schema a reader will not guess, and it is the only thing about the schema
that is not standard-issue. The settings **runtime** — path splitting and walking, the row index,
the single write seam, the all-or-nothing batch and the bulk bracket — is
[`LibKa0s-Schema-1.0`](https://github.com/tusharsaxena/LibKa0s) minor 2 (LibKa0s v1.56.0, adopted in
issue #52). `settings/Schema_Paths.lua` builds the one instance of it (`NS.SchemaRuntime`) and
supplies what is this addon's own:

| Descriptor field | What this addon supplies |
|---|---|
| `rows` | `NS.Schema` itself, by reference, with the hidden [columns row](#the-columns-row) appended |
| `resolveRoot(parts, windowId)` | the window-relative model below: the window id handed in, else the active window, else `db.profile` for a global path; `nil, "No window is selected."` when there is nowhere |
| `announce` / `announceBatch` | one `CONFIG_CHANGED { section, windowId }` plus the panel's in-place scalar re-sync — per write, or **once** per batch |
| `debug` / `format` | `NS.Debug`, resolved at call time; the value handed through untouched so `NS.Debug`'s deferred, secret-safe formatting renders it (the column array logs `N shown`) |
| `resetExempt` | `{ ["global.minimap.shown"] = true }` — the sweep veto `launcher-§3` asks for |
| `writeThrough` | `{ "enabled" }` — `options-ui-§1` route (a). On a load without LibKa0s-Options-1.0 (the library absent, or a partial payload) the composed Master-controls `enabled` row does not exist; the seam then stores the path raw at `db.profile.enabled` and `announce` pulls the latch (`NS.SyncEnabledHold`), the row's absent `onChange`. On a full load the row claims the path and the list does nothing. It is the only composed row a host verb writes: `/mm lock` writes each window's hand-written `window.frame.locked`, and `/mm test` goes through `modules/WindowManager.lua` |
| `L` | this addon's own refusal wording |

The public names every caller used stay, as thin shims over the instance, so no call site moved:
`NS.FindSchemaRow`, `NS.RegisterSchemaRows`, `NS.GetSetting`, `NS.SetByPath`, `NS.SetByPaths`,
`NS.ApplyDefault` and `NS.Bulk`. With LibKa0s absent the same file builds the instance from its own
**degradation stub** — see [below](#the-degradation-stub). The array of rows kept the name
`settings/Schema.lua`.

### The problem

Almost every setting is per-window, and a window is an instance the user creates at runtime. Written
out absolutely, a window row's path would have to be:

```
windows.<id>.frame.width
```

Dynamic, unknowable when `settings/Schema_Paths.lua` loads, and impossible to express in the **flat
path model** that the CLI (`LibKa0s-Slash-1.0`) and the panel (`LibKa0s-Options-1.0`) both read. A
flat path addresses a fixed named leaf; `<id>` is neither fixed nor named.

### The resolution

A window row's path is **relative to a window** and is spelled with a `window.` prefix:

```lua
{ path = "window.frame.width", type = "number", default = 694, page = "frame", ... }
```

The runtime's `resolveRoot` resolves that prefix against the window id a caller names, or, with
none, against the session's **active window** — `NS.State.activeWindowId`, which the settings
panel's window picker moves. Global rows keep absolute paths and resolve against `db.profile` — all
but one: `global.minimap.shown` names its store because `launcher-§3` puts LibDBIcon's table in the
global one, and its own get/set pair reaches it. There are thirty-seven of them:
`enabled`, `global.minimap.shown`, the four `master.*` controls (`options-ui-§15`'s addon-wide visibility, scale and alpha, and Lock frame,
the session-only view over every window's own `frame.locked`), `data.mergePets`, `data.throttle`,
`sim.stepDelay`, the three `general.*` fade rows and `general.toolScale`, `insights.scale`, the four `export.*` preferences, the eight `statColors.*` swatches, the eight `skin.*` rows, and
the three composed `sessionOnly` rows `state.testMode`, `state.sim` and `state.debugConsole`. Those three and
`master.locked` are the four session rows, whose own `get`/`set` are the whole of their storage. The
other 178 rows are window rows.

```lua
-- settings/Schema_Paths.lua (abridged)
local function resolveRoot(parts, windowId)
    if parts[1] == "window" then
        if windowId ~= nil then                  -- an explicit id is taken literally
            local w = NS.Database.FindWindow(windowId)
            if not w then return nil, L["No window is selected."] end
            return w, 2, windowId
        end
        local w, id = activeWindow()             -- picker's selection, else windows[1]
        ...
        return w, 2, id
    end
    ...
    return NS.db.profile, 1, nil
end
```

`activeWindow()` falls back to **the first window in the registry** when nothing is selected, rather
than to nil. The CLI has no picker, and `/mm set window.frame.width 300` typed on a fresh login must
mean something rather than fail with a message about an internal pointer the user has never heard
of. `settings/Windows.lua` and `settings/Columns.lua` heal a stale pointer the same way on every
read.

### What it buys

One schema, one write seam, and one sentence that is true in both surfaces: **`window.frame.width`
means "the window I am editing"**, on the CLI exactly as in the panel. The picker retargets all
178 window rows by moving one integer of session state instead of by rewriting every path. The panel does
not filter rows per window — it *moves the window every row resolves against*, which is why
`NS.SchemaForPage(pageKey, filter)` accepts the library's `ctx.unit` and passes it through
untouched.

### Why `NS.ValidateSchema` exists

The cost of the relative model is that a `window.`-prefixed path is resolved against a table that
does not exist until runtime, so a typo cannot fail at load. `NS.ValidateSchema()` is what closes
that hole. It runs from the options descriptor's `validate` hook at panel creation and is asserted
to return **0** by the headless suite. Two independent checks per non-session row:

1. **Resolution.** Every path must resolve against `defaults/Profile.lua` — `window.` rows against
   `NS.WINDOW_TEMPLATE`, global rows against `NS.defaults.profile`. A path that does not resolve is
   a setting whose writes land on a key nothing reads: the panel renders, the widget shows the row's
   own default, the write succeeds, and nothing anywhere says so. The row's own `default` is **not**
   an escape hatch from this — a row with a good default and a typo'd path is the worst case, not
   the exempt one.
2. **Agreement.** The row's `default` must equal the value the defaults tree ships. The two are
   restated in two files on purpose: one is what a widget shows before the db exists, the other is
   what a fresh profile is built from. A single shared reference would agree with itself by
   construction and prove nothing. A disagreement means a Defaults click silently moves a setting
   somewhere the addon never shipped it — the bug this function exists to catch.

Table defaults (every color) are compared field-wise one level deep, which is exactly as deep as
this schema's table defaults go.

---

## Row shape

```
path         resolution path. `window.`-prefixed = active window; else db.profile.
type         "bool" | "number" | "string" | "color". THE widget dispatch key —
             the options major picks a maker from it and the slash major picks a
             parser from the same field, which is what keeps the CLI and the panel
             agreeing about what a row is. There is deliberately no separate
             `widget` field: a second selector is a second thing to keep in step.
default      the shipped value; MUST equal defaults/Profile.lua's.
page         the page key. Groups `/mm list`, feeds the panel's rowsForPage, names
             the CONFIG_CHANGED section, and `page == "profiles"` is the reset-all
             veto. One key, four jobs.
group        section heading inside the page, AND the tab label on a tabbed page --
             `RenderTabbedSchema` partitions a page's rows by `group`, in
             declaration order, and draws one tab per distinct value. One tab is
             exactly one group; there is deliberately no second field naming a
             tab. A group whose every row is `hidden` is still real for `/mm
             list` and the schema-vs-defaults check, and never becomes a tab —
             `rowsForPage` drops hidden rows before grouping runs.
subgroup     a heading drawn INSIDE a tab, whenever the value CHANGES within a
             group (options-ui-§7). It names the KIND of control a mixed tab is
             holding -- Background, Border, Layout, Icon, Color, Opacity,
             All surfaces -- never a repeat of its own tab's name, and never a
             second tab level. Like a group it must be CONTIGUOUS, or its heading
             prints twice. Most of the Windows rail's tabs carry them; a tab
             holding one kind of control needs none.
label, desc  displayed strings, localized at declaration through NS.L. The flow
             engine reads `row.tooltip or row.desc`, and this addon spells it
             `desc` everywhere -- including on composed rows, where `dress()`
             clears the composer's English `tooltip` as it writes one.
tail         the sentence that closes the tooltip: "Needs <row label>." or
             "Multiplied by ..." (options-ui-§21). `Schema_General.lua`'s last pass
             appends it, so it always follows the default sentence.
defaultAfter the library's stamp for its default sentence (options-ui-§32). A
             composer sets it on its own rows; the same last pass sets it on every
             drawn hand-written row except a color, a Quick style broadcast and
             the window's name. "Default: <value>." is worked out at the hover
             from `default`, so no locale string restates it.
startsLine   flush the pending line BEFORE this row, so a declared pair cannot be
             split across two lines by an odd number of widgets above it. Carried
             by every color swatch, which is what makes "the mode is immediately
             to its right" a property of the declaration rather than of parity.
classColorSource   "player" | "unit" -- WHICH class this surface's `class` mode
             means, DECLARED rather than inferred (options-ui-§17). The path does
             not decide it: everything under `window.*` here is per-window, and the
             split is by surface. A cell, its outline and the tooltip are about the
             ROW's player (`unit`); the window's chrome, both header strips, the
             backdrop and the border are about the window, so they are the local
             player's (`player`).
min/max/step/fmt/isPercent    slider shape.
values/sorting/dialogControl  dropdown shape. A `number` row carrying `values` is
             inferred as an enum by both majors and constrained rather than clamped.
validate     optional predicate; a false answer refuses the write.
normalize    optional (Schema minor 2): runs after `validate` accepts, and its
             answer is what is stored; nil refuses. Only the columns row has one.
hidden       kept off the panel (`NS.SchemaForPage`), still writable, listable
             and validated: `frame.minimized`, the export choices, the header
             controls' five and the column array.
onChange     optional reaction for the few settings CONFIG_CHANGED cannot express.
sessionOnly  never persisted; the row's own get/set are the whole storage.
composed     stamped by `expandBlocks` on every row a LibKa0s composer emitted.
             Inert to every reader of the schema; it exists so
             tests/test_degraded.lua can say exactly which rows a library-less
             install is allowed to be missing rather than compare two totals.
```

### The composed blocks

Roughly a third of the rows are not written out. `options-ui-§15`, `§16` and `§17` fix the master
controls and the font, border and bar groups across the collection, and `LibKa0s-Options-1.0`'s
composers emit each from one declaration (`anti-patterns #73`). What that changes about the row shape
is nothing at all — a composer returns an array of **ordinary rows**, so `rowsForPage`,
`ApplyDefault`, `RestoreDefaults`, the CLI and the reset sweep all keep working untouched.

The calls live in `settings/Schema_Compose.lua`, which is what the array in `settings/Schema.lua`
is declared out of. What they add around the composers is three things:

- **`keys` and `defaults`** on every call, so the composed rows land on this addon's existing paths
  at this addon's shipped values. **The composer must not change what is stored.**
- **`dress(rows, byPath)`** afterwards, which puts back what the composers have no override for: the
  slider bounds, the `%d px` or `%d pt` suffix, the validator, the stored value set behind a dropdown,
  and this addon's own sentence in the tooltip of a row that is not the library's. A size or border
  row's sentence goes in the call's own `tooltips` instead.
- **`withMode(rows, after, modeRow)`**, which swaps the composer's boolean `Use class color`
  companion for this addon's color-**mode** dropdown — the richer form `options-ui-§17` names and
  forbids converting back — splicing it immediately after the swatch.

See [settings-panel.md](settings-panel.md#the-composed-blocks) for which block is used where, and
`docs/ARCHITECTURE.md`'s deviation register for what a load without LibKa0s does to them.

### The minimap row — exactly one inverted row

`global.minimap.shown` is the one stored row that carries its own `get`/`set` pair (declared with the
row's decor in `settings/Schema_Compose.lua`), and two things about it are the library's rather than
this addon's. The runtime hands a row carrying `set` its value and stores nothing itself, so every
route — `/mm set`, the checkbox, `/mm reset` — reaches both through the pair.

**Its store is `db.global`**, not the profile — `launcher-§3`, for the reasons under
[`minimap`](#minimap--and-it-lives-under-global) — so the path is spelled with its store in it, and
the pair resolves `NS.db.global.minimap` at call time rather than through `resolveRoot`.

**Its path reads in its own sense, and names no storage key.** The path is `global.minimap.shown`
(`launcher-§3`, standard v2.65.0), so the CLI name says what the checkbox says. What is stored is
still LibDBIcon's `db.global.minimap.hide` — the key the v15 migration moved to the global store —
so a player's choice made under the old `global.minimap.hide` path carries over untouched, with no
SavedVariables step and no `schemaVersion` bump, and no `shown` key is ever written. The old path is
now an unknown setting (`/mm get global.minimap.hide` answers *Setting not found*).

**Its boolean says SHOWN while LibDBIcon's key says HIDDEN**, so `get` answers `not hide` and `set`
stores `hide = not v`. A checkbox labeled with a negative is the settings-panel double-negative everyone
mis-clicks once, and the alternative — a second `minimap.show` key beside the library's own — would
be two records of one state, free to disagree the first time the player used LibDBIcon's own menu
(**anti-pattern #81**). The row's `default` is therefore what a user would have **clicked** (`true`,
shown) while the defaults tree ships `hide = false`; `NS.ValidateSchema` compares the two as
opposites, and `NS.ApplyDefault` needs no round trip because `set` inverts on the way in.

The `set` also calls `NS.Launcher:SetShown`, so the button follows the checkbox immediately rather
than at the next reload — and so `/mm set global.minimap.shown false` and the checkbox do the
identical thing. This replaced a generic `row.invert` flag that exactly one row ever carried; a
two-line facility with one user reads as a facility, and named for what it is, the next reader knows
there is no second inverted row to find.

### `sessionOnly` — exempt from validation, still rows

`state.testMode` and `state.debugConsole`, both emitted by the `MasterControls` composer and dressed
with their accessors in `settings/Schema_Compose.lua`, and `state.sim` (Sim mode, R6-SIM), whose accessors
the composer builds from the launcher's own sim pair, are never persisted, so they have no home in the defaults
tree and `NS.ValidateSchema` skips them. They are rows anyway because they belong on the page and in
`/mm list` beside the settings they sit next to — a toggle that exists only in the panel is a toggle
the CLI cannot reach. Their own `get` / `set` **are** the whole storage; the runtime's `Get` returns
`row.get()` directly rather than `and`-ing it through, because a session row answering `false` is a
real answer and `row.get() or nil` would turn every "off" into "no such setting".

A row with no `default` is **not restored**: `NS.ApplyDefault` writes nothing and answers exactly
`false`, the contract `LibKa0s-Schema-1.0`'s `S.ApplyDefault` keeps, and `/mm reset <path>` prints
`LibKa0s-Slash-1.0`'s `NO_DEFAULT` line for it (Slash minor 15). That is why both session rows are
handed a `false` default through the composer's `defaults`: without one, Reset all settings would
walk past a running test mode or an open console.

### `onChange` — the exception, not the rule

The default refresh for every row is the `CONFIG_CHANGED` message `NS.SetByPath` sends, and
`settings/Schema_Paths.lua` is its **one sender**. Windows subscribe and re-read their upvalues; the
panel re-reads its scalars. `onChange` exists only where the message genuinely cannot express the effect:

- every `window.visibility.*` row and `master.visibility` → `refreshVisibility()`, because the effect
  is a window appearing or disappearing (the show ladder's decision), not a window redrawing;
- `enabled` → `NS.SyncEnabledHold()`, the stand-down latch;
- `window.data.sortColumn`, `.sortMode` and `.sortAscending` → `dropFrozenOrder()`, which wipes the
  aggregator's cache;
- the six [meta rows](#the-four-meta-rows) → their broadcast;
- the `skin.*` rows but `skin.pickerSeen` → `core/SkinSetup.lua`'s apply functions, each its own half;
- `insights.scale` → `InsightsView.ApplyScale()`.

The minimap row used to be another, with a `refreshMinimap` reactor that
called LibDBIcon directly; moving the button is part of the **write** now, in the row's `set` above,
so `/mm set` and the checkbox cannot take different routes to it. `refreshVisibility` lives in
`settings/Schema_Compose.lua` alongside the composers, and resolves
`NS.Visibility` at **call** time rather than at file scope, so it does not depend on what had
finished loading when the schema file ran.

---

## The write seam

`NS.SetByPath(path, value, windowId)` is the single write seam (`architecture-§5`): the runtime's
`S.Set`, fronted only by the refusal wording for a path into the column array. The panel's
widgets, `/mm set`, `/mm reset`, `NS.ApplyDefault` and the global Defaults sweep all land here, so
validation, the debug line, the row's reaction and the refresh cannot be skipped by whichever caller
forgot one. `windowId` is optional: omitted, a `window.*` path means the active window; given, it
means that window and no other (see [the window registry](#the-window-registry-and-its-writer)).

`NS.SetByPaths(writes, windowId, summary)` is the same seam taking several `{ path, value }` writes
as one change — the runtime's `S.SetMany(entries, { instanceId = windowId, act =, scope = })`. Each
entry is checked exactly as `NS.SetByPath` checks it, and every entry is checked before any is
stored, so one refusal stores nothing. Then every entry is stored, then every row's `onChange` runs,
so a reaction reading a sibling row sees the whole batch. Only the tail differs: one
`CONFIG_CHANGED` for the batch, through the descriptor's `announceBatch`. Its `section` is the page when every row shares one and `nil` when they do not, so no
subscriber skips part of a change. The log follows debug-logging-§10 as ruled on 2026-09-12: a batch
logs one `[Set] <path> = <value>` line per row, whatever it is (a resize drag, a header sort, a
segment pick). A **bulk copy or reset** is the one exception. It passes `summary`, and the batch
runs inside the runtime's bulk bracket (`NS.Bulk`) — its first word is the act and the rest the
scope. Inside the bracket the per-row line is muted, and the close logs one `[Set] <summary>: N rows`
line, such as `[Set] copy from 'A' to 'B': 42 rows`. The tag is `[Set]`, which standard v2.44.0
makes a MUST. N counts the writes whose stored value actually moved: the runtime reads each row back
before and after its write while the bracket is open. A row already holding its value is not
counted; a row written twice in one act would count twice, which no act in this addon does.
Copy-from is the only `summary` caller. The library's reset walks reach the same bracket through
the descriptors' `bulkBegin` / `bulkEnd`:
- each page's **Defaults** button logs `[Set] reset <page>: N rows`;
- the Columns entry brackets its array write around the library's page walk, so the brackets nest
  and only the outermost close logs.

A whole-profile reset adds no line from the bracket, because `OnProfileReset` logs it once.

**Order is load-bearing**, and it is the runtime's contract: refuse an unknown path → `validate` →
`normalize` → refuse a missing root → store → log once → react (`onChange`) → announce
`CONFIG_CHANGED` → re-sync the panel's scalars. Reacting before the store would hand a refresher the
old value; logging in the reactor would log it once per subscriber. (Before issue #52 the host's own
seam logged after the reaction; the library logs first, so a raising `onChange` cannot erase the
trace of a write that landed.)

Values are **deep-copied on the way in**. A color table handed straight from a widget (or from a
row's default) would otherwise be shared with whoever else holds it, and editing one window's color
would edit theirs. `NS.ApplyDefault` copies for the same reason, and takes the **row** rather than
the path because both library majors hand over the row. It sets `NS.__restoring` around the write
(the Frame entry's meta color mode reads it) and answers `nil, err` rather than `false` on a refusal,
because exactly `false` is Slash minor 15's "no default".

The announcement carries `{ section = row.page, windowId = <id or nil> }`. A window ignores a
payload naming a different id, so a twenty-window profile does not re-apply nineteen windows because
one of them was edited.

The refresh at the tail is `Helpers.RefreshScalars()` — an in-place value re-read, never a structural
rebuild. A structural refresh here would rebuild the page under a slider mid-drag, and writing a
value emphatically does not change which rows exist. (The picker on the Windows page *does* force a
structural sweep, because there the rows changed **subject**; see `docs/settings-panel.md`.)

---

## The columns row

`window.columns` is an ordered array whose order is the user's, not the schema's. A path model
addresses named leaves; it has no vocabulary for "move this column above that one". So the array is
**one hidden row**, written whole:

```lua
{ path = "window.columns", page = "columns", group = L["Column list"], hidden = true,
  validate = isColumnList, normalize = normalizeColumns }      -- no `default`
```

| Operation | Behavior |
|---|---|
| `/mm get window.columns` | **reads** — through the row, like any other |
| `NS.SetByPath("window.columns", array)` | **accepted whole-array** — the only granularity a path can honestly express |
| `NS.SetByPath("window.columns.2.enabled", true)` | **refused** — no row declares the path, and `NS.SetByPath` says so in words that point at Windows > Columns; the ordinal moves on the next reorder, so a stored reference to it is wrong by the next edit |

`validate` refuses what is not a table; `normalize` (Schema minor 2) does the rest, and its answer is
what the runtime stores (as a copy), logs, reacts to and announces — exactly as for any scalar row.
It proves the array shape before reading anything out of it (a hole or a string key would make
`#value` an arbitrary answer), then rebuilds it entry by entry.

The row has **no `default`**, so no reset reaches it: the Columns entry's Defaults button writes the
shipped array itself, inside the page's bracket (`settings/Columns.lua`). `NS.ValidateSchema` holds
it to resolution alone.

**It REPAIRS rather than rejects**, which is the change schemaVersion 12 brought with it. An entry
naming a statistic this build does not have used to be stored and listed so the player could remove
it; with no remove button and a list that *is* the catalog, there is nothing they could do with the
row. So the normalizer:

- **drops** an entry whose `stat` is not in `Constants.STAT_BY_KEY`, and **drops** a repeat — the
  first appearance wins, so a later duplicate cannot quietly overrule the position already given it.
  Two Damage columns would show identical numbers twice and double the provider reads for them;
- **appends** every catalog statistic the caller did not mention, `enabled = false`, in catalog
  order — which is what makes a statistic added to `core/Constants.lua` appear on every existing
  profile's page with no migration of its own;
- **partitions** enabled ahead of disabled, stably, so relative order inside each group is the
  caller's.

Two things it still refuses outright, because neither has an answer it could invent: an array that
is not gapless, and one with **nothing enabled** — a window of nothing but names reads as a broken
addon, and there is no way to guess which column was meant to survive.

It is published as `NS.NormalizeColumns` so `core/Database_Migrations.lua`'s `migrations[11]` shares the one
definition. That is a **deferred** read: `settings/Schema_Paths.lua` loads thirty-one TOC entries
later, but the ladder runs on Init, which is the same pattern `migrations[1]` already uses for
`NS.WINDOW_TEMPLATE`.

Rebuilding rather than accepting the caller's table means any extra key someone smuggled in is
dropped rather than persisted into a profile the renderer will not read, and the runtime's copy on
the way in means the stored array never shares a sub-table with whoever handed it over. The write
takes the **same** debug line, `CONFIG_CHANGED` message and panel re-sync every scalar write takes —
a direct table write in the page would be a second seam that looks identical and announces nothing.

## The degradation stub

With `libs/LibKa0s` absent, `settings/Schema_Paths.lua` builds the same instance from its own stub,
in the shape LibKa0s `docs/api/Schema/version-2-docs.md` ("The degradation stub") prescribes,
modeled on BankLedger's and trimmed to what this addon calls: the lib-level `SplitPath`, `Read`,
`Write` and `SameValue`, and `New` answering `FindRow`, `AddRows`, `Get`, `Set`, `SetMany`,
`ApplyDefault`, `BulkBegin`, `BulkEnd` and `BulkRun`. It is **write-completing and log-silent**:
reads, writes, `validate`, `normalize`, `onChange`, `announce`/`announceBatch`, the all-or-nothing
batch, `writeThrough` (the listed `enabled` stored raw; every other row-less path still refused) and
the bracket depth the sweep veto reads are real; the `[Set]` line and the bracket's tally
are not (the degraded DebugLog stub would discard them anyway). The header controls, the window
placement, copy-from, the lock sweep and the degraded Reset All all keep writing through it.

**A deliberate, documented duplication**, pinned by `tests/test_surface_parity.lua`: the stub's
instance against a live one and the stub library against the live library, both from real loads,
each trimmed member named with its reason, plus a degraded batch landing in the store with one
announce.

---

## Merging a stored profile forward

AceDB's defaults merge fills keys of tables it knows about. It does **not** know that
`profile.windows[3]` is supposed to look like `WINDOW_TEMPLATE`, because it cannot reach inside an
array. So the per-window merge is ours, in `Database.EnsureWindowShape` → `fillMissing`.

### The `== nil` rule

```lua
for k, v in pairs(template) do
    if stored[k] == nil then
        stored[k] = copy(v)
    elseif type(v) == "table" and type(stored[k]) == "table" and v[1] == nil then
        fillMissing(stored[k], v)
    end
end
```

The presence test is `stored[k] == nil`. **It is never `stored[k] or template[k]`.**

`or` cannot tell *unset* from a stored `false`, `""` or `0`, and this profile is full of exactly
those values — `frame.locked = false`, `skin.font = ""`, `rows.maxRows = 0`,
`bars.border = false`, `icons.showIcon = false`, `visibility.world = false`. An `or` merge would
silently reset a user's deliberate "off" back to the shipped "on" on every single login, and would
do it invisibly, because the setting they turned off would simply be on again.

The same rule appears in `core/CoreSetup.lua`'s `fallbackRGBA` (a stored channel of `0` survives as
`0`) and in `settings/Schema.lua`'s session-row read. It is one rule, applied everywhere a stored
value can legitimately be falsy.

### Arrays are left alone

The recursion guard is `v[1] == nil` — recurse into **keyed** sub-tables only. `columns` is an
ordered list the user edits, and key-filling it against the template would re-add columns they
removed. An **absent** `columns` array is a broken profile rather than an older one, and gets an
empty table so the window still renders.

`fillMissing` is idempotent and shape-driven, so it is safe to run on every login, every profile
swap, and after every `CopyFrom` and `Duplicate` — which is exactly where
`modules/WindowManager.lua` calls it.

---

## Profile lifecycle

A profile switch, copy or reset runs the migrations, clears the active-window pointer and the session
caches, and fires one `PROFILE_CHANGED`. The addon uses one shared `"Default"` profile unless the
player opts into per-character ones. The handlers, the fan-out and what a profile never holds are in
[profiles.md](profiles.md).

---

## Adding to the schema

The full recipe, with the gotchas, is in [common-tasks.md](common-tasks.md#add-a-new-setting). The short
version: one row in `settings/Schema.lua`, one matching default in `defaults/Profile.lua` at the same
path (relative to `WINDOW_TEMPLATE` for a `window.` row), the label and desc in `locales/enUS.lua`,
and nothing else — `/mm get|set|list|reset`, the page widget, the per-page Defaults button and
`/mm resetall` all follow. Then run `lua tests/run.lua`, which asserts `NS.ValidateSchema() == 0`.
