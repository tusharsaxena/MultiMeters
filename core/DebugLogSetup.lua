local addonName, NS = ...

-- core/DebugLogSetup.lua — wires the addon into LibKa0s-DebugLog-1.0.
--
-- The console window, the copy window, the two formatters, the 3000-line buffer,
-- the scrollbar sync, the line counter and the enable seam live in
-- libs/LibKa0s/DebugLog.lua and are shared across every Ka0s addon. This file
-- supplies only the part that is ours: the frame-name prefix, the title, the
-- monospace font, where the debug flag actually lives, and what the [Init]
-- session summary says.
--
-- (The library's line format and its hex codes are deliberately not quoted
-- anywhere in this file — the degradation suite greps for them to prove the stub
-- below carries no copy, and a comment restating them would satisfy that grep.)
--
-- WHY THIS ADDON NEEDS THE CONSOLE MORE THAN MOST. Every number it renders is a
-- secret value for the whole of a pull, so the interesting bugs are the ones you
-- cannot inspect: a cell that shows nothing, a row that sorted wrong, a column
-- that read nil. The debug pass is how they get diagnosed, and NS.Debug's
-- deferred format is what makes that affordable — the format string and its
-- arguments are only assembled when the flag is on, and every argument goes
-- through safeToString on the way, so a secret reaching a log line renders as the
-- sentinel instead of raising inside the sink.
--
-- TOC POSITION. In core/ rather than modules/, and after core/CoreSetup.lua,
-- which pins three things:
--   * core/Constants.lua has run, so NS.Constants.FONT_MONO resolves;
--   * core/State.lua has run, so NS.State.debug — the flag — exists;
--   * core/CoreSetup.lua has run, so NS.Print and NS.SafeToString exist.
-- Everything that calls NS.Debug loads after it.

-- The monospace font ships to LibSharedMedia at load (debug-logging-§2), but the
-- registration is NOT repeated here: core/MediaSetup.lua owns it, through
-- LibKa0s-Media-1.0's RegisterLSM, and it loads first. A second Register call
-- from this file added the same path under a hardcoded "JetBrains Mono" — a
-- second LSM key for one face, so the font dropdown listed it twice and a profile
-- could store a name the library does not ship. The console takes
-- NS.Constants.FONT_MONO (the PATH) directly below either way, so it needs no
-- registration of its own.

