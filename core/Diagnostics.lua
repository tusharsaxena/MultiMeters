-- core/Diagnostics.lua
--
-- The sections of `/mm diagnostics` (debug-logging-§14) — what the CLIENT
-- actually reports, printed as facts.
--
-- ---------------------------------------------------------------------------
-- WHY THIS FILE EXISTS
-- ---------------------------------------------------------------------------
--
-- Three display bugs in a row were caused by the same thing: something was
-- assumed about the running client at authoring time and never checked against
-- it. Texture paths that do not exist draw nothing and raise nothing. Unicode
-- glyphs the game font lacks draw a replacement box. `SetBreakpoints` accepts an
-- array it then ignores, so a `pcall` that does not throw looks like success.
--
-- Every one of those was invisible to the test suite, because a headless harness
-- can only be as truthful as the person who wrote it, and each was diagnosed by
-- guessing at a screenshot and shipping another guess. This file replaces that
-- loop with one command whose whole job is to answer "what is really there".
--
-- ---------------------------------------------------------------------------
-- WHAT IT MAY AND MAY NOT DO
-- ---------------------------------------------------------------------------
--
-- It reports on WIDGETS and on APIs, never on meter values. Every number printed
-- below is either a plain number this addon produced, a boolean, or a string
-- naming a thing — and a cell's stored figure is described (`present` / `absent`)
-- rather than rendered, because rendering it would be fine and INSPECTING it to
-- describe it would not (rule R1).
--
-- Geometry IS read here, off cells that have held secret values, which the rest
-- of the addon may never do (rule R3). That is deliberate and is confined to this
-- file: `pcall` wraps every such read, and a refusal is itself the answer worth
-- printing — "this frame's geometry is secret" is exactly the kind of fact a
-- layout bug turns on. Nothing here feeds a value back into the render path.
--
-- TOC POSITION: last in the core block. It reaches modules at CALL time and owns
-- no state, so nothing depends on where it loads.
--
-- THE REPORT ITSELF IS THE LIBRARY'S. LibKa0s-DebugLog-1.0 (DebugLogDiagnostics,
-- vendored since v1.60.0) writes the markers, the identity header, the per-section
-- pcall, the line cap, the escape strip and the ungated append into the console
-- (debug-logging-§14). This file hands it SECTIONS, through the descriptor's
-- `diagnostics` field in core/DebugLogSetup.lua, and runs none of that itself.
--
-- THE LONG-LIVED PROBES ARE SIBLINGS. layout-§1 caps a file at 1500 lines and
-- this one was over it; the seam is the probe, so the three probes that answer
-- to one open issue each moved out to core/Diagnostics_DeathRecap.lua (#1),
-- core/Diagnostics_Identity.lua (#22) and core/Diagnostics_Feign.lua (#25) —
-- each of which can now be deleted with its issue. They load immediately AFTER
-- this file and resolve `NS.Diagnostics` and the four print helpers below at
-- FILE SCOPE, which makes their TOC position load-bearing. What stayed here is
-- the frame: the helpers, the sections, the short probes and the entry point.
--
-- THE ADDON-STATE SECTIONS ARE A FOURTH SIBLING. core/Diagnostics_Runtime.lua
-- holds the sections that open the report (state, settings, windows, sessions,
-- the aggregator's last pass, roster and caches); they read the addon rather than
-- the client, and the section list below reaches them at run time.

local _, NS = ...

local Diagnostics = {}
NS.Diagnostics = Diagnostics

-- The atlas candidates modules/Window.lua draws its header from, restated here
-- as a LIST TO PROBE rather than imported. The point of the probe is to find out
-- which names this client has; importing the same table would report on the
-- addon's opinion instead of on the client's, and reporting on our own opinion is
-- how we got here.
local ATLAS_PROBES = {
    "common-dropdown-icon-sortdown", "common-dropdown-icon-sortup",
    "auctionhouse-ui-sortarrow",
    "common-icon-settings", "GM-icon-settings",
    "common-icon-lock", "common-icon-unlock", "Garr_LockedBuilding",
    "UI-HUD-MicroMenu-GameMenu-Up",
    -- The export glyph's candidates. NONE of them has been confirmed on a live
    -- client, which is the entire reason they are in this list: modules/Window.lua
    -- draws the ASCII `>` until one of them answers yes here, and this report is
    -- the only way anybody finds out which.
    "poi-scrollofresonance", "communities-icon-chat", "UI-HUD-MicroMenu-Questlog-Up",
}

-- Values chosen so each one lands on a different rung of the breakpoint ladder in
-- modules/Format.lua. What they SHOULD render as is printed beside what they DO,
-- so a mismatch is visible without anybody having to remember the ladder.
-- WHAT THE CURRENT LADDER RENDERS, not what an earlier one did.
--
-- These wants were written against the three-significant-figure ladder that
-- modules/Format.lua has since retired on purpose — two rungs per suffix made a
-- column change shape partway down itself ("4.75K" above "10.2K"), so the ladder
-- is now ONE DECIMAL AT EVERY MAGNITUDE and 1410000 is meant to read "1.4M".
-- The stale wants outlived it, and a live report duly flagged three correct
-- figures as wrong — a diagnostic accusing the code of matching its own design.
--
-- 475000 is the one that looks off and is not: the ladder asks for a decimal, the
-- live client trims a trailing ".0" and renders "475K", and the offline formatter
-- keeps it. Neither is a ladder failure, so the comparison below normalizes that
-- one difference away rather than reporting a mark a reader can do nothing with.
-- Anything that changes BREAKPOINTS changes this table with it.
local NUMBER_PROBES = {
    { value = 470.66666666667, want = "470"   },
    { value = 4750,            want = "4.7K"  },
    { value = 47500,           want = "47.5K" },
    { value = 475000,          want = "475.0K" },
    { value = 1410000,         want = "1.4M"  },
    { value = 12400000,        want = "12.4M" },
}

--- Where the current report's lines go. Pointed at the library's section writer
--- for the length of one section of the full report (see `hosted` below), and at
--- `D:Report`'s collector by the three topic probes (Diagnostics.RunTopic); nil
--- otherwise.
---
--- The console is the right home: a diagnostic is forty lines that a player has
--- to hand back verbatim, and the console already has the buffer, the scrollback
--- and the copy window that a chat frame does not. Chat also TRUNCATES nothing
--- but interleaves everything, so a report pasted out of it arrives shuffled
--- with combat spam.
local emit = nil

--- Print one line, to the current sink when there is one and to chat otherwise.
---
--- The fallback is not decoration, for the topic probes (`recap`, `identity`,
--- `feign`). With no DebugLog at all, or a console built without the report seam,
--- routing to the console unconditionally would make the one command a player runs
--- when something is wrong print absolutely nothing, on exactly the broken install
--- where they need it most. (With LibKa0s absent the stub's own `Report` streams to
--- chat, debug-logging-§15.)
local function out(line)
    if emit then emit(line) return end
    if NS.Print then NS.Print(line) else print(line) end
end

-- The namespace's sentinel (core/CoreSetup.lua, loaded first): the library's
-- on a full install, the degraded stub's one copy otherwise. The display-types
-- tally below keys on what `shown` printed, so it must be this same string.
local SECRET = NS.SECRET


--- Whether a value can be put in a line at all.
---
--- Defers to the namespace's own concat probe where it exists (core/CoreSetup.lua)
--- so this file inherits one definition of "safe to print" rather than growing a
--- second. Rule R2 is intact: nothing here asks what the value IS.
---
--- @param v any
--- @return boolean
local function safe(v)
    local probeFn = NS.IsConcatSafe
    if probeFn then return probeFn(v) end
    return (pcall(table.concat, { v }))
end

--- A value rendered for a diagnostic line, or the sentinel when it may not be.
---
--- @param v any
--- @return string
local function shown(v)
    if v == nil then return "nil" end
    if type(v) == "boolean" then return tostring(v) end
    if not safe(v) then return SECRET end
    return tostring(v)
end

--- `pcall` a getter and describe the outcome rather than returning it.
---
--- A refusal is the interesting answer: geometry read off a frame that has held a
--- secret is exactly what rule R3 forbids everywhere else, and "this raised" tells
--- a reader the frame is in the secret set.
local function probe(fn, ...)
    local ok, value = pcall(fn, ...)
    if not ok then return "<refused>" end
    if value == nil then return "nil" end
    -- A SECRET RESULT IS DESCRIBED, NEVER FORMATTED. string.format does not
    -- raise on one, it propagates — the whole formatted line comes back secret,
    -- and the console renders the ENTIRE row as `<secret>`. That is how the
    -- three most informative lines in this report (the header's session line,
    -- the sort column's cell, the first enemy) came back carrying nothing at all
    -- in a pull, which is the one moment the report exists for. One field goes
    -- dark now, and the plain fields beside it survive.
    if not safe(value) then return SECRET end
    if type(value) == "number" then return string.format("%.1f", value) end
    return tostring(value)
end

-- ---------------------------------------------------------------------------
-- The frame, published for the sibling probe files
-- ---------------------------------------------------------------------------
--
-- The three peeled probes print through the SAME helpers rather than growing a
-- second definition of "safe to print" — which is the whole reason `safe` defers
-- to core/CoreSetup.lua above rather than answering for itself. `out` is
-- published as itself, so a sibling's line follows whatever route `emit`
-- currently names without the sibling having to know there is a route.
Diagnostics.out    = out
Diagnostics.safe   = safe
Diagnostics.shown  = shown
Diagnostics.probe  = probe

--- Point `out` at the debug console for one report, or clear it again.
---
--- `emit` stays a file-local and the siblings set it through here rather than
--- keeping a copy, so there is still exactly one sink and one place that clears
--- it. A sibling holding its own would route half a report into the console and
--- the other half into chat, which is the failure this whole file exists to stop
--- somebody from having to diagnose from a screenshot.
---
--- @param fn function|nil
function Diagnostics.SetEmit(fn)
    emit = fn
end

--- One topic probe (`/mm debug recap`, `identity`, `feign`) as a REPORT
--- (debug-logging-§15, the owner's ruling of 2026-11-08, LibKa0s#79).
---
--- LibKa0s-DebugLog-1.0's `D:Report` owns the shape: a `/mm <title>` header, the
--- body through the UNGATED append (it lands with logging off and leaves it off),
--- the console revealed, and exactly one chat pointer naming the line count. The
--- stub's `Report` streams the body to chat with no pointer. A console with no
--- `Report` (DebugLogDiagnostics.lua missing from the payload) and a namespace with
--- no DebugLog at all fall back to `out`'s chat arm, so the probe is never silent.
---
--- A probe that raises keeps its own `section failed:` line, inside the report, so
--- the report is still written, still pointed at, and the sink is always cleared.
---
--- @param title string the report's name, its header after `/mm` and its pointer's
--- @param body function the probe, which writes through `out`
function Diagnostics.RunTopic(title, body)
    local function guarded()
        local ok, err = pcall(body)
        if not ok then out("  |cffff2020section failed:|r " .. tostring(err)) end
    end
    local D = NS.DebugLog
    if not (D and type(D.Report) == "function") then
        emit = nil
        return guarded()
    end
    D:Report("Diag", title, function(collect)
        emit = collect
        local ok, err = pcall(guarded)
        emit = nil
        if not ok then error(err, 0) end
    end)
end

-- ---------------------------------------------------------------------------
-- Sections
-- ---------------------------------------------------------------------------

--- The event names the client refused at the last enable (events-frames-taint-§1).
---
--- core/MultiMeters.lua registers every game event through NS.SafeRegisterEvent,
--- which isolates each name and records the ones the client did not know in
--- NS.State.rejectedEvents. That record is only useful if a player can reach it,
--- and this report is what a player is asked to paste. The names are the addon's
--- own constants, never a meter value, so they are printed as they are.
local function reportEvents()
    out("|cff00ff00-- events --|r")
    local rejected = NS.State and NS.State.rejectedEvents
    if type(rejected) ~= "table" then
        out("  rejected events: not recorded (the addon has not enabled)")
    elseif #rejected == 0 then
        out("  rejected events: none")
    else
        out("  rejected events: " .. table.concat(rejected, ", "))
    end
end

local function reportAtlases()
    out("|cff00ff00-- atlases --|r")
    local api = _G.C_Texture
    if not (api and api.GetAtlasInfo) then
        out("  C_Texture.GetAtlasInfo: ABSENT (every atlas falls back to ASCII)")
        return
    end
    for _, name in ipairs(ATLAS_PROBES) do
        local ok, info = pcall(api.GetAtlasInfo, name)
        out(string.format("  %-38s %s", name, (ok and info) and "yes" or "no"))
    end
end

local function reportFormatter()
    out("|cff00ff00-- number formatting --|r")

    local util = _G.C_StringUtil
    out("  C_StringUtil:                      " .. (util and "yes" or "no"))
    if util then
        out("  CreateAbbreviatedNumberFormatter:  "
            .. (util.CreateAbbreviatedNumberFormatter and "yes" or "no"))
        out("  GetDefaultAbbreviationBreakpoints: "
            .. (util.GetDefaultAbbreviationBreakpoints and "yes" or "no"))
    end

    local F = NS.Numbers or NS.NumberFormat
    if not (F and F.Number) then
        out("  the addon's formatter is unreachable")
        return
    end

    -- Through the addon's own path, so what is printed is what a cell would draw.
    -- "475.0K" and "475K" are the same ladder rendered by two formatters that
    -- disagree about a trailing zero — the live client drops it, the offline one
    -- keeps it. Only the digits that carry magnitude are compared, so a mark in
    -- this column always means something the reader can act on.
    local function trimmed(text)
        return (text:gsub("%.0(%a*)$", "%1"))
    end

    for _, p in ipairs(NUMBER_PROBES) do
        local got = tostring(F.Number(p.value))
        local mark = (trimmed(got) == trimmed(p.want)) and ""
            or "   <-- expected " .. p.want
        out(string.format("  %-16s -> %-10s%s", tostring(p.value), got, mark))
    end
end

--- One line per cell in the first drawn row of the first window.
---
--- THE FIGURE IS NOT PRINTED, only whether there is one. Rendering it would be
--- legal and asking what it is would not, and this file is not core/Secrets.lua.
local function reportCells()
    out("|cff00ff00-- first row's cells --|r")

    local M = NS.WindowManager
    local inst = M and M.All and M.All()[1]
    if not inst then out("  no window") return end

    local row = inst.pool and inst.pool.active and inst.pool.active[1]
    if not row then out("  no drawn row (is the window showing data?)") return end

    out(string.format("  columns in layout: %d", #inst.layout.columns))
    for _, col in ipairs(inst.layout.columns) do
        local cell = row.cells[col.key]
        if not cell then
            out(string.format("  %-22s NO CELL", col.key))
        else
            local mn, mx = probe(cell.frame.GetMinMaxValues, cell.frame)
            out(string.format(
                "  %-22s showBar=%-5s w=%-6s value=%-8s max=%s/%s secret=%s text=%q",
                col.key,
                tostring(cell.showBar),
                tostring(col.width),
                probe(cell.frame.GetValue, cell.frame),
                tostring(mn), tostring(mx),
                probe(cell.frame.HasSecretValues, cell.frame),
                shown(cell.left:GetText())))
        end
    end
end

local function reportNameColumn()
    out("|cff00ff00-- name column --|r")
    local M = NS.WindowManager
    local inst = M and M.All and M.All()[1]
    if not inst then out("  no window") return end

    local icons = (inst.config.icons or {})
    out(string.format("  width=%d  showIcon=%s size=%s position=%s",
        inst.layout.nameColumn.width,
        tostring(icons.showIcon), tostring(icons.size), tostring(icons.position)))

    local row = inst.pool and inst.pool.active and inst.pool.active[1]
    if row and row.nameCell then
        out(string.format("  text inset=%s  text=%q",
            probe(row.nameCell.left.GetLeft, row.nameCell.left),
            shown(row.nameCell.left:GetText())))
    end
end

--- The `, overridden: shown (requested)` tail when the window's real outcome
--- (WindowProto:EffectiveOverRule: the full ladder plus its explicit show) puts
--- it on the other side of the screen from the rule's answer, else "".
local function overrideText(id, show, reason)
    local M = NS.WindowManager
    local inst = M and M.Get and M.Get(id)
    if not (inst and inst.EffectiveOverRule) then return "" end
    local effShow, effReason = inst:EffectiveOverRule(show, reason)
    if effShow == show then return "" end
    return string.format(", overridden: %s (%s)", effShow and "shown" or "hidden", tostring(effReason))
end

--- One line per window: what modules/Visibility.lua's Evaluate pass last
--- answered for it. That pass runs only under debug (MultiMeters-R-09), so a
--- window it never reached says so instead of printing a stale or guessed answer.
--- The answer is the context RULE's, which a forced show outranks, so the line
--- says `rule` and names the override when one applies (perf 20261210-130818,
--- Action 1).
local function reportLastPass(V)
    local Database = NS.Database
    local windows = Database and Database.GetWindows and Database.GetWindows()
    if type(windows) ~= "table" then return end
    for i = 1, #windows do
        local id = (type(windows[i]) == "table" and windows[i].id) or i
        local show, reason
        if V and V.LastResult then show, reason = V.LastResult(id) end
        if show == nil then
            out(string.format("  last pass #%s: not evaluated (debug was off)", tostring(id)))
        else
            out(string.format("  last pass #%s: rule %s (%s)%s", tostring(id),
                show and "shown" or "hidden", tostring(reason), overrideText(id, show, reason)))
        end
    end
end

--- Why the window is or is not on screen — the show ladder's own answer.
---
--- Added because "changing a setting closes my window" turned out to be the
--- ladder correctly refusing a context the player had not noticed, and there was
--- no way to see that from outside.
local function reportVisibility()
    out("|cff00ff00-- visibility --|r")
    local M = NS.WindowManager
    local inst = M and M.All and M.All()[1]
    if not inst then out("  no window") return end

    local v = inst.config.visibility or {}
    out(string.format("  dungeon=%s raid=%s arena=%s bg=%s delve=%s scenario=%s world=%s",
        tostring(v.dungeon), tostring(v.raid), tostring(v.arena),
        tostring(v.battleground), tostring(v.delve), tostring(v.scenario),
        tostring(v.world)))
    out(string.format("  hideWhenSolo=%s hideInVehicle=%s hideWhenMounted=%s hideWhenSkyriding=%s",
        tostring(v.hideWhenSolo), tostring(v.hideInVehicle),
        tostring(v.hideWhenMounted), tostring(v.hideWhenSkyriding)))
    out(string.format("  hideOnTaxi=%s hideInHousing=%s hideInPetBattle=%s hideWhenDead=%s",
        tostring(v.hideOnTaxi), tostring(v.hideInHousing),
        tostring(v.hideInPetBattle), tostring(v.hideWhenDead)))
    out(string.format("  hideInCombat=%s hideOutOfCombat=%s",
        tostring(v.hideInCombat), tostring(v.hideOutOfCombat)))

    local inInstance, kind = false, "none"
    if _G.IsInInstance then inInstance, kind = _G.IsInInstance() end
    -- The resolved context as well as Blizzard's raw token, because the two stop
    -- matching exactly where this report is most needed: a delve reports
    -- "scenario" and resolves to `delve`.
    local V = NS.Visibility
    out(string.format("  context: inInstance=%s type=%s resolved=%s inGroup=%s testMode=%s",
        tostring(inInstance), tostring(kind),
        tostring(V and V.GetContext and V.GetContext()),
        tostring(_G.IsInGroup and _G.IsInGroup()),
        tostring(NS.State and NS.State.testMode)))

    local show, reason = true, "?"
    if NS.ShouldShow then show, reason = NS.ShouldShow(inst.config) end
    out(string.format("  ShouldShow -> %s (%s)   shown=%s forcedShow=%s",
        tostring(show), tostring(reason),
        tostring(inst:IsShown()), tostring(inst.forcedShow)))

    reportLastPass(V)
end

--- Which rung a header control drew on, and the thing that rung drew.
---
--- Read off `button.mmRung`, which modules/HeaderControls.lua records at draw
--- time. This used to print the atlas and the glyph whatever the rung, so a
--- strip drawn from the collection's own texture art -- rung one, the usual
--- case -- reported `atlas=nil glyph="nil"` for every control while every
--- control was plainly on screen.
---
--- @param button table
--- @return string
local function drawnBy(button)
    local rung = button.mmRung
    if rung == "art" then
        local loaded = button.tex and button.tex.GetTexture and button.tex:GetTexture()
        return string.format("rung=art texture=%s%s",
            tostring(button.mmArt):gsub("^.*[\\/]", ""),
            loaded == nil and " (NOT LOADED)" or "")
    elseif rung == "atlas" then
        return string.format("rung=atlas atlas=%s",
            tostring(button.tex and button.tex.GetAtlas and button.tex:GetAtlas()))
    elseif rung == "ascii" then
        return string.format("rung=ascii glyph=%q",
            tostring(button.glyph and button.glyph:GetText()))
    end
    return "rung=" .. tostring(rung) .. " (never drawn)"
end

local function reportHeader()
    out("|cff00ff00-- header --|r")
    local M = NS.WindowManager
    local inst = M and M.All and M.All()[1]
    if not inst then out("  no window") return end

    local header = inst.config.header or {}
    -- showSessionName, showDuration and showTotals were deleted by migration
    -- v7 -> v8, and printing them printed `nil` three times for every player.
    -- What governs the session line now is the frame's showSegmentText.
    out(string.format("  showSegmentText=%s align=%s",
        tostring((inst.config.frame or {}).showSegmentText ~= false),
        tostring(header.align)))
    out(string.format("  title=%q", shown(inst.frame.title:GetText())))
    -- The session line carries the header TOTALS, which are secret for the
    -- whole of a pull. Printed through `shown` the line still says so; printed
    -- through tostring it took the title above it down with it.
    out(string.format("  session line=%q", shown(inst.sessionText:GetText())))

    -- EVERY CONTROL, WALKED OFF THE WINDOW ITSELF. This used to name three
    -- fields -- configButton, lockButton, exportButton -- inside `if button
    -- then`, so when the controls moved to modules/HeaderControls.lua the loop
    -- printed nothing at all: no error, just a diagnostic that had quietly
    -- stopped covering the header. Walking `inst.controls` means a control added
    -- later appears here without anyone remembering to add it.
    local controls = inst.controls
    if not controls then
        out("  header controls: none built")
        return
    end
    for _, key in ipairs({ "close", "minimize", "lock", "settings",
                           "segment", "reset", "export" }) do
        local button = controls[key]
        if not button then
            out(string.format("  %-9s absent", key))
        else
            out(string.format("  %-9s %s shown=%s alpha=%s",
                key, drawnBy(button),
                tostring(button:IsShown()),
                tostring(button.GetAlpha and button:GetAlpha())))
        end
    end
end

-- ---------------------------------------------------------------------------
-- Tooltip font — did our SetFont stick, and did it survive the layout?
-- ---------------------------------------------------------------------------

--- Report what the last spell line's font actually was, at two moments.
---
--- "The spell name kept the game's font" has two causes that look identical on
--- screen and need opposite fixes:
---
---   * SetFont was REFUSED or given a bad path — then `asked` and `after set`
---     disagree, and the fix is in what we pass;
---   * SetFont took and something later put it back — then `asked` and `after
---     set` agree while `after Show` differs, and the fix is to apply the font
---     after GameTooltip:Show() rather than before it.
---
--- modules/Tooltip.lua samples the same FontString at both moments while the
--- debug flag is on. A missing probe means no tooltip has been built since the
--- flag went on, which is its own useful answer.
local function reportTooltipFont()
    out("|cff00ff00-- tooltip font --|r")

    local Tip = NS.Tooltip
    local sample = Tip and Tip.__fontProbe
    if not sample then
        out("  no sample yet — turn the debug flag on, then hover a cell with a")
        out("  spell breakdown, then run this again.")
        return
    end

    local function line(label, path, size, flags)
        out(string.format("  %-12s %-42s %s / %s", label,
            tostring(path):gsub("^.*[\\/]", ""), tostring(size), tostring(flags)))
    end

    out(string.format("  tooltip line index: %s", tostring(sample.index)))
    line("asked:",      sample.askedPath, sample.askedSize, sample.askedFlags)
    line("after set:",  sample.setPath,   sample.setSize,   sample.setFlags)
    line("after Show:", sample.showPath,  sample.showSize,  sample.showFlags)

    -- NEAR-equality, not equality. The client stores a font size as a float and
    -- reads 10 back as 10.000000953674, so `~=` reported "SetFont did not take"
    -- for a SetFont that took perfectly — a diagnostic confidently naming the
    -- wrong cause, which is worse than no diagnostic at all.
    local function near(a, b)
        if type(a) ~= "number" or type(b) ~= "number" then return a == b end
        return math.abs(a - b) < 0.5
    end

    if not near(sample.setSize, sample.askedSize) then
        out("  |cffff2020SetFont did not take|r — the path or size we passed was refused.")
    elseif not near(sample.showSize, sample.setSize)
        or (sample.showFlags or "") ~= (sample.askedFlags or "") then
        out("  |cffff2020the layout reverted it|r — apply the font AFTER Show.")
    else
        out("  the font stuck through layout; if the name still looks wrong the")
        out("  cause is elsewhere (wrong FontString, or the name is not line N).")
    end
end

-- ---------------------------------------------------------------------------
-- Tooltip width — why the spell names and the amounts collide
-- ---------------------------------------------------------------------------

--- Report how the tooltip's minimum width is composed.
---
--- Every term comes from config or from the tooltip's own ruler, never from a
--- widget that has held a meter value, so this is safe to run at any time. It is
--- here because the width was got wrong three times: the spell captions are
--- SECRET in combat, so the span reserved for a name is a fixed number of
--- characters rather than anything measured off the names. See
--- `applyMinimumWidth` in modules/Tooltip.lua.
local function reportTooltipWidth()
    out("|cff00ff00-- tooltip width --|r")

    local Tip = NS.Tooltip
    local parts = Tip and Tip.WidthParts and Tip.WidthParts()
    if not parts then
        out("  the tooltip module is not loaded.")
        return
    end

    out(string.format("  name span: %s chars -> %.1fpx", tostring(parts.chars), parts.nameSpan))
    out(string.format("  + gap %s + amount %s + gap %s + share %.1f + padding %s",
        tostring(parts.nameGap), tostring(parts.amount), tostring(parts.slotGap),
        parts.share, tostring(parts.padding)))
    out(string.format("  = minimum width %.1fpx, the same in combat and out", parts.total))
end

-- ---------------------------------------------------------------------------
-- Targets — where the enemy cross-reference stops
-- ---------------------------------------------------------------------------

--- How many of the enemy column's sources carry a class RAID_CLASS_COLORS knows.
---
--- @param column table
--- @return number
local function classedEnemies(column)
    local classes, n = _G.RAID_CLASS_COLORS, 0
    if type(classes) ~= "table" then return 0 end
    for _, src in ipairs(column.sources) do
        local class = src.classFilename
        if type(class) == "string" and NS.Secrets.CanAccess(class) and classes[class] then
            n = n + 1
        end
    end
    return n
end

--- How many enemy sources the GUID join's unowned gate would admit as a row
--- (issue #56), through the aggregator's own predicate, resolved at call time
--- (the aggregator is not this file's dependency); nil when it is absent.
local function admittedEnemies(column)
    local seam = NS.Aggregator and NS.Aggregator._identity
    local admits = seam and seam.admitsUnowned
    if not admits then return nil end
    local n = 0
    for _, src in ipairs(column.sources) do
        if admits(src) then n = n + 1 end
    end
    return n
end

--- What the client flags the enemy column's sources as, and whether they carry
--- a player class.
---
--- modules/Aggregator.lua admits an unowned source flagged `None` when it
--- carries a class RAID_CLASS_COLORS knows (the delve companion rule). This
--- section used to call a `None` here the sign that a mob could reach the grid,
--- on the belief that enemies report `Enemy`. MEASURED 2026-09-26, out of
--- combat: every source of a live enemy column read `None` (0), 28 of 28. And a
--- `None` here reaches no grid row: the grid never reads EnemyDamageTaken
--- (modules/Aggregator.lua keeps only `STAT_BY_KEY` columns, and this one is in
--- `OFF_CATALOG_STATS`). So the tally is stated as the client fact it is, and
--- the question that would matter if a mob ever did land in a grid column --
--- does it carry a player class -- is counted instead of assumed.
---
--- @param column table
local function reportEnemyDisplayTypes(column)
    local tally, order = {}, {}
    for _, src in ipairs(column.sources) do
        local key = shown(src.sourceDisplayType)
        if tally[key] == nil then order[#order + 1] = key end
        tally[key] = (tally[key] or 0) + 1
    end

    local parts = {}
    for _, key in ipairs(order) do
        parts[#parts + 1] = string.format("%s x%d", key, tally[key])
    end
    out("  display types: " .. (parts[1] and table.concat(parts, " · ") or "none"))

    -- THE BELT CANNOT ANSWER MID-PULL, and it must say so rather than look calm.
    -- `sourceDisplayType` is secret for the whole of a pull — measured, not
    -- assumed: a live report printed `display types: <secret> x5`. With every
    -- entry unreadable the check below finds no `0` and prints nothing, which
    -- reads exactly like "checked, all clear" and is not.
    if tally[SECRET] and tally[SECRET] == #column.sources then
        out("  |cffffd100every display type is secret|r — they are for the whole of a")
        out("  pull, so this check has not run. Re-run out of combat.")
        return
    end

    -- 2 is Enemy. Naming the number rather than the enum keeps this readable
    -- against a raw log line, which is the form it is pasted back in.
    if tally["0"] then
        out("  the client files this column's enemies under None (0), not Enemy (2);")
        out("  the grid never reads this column, so that puts no row on it.")
    end
    out(string.format("  enemies carrying a player class: %d of %d",
        classedEnemies(column), #column.sources))
    local admitted = admittedEnemies(column)
    if admitted then
        out(string.format("  enemies the grid would admit as a row: %d of %d",
            admitted, #column.sources))
    end
end

-- ---------------------------------------------------------------------------
-- The provider-order probe
-- ---------------------------------------------------------------------------
--
-- modules/Provider.lua rests on ONE assumption that nothing in Blizzard's
-- documentation supports: that `combatSources` arrives already ranked by the
-- stat that was asked for, descending. Everything the addon draws in a pull
-- stands on it. Identity mode takes row IDENTITY from position, so if the order
-- is not the ranking then the mid-pull grid is wrong rather than merely
-- misordered — and no amount of reading the source can settle it.
--
-- It is settleable HERE. Out of combat the amounts are plain and `<` is legal,
-- so walking each column in the order the API returned it and asking whether the
-- totals descend is a direct measurement of the assumption. A break disproves it
-- outright; a clean walk is strong evidence for it, short of proof only because
-- the API could in principle build the array differently under the restriction.
--
-- The probe therefore prints a DECISION rather than a dump: ranked, NOT ranked
-- with the index where it broke, or an explicit admission that it could not run.

--- Where the sources stop descending, or nil if they never do.
---
--- Comparability is proved for BOTH operands before `<` is reached, exactly as
--- modules/Aggregator.lua's sort ladder does it: a comparison that discovers a
--- secret has already raised. A single unreadable pair abandons the whole walk
--- rather than skipping past it, because a probe that silently steps over the
--- values it cannot see reports a clean column it never actually checked.
---
--- @param column table  a provider column
--- @return number|nil breakIndex, boolean checked
local function firstOrderBreak(column)
    local Secrets = NS.Secrets
    local previous = nil

    for index, src in ipairs(column.sources) do
        local total = src.totalAmount
        if total == nil then return nil, false end
        if previous ~= nil then
            if not (Secrets and Secrets.CanCompare2(previous, total)) then
                return nil, false
            end
            if previous < total then return index, true end
        end
        previous = total
    end

    return nil, true
end

--- One column's verdict, as the line it prints.
---
--- Split from the section below so each of them says one thing: this decides,
--- that walks the catalog. It also keeps both under the complexity ceiling the
--- release gate enforces, which a single nested ladder was over.
---
--- @return string line, boolean isBroken
local function orderVerdict(statKey, column)
    local count = (type(column) == "table" and #column.sources) or 0

    -- One source cannot be out of order with itself, and a verdict on it would
    -- pad the section with lines that carry nothing.
    if count < 2 then
        return string.format("  %-22s %d sources — nothing to check", statKey, count), false
    end

    local breakIndex, checked = firstOrderBreak(column)
    if not checked then
        return string.format("  %-22s %d sources — |cffffd100cannot be checked|r",
            statKey, count), false
    end
    if breakIndex then
        return string.format("  %-22s %d sources — |cffff2020NOT ranked|r, breaks at index %d",
            statKey, count, breakIndex), true
    end
    return string.format("  %-22s %d sources — ranked, descending", statKey, count), false
end

--- Measure the one assumption modules/Provider.lua admits it cannot verify.
local function reportProviderOrder()
    out("|cff00ff00-- provider order --|r")

    local P = NS.Provider
    if not (P and P.GetColumn) then
        out("  provider unavailable")
        return
    end

    local windows = NS.Database and NS.Database.GetWindows and NS.Database.GetWindows()
    local data = windows and windows[1] and windows[1].data or {}
    local sessionType = data.sessionType or 1

    local broken = false
    for _, stat in ipairs(NS.Constants.STATS) do
        local line, isBroken = orderVerdict(stat.key,
            P:GetColumn(sessionType, stat.key, NS.Database.PinnedSegment(data)))
        if isBroken then broken = true end
        out(line)
    end

    if broken then
        out("  |cffff2020the provider-order assumption is FALSE on this client|r —")
        out("  modules/Provider.lua names the fix: a sort inside GetColumn, which is")
        out("  legal out of combat. Paste this section into issue #14.")
    else
        out("  Values are secret for the whole of a pull, so a `cannot be checked`")
        out("  line means only that: re-run this out of combat for a verdict.")
    end
end

--- Print the session and the enemy column; the walk's tally, or nil (after saying why).
local function targetsColumn(P)
    local windows = NS.Database and NS.Database.GetWindows and NS.Database.GetWindows()
    local cfg = windows and windows[1]
    local sessionType = (cfg and cfg.data and cfg.data.sessionType) or 1
    local sessionID   = NS.Database.PinnedSegment(cfg and cfg.data)
    out(string.format("  session type=%s id=%s", tostring(sessionType), tostring(sessionID)))

    local column = P:GetColumn(sessionType, "EnemyDamageTaken", sessionID)
    if type(column) ~= "table" then
        out("  enemy column: nil")
        return nil
    end
    out(string.format("  enemy column: %d sources, reason=%s",
        #column.sources, tostring(column.reason)))
    reportEnemyDisplayTypes(column)
    if #column.sources == 0 then
        out("  |cffff2020no enemies|r — either the session holds none, or every one")
        out("  was dropped by the provider's `sourceGUID == nil` guard.")
        return nil
    end
    -- `identified`: how many enemies could be ASKED about at all (else the walk's
    -- first failure and its last read the same).
    return { column = column, sessionType = sessionType, sessionID = sessionID,
             withDetail = 0, withSpells = 0, withDetails = 0, identified = 0, names = {} }
end

--- Count one detail's spells into the walk, sampling up to six caster names.
--- @return number  the spells counted
local function tallySpells(source, walk)
    local Secrets = NS.Secrets
    local spells = 0
    Secrets.SafeIterate(source.combatSpells, function(_, spell)
        if type(spell) ~= "table" then return end
        spells = spells + 1
        local d = spell.combatSpellDetails
        if not Secrets.CanAccessTable(d) then return end
        walk.withDetails = walk.withDetails + 1
        local n = d.unitName
        if n ~= nil and Secrets.CanAccess(n) and type(n) == "string" and #walk.names < 6 then
            walk.names[#walk.names + 1] = n
        end
    end)
    return spells
end

--- An enemy's identifiers, each nil unless a legal key, plus the two answers.
--- `plainGUID`, not `safe`: this file's module-level `safe` means "printable". The
--- creature ID gets the GUID's gate: it is SECRET in a pull, and forwarding a
--- secret one raised `bad argument #4` here and on the tooltip's render path
--- (see modules/Targets.lua).
local function enemyIds(enemy)
    local Secrets = NS.Secrets
    local guid, creatureID = enemy.guid, enemy.creatureID
    local plainGUID = Secrets and Secrets.IsSafeKey(guid)
    local safeID = Secrets and Secrets.IsSafeKey(creatureID)
    return plainGUID and guid or nil, safeID and creatureID or nil, plainGUID, safeID
end

--- Print one enemy's line, then ask for and count its detail.
local function probeEnemy(P, walk, i, enemy)
    local guid, creatureID, plainGUID, safeID = enemyIds(enemy)
    out(string.format("  [%d] name=%s guid=%s creatureID=%s display=%s class=%s",
        i, shown(enemy.name), plainGUID and "plain" or "secret/absent",
        safeID and tostring(creatureID) or "secret/absent",
        shown(enemy.sourceDisplayType), shown(enemy.classFilename)))

    local source
    if plainGUID or safeID then
        walk.identified = walk.identified + 1
        source = P:GetSourceDetail(walk.sessionType, "EnemyDamageTaken", guid, creatureID, walk.sessionID)
    end
    if type(source) ~= "table" then
        out("        detail: nil")
        return
    end
    walk.withDetail = walk.withDetail + 1
    local spells = tallySpells(source, walk)
    if spells > 0 then walk.withSpells = walk.withSpells + 1 end
    out(string.format("        detail: yes, %d spells", spells))
end

--- WHERE THE WALK DIED DECIDES WHAT THIS MEANS, and conflating the two readings
--- is how a live report came back accusing the client of a missing field it in
--- fact carries. In a pull BOTH identifiers on every enemy are secret, so
--- `GetSourceDetail` is never called, so no spell is ever seen — and the old
--- verdict read that silence as "this build does not carry the caster". The same
--- client, out of combat, hands over the caster name immediately. Only a walk
--- that actually REACHED spells can say anything about the field.
local function reportTargetsVerdict(walk)
    if walk.identified == 0 then
        out("  |cffffd100no enemy had a readable GUID or creature ID|r — both are")
        out("  secret for the whole of a pull, so the walk stops before it reaches")
        out("  a spell. This says nothing about the build; re-run out of combat.")
    elseif walk.withDetail == 0 then
        out("  |cffff2020every source detail came back nil|r — the identifiers were")
        out("  readable but resolved to nothing.")
    elseif walk.withDetails == 0 then
        out("  |cffff2020no combatSpellDetails on any spell|r — this build does not")
        out("  carry the caster, and the cross-reference cannot work at all.")
    end
end

--- The caster names the walk saw, then the roster's: the comparison that decides
--- it. A realm suffix on one side only fails every match while both look right.
local function reportTargetNames(sampleNames)
    if #sampleNames > 0 then
        out("  caster names seen: " .. table.concat(sampleNames, ", "))
    else
        out("  caster names seen: none readable")
    end

    local roster = NS.Roster and NS.Roster.GetGroup and NS.Roster.GetGroup()
    if roster then
        local names = {}
        for i = 1, math.min(#roster, 6) do names[#names + 1] = tostring(roster[i].name) end
        out("  roster names:      " .. table.concat(names, ", "))
        out("  ^ these two lists must match EXACTLY for a target row to appear.")
    end
end

--- Walk the enemy column the way modules/Targets.lua does, and say where it dies.
---
--- The section has five places it can silently produce nothing, and they are
--- indistinguishable from "no Targets header": no enemy column, enemies dropped
--- for want of a GUID, a source detail that will not resolve, spells with no
--- `combatSpellDetails`, or a `unitName` that never matches the row's name. This
--- prints a count at each step, so the first zero is the answer.
---
--- Rule R1 holds: every read goes through modules/Provider.lua. No amount is
--- inspected — spells are COUNTED and names are described, never rendered.
local function reportTargets()
    out("|cff00ff00-- targets cross-reference --|r")

    local P = NS.Provider
    if not (P and P.GetColumn and P.GetSourceDetail) then
        out("  provider unavailable")
        return
    end

    local walk = targetsColumn(P)
    if not walk then return end
    for i = 1, math.min(#walk.column.sources, 8) do
        probeEnemy(P, walk, i, walk.column.sources[i])
    end

    out(string.format("  enemies with a detail: %d · with spells: %d · spells carrying combatSpellDetails: %d",
        walk.withDetail, walk.withSpells, walk.withDetails))
    reportTargetsVerdict(walk)
    reportTargetNames(walk.names)
end

-- ---------------------------------------------------------------------------
-- The section list, handed to the library
-- ---------------------------------------------------------------------------

--- The addon-state sections, in core/Diagnostics_Runtime.lua (DX-MM): they open
--- the report, after the library's identity header, in debug-logging-§14's order:
--- state flags, the settings that differ, then the domain state. They write to the
--- library's writer directly, so they are not `hosted`; each is resolved through
--- the shared table when it RUNS, because the sibling loads after this file.
local RUNTIME = {
    { "state",             "state" },
    { "settings",          "settings" },
    { "window settings",   "windowSettings" },
    { "windows",           "windows" },
    { "sessions",          "sessions" },
    { "aggregator",        "aggregator" },
    { "roster and caches", "rosterAndCaches" },
    { "sim",               "sim" },
}

--- Every client-probe section of the full report, in the order it prints, after
--- the runtime sections above. The rejected events close the report, where
--- debug-logging-§14's content contract puts them (STD-10 (e)).
---
--- The recap section is reached through the shared table because it lives in
--- core/Diagnostics_DeathRecap.lua, which loads after this file; it is resolved
--- when the section RUNS, so a sibling that failed to load costs its one
--- `section death recap failed` line and nothing else.
local SECTIONS = {
    { "atlases",          reportAtlases },
    { "number formatting", reportFormatter },
    { "visibility",       reportVisibility },
    { "header",           reportHeader },
    { "name column",      reportNameColumn },
    { "cells",            reportCells },
    { "tooltip font",     reportTooltipFont },
    { "tooltip width",    reportTooltipWidth },
    { "targets",          reportTargets },
    { "provider order",   reportProviderOrder },
    { "death recap",      function() return Diagnostics.reportDeathRecap() end },
    { "events",           reportEvents },
}

--- One section, run against the library's writer.
---
--- The sections print through `out` above, which the three topic probes share,
--- so rather than rewrite every line of them this points `emit` at the writer's
--- `add` for the length of the section. Each line is already built and already
--- passed through `shown` / `probe`, so it goes in as one `%s` argument; the
--- writer stringifies it again, strips the color escapes the sections still use,
--- and drops it past the cap.
---
--- THE SINK IS PUT BACK EVEN WHEN THE SECTION RAISES, and the raise is passed on.
--- The library's pcall around each section is what turns it into the one
--- `section <name> failed: <err>` line (debug-logging-§14); swallowing it here
--- would print nothing, and leaving `emit` on a finished writer would send the
--- next topic probe's lines into a report that has already been written.
---
--- @param fn function  a section printing through `out`
--- @return function    fn(w), the shape the library calls
local function hosted(fn)
    return function(w)
        local previous = emit
        emit = function(line) w:add("Diag", "%s", line) end
        local ok, err = pcall(fn)
        emit = previous
        if not ok then error(err, 0) end
    end
end

--- The full report's sections, as LibKa0s-DebugLog-1.0's descriptor field
--- `diagnostics` wants them: `{ { name, fn(w) }, ... }`.
---
--- Built per call, like the list it replaced, so nothing is held between reports.
--- `/mm diagnostics` and `/mm debug diagnostics` both reach it through
--- `NS.DebugLog:RunDiagnostics()`; nothing in this file runs a report.
---
--- @return table
function Diagnostics.Sections()
    local list = {}
    for _, section in ipairs(RUNTIME) do
        local key = section[2]
        list[#list + 1] = { section[1], function(w) return Diagnostics.Runtime[key](w) end }
    end
    for _, section in ipairs(SECTIONS) do
        list[#list + 1] = { section[1], hosted(section[2]) }
    end
    -- The open timer's counts (DebugLogTiming 1, performance-§13): each timed open and transition
    -- this session, its count, first, last and largest ms. The library's section, printed as is.
    local D = NS.DebugLog
    if D and type(D.TimingSection) == "function" then list[#list + 1] = { "timing", D.TimingSection } end
    return list
end
