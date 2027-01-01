-- core/Constants.lua
--
-- Named constants pulled out of the modules so each value lives in exactly one
-- place and a reader doesn't have to puzzle out a magic number at the use site.
--
-- TOC POSITION: second in the core block — after core/Compat.lua and BEFORE
-- core/Namespace.lua — so every consumer loaded later can read NS.Constants.*
-- without an existence check. Nothing below reads a field this file did not
-- itself publish, so sitting ahead of Namespace costs nothing: the only external
-- table it touches is `_G.Enum`, which the client owns.
--
-- This file MUST stay free of logic — no frame creation, no event registration,
-- no API calls beyond reading Enum tables — so that loading it early has no side
-- effects. Add a constant here only when it is used across modules, or when a
-- comment at the use site would otherwise have to explain the number.
--
-- The largest thing here is the STAT CATALOG: the single source of truth for
-- which Enum.DamageMeterType values this addon is willing to show. Add a column
-- to the addon by adding a row to it; the settings panel's column editor, the
-- defaults, the aggregator's per-stat read loop and the tooltip's header all
-- read the same table.

local addonName, NS = ...

local Constants = {}
NS.Constants = Constants

-- Short alias matching the collection's `Const` idiom. Both names point at the
-- same table, so a reader who learned one in a sibling addon finds it here.
NS.Const = Constants

-- The brand, `Ka0s <Name>` (launcher-§1), in ONE place. Every surface that names the addon to the
-- player reads it from here: the launcher's label, the Keybindings category title
-- (BINDING_HEADER_MULTIMETERS, launcher-§6: "read from the addon's one brand constant (the one its
-- launcher label reads), never a retyped literal"), the debug console's diagnostics brand, the skin owner's label, the settings canvas's parent title, the disabled line and
-- the missing-library line. Not routed through NS.L: a name is not translated. NOT the folder name
-- (`addonName`, an identifier) and NOT the TOC `Title`, which MAY carry color escapes.
Constants.BRAND = "Ka0s Multi Meters"

-- The name a window's title bar reads, without the brand word (standalone-windows, *Title text*;
-- WT-MM, owner ruling 2026-12-18): the debug console's and the perf panel's titles, and the
-- front half of the Insights and Export windows' (MM-A-52). Everything else listed above keeps BRAND.
Constants.BRAND_SHORT = "Multi Meters"

-- ---------------------------------------------------------------------------
-- Shipped media
-- ---------------------------------------------------------------------------

-- The monospace face, from LibKa0s rather than from this addon. A meter is a grid
-- of numbers, and proportional digits make a column jitter as it ticks; a
-- monospace face is what makes "12.4M / 9.87M / 240K" line up on the decimal.
--
-- IT USED TO BE OURS, under media/fonts/. It ships inside the LibKa0s payload now
-- (v1.9.0, `LibKa0s-Media-1.0`) so that every Ka0s addon prints its numbers in
-- one face rather than in one copy of it each — see core/MediaSetup.lua, which
-- publishes this seam and registers the face with LibSharedMedia.
--
-- THE FALLBACK IS A REAL CLIENT FONT, NOT NIL. A degraded install has no LibKa0s
-- and therefore no face, and every reader of this constant uses it as the last
-- rung of a `path or FONT_MONO or STANDARD_TEXT_FONT` chain — so a nil here would
-- fall through, but a path to a file that is not there would NOT: SetFont takes
-- it, fails to load it, and the text simply does not draw. Resolving to the
-- client's own font means a degraded install loses the monospace grid and keeps
-- every number on screen.
Constants.FONT_MONO = NS.MediaFont and NS.MediaFont("JetBrains Mono")
    or _G.STANDARD_TEXT_FONT