-- ABOVE THE LIBRARY FORK ON PURPOSE. The stub branch below `return`s, so
-- anything defined after it does not exist on an install without LibKa0s — and
-- NS.DebugSteady is called from the render path behind `if State.debug`, so the
-- absence would surface only for a player who turned logging on with the library
-- missing. That is precisely the "crash moved to a rarer code path" the stub's
-- own comment warns about. It needs no library: it holds its own state and
-- forwards to NS.Debug, which both branches publish.
-- ---------------------------------------------------------------------------
-- The steady-state sink — one line per CHANGE, not one line per pass
-- ---------------------------------------------------------------------------
--
-- debug-logging-§9 collapses a repeating path from one line per ITEM to one line
-- per PASS. That is the right rule and this addon obeys it. It leaves the other
-- axis open: a pass that runs on a TIMER and reports the same thing every time.
--
-- Measured on this addon. `throttle = 0.25` is four passes a second, each
-- emitting an `[Aggregator]` line and a `[Render]` line, plus a second
-- `[Aggregator]` line while restricted — twelve lines a second, into a buffer
-- then capped at 500 (debug-logging-§1; 1500 from LibKa0s v1.15.0, and 3000 from
-- v1.60.0, the figure §9 now quotes). THE CONSOLE HELD FORTY SECONDS. A live
-- capture showed `identity rows=2 keys=3 collisions=0 filled=3/10` byte-identical
-- for forty-one seconds: ~160 passes, ~480 lines, one string. That steady state
-- evicts the history behind it, the harm §9 names ("it EVICTS it") arriving by a
-- route §9 does not cover.
--
-- So the pass is coalesced one step further, and the shape is chosen so that
-- nothing a reader wants is ever the thing that goes missing:
--
--   * A CHANGE IS NEVER DELAYED AND NEVER DROPPED. It emits on the pass it
--     happens. Throttling on a clock would suppress changes, and a change is the
--     only content these lines carry — a log that drops one to save nine
--     identical ones has thrown away the signal to save the noise.
--   * A RUN IS REPORTED ON THE LINE IT DESCRIBES. When a run of identical passes
--     ends, the run is emitted as `… (x160)` BEFORE the line that broke it, so
--     the count belongs to the state it counts rather than to the next one.
--   * AN UNCHANGED RUN IS SILENT, WITH NO HEARTBEAT (debug-logging-§9, "Quiet
--     steady state", v2.70.0). This sink used to re-emit an unchanged run every
--     ten seconds as `… (x41)`, so a frozen loop and an idle one would read
--     differently. Through a whole dungeon key that was a folded
--     `[Aggregator]`/`[Render]` pair every ten seconds with nothing changing,
--     which is the steady stream §9 now forbids: the console's own `(xN)`
--     folding does not stop it, and it still evicts the lines that matter.
--     Liveness is answered where it is asked instead: `/mm diagnostics`'s
--     `aggregator` section prints each window's last pass with its `age=`, and a
--     frozen loop is a large age (core/Diagnostics_Runtime.lua).
--
-- This is the rule debug-logging-§9 states, so it is no longer a deviation: the
-- register row it used to be retired when §9 gained the quiet-steady-state rule.

--- Per FORMAT STRING, per key: the last arguments emitted and how the run stands.
---
--- KEYED ON THE FORMAT, NOT THE TAG, and the first version got this wrong in a
--- way that looked like tuning rather than a bug. `modules/Aggregator.lua` has
--- TWO call sites under the tag `Aggregator` — the pass summary and the identity
--- line — and on one window they share a key. Sharing one slot, they alternated
--- through it: every call found the other's format sitting there, called itself a
--- change, and emitted. `[Render]` deduped perfectly while `[Aggregator]` never
--- deduped once, which reads as "the throttle is too generous" and is really
--- "the cache cannot tell two call sites apart".
---
--- A format string is a literal, so it identifies the call site for free and the
--- outer table holds one entry per site. `key` then separates emitters that share
--- a site — two windows both rendering. Both axes are needed and neither is
--- sufficient: the tag is not, which is what this comment is for.
local steady = {}

--- Whether every argument may be held and compared.
---
--- A SECRET IS NEVER STORED AND NEVER REPLAYED. Holding one is legal (rule R1
--- permits store and pass), and comparing one is legal too — `==` against a
--- secret answers false rather than raising. The problem is the third thing this
--- function does: a suppressed run is RE-EMITTED later, and re-emitting a handle
--- captured ten seconds ago prints a stale figure with a current timestamp on it.
--- That is the one failure mode a debug line must not have. So an argument that
--- is not concat-safe forces the line out immediately and keeps it out of the
--- store.
local function holdable(n, ...)
    for i = 1, n do
        local v = select(i, ...)
        if v ~= nil and not NS.IsConcatSafe(v) then return false end
    end
    return true
end

--- Whether `...` differs from the run recorded in `slot`.
---
--- Compared as ARGUMENTS rather than as a formatted string, so a suppressed pass
--- builds nothing it then throws away — which is the whole point of §4's
--- deferred format, applied to the comparison as well as to the emission.
local function changed(slot, n, fmt, ...)
    if slot.fmt ~= fmt or slot.n ~= n then return true end
    for i = 1, n do
        if slot[i] ~= select(i, ...) then return true end
    end
    return false
end

local function remember(slot, n, fmt, ...)
    slot.fmt, slot.n = fmt, n
    for i = 1, n do slot[i] = select(i, ...) end
end

--- One shared buffer for building the `(xN)` argument list.
---
--- IT HAS TO BE A TABLE, and this is the seam where getting it wrong is silent.
--- `NS.Debug(tag, fmt, ..., count)` and `NS.Debug(tag, fmt, unpack(slot), count)`
--- both TRUNCATE the expansion to its first value — Lua adjusts a vararg or a
--- multi-return to one result anywhere but the last argument position. The line
--- would still print, with every field after the first replaced by the count, and
--- nothing would raise. So the count is appended to a real list and the whole
--- list is expanded last.
---
--- Reused rather than allocated per emission: this runs on the refresh path.
local scratch = {}

--- Re-emit the run recorded in `slot`, carrying how many passes it stood for.
local function emitRun(tag, slot, passes)
    local n = slot.n
    for i = 1, n do scratch[i] = slot[i] end
    scratch[n + 1] = passes
    NS.Debug(tag, slot.fmt .. " (x%d)", unpack(scratch, 1, n + 1))
end

--- One debug line per CHANGE of a timer-driven pass, and nothing while it holds.
---
--- `key` separates emitters that share a CALL SITE — two windows both logging the
--- same `Render` line would otherwise alternate and defeat each other's
--- comparison. The call site itself is identified by `fmt`; see the cache above
--- for why the tag cannot do that job.
---
--- Callers stay gated exactly as they were: this is not a replacement for the
--- `if State.debug` check at the call site, because the arguments are evaluated
--- to get here.
---
--- @param key any        stable identity of the emitter (a window id)
--- @param tag string     the log tag, as NS.Debug takes it
--- @param fmt string     the format string, a literal at the call site
local function DebugSteady(key, tag, fmt, ...)
    -- A nil key would raise as a table index; an emitter with no id shares one.
    if key == nil then key = "?" end
    local byKey = steady[fmt]
    if byKey == nil then byKey = {} steady[fmt] = byKey end
    local slot = byKey[key]
    if slot == nil then slot = { n = -1 } byKey[key] = slot end

    local n = select("#", ...)

    if not holdable(n, ...) then
        slot.n, slot.fmt, slot.repeats = -1, nil, 0
        NS.Debug(tag, fmt, ...)
        return
    end

    if changed(slot, n, fmt, ...) then
        -- The run that just ended gets its count, on its own line, before the
        -- line that ended it.
        if (slot.repeats or 0) > 0 and slot.fmt then
            emitRun(tag, slot, slot.repeats + 1)
        end
        remember(slot, n, fmt, ...)
        slot.tag, slot.repeats = tag, 0
        NS.Debug(tag, fmt, ...)
        return
    end

    -- Unchanged: count it and say nothing. The count comes out on the run's own
    -- line when the run ends, above.
    slot.repeats = (slot.repeats or 0) + 1
end

NS.DebugSteady = DebugSteady

--- Forget every run, so the next pass of each speaks again.
---
--- Wired to both edges a reader means "start again" by: turning logging on
--- (`setEnabled` below) and the console's Clear (`onClear` below, LibKa0s-
--- DebugLog minor 18). Before that hook a cleared console stayed silent until
--- the next change, which read as "nothing is happening".
---
--- WHY THIS SINK IS KEPT RATHER THAN SWAPPED FOR THE CONSOLE'S `DebugChanged`
--- (debug-logging-§9's SHOULD, which names this route for a host that keeps
--- its own gate). `DebugChanged` suppresses a repeat; this sink also COUNTS the
--- run and writes it as `… (xN)` on the state's own line when the run ends, which
--- tests/test_debuglogsetup.lua's DebugSteady cases pin. The library's gate has
--- no count, so moving to it would drop that line from every timer-driven pass.
function NS.DebugSteadyReset()
    for fmt in pairs(steady) do steady[fmt] = nil end
