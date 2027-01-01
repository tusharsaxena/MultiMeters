-- modules/Export.lua
--
-- Takes what a meter window is showing and turns it into text a human can carry
-- somewhere else: a CSV of the whole segment for a spreadsheet, or a short
-- ranked list for chat. A glyph in the window header opens the modal below;
-- `/mm export` opens the same one.
--
-- TOC POSITION: modules/, after modules/DrillDown.lua. Everything it needs from
-- a sibling module is resolved at CALL time (see `mod` below), so its place in
-- the modules/ block carries no meaning beyond "after the things it reads".
--
-- ---------------------------------------------------------------------------
-- WHY THIS FILE HAS NO DATA PATH OF ITS OWN
-- ---------------------------------------------------------------------------
--
-- The tempting shape is a walk over the meter API: an export wants every stat
-- for every player, which is exactly the loop modules/Provider.lua already
-- writes. Doing it again here would put a SECOND caller on C_DamageMeter, and
-- rule R1 (docs/data-flow.md) allows exactly one.
--
-- So this file asks for its data the way a window does. SessionConfig builds a
-- SYNTHETIC window config — one naming every stat in the catalog, pointed at the
-- invoking window's segment — and hands it to Aggregator.Build. The aggregator
-- does not know or care that no frame will ever draw the result. Nothing below
-- touches Provider, Compat's meter shims, or C_DamageMeter, and it must stay
-- that way: an export is a consumer of the grid's data, not a second producer.
--
-- ---------------------------------------------------------------------------
-- WHY THE WHOLE THING IS A REFUSAL IN COMBAT
-- ---------------------------------------------------------------------------
--
-- A CSV cell is `tostring(value)`, and `tostring` is NOT on docs/data-flow.md's
-- list of operations permitted on a secret. It does not raise and it does not
-- launder: it answers a SECRET STRING, which then poisons the `find`, the `gsub`
-- and the `..` that RFC-4180 quoting is made of. There is no way to write a
-- serializer that is correct while the Combat restriction is active, and a
-- serializer that is subtly wrong mid-pull is worse than one that says no.
--
-- Hence two independent guards, deliberately belt-and-braces:
--
--   1. STRUCTURAL. Secrets.IsRestricted() is asked when the modal opens, again
--      inside each click handler, and once more at the top of the serializers.
--      The restriction can activate while the modal sits open; the click is the
--      last moment anyone can check.
--   2. PER VALUE. Every field passes CanAccess on its way in (LibKa0s-Export-1.0's
--      Cell, which writes every CSV this file makes, LibKa0s#159) and yields
--      "" when it fails. A race between the check and the walk can therefore
--      produce a blank cell. It can never produce an error.
--
-- ---------------------------------------------------------------------------
-- WHAT IS HERE, AND WHAT IS THE LIBRARY'S
-- ---------------------------------------------------------------------------
--
-- The serializing half is PURE: no frames, no globals beyond the ones the fields
-- come from, and every function reachable from the headless harness
-- (tests/test_export.lua). The modal, its Print to Chat and the send policy are
-- LibKa0s-Export-1.0's window (ExportWindow 4, ExportChat 1; FU-MM-EXPORT); the
-- section at the bottom of this file hands it what only this addon knows. The
-- window answers nil on a harness with no client, so this half still loads and
-- works there.

local _, NS = ...

-- A PLAIN TABLE on NS, like NS.Slash — not an AceAddon module. There is no
-- OnEnable to run and nothing to wire at load: it is called directly
-- (NS.Export:Open) and nothing else.
--
-- It does take ONE bus subscription, and only once the window has been built:
-- RESTRICTION_CHANGED, on a private target, so an open dialog grays its buttons
-- when a pull starts instead of waiting for a click to explain itself. Its only
-- other lasting state is the window it was opened from and the library's handle.
NS.Export = NS.Export or {}
local Export = NS.Export

local Const = NS.Constants
local L     = NS.L

-- U+2014 EM DASH, spelled in bytes. The source files in this addon are read and
-- edited by tools whose encoding cannot be assumed; the escape always survives.
local EM_DASH = " \226\128\148 "

-- The title bar names the addon, then the view (standalone-windows, *Title text*; MM-A-52).
local WINDOW_TITLE = Const.BRAND_SHORT .. " \194\183 " .. L["Export"]

--- Resolve a collaborator by either shape it can have: a plain table hung on NS,
--- or an AceAddon module in the registry. Same helper modules/Window.lua uses,
--- and here for a second reason as well — modules/ load order relative to this
--- file is not guaranteed, so NOTHING below may be captured at file scope.
---
--- @param name string
--- @return table|nil
local function mod(name)
    local m = NS[name]
    if m then return m end
    if NS.GetModule then return NS:GetModule(name, true) end
    return nil
end

--- The number formatter, resolved defensively. NS.Format is a callable table and
--- NS.NumberFormat is the same object under its other name; a degraded install
--- can have published only one of them.
---
--- @return table|nil
local function fmt()
    local F = mod("Format")
    if type(F) ~= "table" or not F.Number then F = NS.NumberFormat end
    if type(F) ~= "table" or not F.Number then return nil end
    return F
end

--- Accept either a Window instance or a bare config table.
---
--- The slash verb has only a config (it walks the registry), the header glyph
--- has only an instance, and every entry point below is reachable from both. One
--- unwrap at the top of each is cheaper than two APIs.
---
--- @param win table|nil  a Window instance, or a window config
--- @return table  a config table, possibly empty
local function cfgOf(win)
    if type(win) ~= "table" then return {} end
    if type(win.config) == "table" then return win.config end
    return win
end

-- ---------------------------------------------------------------------------
-- Serialization — pure
-- ---------------------------------------------------------------------------

--- LibKa0s-Export-1.0, the serializer every export is written by (LibKa0s#159),
--- resolved at CALL time like every other collaborator here. nil on a payload
--- without it, and the CSV then answers empty with the missing-library reason.
---
--- @return table|nil
local function exportLib()
    local Lib = LibStub and LibStub("LibKa0s-Export-1.0", true)
    if Lib and type(Lib.Serialize) == "function" then return Lib end
    return nil
end

--- Is exporting legal right now?
---
--- The one gate the whole file hangs off. False while the Combat restriction is
--- active, because a serializer cannot run there (see the header). Answers a
--- real boolean and a sentence the caller may show verbatim.
---
--- @return boolean available, string|nil reason
function Export.Available()
    local Secrets = mod("Secrets")
    if Secrets and Secrets.IsRestricted() then
        return false, L["Export is not available while the game restricts combat data."]
    end
    return true, nil
end

--- A stat key as a CSV header name: "DamageDone" -> "damage_done".
---
--- DERIVED, never a restated list. A hand-written table of nine header names is a
--- table that goes stale the first time the catalog grows a tenth stat, and it
--- goes stale silently — the new column would export under whatever name the
--- table's fallback picked. The one rule below covers every key the catalog has
--- and every key it will have, because the keys are CamelCase by construction.
---
--- A localized label is emphatically NOT what goes here: a CSV is a data
--- interchange, and a German client must produce a file a colleague on an
--- English client can open with the same formulas.
---
--- @param statKey string
--- @return string
function Export.HeaderName(statKey)
    local out = tostring(statKey):gsub("(%l)(%u)", "%1_%2")
    return out:lower()
end

--- One CSV field, RFC-4180 quoted: wrapped when it contains a comma, a quote, a
--- CR or an LF, with embedded quotes doubled. LibKa0s-Export-1.0's own field rule
--- (LibKa0s#159): one cell written by the library's Serialize with no header and
--- its line end taken off, so this addon carries no quoter of its own.
---
--- This is the LAUNDERING POINT of the whole file. Everything upstream of it may
--- be an opaque meter handle; everything downstream is a plain Lua string. The
--- library's Cell asks CanAccess before any `tostring`, because `tostring` on a
--- secret answers a secret string rather than raising, and a secret string
--- poisons the quoting behind it -- so a value it may not look at is a blank field.
---
--- @param v any     a plain value, or an opaque meter handle, or nil
--- @return string
function Export.CsvField(v)
    local Lib = exportLib()
    if not Lib then return "" end
    local text = Lib.Serialize({ columns = { { label = "", export = function() return v end } },
        rows = { true } }, "csv", { header = false })
    return (text:sub(1, -3))
end

--- The stat half of the CSV column set, in catalog order.
---
--- Three kinds, and the reason each exists:
---   * `total` — one per stat, always. The raw amount.
---   * `rate`  — one per `isRate` stat and no others, suffixed `_ps`. A
---               per-second figure for Deaths or Interrupts is nonsense, and an
---               always-blank column is worse than an absent one.
---   * `pct`   — one per stat, suffixed `_pct`. Blank rather than absent when the
---               share cannot be computed (a counted stat has no column total,
---               and no stat has one mid-pull), because a spreadsheet's columns
---               must line up between two exports of different fights.
---
--- Each entry carries the same three facts twice: positionally, for the terse
--- `for _, c in ipairs` walk the serializer does, and by name, so a call site
--- that wants one of them reads as prose.
---
--- @return table  array of { header, statKey, kind } / { header=, statKey=, kind= }
function Export.Columns()
    local columns = {}
    local function add(header, statKey, kind)
        columns[#columns + 1] = {
            header, statKey, kind,
            header = header, statKey = statKey, kind = kind,
        }
    end

    for _, stat in ipairs(Const.STATS) do
        local base = Export.HeaderName(stat.key)
        add(base, stat.key, "total")
        if stat.isRate then add(base .. "_ps", stat.key, "rate") end
        add(base .. "_pct", stat.key, "pct")
    end

    return columns
end

--- The window config an export is built from: every stat in the catalog, the
--- invoking window's segment, and the aggregator's own row ceiling.
---
--- Deliberately NOT the window's own config. What is on screen is a display
--- choice — three columns, sorted by damage, capped at ten rows — and none of
--- that is what someone asking for "the data" means. The segment IS inherited,
--- because "export this" said while looking at last pull means last pull.
---
--- `sortColumn` is an argument rather than always the window's, so Print to Chat
--- can rank by the metric it is about to print. Ranking happens here, in the
--- aggregator, where comparing two values is legal; nothing below ever sorts.
---
--- @param win table|nil            a Window instance or config
--- @param sortColumn string|nil    override the window's sort column
--- @return table  a synthetic window config for Aggregator.Build
function Export.SessionConfig(win, sortColumn)
    local cfg  = cfgOf(win)
    local data = cfg.data or {}

    local columns = {}
    for _, stat in ipairs(Const.STATS) do
        columns[#columns + 1] = { stat = stat.key, enabled = true }
    end

    if sortColumn == nil or Const.STAT_BY_KEY[sortColumn] == nil then
        sortColumn = data.sortColumn
    end
    if sortColumn == nil or Const.STAT_BY_KEY[sortColumn] == nil then
        sortColumn = Const.STATS[1] and Const.STATS[1].key
    end

    return {
        -- A string id, where a window's is a number. It never enters the
        -- registry — it exists so the rows the aggregator stamps say where they
        -- came from if one ever turns up in a log.
        id      = "export",
        columns = columns,
        -- MAX_ROWS is the aggregator's hard ceiling anyway; naming it here makes
        -- the 40-row truncation a documented property of an export rather than
        -- something a reader has to find in ApplyRowLimit.
        rows    = { maxRows = Const.MAX_ROWS },
        data    = {
            sessionType   = data.sessionType or Const.SESSION_TYPE.Current,
            sessionID     = NS.Database.PinnedSegment(data),
            sortColumn    = sortColumn,
            sortMode      = "value",
            sortAscending = false,
            -- Addon-wide (defaults/Profile.lua's NS.DataSetting), so an export
            -- merges pets exactly as the grid it was taken from does.
            mergePets     = NS.DataSetting and NS.DataSetting("mergePets") or false,
        },
    }
end

--- Build the data an export renders.
---
--- @param win table|nil            a Window instance or config
--- @param sortColumn string|nil    rank by this stat instead of the window's
--- @return table|nil  an Aggregator.Build result, or nil with no aggregator
function Export.Build(win, sortColumn)
    local Aggregator = mod("Aggregator")
    if not (Aggregator and Aggregator.Build) then return nil end
    return Aggregator.Build(Export.SessionConfig(win, sortColumn))
end

--- What to call the segment being exported.
---
--- Asked of the WINDOW, never of the provider: naming a stored session means
--- matching an id against the session list, and this file is not allowed near
--- that API (rule R1). A window instance already answers the question for its
--- own header, so the instance answers it here too; a bare config falls back to
--- the two names a config can produce on its own.
---
--- pcall'd because SessionLabel reaches through a collaborator that a degraded
--- install may not have, and a missing label must cost an export nothing.
---
--- @param win table|nil
--- @return string
function Export.SessionLabel(win)
    if type(win) == "table" and type(win.SessionLabel) == "function" then
        local ok, label = pcall(win.SessionLabel, win, false)
        -- No `~= ""`: that is a comparison, and a window's label is a string
        -- built from a session name the meter may be hiding. type() is the whole
        -- test the answer needs.
        if ok and type(label) == "string" then return label end
    end

    local data = cfgOf(win).data or {}
    if NS.Database.PinnedSegment(data) ~= nil then return L["Segment"] end
    if data.sessionType == Const.SESSION_TYPE.Overall then return L["Overall"] end
    return L["Current"]
end

--- A cell's percentage as a bare two-decimal number, or "".
---
--- NOT Format.Percent, which appends a "%" — a spreadsheet wants a number it can
--- average. `cell.percent` is already scaled 0..100 and is computed by the
--- aggregator only when the comparison behind it was legal, so it is a plain
--- number or nil; the guards below are for the nil and for the impossible.
---
--- @param cell table|nil
--- @return string
local function percentField(cell)
    local pct = cell and cell.percent
    if type(pct) ~= "number" then return "" end
    return string.format("%.2f", pct)
end

--- A duration as raw whole seconds, for a spreadsheet. "" when it is missing or
--- cannot be looked at.
---
--- @param seconds any
--- @return string
local function durationField(seconds)
    if seconds == nil then return "" end
    local Secrets = mod("Secrets")
    if Secrets and Secrets.CanAccess and not Secrets.CanAccess(seconds) then return "" end
    if type(seconds) ~= "number" then return "" end
    return string.format("%d", math.floor(seconds + 0.5))
end

--- An Aggregator.Build result as an export table: LibKa0s-Export-1.0's shape
--- (`{ columns, rows }`), the identity columns first and the derived stat columns
--- after, each column declaring the plain `export` cell it writes. The rows are the
--- build's own row objects, handed over with no copy; the library asks CanAccess of
--- every cell before it looks at it (its Cell), so a secret is a blank field.
---
--- @param result table        an Aggregator.Build result
--- @param session string|nil  the segment's name, for the leading column
--- @return table
function Export.Table(result, session)
    local duration = durationField(result.durationSeconds)
    -- The identity columns every row leads with. Session and duration ride on EVERY
    -- row rather than sitting in a preamble on purpose: two exports concatenated in
    -- one sheet then still mean something, and a pivot table can group by fight
    -- without anyone hand-editing the file first.
    local columns = {
        { key = "session",  export = function() return session end },
        { key = "duration", export = function() return duration end },
        { key = "name",     export = function(row) return row.name end },
        { key = "class",    export = function(row) return row.classFilename end },
        { key = "spec",     export = function(row) return row.specIconID end },
        { key = "role",     export = function(row) return row.role end },
    }
    for _, column in ipairs(Export.Columns()) do
        local statKey, kind = column.statKey, column.kind
        columns[#columns + 1] = { key = column.header, export = function(row)
            -- An absent cell is the COMMON case, not an error: most players have
            -- no row in Dispels, Interrupts or Deaths. It exports as blank.
            local cell = row.values and row.values[statKey]
            if kind == "pct" then return percentField(cell) end
            if kind == "rate" then return cell and cell.rate end
            return cell and cell.total
        end }
    end
    -- `result.rows` and `result` are the same table in a normal build; the
    -- degenerate "no config" build returns a `rows` that is a separate empty
    -- array. Reading the field first is correct for both.
    return { columns = columns, rows = result.rows or result }
end

--- An Aggregator.Build result as CSV text, written by LibKa0s-Export-1.0's
--- serializer (LibKa0s#159) over Export.Table.
---
--- Pure CSV: no preamble, no comment line, CRLF endings and a trailing CRLF, so
--- it pastes into a sheet without anyone deleting a header block first. At most
--- MAX_ROWS (40) rows, so it is written in the click's frame: the library's
--- stepped job (`Job`) earns a step only past its 1000-row slice.
---
--- Refuses outright while the Combat restriction is active -- see the file
--- header. The refusal is an EMPTY STRING rather than nil so a caller that hands
--- the answer straight to an EditBox cannot be the thing that errors; the reason
--- rides on the second return for a caller that wants to say why.
---
--- @param result table|nil   an Aggregator.Build result
--- @param session string|nil the segment's name, for the leading column
--- @return string csv, string|nil reason
function Export.CSV(result, session)
    local ok, reason = Export.Available()
    if not ok then return "", reason end
    if type(result) ~= "table" then return "", nil end
    local Lib = exportLib()
    if not Lib then return "", NS.LIBKA0S_MISSING end
    return (Lib.Serialize(Export.Table(result, session), "csv")), nil
end

--- One player's name, as a string safe to concatenate into a chat line.
---
--- `row.name` is ConditionalSecret — the roster's answer is plain, the meter's
--- fallback is not — so it is asked twice before it is used: CanAccess for "may
--- this context look at it", IsConcatSafe for "will `..` survive it". Out of
--- combat both say yes and this is one tostring; mid-pull neither is reached,
--- because ChatLines refuses before it gets here.
---
--- @param row table
--- @return string
local function displayName(row)
    local name = row.name
    if name == nil then return L["Unknown"] end

    local Secrets = mod("Secrets")
    if Secrets and Secrets.CanAccess and not Secrets.CanAccess(name) then
        return L["Unknown"]
    end
    if NS.IsConcatSafe and not NS.IsConcatSafe(name) then
        return NS.SafeToString and NS.SafeToString(name) or L["Unknown"]
    end
    return tostring(name)
end

--- The first line of a chat dump: addon, metric, segment and duration.
---
--- Built with `..` rather than table.concat, which is the house rule for any
--- string a meter value can reach: concat raises on a secret where `..` is on
--- the permitted list, and a formatter can hand back a handle rather than a
--- string on a client we have not met yet.
---
--- Each half of the title is independently optional and losing one may only lose
--- itself: a session that is not a string drops its own segment, a result with no
--- `durationSeconds` (or a formatter with no Duration) drops the parenthetical,
--- and the addon-and-metric stem is always there.
---
--- @param result table       an Aggregator.Build result
--- @param stat table         the catalog stat being printed
--- @param session string|nil the segment's name
--- @param F table            the formatter table
--- @return string
local function chatHeader(result, stat, session, F)
    local head = L["Multi Meters"] .. EM_DASH .. (L[stat.label] or stat.label)
    -- `type()` is permitted on a secret and `..` is permitted on one; asking
    -- whether it is the empty string is not. Window never answers "" anyway.
    if type(session) == "string" then
        head = head .. EM_DASH .. session
    end
    -- DECIDED FROM THE PLAIN INPUT, never from the formatter's answer. Duration
    -- can hand back a secret string, and `~= ""` on one is a comparison — which
    -- is on the forbidden list even though `..` two lines up is not.
    -- The retired DurationText made the same distinction.
    local seconds = result.durationSeconds
    if seconds ~= nil and F.Duration then
        head = head .. " (" .. F.Duration(seconds) .. ")"
    end
    return head
end

--- One ranked line: "3. Mockflame 4.8M (240.1K, 31.2%)".
---
--- A row with no cell for this stat is still named and still ranked — the amount
--- is whatever F.Number makes of nil — because a dump that silently skips a rank
--- reads as a missing player rather than as a missing figure.
---
--- @param index number  the rank, which is the aggregator's order
--- @param row table     one Aggregator.Build row
--- @param stat table    the catalog stat being printed
--- @param F table       the formatter table
--- @return string
local function chatLine(index, row, stat, F)
    local cell = row.values and row.values[stat.key]
    local line = index .. ". " .. displayName(row) .. " "
        .. F.Number(cell and cell.total)

    -- The parenthetical carries whatever is meaningful and nothing else: no
    -- per-second figure for a counted stat, no share when the aggregator
    -- could not compute one. An empty "( )" would be noise on every line of
    -- a Deaths dump.
    -- `hasExtra` rather than `extra ~= ""`, for the same reason the duration
    -- in the header is decided from its input: a formatter may have put a secret
    -- string into `extra`, and reading one back to ask whether it is empty is
    -- a comparison. The boolean knows the answer without looking.
    local extra, hasExtra = "", false
    if stat.isRate and cell and cell.rate ~= nil and F.Rate then
        extra, hasExtra = extra .. F.Rate(cell.rate), true
    end
    if cell and type(cell.percent) == "number" and F.Percent then
        if hasExtra then extra = extra .. ", " end
        extra, hasExtra = extra .. F.Percent(cell.percent), true
    end
    if hasExtra then line = line .. " (" .. extra .. ")" end

    return line
end

--- An Aggregator.Build result as a short ranked list for chat.
---
--- The first line names the addon, the metric, the segment and its duration; the
--- rest are ranked entries. Abbreviated numbers here, unlike the CSV — chat
--- wants "4.8M", and nobody reads a nine-digit figure out of a scrolling frame.
---
--- The RANK IS THE ORDER THE AGGREGATOR RETURNED. Nothing here sorts: comparing
--- two meter values is the operation the restriction forbids, and the aggregator
--- has already done it under its own guards. Rank by a different stat by asking
--- Export.Build for that sort column.
---
--- Refuses to the empty array while restricted, for the reason in the header.
---
--- @param result table|nil    an Aggregator.Build result
--- @param statKey string|nil  which stat to print; defaults to the first catalog stat
--- @param limit number|nil    how many ranked lines; clamped 1..MAX_ROWS, default 5
--- @param session string|nil  the segment's name, for the header line
--- @return table  array of strings, possibly empty
function Export.ChatLines(result, statKey, limit, session)
    if not Export.Available() then return {} end
    if type(result) ~= "table" then return {} end

    local stat = Const.STAT_BY_KEY[statKey] or Const.STATS[1]
    if not stat then return {} end

    limit = tonumber(limit) or 5
    if limit < 1 then limit = 1 end
    if limit > Const.MAX_ROWS then limit = Const.MAX_ROWS end

    local F = fmt()
    if not F then return {} end

    local lines = { chatHeader(result, stat, session, F) }
    local rows  = result.rows or result

    for index, row in ipairs(rows) do
        if index > limit then break end
        lines[#lines + 1] = chatLine(index, row, stat, F)
    end

    return lines
end

-- ---------------------------------------------------------------------------
-- The export window: LibKa0s-Export-1.0's (FU-MM-EXPORT, LibKa0s#163)
-- ---------------------------------------------------------------------------
--
-- This addon drew its own modal (modules/Export_Modal.lua) and sent its own chat
-- (Send, SendDelay, ResolveChannel, TargetName and the player-not-found watch)
-- until the library's window grew what it lacked: host rows, a Channel row with
-- its Whisper-to row, Print to Chat, a status line and a host-owned memory
-- (LibKa0s v1.139.0, the owner's C7, row order O1). Both now live there, written
-- once for the collection. What stays here is everything only this addon knows:
--
--   * WHAT TO EXPORT. The CSV dataset (Export.Table over Export.Build) and the
--     chat lines (Export.ChatLines over a build ranked by the chosen metric).
--   * WHERE THE CHOICES LIVE. `memory` maps the window's keys onto the four
--     hidden schema rows at `export.*`, through NS.GetSetting and NS.SetByPath,
--     so validation, logging, CONFIG_CHANGED and WINDOWLESS_GROUPS keep working
--     and no SavedVariables key moved (no migration).
--   * WHEN EXPORTING IS LEGAL. `available` is Export.Available: the secret-value
--     rule, not a frame budget. The open refuses before the window is asked.
--   * THE WORDS, THE CHANNEL LIST, THE PRINTER AND THE SENDER (test mode).
--
-- The window is built lazily, once, by the library (`Export.Handle`), and keeps
-- the names it always had (MultiMetersExportWindow, MultiMetersExportCopyWindow).

local EXPORT_GROUP = "export"

-- The window's memory keys that are this addon's schema rows. Anything else the
-- library remembers (its "format" and "dataset:<title>") stays in its session
-- memory: this addon exports CSV from one dataset and stores neither.
local MEMORY_KEYS = { metric = true, channel = true, whisperTo = true, lines = true }

--- Read one remembered export choice: NS.GetSetting, else the raw profile.
---
--- The raw fallback is for a degraded or partial load with settings/Schema.lua
--- absent, where GetSetting is missing. Writes never take a fallback (below).
---
--- @param key string       the leaf name under `export.`
--- @param fallback any     what to answer when nothing is stored
--- @return any
local function readExport(key, fallback)
    if type(NS.GetSetting) == "function" then
        local v = NS.GetSetting(EXPORT_GROUP .. "." .. key)
        if v ~= nil then return v end
    end
    local db = NS.db
    local group = db and db.profile and db.profile[EXPORT_GROUP]
    local stored = group and group[key]
    if stored ~= nil then return stored end
    return fallback
end

--- Remember one export choice, through the seam or not at all.
---
--- All four choices are rows (settings/Schema_General.lua), so NS.SetByPath
--- validates, logs and announces each. A value the seam refuses is NOT stored
--- around it: that is what the refusal means. The window keeps its own session
--- copy, so the choice still holds until the modal is next opened.
---
--- @param key string
--- @param value any
--- @return boolean  whether it was stored
local function writeExport(key, value)
    if type(NS.SetByPath) ~= "function" then return false end
    return NS.SetByPath(EXPORT_GROUP .. "." .. key, value) and true or false
end

-- The window an Open was invoked from. Module-level because the window is built
-- once and reused for every meter window: the view's dataset, the chat lines and
-- the anchor all read it at call time.
local invoker

-- The choices the Lines selector offers. Not 1..40 in a spinner: the point of a
-- chat dump is that it is short, and five numbers are quicker to hit than a
-- slider. The last one is the aggregator's own ceiling rather than a literal 40,
-- so a change to MAX_ROWS moves both.
local LINE_CHOICES = { 3, 5, 10, 20, Const.MAX_ROWS }

--- Which stat the chat dump actually ranks by, right now.
---
--- The stored choice, when the catalog still answers for it. It always does on a
--- profile this build wrote: Export.Open SEEDS the invoking window's sort column
--- on the way in, so the selector shows a real stat before anyone has touched it.
---
--- The two fallbacks below are for the profiles that predate that. `""` was once
--- a deliberate choice meaning "match whichever column the window is sorted by",
--- and a build that offered a stat this one dropped leaves a key the catalog has
--- never heard of. Both read as unset, both land on the window's own column, and
--- neither needs a migration step — which is why there is not one.
---
--- @param win table|nil  a Window instance or config; the invoking window if nil
--- @return string  a key that Const.STAT_BY_KEY answers for
function Export.ResolveMetric(win)
    if win == Export then win = nil end

    local stored = readExport("metric", nil)
    if stored ~= nil and Const.STAT_BY_KEY[stored] then return stored end

    local data = cfgOf(win or invoker).data or {}
    local sortColumn = data.sortColumn
    if sortColumn and Const.STAT_BY_KEY[sortColumn] then return sortColumn end
    return Const.STATS[1].key
end

--- The Metric selector's options: the catalog, in catalog order.
--- @return table
local function metricOptions()
    local out = {}
    for i, stat in ipairs(Const.STATS) do
        out[i] = { value = stat.key, label = L[stat.label] or stat.label }
    end
    return out
end

--- The Lines selector's options: the five choices, plus a stored count that is
--- not one of them (the schema row takes any 1..MAX_ROWS, and `/mm set` can
--- write 12). Offered rather than dropped, because the library falls back to the
--- default for a remembered value its options do not hold.
--- @return table
local function linesOptions()
    local counts, seen = {}, {}
    for _, n in ipairs(LINE_CHOICES) do counts[#counts + 1], seen[n] = n, true end
    local stored = tonumber(readExport("lines", nil))
    if stored and stored >= 1 and stored <= Const.MAX_ROWS and stored % 1 == 0 and not seen[stored] then
        counts[#counts + 1] = stored
        table.sort(counts)
    end
    local out = {}
    for i, n in ipairs(counts) do out[i] = { value = n, label = tostring(n) } end
    return out
end

--- The channel list in the library's row shape (LibKa0s-Export-1.0 CHAT_CHANNELS:
--- `needsName`, `usesTarget`, `selfOnly`), built from core/Constants.lua's catalog
--- with each label localized. The catalog stays the one list: the settings panel
--- reads it too.
--- @return table
local function chatChannels()
    local out = {}
    for _, row in ipairs(Const.EXPORT_CHANNELS or {}) do
        out[#out + 1] = {
            key = row.key, label = L[row.label] or row.label, chatType = row.chatType,
            needsName = row.needsTarget, usesTarget = row.usesUnitTarget, selfOnly = row.selfOnly,
        }
    end
    return out
end

--- The [Export] trace (debug-logging-§8), gated before anything is formatted.
--- The library hands its send and build lines here already formatted.
local function traceExport(pattern, ...)
    if NS.State and NS.State.debug and NS.Debug then NS.Debug("Export", pattern, ...) end
end

--- Say why an export did not happen, to the player and to the log (debug-logging-§8,
--- Diagnosis: a refusal names its guard). `act` is which button or open was refused.
---
--- @param act string     csv | chat | open
--- @param line string    the sentence
local function refuse(act, line)
    traceExport("%s refused: %s", act, line)
    if NS.Print then NS.Print(line) end
end

--- Whether the simulator's test mode is on (NS.State.testMode).
local function inTestMode()
    return NS.State and NS.State.testMode
end

--- What the rows on show are (ExportWindow's `marker`, LibKa0s#171): "sim" while a simulation runs,
--- "test" in test mode, nil for a real fight; the order Insights places its strips in. No words of its
--- own, so the strip under the title says the library's. The exported text never says it.
local function rowsAre()
    if NS.Sim and NS.Sim:IsActive() then return "sim" end
    return inTestMode() and "test" or nil
end

--- Under test mode nothing is sent (events-frames-taint-§11). Every column the
--- export read is invented, so a channel export prints each line locally in the
--- simulator's own shape (core/SimSetup.lua's `[sim] <chatType>[ -> target]:`)
--- with a `[test]` prefix. Handed to the library as the sender, so its pacing,
--- warning and confirmation run exactly as they would for real.
local function printTestMode(line, chatType, _, to)
    if not NS.Print then return end
    local arrow = to and (" -> " .. tostring(to)) or ""
    NS.Print(("[test] %s%s: %s"):format(tostring(chatType), arrow, tostring(line)))
end

--- The function a chat line goes out through: the test-mode printer, else
--- NS.Compat.ChatSender's (C_ChatInfo.SendChatMessage, else the global). Asked at
--- every send, so test mode and the simulator's swapped sender are read live.
--- Published as the window's `chat.sender` seam, and for the simulator suite.
---
--- @return function|nil
function Export.ChatSender()
    if inTestMode() then return printTestMode end
    local Compat = NS.Compat
    return Compat and Compat.ChatSender and Compat.ChatSender() or nil
end

--- The CSV dataset: the invoking window's segment, every stat in the catalog.
--- `false, reason` is the library's refusal: a window showing "No combat data
--- yet" has nothing to serialize, and a click answered with nothing reads as broken.
local function segmentTable()
    local result = Export.Build(invoker)
    if not result or #result == 0 then
        traceExport("csv refused: %s", L["There is nothing to export."])
        return false, L["There is nothing to export."]
    end
    return Export.Table(result, Export.SessionLabel(invoker))
end

--- The chat lines, built in the click: a build ranked by the chosen metric, so
--- "top 5 healing" is the top five healers rather than the top five damage
--- dealers listed with their healing beside them. The library has already
--- checked the restriction and the recipient, in that order, before it asks.
local function chatLines(_, choices)
    local statKey = choices and choices.metric
    if not Const.STAT_BY_KEY[statKey] then statKey = Export.ResolveMetric() end
    local result = Export.Build(invoker, statKey)
    if not result or #result == 0 then
        traceExport("chat refused: %s", L["There is nothing to export."])
        return nil, L["There is nothing to export."]
    end
    return Export.ChatLines(result, statKey, choices and choices.lines or readExport("lines", 5),
        Export.SessionLabel(invoker))
end

--- A flat button in the skin's colors, the library's `makeButton` seam. S.Button
--- paints the box, the label at rest, under the pointer and disabled, and the
--- icon's tint. THE ICON IS BESIDE THE LABEL, NEVER INSTEAD OF IT: one button opens
--- a copy window, the other writes to a channel other people read.
local function makeButton(parent, text, width, height, onClick, icon)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(width, height)
    local path = icon and NS.Icon and NS.Icon(icon)
    if path then
        local art = button:CreateTexture(nil, "OVERLAY")
        art:SetPoint("LEFT", button, "LEFT", 10, 0)
        art:SetSize(14, 14)
        art:SetTexture(path)
        button.icon = art
    end
    local label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("CENTER")
    label:SetText(text)
    button.text = label
    button:SetScript("OnClick", onClick)
    if NS.Skin then NS.Skin.Button(button) end
    return button
end

--- Every sentence the window says, in this addon's locale (the library has none).
local function windowStrings()
    return {
        title     = WINDOW_TITLE,
        button    = L["Export to CSV"],   -- CSV only; the library formats in the label it would say
        channel   = L["Channel: "],
        whisperTo = L["Whisper to:"] .. " ",
        print     = L["Print to Chat"],
        noName    = L["Enter a name to whisper to."],
        noTarget  = L["You have no target to whisper to."],
        notPlayer = L["Your target is not a player."],
        burstWarn = L["Say and Yell go out all at once outside instances, so the server may drop some of %d lines. Fewer lines, or a group channel, will arrive whole."],
        sent      = L["Exported %d rows to chat."],
        notFound  = L["There is nobody called '%s' to whisper to. The rest of the export was not sent."],
        noSender  = L["This client has no way to send chat messages, so the export was printed to you instead."],
    }
end

--- The descriptor: names, chrome, rows, chat, memory and the gate.
local function descriptor()
    return {
        addonName  = NS.name,
        name       = "MultiMetersExportWindow",
        copyName   = "MultiMetersExportCopyWindow",
        copyTitle  = WINDOW_TITLE .. EM_DASH .. L["Ctrl+C, then Esc"],
        font       = Const.FONT_MONO,
        fontSize   = 10,
        -- DIALOG (LAYERS.STRATA.MODAL): above the HUD windows, below the copy window
        -- and the shared dropdown menu (frame-layering-§4).
        strata     = Const.LAYERS.STRATA.MODAL,
        -- The window's ANCHOR, never its visible frame: the visible frame has held
        -- secret meter values, and anchoring to it would propagate that (rule R3).
        anchorTo   = function() return type(invoker) == "table" and invoker.anchor or nil end,
        makeButton = makeButton,
        lifecycle  = NS.lifecycle,
        debug      = function(_, message) traceExport("%s", tostring(message)) end,
        strings    = windowStrings(),
        hideSingleFormat = true,
        chevron    = NS.Icon and NS.Icon("chevron-down") or nil,
        statusRole = "mm.warn",
        available  = function() return Export.Available() end,
        marker     = rowsAre,
        memory     = {
            get = function(key) if MEMORY_KEYS[key] then return readExport(key, nil) end end,
            set = function(key, value) if MEMORY_KEYS[key] then writeExport(key, value) end end,
        },
        rows = {
            { key = "metric", label = L["Metric: "], options = metricOptions,
              default = function() return Export.ResolveMetric() end },
            { key = "lines", label = L["Lines: "], options = linesOptions, default = 5 },
        },
        chat = {
            lines       = chatLines,
            channels    = chatChannels(),
            print       = function(line) if NS.Print then NS.Print(line) end end,
            sender      = Export.ChatSender,
            -- core/MultiMeters.lua's CHAT_MSG_SYSTEM fan-out feeds Export.NoteSystemMessage
            -- (architecture-§4: core gets every game event), so the library arms no listener.
            noteSystem  = false,
            headerLines = 1,
        },
    }
end

-- The view: one dataset, CSV only. Every function in it reads `invoker` at call
-- time, so one table serves every Open.
local VIEW = {
    title    = WINDOW_TITLE,   -- the library's window shows this one, over strings.title
    formats  = { "csv" },
    datasets = { { key = "segment", label = L["Segment"], get = segmentTable } },
}

-- Built lazily, kept forever (frames are never destroyed in WoW).
local handle

--- The library's window handle, built on first use; nil without the library's
--- window or a client to build it on.
---
--- @return table|nil
function Export.Handle()
    if handle then return handle end
    local Lib = exportLib()
    if not (Lib and type(Lib.Window) == "function") then return nil end
    handle = Lib.Window(descriptor())
    if handle then
        -- THE RESTRICTION ARRIVES WHILE THE MODAL IS OPEN, and that is the ordinary
        -- case: a player opens this between pulls and the tank pulls. Refresh reads
        -- `available` again, grays both buttons and shows the reason. One private
        -- bus target, taken once with the handle; nil on a degraded load.
        local bus = NS.NewBusTarget and NS.NewBusTarget()
        if bus and Const.MSG then
            bus:RegisterMessage(Const.MSG.RESTRICTION_CHANGED, function() handle:Refresh() end)
            -- What the rows are, asked again by an open modal; a closed one asks at its next open.
            local function mode()
                local frame = handle:GetFrame()
                if frame and frame:IsShown() then handle:Refresh() end
            end
            bus:RegisterMessage(Const.MSG.TEST_MODE_CHANGED, mode)
            bus:RegisterMessage(Const.MSG.SIM_CHANGED, mode)
        end
    end
    return handle
end

--- Show the export modal for one window.
---
--- Callable as `NS.Export:Open(win)` (what the header glyph does) and as
--- `NS.Export.Open(cfg)` (what the slash verb does).
---
--- Refuses to open at all while restricted, rather than opening a modal with two
--- dead buttons — the sentence in chat is the useful half of that interaction.
---
--- @param a table|nil  Export, or a Window instance / config
--- @param b table|nil  a Window instance / config when called with a colon
--- @return table|nil  the modal, or nil when it did not open
function Export.Open(a, b)
    local win = (a == Export) and b or a

    local available, reason = Export.Available()
    if not available then
        refuse("open", reason)
        return nil
    end

    invoker = win

    -- [TIMING] (performance-§13): the seed, then the library's open.
    local t = NS.OpenTimer and NS.OpenTimer("Export", "open")

    -- SEEDED from the invoking window's sort column, through the seam, and only
    -- when it CHANGES: the write is a global CONFIG_CHANGED, and a reopen on the
    -- metric already stored would buy nothing for that. A window that has never
    -- been sorted leaves whatever was chosen last time.
    local seed = (cfgOf(win).data or {}).sortColumn
    if seed and Const.STAT_BY_KEY[seed] and readExport("metric", nil) ~= seed then
        writeExport("metric", seed)
    end
    if t then t:Mark("seed") end

    -- SPEC §10. No window, no modal: three labels that open nothing look like a
    -- broken addon; a sentence looks like a missing library, which is what it is.
    local h = Export.Handle()
    if not (h and h:Open(VIEW)) then
        refuse("open", L["The export window needs LibKa0s."])
        return nil
    end
    local frame = h:GetFrame()
    -- TOPLEVEL and raised on every open, so it comes up over a meter the player
    -- put at Dialog strata and over the library's panels that share DIALOG.
    if frame and frame.Raise then frame:Raise() end
    if t then t:Mark("window"); t:Done() end
    return frame
end

--- Drop the queued rest of a chat dump. core/LifecycleSetup.lua's stand-down
--- calls it: a staggered dump rides its own C_Timer.NewTimer handles, which
--- `NS:CancelAllTimers()` does not reach (slash-commands-§7). The window's
--- `lifecycle` latch drops a line that wakes anyway.
---
--- @return boolean  whether a tail was dropped
function Export.CancelSend()
    return handle ~= nil and handle:CancelSend() or false
end

--- Close the export window and its copy window. core/LifecycleSetup.lua's stand-down calls it:
--- neither window asks the show ladder, so left alone both stay up, and Print to Chat keeps
--- printing, over an addon that is off (slash-commands-§7, MM-A-50). Hiding the modal cancels a CSV
--- build under way with it. Nothing is built for this: no handle means no export was ever opened,
--- and the copy window's own Hide does nothing before its first Show.
function Export.Hide()
    if not handle then return end
    handle:Hide()
    local copy = handle:GetCopyWindow()
    if copy then copy:Hide() end
end

--- One CHAT_MSG_SYSTEM line, offered by core/MultiMeters.lua's fan-out. While a
--- whisper dump's tail is queued, the server's "no player named" line for its
--- name drops the tail and says so once (the library's match). A nil test with
--- no handle, a plain false with no whisper in flight: that is every system
--- message the player will see but a handful.
---
--- @param message string|nil  the system line
--- @return boolean  whether it was the error this watches for
function Export.NoteSystemMessage(message)
    return handle ~= nil and handle:NoteSystemMessage(message) or false
end