-- The LibSharedMedia key the font is registered under — by the LIBRARY, whose
-- catalog spells it this way (`LibKa0s-Media-1.0`'s `FONTS`). Kept beside the
-- path so this addon's defaults, which name the font by key, cannot drift from
-- what was registered.
Constants.FONT_MONO_NAME = "JetBrains Mono"

-- The About/landing-page logo, drawn by LibKa0s' O.BuildLandingPage through the
-- `logo` field of the spec in settings/OptionsSetup.lua. That call site has
-- always reached for this constant; until the collection-wide logo set landed
-- there was no art to point it at, and a nil `logo` makes the library skip the
-- block entirely — which is why the landing page had no picture on it.
--
-- THE .tga IS THE ONLY LOADABLE FORM. The client cannot read the .png master or
-- the .jpg render sitting beside it in media/logos/; both are there for the
-- project page and for regenerating this file, and .pkgmeta keeps them out of
-- the packaged build. A path to a file that is not present draws nothing and
-- raises nothing, so this name must track the file on disk exactly.
--
-- 300x300 is the art's native size AND `LANDING_LOGO`, the size the library
-- draws it at, so it renders pixel-exact rather than resampled.
Constants.LOGO = "Interface\\AddOns\\MultiMeters\\media\\logos\\multimeters.logo.tga"

-- The ICON form of the same art, and a DIFFERENT FILE doing a different job
-- (layout-§4). One file is this addon's face in three places -- the AddOns list
-- (the TOC's `## IconTexture`), the minimap button and a broker display
-- (launcher-§4) -- so a player who has seen the addon once recognizes it in all
-- three, and core/LauncherSetup.lua hands this exact string to the launcher.
--
-- 128x128, UNCOMPRESSED 32-BIT (TGA image type 2, 32 bpp), regenerated from the
-- 2000x2000 `.png` master beside it rather than hand-edited:
--
--   python3 -c "from PIL import Image; \
--     Image.open(SRC).convert('RGBA').resize((128,128), Image.LANCZOS).save(OUT, format='TGA')"
--
-- The format is not a preference. The RLE-compressed (type 10) logos the
-- collection also ships are unproven as an `IconTexture`, and an icon that fails
-- to load draws nothing and raises nothing -- so no gate would report it, which
-- is anti-pattern #82's subtler half. 128 is also power-of-two, which the
-- 300x300 landing-page file above is not.
Constants.LOGO_128 = "Interface\\AddOns\\MultiMeters\\media\\logos\\multimeters.logo.128.tga"

-- ---------------------------------------------------------------------------
-- Enum resolution
-- ---------------------------------------------------------------------------
--
-- C_DamageMeter and its enums are new in 12.0. On a client that does not have
-- them, `Enum.DamageMeterType.Interrupts` is an index into nil and raises at
-- FILE LOAD — which would take the whole addon down before it could render the
-- "meter unavailable" notice it already knows how to show.
--
-- So every enum read below is guarded and falls back to the documented numeric
-- literal. The literals are not a guess: they are the values published on
-- warcraft.wiki.gg for 12.0 and restated in docs/superpowers/specs. If Blizzard
-- ever renumbers them, the guarded read wins on any client that HAS the enum,
-- and only a client that lacks it entirely — where the meter does not exist —
-- would use the stale literal.

local function enumValue(enumName, key, fallback)
    local group = _G.Enum and _G.Enum[enumName]
    local value = group and group[key]
    if type(value) == "number" then return value end
    return fallback
end

--- Enum.DamageMeterType, resolved defensively. The values this addon actually
--- reads; Dps (1) and Hps (3) are deliberately ABSENT because it never queries
--- them — `amountPerSecond` ships on the same source row as `totalAmount`, so
--- one DamageDone read fills both halves of the Damage column (design §3).
Constants.STAT_TYPE = {
    DamageDone           = enumValue("DamageMeterType", "DamageDone",           0),
    HealingDone          = enumValue("DamageMeterType", "HealingDone",          2),
    Absorbs              = enumValue("DamageMeterType", "Absorbs",              4),
    Interrupts           = enumValue("DamageMeterType", "Interrupts",           5),
    Dispels              = enumValue("DamageMeterType", "Dispels",              6),
    DamageTaken          = enumValue("DamageMeterType", "DamageTaken",          7),
    AvoidableDamageTaken = enumValue("DamageMeterType", "AvoidableDamageTaken", 8),
    Deaths               = enumValue("DamageMeterType", "Deaths",               9),
    EnemyDamageTaken     = enumValue("DamageMeterType", "EnemyDamageTaken",    10),
}

--- Enum.DamageMeterSessionType. `Current` is the live pull, `Overall` is the
--- accumulated run, `Expired` is what the client keeps after a session closes.
--- Windows default to Current (design §8).
Constants.SESSION_TYPE = {
    Overall = enumValue("DamageMeterSessionType", "Overall", 0),
    Current = enumValue("DamageMeterSessionType", "Current", 1),
    Expired = enumValue("DamageMeterSessionType", "Expired", 2),
}

--- The pinned segment's "no pin" (`window.data.sessionID`). A window follows its
--- session type unless a stored segment is pinned, and a row needs a default it
--- can state, so "none" is this number rather than nil. The client's session ids
--- are positive; Database.PinnedSegment is the one reader that turns this back
--- into "no pin" for every consumer.
Constants.NO_SEGMENT = 0

--- Enum.DamageMeterSourceDisplayType. Rows are filtered to Ally, plus None with
--- a player class and a companion identity (a delve companion; issue #56). The enemy column modules/Targets.lua
--- reads is NOT filed under Enemy: measured out of combat, its sources read None
--- (docs/midnight-quirks.md).
Constants.SOURCE_DISPLAY_TYPE = {
    None  = enumValue("DamageMeterSourceDisplayType", "None",  0),
    Ally  = enumValue("DamageMeterSourceDisplayType", "Ally",  1),
    Enemy = enumValue("DamageMeterSourceDisplayType", "Enemy", 2),
}

--- The creature ids of the companions a None-filed source may be admitted as
--- (issue #56). A None source with a real class is NOT enough on its own: the PvP
--- Training Dummy (243211) reports None with class WARRIOR. So an NPC needs its id
--- here. Seeded ONLY with what has been measured: Valeera Sanguinar's id is read
--- off her live drop line. A new companion is added from a measurement -- the
--- `/mm diagnostics` enemy line and the aggregator's drop line both print the
--- creature id -- and never guessed (Brann Bronzebeard's is unmeasured, so absent).
Constants.COMPANION_CREATURE_IDS = {
    [248567] = "Valeera Sanguinar",
}

-- ---------------------------------------------------------------------------
-- The stat catalog
-- ---------------------------------------------------------------------------
--
-- One row per column the addon can show, in the order the column editor offers
-- them. Fields:
--
--   key            stable identifier. This is what a window's column config
--                  stores, what `/mm` accepts, and what a test asserts on. It is
--                  NOT the enum name by accident — it is the enum name on
--                  purpose, so a reader holding Blizzard's documentation can map
--                  a row to an API value without a lookup table.
--   enumValue      the Enum.DamageMeterType number handed to the provider.
--   label          full English label for the settings panel and the tooltip
--                  header. LOCALIZE AT THE USE SITE — `NS.L[stat.label]` — never
--                  here: locales/enUS.lua may load before or after this file
--                  depending on the TOC, and a value frozen at load would miss a
--                  locale that registers later.
--   shortLabel     the three-or-four letter form. Still used by anything that
--                  has to fit a name into almost no width; the column HEADER no
--                  longer uses it (see headerLabel).
--   headerLabel    what the grid's column header says. Optional — defaults to
--                  `label`, and is only spelled out where the full label does not
--                  fit COLUMN_WIDTH. Full words beat abbreviations in a header: a
--                  player reading "AVD" has to remember what it stood for, and
--                  the header is read far less often than the numbers under it,
--                  so the space is worth spending.
--   isCount        the session reports this stat as ONE ROW PER EVENT rather
--                  than as a per-source total, so the figure is how many rows a
--                  GUID has and `totalAmount` is meaningless. TRUE only for
--                  Deaths — see the note on the catalog row.
--   isRate         whether `amountPerSecond` is meaningful for this stat. TRUE
--                  ONLY for DamageDone and HealingDone. Counting stats (kicks,
--                  dispels, deaths) do carry an amountPerSecond field, but
--                  "0.42 interrupts per second" is noise, and the text assembler
--                  uses this flag to decide whether the right-hand text slot has
--                  anything to say.
--   defaultWidth   pixel width of the cell when the column is first added.
--                  UNIFORM ACROSS EVERY STAT — see COLUMN_WIDTH below.
--   defaultEnabled whether a brand-new window ships with this column.
--
-- ADDING A STAT: add a row. Nothing else in the addon enumerates these values.

--- The width every column is born at.
---
--- ONE NUMBER FOR EVERY STAT, and that is the point. Sizing each column to its
--- own content — 92 for damage, 44 for deaths — produced a ragged grid whose
--- header labels sat at nine different offsets, and the eye reads a meter by
--- scanning down a column, which a ragged grid makes harder for a saving of a
--- few dozen pixels. 92 is the widest of the old per-stat values (damage's),
--- which is the one that has to hold "1.41M" and a rate beside it; every other
--- column simply has room to spare.
---
--- Per-column width remains a SETTING. This is the default, not a constraint —
--- a player who wants a narrow deaths column still has one.
Constants.COLUMN_WIDTH = 92

-- The shipped gap between two adjacent columns: the visual seam that keeps two
-- numbers from reading as one. A player changes it with `window.rows.columnSpacing`
-- (Row spacing's neighbor), and this is what a window that stores none draws with.
--
-- Lives here rather than in modules/Window.lua because core/Database_Migrations.lua's
-- width migration sizes an old frame to hold the grid at this gap. That step ran
-- before the setting existed, so it keeps the constant and never reads the setting.
Constants.COLUMN_GAP = 2

-- The narrowest a stat column may be drawn.
--
-- Columns share the frame's width equally, so dragging the window narrow keeps
-- squeezing them — and below this a column cannot hold an abbreviated number and
-- its header at the same time, which is the point at which the window stops
-- being a meter. modules/Window.lua stops shrinking here and clamps the frame
-- instead of drawing something illegible.
Constants.COLUMN_MIN_WIDTH = 50
Constants.STATS = {
    {
        key = "DamageDone", enumValue = Constants.STAT_TYPE.DamageDone,
        label = "Damage", shortLabel = "DMG",
        isRate = true, defaultWidth = Constants.COLUMN_WIDTH, defaultEnabled = true,
    },
    {
        key = "HealingDone", enumValue = Constants.STAT_TYPE.HealingDone,
        label = "Healing", shortLabel = "HEAL",
        isRate = true, defaultWidth = Constants.COLUMN_WIDTH, defaultEnabled = true,
    },
    {
        key = "Absorbs", enumValue = Constants.STAT_TYPE.Absorbs,
        label = "Absorbs", shortLabel = "ABS",
        isRate = false, defaultWidth = Constants.COLUMN_WIDTH, defaultEnabled = false,
    },
    {
        key = "Interrupts", enumValue = Constants.STAT_TYPE.Interrupts,
        label = "Interrupts", shortLabel = "INT",
        isRate = false, defaultWidth = Constants.COLUMN_WIDTH, defaultEnabled = true,
    },
    {
        key = "Dispels", enumValue = Constants.STAT_TYPE.Dispels,
        label = "Dispels", shortLabel = "DIS",
        isRate = false, defaultWidth = Constants.COLUMN_WIDTH, defaultEnabled = true,
    },
    {
        key = "DamageTaken", enumValue = Constants.STAT_TYPE.DamageTaken,
        label = "Damage Taken", shortLabel = "DTK", headerLabel = "Taken",
        isRate = false, defaultWidth = Constants.COLUMN_WIDTH, defaultEnabled = false,
    },
    {
        key = "AvoidableDamageTaken", enumValue = Constants.STAT_TYPE.AvoidableDamageTaken,
        label = "Avoidable Damage", shortLabel = "AVD", headerLabel = "Avoidable",
        isRate = false, defaultWidth = Constants.COLUMN_WIDTH, defaultEnabled = true,
    },
    {
        key = "Deaths", enumValue = Constants.STAT_TYPE.Deaths,
        label = "Deaths", shortLabel = "DTH",
        -- DEATHS IS COUNTED, NOT SUMMED, and this flag is the whole reason the
        -- column read zero for everybody.
        --
        -- Every other stat hands back one source row per player carrying that
        -- player's total. Deaths hands back one row PER DEATH — the same
        -- sourceGUID appears once for each time they died, each with its own
        -- deathRecapID, and `totalAmount` is 0 on every one of them (and 0 on the
        -- session). Reading totalAmount therefore answers 0, correctly and
        -- uselessly. The figure a player means by "deaths" is how many rows they
        -- have.
        --
        -- Counting is arithmetic on a number THIS ADDON produced, not on a meter
        -- value, so it stays legal mid-pull where summing two secrets would not.
        isCount = true,
        isRate = false, defaultWidth = Constants.COLUMN_WIDTH, defaultEnabled = true,
    },
}

-- ENEMY DAMAGE TAKEN IS DELIBERATELY NOT A CATALOG ROW — issue #2.
--
-- It was one, disabled by default, and it did not belong: every row above
-- answers a question about a GROUP MEMBER ("how much did Alpha do"), and this
-- one answers a question about an ENEMY ("how much did the boss take"). Offered
-- as a column it asked one grid row to be both a player and a mob, which the
-- roster filter in modules/Aggregator.lua then has to special-case.
--
-- `STAT_TYPE.EnemyDamageTaken` above STAYS, and is still read: modules/Targets.lua
-- walks that column to build "which enemies this player hit", and
-- core/Diagnostics.lua probes it. Removing the catalog row removes the COLUMN,
-- not the data.
--
-- It comes back as its own window type, whose rows are enemies — see issue #2.
-- A profile that already holds an EnemyDamageTaken column keeps it in the saved
-- variables and is not migrated: every consumer resolves a stored column through
-- STAT_BY_KEY and drops what it cannot resolve, and settings/Columns.lua still
-- LISTS the orphan so a player can see it and remove it.

--- The one stat this addon READS without offering it as a column.
---
--- Shaped like a catalog row because the provider takes it exactly as it takes
--- one — it wants `enumValue` and nothing else — but deliberately NOT in
--- `Constants.STATS`, because everything that builds a column list walks that
--- array and this is not a column (issue #2). modules/Targets.lua and
--- core/Diagnostics.lua are its only readers.
Constants.OFF_CATALOG_STATS = {
    {
        key = "EnemyDamageTaken", enumValue = Constants.STAT_TYPE.EnemyDamageTaken,
        label = "Enemy Damage Taken", shortLabel = "EDT", headerLabel = "Enemy Taken",
        isRate = false,
    },
}

--- key -> catalog row, built from the array above so the two cannot disagree.
--- Consumers that hold a stored column's `stat` string resolve it through here
--- and treat nil as "a column the user configured against a build that offered
--- more stats than this one" — which they drop rather than render blank.
Constants.STAT_BY_KEY = {}
for _, stat in ipairs(Constants.STATS) do
    Constants.STAT_BY_KEY[stat.key] = stat
end

--- ONE COLOR PER STATISTIC, and the single place either of the two surfaces that
--- wear it may read it from: modules/Row.lua paints a bar with it when
--- `bars.colorMode == "stat"`, and modules/Tooltip.lua colors the name tooltip's
--- "All statistics" labels with it ALWAYS — the palette is how you tell one
--- column from another at a glance, and a tooltip that lists all eight of them
--- at once is the surface that needs that most. Keyed by the catalog's stat key.
---
--- EIGHT HUES THAT STAY APART. The palette's only job is telling one column from
--- another at a glance, so what matters is not that any one color is pretty but
--- that no two are confusable — red · green · steel blue · gold · violet ·
--- turquoise · orange · magenta. Each has to work in both of its
--- surfaces at once: behind white text on a bar, and AS text on the tooltip's
--- dark backing. That rules out the two shapes this palette has already tried
--- and lost: a color dark and muted enough to be a comfortable bar backing
--- (Damage Taken's old brown) is barely legible
--- as text, and a NEUTRAL (Deaths' old gray) reads as "disabled" rather than as
--- a statistic, which is the one thing a palette entry must never say.
Constants.STAT_COLORS = {
    DamageDone           = { 0.78, 0.25, 0.25 },  -- red
    HealingDone          = { 0.25, 0.70, 0.35 },  -- green
    Absorbs              = { 0.45, 0.65, 0.80 },  -- steel blue
    Interrupts           = { 0.85, 0.65, 0.20 },  -- gold
    Dispels              = { 0.55, 0.45, 0.80 },  -- violet
    DamageTaken          = { 0.25, 0.78, 0.75 },  -- turquoise
    AvoidableDamageTaken = { 0.80, 0.45, 0.15 },  -- orange
    Deaths               = { 0.92, 0.25, 0.68 },  -- magenta
}

--- How far a statistic NOT on screen in the hovered window is taken down.
---
--- The dimming is what carries "this window has no column for this one" — the
--- same hue at a lower level rather than a flat gray, so a hidden statistic is
--- still identifiably itself.
---
--- ONE PALETTE, WORN UNCHANGED. The tooltip's text takes the same three numbers
--- the bar does rather than a variant lifted toward white to "read better as
--- text": lifting DESATURATES, and a washed-out label beside a saturated bar of
--- the same statistic reads as a different color, not as a brighter one. The
--- palette only does its job — tying a tooltip line to a column in the grid
--- behind it — when the two are literally the same color.
Constants.STAT_DIM = 0.6

--- key -> ANY stat the provider may be asked for: every column plus every
--- off-catalog read.
---
--- Two lookups, and the difference between them is the point. `STAT_BY_KEY`
--- answers "may this be a column", which is the question every settings page,
--- every layout and every export asks. This one answers "may this be read",
--- which is the question modules/Provider.lua asks — and only it. A key in
--- neither is a column configured against a build with more stats than this one,
--- and stays named rather than silently skipped.
Constants.READABLE_STAT_BY_KEY = {}
for key, stat in pairs(Constants.STAT_BY_KEY) do
    Constants.READABLE_STAT_BY_KEY[key] = stat
end
for _, stat in ipairs(Constants.OFF_CATALOG_STATS) do
    Constants.READABLE_STAT_BY_KEY[stat.key] = stat
end

--- The default column set, in display order, left to right after the name
--- column: Damage · Healing · Interrupts · Dispels · Avoidable Damage · Deaths
--- (design §5). Derived from `defaultEnabled` rather than restated, so the two
--- can never drift; the ORDER is the catalog's order, which is why the catalog
--- is written in the order a player wants to read.
Constants.DEFAULT_STAT_KEYS = {}
for _, stat in ipairs(Constants.STATS) do
    if stat.defaultEnabled then
        Constants.DEFAULT_STAT_KEYS[#Constants.DEFAULT_STAT_KEYS + 1] = stat.key
    end
end

-- Width of the leading name column. Not a stat — every row has one and it can
-- never be removed — so it is a constant rather than a catalog entry.
--
-- WIDER THAN COLUMN_WIDTH ON PURPOSE, and the one place the uniform grid is
-- deliberately broken: it holds a class icon, a spec icon, a role icon and a
-- name of up to `text.maxNameLength` characters, where a stat column holds two
-- short numbers. 140 fits the 20-character default cap at 11pt with the icon
-- row in front of it.
Constants.NAME_COLUMN_WIDTH = 118

-- What the Player column is worked out FROM, once `text.maxNameLength` is set to
-- something (0 means "no cap", and a window with no cap keeps the width above).
-- modules/Window.lua's nameColumnWidth is the one reader; these are here because
-- a layout number belongs with the other layout numbers.
--
-- NAME_CHAR_RATIO is pixels of width per point of font size, per character. The
-- width is COMPUTED rather than measured (rule R3 -- layout never reads a frame
-- back), so it is an estimate whatever number goes here.
--
-- CALIBRATED AGAINST THE SHIPPED WIDTH ABOVE, deliberately, rather than picked
-- for the look of it: these three numbers are set so that the shipped config --
-- a 20-character cap at 11pt with the icon on -- lands on exactly
-- NAME_COLUMN_WIDTH. 118 is a measured value that has been right in the client
-- for as long as this addon has had a name column; anchoring the formula to it
-- means the change is a NEW response to the setting rather than a new look for
-- every window that never touched it. tests/test_window.lua pins that identity.
Constants.NAME_CHAR_RATIO = 0.41
-- Room for the text inset at each end, so the longest permitted name is not
-- flush against the column seam.
Constants.NAME_COLUMN_PAD = 9
-- The floor. Below this the COLUMN HEADER -- the word "Player" -- stops fitting,
-- and a column whose own label is clipped reads as broken however short the
-- names in it are.
Constants.NAME_COLUMN_MIN = 46

-- ---------------------------------------------------------------------------
-- The export channel catalog
-- ---------------------------------------------------------------------------
--
-- One row per destination the export modal's "Print to Chat" can reach, in the
-- order the dropdown lists them. Fields:
--
--   key          stable identifier. This is what the profile stores and what
--                `/mm set export.channel` accepts. For the five ordinary
--                channels it is SendChatMessage's own chatType string, on
--                purpose rather than by accident, so a reader holding
--                Blizzard's documentation can map a row to the API call
--                without a lookup table.
--   label        full English label for the settings dropdown and the modal.
--                LOCALIZE AT THE USE SITE — `NS.L[channel.label]` — never here,
--                for exactly the reason the stat catalog above gives.
--   chatType     the string handed to SendChatMessage, or nil where there is
--                nothing to hand it: SELF never sends at all.
--   selfOnly     print through NS.Print and send nothing.
--   needsTarget  the whisper-name field is meaningful for this row.
--   usesUnitTarget  the recipient is whoever the player has TARGETED, read at
--                send time. The two whisper rows differ only in where the name
--                comes from — a box the player types into, or the game — which
--                is why they share a chatType and neither is the other's mode.
--
-- SELF IS THE SHIPPED DEFAULT, and that is a safety decision rather than a
-- timid one: every other row puts the player's numbers in front of other
-- people, and a misclick on a glyph in a title bar must not be able to do that.
--
-- ADDING A CHANNEL: add a row. The settings dropdown and the export module both
-- derive from this array and neither restates it.
--
-- THERE IS NO "AUTO" ROW, and its absence is a decision rather than an omission.
-- A row that resolved itself at send time — instance, then raid, then party,
-- then say — reads as a convenience and behaves as a guess: the one thing a
-- player wants to be certain of, before pressing a button that puts their
-- numbers in front of other people, is WHICH other people. It was removed as
-- ambiguous; core/Database_Migrations.lua's v3 -> v4 step folds a stored "AUTO" back to
-- SELF, and a profile that escaped the migration opens the export window on SELF:
-- LibKa0s-Export-1.0's window falls back to it for a key this list does not hold.
Constants.EXPORT_CHANNELS = {
    { key = "SAY",           label = "Say",             chatType = "SAY" },
    { key = "PARTY",         label = "Party",           chatType = "PARTY" },
    { key = "RAID",          label = "Raid",            chatType = "RAID" },
    { key = "INSTANCE_CHAT", label = "Instance",        chatType = "INSTANCE_CHAT" },
    { key = "GUILD",         label = "Guild",           chatType = "GUILD" },
    { key = "WHISPER",       label = "Whisper",         chatType = "WHISPER", needsTarget = true },
    { key = "TARGET",        label = "Whisper my target", chatType = "WHISPER", usesUnitTarget = true },
    { key = "SELF",          label = "Self only",       chatType = nil,             selfOnly = true },
}

--- key -> channel row, built from the array above so the two cannot disagree.
--- A stored channel this build does not offer resolves to nil, which the export
--- module treats as "print to myself" rather than as a send — the same reading
--- an unknown stat key gets from STAT_BY_KEY, and for the same reason: the safe
--- answer is the one that does nothing the player did not ask for.
Constants.EXPORT_CHANNEL_BY_KEY = {}
for _, channel in ipairs(Constants.EXPORT_CHANNELS) do
    Constants.EXPORT_CHANNEL_BY_KEY[channel.key] = channel
end

-- ---------------------------------------------------------------------------
-- The message bus
-- ---------------------------------------------------------------------------
--
-- Modules talk to each other through AceEvent messages named
-- "Ka0s_MultiMeters_<Event>" and never by reaching into another module's table
-- (architecture-§4). Every name is declared here so the catalog in
-- docs/message-bus.md has one place to be checked against.
--
-- `<Event>` IS PascalCase (naming-cheatsheet, MUST) and the KEY is
-- SCREAMING_SNAKE. Until LibKa0s v1.55.0 this addon let the key's casing leak
-- into the wire string ("Ka0s_MultiMeters_METER_UPDATED"); the wire strings were
-- renamed when the catalog below was adopted, which refuses the old spelling.
-- Every sender and subscriber reads the constant, never the literal, so the
-- rename moved nothing but these fourteen strings.
--
-- STRICT, through LibKa0s-Bus-1.0's `Catalog` (LibKa0s/docs/api/Bus/version-1-docs.md):
-- the table is validated once here, at load, and what comes back raises on a
-- read of a key that was never declared -- so a typo fails at the call site for a
-- PUBLISHER as well as a subscriber. Without it `SendMessage(MSG.TYPO)` is a
-- silent nil send, because CallbackHandler returns quietly on an event nobody
-- registered. On an install with no LibKa0s the plain table below is the catalog,
-- and the typo is a subscriber's nil-index again.
--
-- ONE SENDER EACH. The owner is named in the comment beside each constant; a
-- second sender is a bug, not a convenience.
local MSG = {
    -- core/MultiMeters.lua fans the raw game events onto the bus. Nothing else
    -- registers DAMAGE_METER_* / GROUP_ROSTER_UPDATE / ... directly, so there is
    -- one place where "the game said something" becomes "the addon knows".
    METER_UPDATED       = "Ka0s_MultiMeters_MeterUpdated",       -- current session ticked
    METER_SESSION       = "Ka0s_MultiMeters_MeterSession",       -- { type, sessionID }
    METER_RESET         = "Ka0s_MultiMeters_MeterReset",         -- sessions wiped
    ROSTER_CHANGED      = "Ka0s_MultiMeters_RosterChanged",      -- group composition moved
    ZONE_CHANGED        = "Ka0s_MultiMeters_ZoneChanged",        -- instance context moved
    ENTERING_WORLD      = "Ka0s_MultiMeters_EnteringWorld",      -- login / reload / zone-in
    RESTRICTION_CHANGED = "Ka0s_MultiMeters_RestrictionChanged", -- { type, state }

    -- The player's own state, for modules/Visibility.lua's rules. Two messages
    -- rather than one because they are two different kinds of transition:
    -- COMBAT_CHANGED fires twice a pull and is the only one anything other than
    -- visibility is ever likely to want, while PLAYER_STATE_CHANGED is the
    -- catch-all edge for mounting, gliding, shapeshifting, boarding a taxi,
    -- opening a pet battle and dying. Neither carries the state itself: the
    -- rules read it live at the moment they are asked, so a payload here would
    -- be a second answer that can disagree with the first.
    COMBAT_CHANGED      = "Ka0s_MultiMeters_CombatChanged",      -- entered or left combat
    PLAYER_STATE_CHANGED = "Ka0s_MultiMeters_PlayerStateChanged", -- mount / glide / taxi / ...

    -- core/Database.lua, on an AceDB profile swap / copy / reset.
    PROFILE_CHANGED     = "Ka0s_MultiMeters_ProfileChanged",     -- { newProfileKey }

    -- settings/ — the single write seam (NS.SetByPath) announces, nobody else.
    CONFIG_CHANGED      = "Ka0s_MultiMeters_ConfigChanged",      -- { section, windowId, group }

    -- modules/WindowManager.lua, when the window REGISTRY changes shape (a
    -- window created, deleted, renamed or duplicated). Distinct from
    -- CONFIG_CHANGED, which is a setting moving inside a window that already
    -- exists: the registry message forces a rebuild, the config message a
    -- refresh.
    WINDOWS_CHANGED     = "Ka0s_MultiMeters_WindowsChanged",     -- { windowId, action }

    -- core/State.lua, when preview mode is toggled by the unlock state or by
    -- `/mm test`.
    TEST_MODE_CHANGED     = "Ka0s_MultiMeters_PreviewChanged",     -- { enabled }

    -- modules/DrillDown.lua, when a window enters or leaves a per-source
    -- breakdown. Declared here rather than spelled out at the two use sites: a
    -- hand-written wire string in the sender and another in the subscriber is
    -- exactly the pair this catalog exists to make impossible to mistype.
    DRILLDOWN_CHANGED   = "Ka0s_MultiMeters_DrillDownChanged",   -- { windowId, active }

    -- modules/Sim.lua, when a simulation session starts or stops (MultiMeters#60):
    -- the start's prepare and the stop's last-but-one step. One sender: modules/Sim.lua.
    SIM_CHANGED         = "Ka0s_MultiMeters_SimChanged",         -- { active }
}

local BusLib = LibStub and LibStub("LibKa0s-Bus-1.0", true)
Constants.MSG = BusLib and BusLib.Catalog(addonName, MSG) or MSG

--- How long to wait before asking the player-state rules a second time, in
--- seconds.
---
--- SOME CLIENT STATE LAGS ITS OWN EVENT. IsMounted() has already flipped by the
--- time PLAYER_MOUNT_DISPLAY_CHANGED arrives; C_PlayerInfo.GetGlidingInfo's
--- canGlide has not always done so at its edge. Read at the edge alone, a
--- lagging input answers with the state the player just left — and because a
--- hidden window has no OnUpdate running, that stale answer is the last one
--- anything takes until the next zone change or settings write.
---
--- So every player-state edge is answered twice: once immediately, and once
--- after this delay. Long enough for the client to settle, short enough that a
--- window coming back is not something the player waits on.
Constants.PLAYER_STATE_SETTLE = 0.5

-- ---------------------------------------------------------------------------
-- Refresh timing
-- ---------------------------------------------------------------------------

-- Floor on the per-window refresh throttle, in seconds. The meter events fire
-- far faster than a human can read, so a window coalesces them; letting a user
-- configure the interval down to zero would turn every event into a full
-- rebuild, which is the exact failure the throttle exists to prevent
-- (performance-§6). The settings slider clamps to this.
Constants.THROTTLE_MIN = 0.05

-- Ceiling on the same slider. Past this the display reads as broken rather than
-- as economical.
Constants.THROTTLE_MAX = 2.0

-- Row-pool growth step. Frames are never destroyed, only released, so this is
-- the size of the batch created when a bigger group arrives mid-session. Sized
-- to a party so a 5-man never grows twice.
Constants.POOL_GROW_STEP = 5

-- Upper bound on rows a single window will draw regardless of configuration.
-- A 40-player raid is the largest real group; the cap exists so a corrupted
-- config cannot ask the pool for thousands of frames.
Constants.MAX_ROWS = 40

-- The row animations of issue #62 (modules/Row_Anim.lua): the rank slide, the
-- enter and leave fades, and the change pulse.
--
-- EVERY ONE FINISHES INSIDE ONE REFRESH. A window redraws every `data.throttle`
-- seconds (0.25 by default, 0.05 at the floor), so an animation is the shorter
-- of MAX_DURATION and TICK_SHARE of the throttle: the next pass then finds it
-- done, and only a pass the clock did not drive (a wheel scroll, a click into a
-- breakdown) ever has to retarget one in flight.
--
-- MIN_SLIDE_PX: a retargeted slide shorter than this is dropped as a snap rather
-- than played as a twitch. PULSE_ALPHA is the peak opacity of the change wash.
Constants.ROW_ANIM = {
    MAX_DURATION = 0.2,
    TICK_SHARE   = 0.8,
    MIN_SLIDE_PX = 0.5,
    PULSE_ALPHA  = 0.3,
}

-- ---------------------------------------------------------------------------
-- Frame layering (frame-layering-§5)
-- ---------------------------------------------------------------------------

-- THE ONE LAYERS TABLE. Every SetFrameStrata and SetFrameLevel in the addon reads
-- it, so the whole draw order is written down here and nowhere else. Back to front:
--
--   MEDIUM (fixed)     the window ANCHOR: invisible geometry, never parent anything
--                      visible to it (it does not follow the strata setting)
--   STRATA.HUD         a meter window's art frame: MEDIUM by default, or the
--                      player's `window.frame.strata` (Low / Medium / High / Dialog,
--                      kept as shipped: CALL-04); toplevel, raised on drag and on a
--                      header-control click, so overlapping windows stack whole.
--                      Inside a window of base level W:
--                        W + CHROME       drag bar, session line, column-header strip,
--                                         body, test and sim strips (implicit + 1)
--                        W + ROWS         rows, column-header buttons, empty state
--                        W + CELLS        the cells (implicit + 1 over their row)
--                        W + ROW_OVERLAY  a row's overlay frame: the self edge and the
--                                         hover wash, mouse-off, above the cells it marks
--                        W + CONTROLS     the header controls, frame-relative
--                        W + GRIP         LibKa0s-Core-1.0's resize grip (its GRIP_LEVEL)
--   STRATA.MODAL       the export modal: DIALOG, toplevel, clamped, raised on open;
--                      beside the library's debug console, perf and sim panels and the
--                      Blizzard StaticPopups
--   FULLSCREEN         the library's copy window, one strata above the modal
--   FULLSCREEN_DIALOG  the library's dropdown menu, AceGUI pullouts, Blizzard menus
--   TOOLTIP            GameTooltip and its spell lines at the tooltip's own level
--                      (+ TOOLTIP_LINE, re-stated per draw); the reorder drag ghost;
--                      the Ka0sMedia_* pull-outs
--
-- The library's reorder drop line (+20) belongs to the settings panel, not to a
-- window. Levels are always `base:GetFrameLevel() + LEVEL.<NAME>`, never absolute
-- and never relative to a sibling.
Constants.LAYERS = {
    STRATA = {
        HUD   = "MEDIUM",
        MODAL = "DIALOG",
    },
    LEVEL = {
        CHROME       = 1,
        ROWS         = 2,
        CELLS        = 3,
        ROW_OVERLAY  = 4,
        CONTROLS     = 6,
        GRIP         = 10,
        TOOLTIP_LINE = 0,
    },
}