end

--- End one emitter's runs: report any it was holding, then forget them.
---
--- For an emitter whose "same again" becomes news once it has gone away and come
--- back. A tooltip is the case: resting on one cell rebuilds it with the same
--- figures (a steady state, held), but leaving and hovering that cell again is a
--- new hover, and a reader asking "did the tooltip fire?" expects a line for it.
--- modules/Row.lua calls this on leave with the hovered frame as `key`, so each
--- hover speaks once, and the count of a held run lands on its own line as it
--- ends, as it does when a run is broken by a change.
---
--- @param key any  the key the emitter passed to NS.DebugSteady
function NS.DebugSteadyForget(key)
    if key == nil then key = "?" end
    for _, byKey in pairs(steady) do
        local slot = byKey[key]
        if slot then
            if (slot.repeats or 0) > 0 and slot.fmt and slot.tag then
                emitRun(slot.tag, slot, slot.repeats + 1)
            end
            byKey[key] = nil
        end
    end
end

--- An open timer for one window open or transition (`kind` "open" or "transition"), out of the
--- console: `local t = NS.OpenTimer("Insights", "open")`, `t:Mark(part)`, `t:Done()`, which writes
--- the [TIMING] line (DebugLogTiming 1). Resolved at call time, so the degraded stub's no-op timer
--- answers on a load without the library.
function NS.OpenTimer(label, kind)
    return NS.DebugLog:OpenTimer(label, kind)
end

local lib = LibStub and LibStub("LibKa0s-DebugLog-1.0", true)

if not lib then
    -- A missing vendored lib must degrade, not error at load. The stub covers
    -- EVERY member the addon calls — settings/Slash.lua's `/mm debug` verbs, the
    -- General page's console checkbox, core/PerfSetup.lua's `Add` sink, and the
    -- buffer introspection the suites drive — because a stub that omits one is
    -- not a fallback, it is a crash moved to a rarer code path.
    --
    -- The flag itself still works: NS.State.debug is ours, and a user who types
    -- `/mm debug on` must not be told nothing happened. What is lost is the
    -- WINDOW, and the stub says so once, honestly.
    --
    -- WHAT IS NOT HERE, AND WHY. debug-logging-§3 forbids reproducing the line
    -- format OR its color codes in a fallback, and the format is the half that
    -- matters: a log pasted from any Ka0s addon parses the same way by eye
    -- BECAUSE one library renders it. So the stub renders NO line — it has no
    -- console to render one into, and inventing a shape here would be a second
    -- format to keep in step with the library's. FormatPlain / FormatColored
    -- answer the member (surface parity is what debug-logging-§7 asks for) and
    -- hand back the message unchanged. The ON/OFF words in the ack below are
    -- likewise uncolored: those hexes are the library's string, not this file's
    -- to copy.
    --
    -- The cause half is core/CoreSetup.lua's shared clause (NS.LIBKA0S_MISSING);
    -- only the consequence is this seam's. Do not re-spell the cause here.
    local missing = NS.LIBKA0S_MISSING .. ", so the debug console window is unavailable."
    local announced = false
    local function sayOnce()
        if announced then return end
        announced = true
        if NS.Print then NS.Print(missing) end
    end

    local D
    D = {
        buffer          = {},
        Add             = function() end,
        -- The bare gated sink, matching the live instance's shape exactly: a
        -- plain function taking (tag, fmt, ...), so every call site reads
        -- NS.Debug("Render", "%s", x) on both paths.
        Debug           = function() end,
        Clear           = function() end,
        Show            = function() sayOnce() end,
        Hide            = function() end,
        Toggle          = function() sayOnce() end,
        IsShown         = function() return false end,
        IsEnabled       = function() return NS.State and NS.State.debug or false end,
        RefreshHeader   = function() end,
        ShowCopy        = function() sayOnce() end,
        CopyText        = function() return "" end,
        UpdateScrollBar = function() end,
        UpdateStatus    = function() end,
        BufferSize      = function() return 0 end,
        LastLine        = function() return nil end,
        FindLine        = function() return nil end,
        Text            = function(key) return key end,
        MakeCloseButton = function() return nil end,
        -- The message, verbatim. NOT the library's line — see the note above.
        FormatPlain     = function(_ts, _tag, msg) return tostring(msg) end,
        SetEnabled      = function(_, on)
            on = not not on
            if NS.State then NS.State.debug = on end
            -- The ACK is required (debug-logging-§7): a user who types
            -- `/mm debug on` has to be told it took.
            if NS.Print then NS.Print("debug logging " .. (on and "ON" or "OFF")) end
            if on then sayOnce() end
        end,
        ConsoleCheckbox = function()
            return {
                label   = "Debug console",
                tooltip = missing,
                get     = function() return false end,
                set     = function() sayOnce() end,
            }
        end,
        -- The diagnostics report (LibKa0s-DebugLog 14.1, DebugLogDiagnostics.lua).
        -- With no library there is no report to build, so the stub says so in the
        -- collection's one placeholder line (debug-logging-§14), writes nothing and
        -- answers 0 lines. BuildDiagnostics answers the empty report, DebugVerb
        -- answers "not mine" so the host keeps its own `debug` fallback.
        RunDiagnostics  = function()
            if NS.Print then
                NS.Print(NS.L["%s is unavailable: the LibKa0s library did not load."]
                    :format("/mm diagnostics"))
            end
            return 0
        end,
        BuildDiagnostics = function()
            return { lines = {}, dropped = 0, capped = false, capsHit = false }
        end,
        DebugVerb       = function() return false end,
        -- The report seam and its serializer (LibKa0s-DebugLog 23,
        -- DebugLogDiagnostics.lua minor 11), both methods. With no console the
        -- report the player asked for streams to chat, with no pointer line, and
        -- a serialize answers one line: the library-absent arm the API document
        -- prescribes (docs/api/DebugLog/version-23.11.1.5-docs.md).
        Report          = function(_, _, _, fn)
            local n = 0
            if type(fn) == "function" then
                fn(function(line)
                    n = n + 1
                    if NS.Print then NS.Print(NS.SafeToString(line)) end
                end)
            end
            return n
        end,
        Serialize       = function(_, v)
            return { NS.SafeToString(type(v) == "table" and "<table>" or v) }
        end,
        -- The change gates and the at-enable queue (LibKa0s-DebugLog 18,
        -- DebugLogGates.lua). With no console nothing is written, so each answers
        -- false ("did not write"), exactly as the live members do with logging off.
        DebugOnce       = function() return false end,
        DebugChanged    = function() return false end,
        DebugForget     = function() end,
        DebugAtEnable   = function() return false end,
        -- The stepped report's stop (LibKa0s-DebugLog 26). With no console the report
        -- went to chat in one go, so nothing is ever pending: 0 lines dropped.
        CancelReport    = function() return 0 end,
        -- The open timer and long-frame watch (DebugLogTiming 1). With no console there
        -- is no TIMING line and no count to keep: a timer whose Mark and Done do
        -- nothing (Done answers nil, the no-clock answer), no notes, no timings.
        OpenTimer       = function()
            return { Mark = function() end, Done = function() return nil end }
        end,
        TimingNote      = function() end,
        Timings         = function() return {} end,
        TimingSection   = function() end,
        WatchLongFrames = function() end,
    }
    D.FormatColored = D.FormatPlain
    NS.DebugLog = D
    NS.Debug = D.Debug
    NS.DebugAtEnable = D.DebugAtEnable
    NS.DebugOnce = D.DebugOnce
    NS.DebugChanged = D.DebugChanged
    return
end

NS.DebugLog = lib:New({
    -- Seeds MultiMetersDebugWindow / MultiMetersDebugCopyWindow /
    -- MultiMetersDebugCopyScroll. Two hosts sharing a name would clobber each
    -- other's globals and each other's Esc handler.
    name  = addonName,
    -- THE FOLDER NAME, which is a different question from the one above even though
    -- this addon answers both with the same string. `name` seeds frame globals;
    -- `addonName` is what the library builds a texture path from, so its own close,
    -- copy and clear controls can draw this collection's art instead of a
    -- multiplication sign and two words. A vendored library cannot work that out for
    -- itself -- there is no one path to it -- and a host where the two strings
    -- diverge would hand it a path into nowhere, which draws nothing and raises
    -- nothing. Passed explicitly for that reason rather than left to the library to
    -- infer from `name`.
    addonName = addonName,
    -- The library appends its own " — Debug", giving "Multi Meters — Debug": a title bar
    -- reads the bare name (WT-MM, owner ruling 2026-12-18).
    title = NS.Constants.BRAND_SHORT,
    -- The brand both diagnostics markers carry (debug-logging-§14), with Ka0s, so the
    -- markers do not depend on the window title.
    brandName = NS.Constants.BRAND,
    -- The report's sections, from core/Diagnostics.lua. Asked for each time a report
    -- runs, never here: that file loads after this one, and a list captured now would
    -- be empty. A missing module answers no sections, so the report still carries the
    -- markers and the library's identity header.
    diagnostics = function()
        local Diag = NS.Diagnostics
        return Diag and Diag.Sections and Diag.Sections() or {}
    end,
    font  = NS.Constants and NS.Constants.FONT_MONO,
    slash = "/mm",
    -- performance-§13: a D:Report past REPORT_SYNC_LINES (100) writes its first lines in the verb's
    -- frame and the rest a step a frame (DebugLog minor 26). /mm diagnostics (about 225 lines) is NOT
    -- stepped: the library's RunDiagnostics writes its whole report at once (docs/performance.md,
    -- Recorded, not done). core/LifecycleSetup.lua's stand-down calls D:CancelReport().
    stepReports = true,
    -- fontSize omitted: 10 is the library's default and is this addon's value.

    -- The flag stays ours. NS.State.debug is session-only — never in
    -- SavedVariables, because a console left on across a login is a console
    -- nobody asked for — and it is read by the settings panel and by `/mm debug`,
    -- so a second copy inside the library would be a second truth.
    isEnabled  = function() return NS.State and NS.State.debug or false end,
    -- Toggling the flag also forgets every steady-state run. Without it, logging
    -- turned off and on again resumes mid-comparison: the first pass after the
    -- toggle matches a run the reader never saw and is suppressed, so the console
    -- opens on silence until something changes — which reads exactly like the
    -- addon doing nothing.
    setEnabled = function(on)
        if NS.State then NS.State.debug = on end
        if NS.DebugSteadyReset then NS.DebugSteadyReset() end
    end,
    -- The console's Clear re-arms the steady-state sink too (DebugLog minor 18),
    -- so the first pass after a Clear speaks again instead of matching a run the
    -- reader just wiped. The console re-arms its own gates itself.
    onClear = function()
        if NS.DebugSteadyReset then NS.DebugSteadyReset() end
    end,

    -- Both resolved at CALL time rather than captured. core/CoreSetup.lua has
    -- already run, so a captured reference would in fact be correct here — but
    -- the forwarder costs nothing and is what keeps this file's correctness from
    -- depending on a TOC line staying where it is (anti-patterns #36).
    print        = function(line) if NS.Print then NS.Print(line) end end,
    safeToString = function(v) return NS.SafeToString(v) end,

    -- The [Init] line the console brackets a session with. The library owns WHEN
    -- it is emitted — on enable, because the flag is off at login and a load-time
    -- summary would always be gated off — and only we can know what it says.
    --
    -- The window count is the addon's record count (debug-logging-§8, Lifecycle),
    -- and LibSharedMedia is its one dependency that can be absent while the
    -- console itself loads (debug-logging-§8, Diagnosis: dependencies, once, at
    -- enable) -- without it every font and texture falls back to the client's.
    initSummary = function()
        local ver     = NS.version or "?"
        local schema  = NS.db and NS.db.global and NS.db.global.schemaVersion or "?"
        local profile = NS.db and NS.db.GetCurrentProfile and NS.db:GetCurrentProfile() or "?"
        local D       = NS.Database
        local windows = D and D.GetWindows and #D.GetWindows() or "?"
        local lsm     = LibStub and LibStub("LibSharedMedia-3.0", true) and "yes" or "missing"
        return ("MultiMeters v%s, schema v%s, profile '%s', windows %s, LibSharedMedia %s"):format(
            NS.SafeToString(ver), NS.SafeToString(schema), NS.SafeToString(profile),
            NS.SafeToString(windows), lsm)
    end,

    -- The General page's "Debug console" checkbox mirrors the window's
    -- visibility, so a console closed with Esc or opened from `/mm debug` has to
    -- move the checkbox on a settings panel that is already open.
    onVisibilityChanged = function()
        local H = NS.Helpers
        if H and H.RefreshAllPanels then H.RefreshAllPanels() end
    end,
})

-- The addon-wide gated sink (debug-logging-§4), published under the name every
-- call site uses. Bound BARE rather than wrapped: it is a plain function
-- precisely so `NS.Debug("Aggregate", "rows=%d", n)` keeps working with no self
-- and no allocation when the flag is off.
NS.Debug = NS.DebugLog.Debug

-- The console's at-enable queue (DebugLog minor 18, DebugLogGates.lua): a STATE
-- line written while logging is off -- the flag is off at login, so anything
-- written from OnEnable -- is held and written when logging is turned on
-- (debug-logging-§8, dependencies once at enable). Bound bare, as NS.Debug is.
-- Falls back to the gated sink on a console built without the gates file.
NS.DebugAtEnable = NS.DebugLog.DebugAtEnable or NS.Debug

-- The console's two change gates (the same file), bound bare: once per key, and once per change of
-- the whole line under a key. NS.DebugSteady above stays the gate of the timer-driven passes, whose
-- runs are counted; these serve a line that is not a pass, or that has two shapes under one key.
NS.DebugOnce = NS.DebugLog.DebugOnce
NS.DebugChanged = NS.DebugLog.DebugChanged

-- The open timer (DebugLogTiming 1, performance-§13 *Measured in game*): each window's open and each
-- heavy transition is bracketed, and `/mm debug` prints one [TIMING] line per bracket. The counts are
-- kept with logging off too, and `/mm diagnostics` lists them (core/Diagnostics.lua, `timing`). The
-- long-frame watch costs nothing while logging is off (the library sets its OnUpdate only with it on).
if NS.DebugLog.WatchLongFrames then NS.DebugLog:WatchLongFrames(true) end
