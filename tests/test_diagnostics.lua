-- tests/test_diagnostics.lua — core/Diagnostics.lua, the sections of the
-- `/mm diagnostics` report (debug-logging-§14).
--
-- The report exists because three display bugs in a row were caused by assuming
-- something about the running client and never checking it. So the property that
-- matters most here is that the report itself cannot become another one: it must
-- run to completion on a hostile client, print rather than raise, and never be
-- the reason a player cannot describe what they are seeing.
--
-- What lives here is the frame, the entry point and the short probes — the same
-- cut core/Diagnostics.lua was peeled along, and for the same reason. A probe
-- written for one issue is meant to be DELETED WITH THAT ISSUE, which only works
-- if its cases go out with it, so each long-lived probe's cases sit beside its
-- module in a sibling suite: test_diagnostics_deathrecap.lua (issue #1),
-- test_diagnostics_identity.lua (issue #22) and test_diagnostics_feign.lua
-- (issue #25).

local T = _G.MULTIMETERS_TEST

local test        = T.test
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse

--- Run the report and hand back everything it wrote, as one string.
---
--- The report is the LibKa0s helper's (`RunDiagnostics`, debug-logging-§14): it
--- writes every line into the debug console buffer, after whatever is already
--- there, and prints ONE chat line naming the count. The content cases below read
--- the buffer; the routing is left to the cases that actually test it.
local function report(inst)
    local D      = inst.NS.DebugLog
    local buffer = D.buffer
    local bufN   = #buffer

    D:RunDiagnostics()
    -- A report past REPORT_SYNC_LINES fills a step a frame on this opted-in console
    -- (stepReports, DebugLogDiagnostics 19): drain it before reading the buffer.
    if D.__flushReport then D.__flushReport() end

    local lines = {}
    for i = bufN + 1, #buffer do lines[#lines + 1] = buffer[i] end
    return table.concat(lines, "\n"), lines
end

local BRAND = "Ka0s Multi Meters"

--- The report alone: `lines` from its begin marker on. With logging on, a gated
--- trace the report's own reads cause (the provider's `meter available` line)
--- can land ahead of the marker, and so, on a run that turns logging on, do the
--- `[Debug] logging enabled` line and the [Init] summary (debug-logging-§14).
local function fromBegin(lines)
    local out, seen = {}, false
    for _, line in ipairs(lines) do
        if not seen and line:find("diagnostics begin", 1, true) then seen = true end
        if seen then out[#out + 1] = line end
    end
    return out
end

test("Diagnostics: the sections are handed to the LibKa0s helper, not run by hand", function()
    -- debug-logging-§14 (STD-16): the host writes SECTIONS only. The line buffer,
    -- the per-section pcall, the markers and the cap are the library's, so this
    -- file publishes a section list and nothing that runs it.
    -- red under: a host-written Report() that loops, pcalls and prints itself.
    local inst = T.load{ enable = true }
    local Diag = inst.NS.Diagnostics
    assertEqual(type(Diag.Sections), "function", "the section list is published")
    assertEqual(Diag.Report, nil, "the hand-rolled entry point is retired")
    local list = Diag.Sections()
    assertTrue(#list >= 12, "every existing section is on the list: " .. #list)
    for _, entry in ipairs(list) do
        assertEqual(type(entry[1]), "string", "each section is named")
        assertEqual(type(entry[2]), "function", "each section is a function of the writer")
    end
end)

test("Diagnostics: the report carries both markers with the addon's brand", function()
    -- STD-08: the first line is the begin marker and the last the end marker with
    -- the line count, both naming `Ka0s Multi Meters`.
    -- red under: a descriptor with no `brandName`, which falls back to the title.
    local inst = T.load{ enable = true }
    assertFalse(inst.NS.DebugLog:IsEnabled(), "logging starts off")
    local _, added = report(inst)
    -- The run turns logging on for the session first (debug-logging-§14,
    -- DebugLogDiagnostics 2), so the `[Debug] logging enabled` line and the
    -- [Init] summary land ahead of the report.
    -- red under: a run that leaves the flag off, so no enable line precedes it.
    local first
    for i, line in ipairs(added) do
        if line:find("diagnostics begin", 1, true) then first = i break end
    end
    assertTrue(first ~= nil and first > 1, "the report is preceded by the enable lines")
    local enabled = false
    for i = 1, first - 1 do
        if added[i]:find("[Debug] logging enabled", 1, true) then enabled = true end
    end
    assertTrue(enabled, "the `logging enabled` line precedes the begin marker")
    assertTrue(inst.NS.DebugLog:IsEnabled(), "the report turns logging on for the session")
    local lines = fromBegin(added)
    assertTrue(lines[1]:find("[Diag] ==== " .. BRAND .. " diagnostics begin ====", 1, true) ~= nil,
        "the first line is the begin marker: " .. tostring(lines[1]))
    local last = lines[#lines]
    assertTrue(last:find("[Diag] ==== " .. BRAND .. " diagnostics end: " .. #lines
        .. " line(s) ====", 1, true) ~= nil, "the last line is the end marker: " .. tostring(last))
end)

test("Diagnostics: the report is plain text, with no color escapes left in it", function()
    -- STD-11: the sections still color their headings and verdicts, and the
    -- helper strips every escape so the Copy text pastes clean.
    -- red under: sections written straight to the console, around the helper.
    local inst = T.load{ enable = true }
    local _, lines = report(inst)
    for _, line in ipairs(lines) do
        assertTrue(line:find("|c%x%x%x%x%x%x%x%x") == nil and line:find("|r", 1, true) == nil,
            "a color escape survived: " .. line)
    end
end)

test("Diagnostics: the report prints exactly one chat line, with its count", function()
    -- STD-09: the lines go to the console, and chat gets one tagged line with the
    -- count. Chat interleaves everything with combat spam, so the report itself
    -- never lands there.
    -- Logging is turned on first, so the run adds the report's own line alone: a
    -- run with logging off also prints the seam's `debug logging ON` line.
    local inst = T.load{ enable = true }
    inst.NS.DebugLog:SetEnabled(true)
    local chatN = #inst.mocks.__chat
    local _, added = report(inst)
    local lines = fromBegin(added)
    assertEqual(#inst.mocks.__chat, chatN + 1, "the report spammed chat, or said nothing")
    local said = inst.mocks.__chat[#inst.mocks.__chat]
    -- LibKa0s v1.138.0 (DebugLogDiagnostics 19): a report this long steps on the opted-in
    -- console, so its one chat line is DIAG_QUEUED, the lines written now and the lines to
    -- come, which add up to the whole report (DIAG_WRITTEN, naming Copy, is a short report's).
    local now, later = said:match("(%d+) lines written, (%d+) to come")
    assertTrue(now ~= nil, "the line is the queued count: " .. said)
    assertEqual(tonumber(now) + tonumber(later), #lines, "the two counts add up to the report: " .. said)
end)

test("Diagnostics: with LibKa0s absent both forms print the placeholder and nothing else", function()
    -- STD-14: the DebugLog stub has no console to write into, so the report is the
    -- collection's one placeholder line, naming `/mm diagnostics`, from either form.
    -- red under: a form that bypasses the stub's RunDiagnostics.
    local inst = T.load{ libFiles = {} }
    for _, form in ipairs({ "diagnostics", "debug diagnostics" }) do
        local n = #inst.mocks.__chat
        inst.NS.Slash:OnSlash(form)
        assertEqual(#inst.mocks.__chat, n + 1, "`/mm " .. form .. "` printed one line")
        assertTrue(inst.mocks.__chat[#inst.mocks.__chat]:find(
            "/mm diagnostics is unavailable: the LibKa0s library did not load.", 1, true) ~= nil,
            "`/mm " .. form .. "` printed the placeholder")
    end
end)

test("Diagnostics: every section appears", function()
    local inst = T.load{ enable = true }
    local text = report(inst)
    for _, section in ipairs({ "atlases", "number formatting", "visibility",
                               "header", "name column", "cells" }) do
        assertTrue(text:find(section, 1, true) ~= nil, "missing section: " .. section)
    end
end)

test("Diagnostics: the rejected event names are printed, or `none`", function()
    -- events-frames-taint-§1: the record of refused names has to be reachable by
    -- the player, and this report is what a player is asked to paste.
    -- red under: a report with no events section.
    local clean = report(T.load{ enable = true })
    assertTrue(clean:find("rejected events: none", 1, true) ~= nil, "no rejected-events line")

    local inst = T.load{ enable = true, mutate = function(m)
        m.__badEvents = { UNIT_SPELLCAST_SUCCEEDED = true }
    end }
    local text = report(inst)
    assertTrue(text:find("rejected events: UNIT_SPELLCAST_SUCCEEDED", 1, true) ~= nil,
        "the refused name is not in the report")
end)

test("Diagnostics: it reports what the CLIENT has, not what the addon wants", function()
    -- The whole point. Importing the addon's own candidate list would report on
    -- our opinion instead of on the client's, and reporting on our own opinion is
    -- how the three bugs happened.
    local inst = T.load{ enable = true }
    inst.mocks.setAtlases({ ["common-icon-settings"] = true })

    local text = report(inst)
    assertTrue(text:find("common%-icon%-settings%s+yes") ~= nil,
        "an atlas the client HAS must read yes")
    assertTrue(text:find("common%-icon%-lock%s+no") ~= nil,
        "and one it lacks must read no")
end)

test("Diagnostics: a number that misses the ladder is FLAGGED, not just printed", function()
    -- A column of numbers with no expectation beside them is a column somebody
    -- has to check by eye, which is the step that keeps going wrong.
    local inst = T.load{ enable = true }
    local text = report(inst)
    assertTrue(text:find("47500", 1, true) ~= nil, "the probe values must appear")
    assertTrue(text:find("47.5K", 1, true) ~= nil, "and what each one should render as")
end)

test("Diagnostics: one broken section cannot take the report down", function()
    -- A diagnostic that dies halfway is worse than none, because it looks like
    -- the thing it was diagnosing. STD-12: a raise costs exactly ONE line,
    -- `section <name> failed: <err>`, and the next section runs.
    -- red under: a section adapter that swallows the raise, or one that leaves
    -- the sink pointed at the dead section's writer.
    local inst = T.load{ enable = true }
    inst.NS.Tooltip.WidthParts = function() error("boom", 2) end

    local text, lines = report(inst)
    local failed = 0
    for _, line in ipairs(lines) do
        if line:find("section tooltip width failed:", 1, true) then failed = failed + 1 end
    end
    assertEqual(failed, 1, "the broken section says so, on exactly one line")
    assertTrue(text:find("boom", 1, true) ~= nil, "and the line carries the error")
    assertTrue(text:find("atlases", 1, true) ~= nil, "sections before the break still ran")
    assertTrue(text:find("targets cross-reference", 1, true) ~= nil,
        "and sections after it still ran")
end)

test("Diagnostics: it never renders a meter value", function()
    -- It reports on widgets and APIs, never on numbers. A cell's stored figure is
    -- described rather than read: rendering it would be legal and INSPECTING it to
    -- describe it would not (rule R1). The simulator raises on an inspection, and
    -- every section runs under the helper's pcall, so the proof is that NO section
    -- reports a failure.
    local inst = T.load{ enable = true }
    inst.mocks.setRestricted(true)
    inst.mocks.setSecretValues(true)

    local text = report(inst)
    assertTrue(text:find(" failed: ", 1, true) == nil, "a section inspected a secret: " .. text)
end)

test("Diagnostics: one visibility line per window, from the debug pass's last answer", function()
    -- Visibility.LastResult is filled only by the debug-gated Evaluate pass
    -- (MultiMeters-R-09), and this report is its reader. With debug off the line
    -- says the pass never ran instead of guessing; with debug on it prints the
    -- answer the pass remembered.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    local windows = NS.Database.GetWindows()

    NS.State.debug = false
    local _, lines = report(inst)
    local seen = 0
    for _, line in ipairs(lines) do
        if line:find("last pass #", 1, true) then
            seen = seen + 1
            assertTrue(line:find("not evaluated (debug was off)", 1, true) ~= nil, line)
        end
    end
    assertEqual(seen, #windows, "one visibility line per window")

    NS.State.debug = true
    NS.Visibility:Evaluate()
    local _, reason = NS.Visibility.LastResult(windows[1].id)
    local text = report(inst)
    assertTrue(text:find("last pass #" .. tostring(windows[1].id) .. ": ", 1, true) ~= nil)
    assertTrue(text:find("(" .. reason .. ")", 1, true) ~= nil,
        "the line must carry the ladder's reason")
end)

test("Diagnostics: with no window it says so rather than erroring", function()
    local inst = T.load{}
    local text = report(inst)
    assertFalse(text == "", "the report must still print")
end)

-- ---------------------------------------------------------------------------
-- The header probe
-- ---------------------------------------------------------------------------

--- The report's line for one header control, or nil.
local function controlLine(lines, key)
    for _, line in ipairs(lines) do
        if line:find("  " .. key .. " ", 1, true) and line:find("rung=", 1, true) then
            return line
        end
    end
    return nil
end

local ICON_PATH = "Interface\\AddOns\\MultiMeters\\libs\\LibKa0s\\media\\icons\\"

test("Diagnostics: the header probe names the rung each control drew and what it drew", function()
    -- THE BUG THIS EXISTS FOR: a live report printed `atlas=nil glyph="nil"` for
    -- all seven controls while all seven were plainly on screen. They were on
    -- rung one, the collection's own texture art, and the probe asked only the
    -- atlas and the glyph -- the two rungs that had NOT drawn. A probe that reads
    -- the wrong rung reports a blank strip over a working one.
    -- red under: the probe reading GetAtlas and the glyph text and never mmRung.
    local inst = T.load{ enable = true }
    local _, lines = report(inst)
    local close = controlLine(lines, "close")
    assertTrue(close ~= nil, "no rung line for the close control")
    assertTrue(close:find("rung=art", 1, true) ~= nil, "rung one is ours: " .. close)
    assertTrue(close:find("texture=close", 1, true) ~= nil,
        "and the line names the file it drew: " .. close)

    -- Rung two and rung three each name their OWN drawn thing: close falls to
    -- the atlas it has, settings past the atlas it lacks to its character.
    for _, name in ipairs({ "close", "settings" }) do
        inst.mocks.setTextureLoadable(ICON_PATH .. name, false)
    end
    inst.mocks.setAtlases({ ["common-icon-redx"] = true })
    local window = inst.NS.WindowManager.All()[1]
    inst.NS.HeaderControls:Apply(window)
    _, lines = report(inst)
    close = controlLine(lines, "close")
    assertTrue(close:find("rung=atlas atlas=common-icon-redx", 1, true) ~= nil,
        "the atlas rung names its atlas: " .. close)
    local settings = controlLine(lines, "settings")
    assertTrue(settings:find("rung=ascii glyph=", 1, true) ~= nil,
        "the ASCII rung names its character: " .. settings)
end)

test("Diagnostics: the header probe prints no setting the migrations deleted", function()
    -- showSessionName, showDuration and showTotals went in migration v7 -> v8,
    -- so a report printing them prints `nil` three times for every player and
    -- reads as if the header had lost its settings. What governs the session
    -- line now is `frame.showSegmentText`.
    -- red under: the old `showSessionName=%s showDuration=%s showTotals=%s` line.
    local inst = T.load{ enable = true }
    local text = report(inst)
    for _, key in ipairs({ "showSessionName", "showDuration", "showTotals" }) do
        assertTrue(text:find(key, 1, true) == nil, "a retired key is still printed: " .. key)
    end
    assertTrue(text:find("showSegmentText=true", 1, true) ~= nil,
        "the setting that governs the session line is printed")
end)

-- ---------------------------------------------------------------------------
-- Where the report goes
-- ---------------------------------------------------------------------------

test("Diagnostics: the report lands in the debug console, not in chat", function()
    -- Forty lines a player has to hand back verbatim belong in the window that
    -- has a buffer, scrollback and a copy button. Chat interleaves them with
    -- combat spam, so a report pasted out of it arrives shuffled.
    -- red under: a section adapter that leaves `out` on NS.Print.
    local inst = T.load{ enable = true }
    local D = inst.NS.DebugLog

    local chatN, bufN = #inst.mocks.__chat, #D.buffer
    D:RunDiagnostics()
    D.__flushReport()

    assertTrue(#D.buffer > bufN + 10, "the report did not reach the console buffer")
    -- Two chat lines with logging off: the seam's `debug logging ON` (the run
    -- turns logging on for the session, debug-logging-§14), then the count line.
    assertEqual(#inst.mocks.__chat, chatN + 2, "only the enable line and the count line go to chat")
    assertTrue(inst.mocks.__chat[chatN + 1]:find("debug logging", 1, true) ~= nil,
        "the first is the seam's enable line: " .. tostring(inst.mocks.__chat[chatN + 1]))
end)

test("Diagnostics: the console is OPENED, so the report is not written out of sight", function()
    -- Writing into a closed window would be the same failure as writing into a
    -- no-op: the player sees nothing and reports that the command does nothing.
    -- red under: Add without Show.
    local inst = T.load{ enable = true }
    inst.NS.DebugLog:Hide()
    assertFalse(inst.NS.DebugLog:IsShown(), "the console was already open")

    inst.NS.DebugLog:RunDiagnostics()
    assertTrue(inst.NS.DebugLog:IsShown(), "the report never opened the console")
end)

test("Diagnostics: a font size read back as 10.000000953674 is not called a failure", function()
    -- The client stores a font size as a float and reads 10 back as
    -- 10.000000953674, so an equality test reported "SetFont did not take" for a
    -- SetFont that took perfectly. A diagnostic that confidently names the wrong
    -- cause is worse than no diagnostic — it sends the fix to the wrong place.
    -- red under: `sample.setSize ~= sample.askedSize`.
    local inst = T.load{ enable = true }
    inst.NS.Tooltip.__fontProbe = {
        index = 4, line = inst.mocks.__stubFrame("FontString"),
        askedPath = "X.ttf", askedSize = 10,               askedFlags = "OUTLINE",
        setPath   = "X.ttf", setSize   = 10.000000953674,  setFlags   = "OUTLINE",
        showPath  = "X.ttf", showSize  = 10.000000953674,  showFlags  = "OUTLINE",
    }

    local text = report(inst)
    assertFalse(text:find("SetFont did not take") ~= nil,
        "a float-precision difference was reported as a refused SetFont")
    assertTrue(text:find("stuck through layout") ~= nil,
        "the font verdict is missing entirely")
end)

test("Diagnostics: a font the layout reverted is named as such", function()
    -- The other half of the same verdict, and the one the live client hit: the
    -- SetFont takes, and the show path re-fonts the line at its own size with no
    -- flags. That needs the opposite fix to a refused SetFont, so the report has
    -- to tell them apart.
    -- red under: collapsing the two branches into one message.
    local inst = T.load{ enable = true }
    inst.NS.Tooltip.__fontProbe = {
        index = 13, line = inst.mocks.__stubFrame("FontString"),
        askedPath = "X.ttf", askedSize = 10,              askedFlags = "OUTLINE",
        setPath   = "X.ttf", setSize   = 10.000000953674, setFlags   = "OUTLINE",
        showPath  = "X.ttf", showSize  = 10.999999046326, showFlags  = "",
    }

    local text = report(inst)
    assertTrue(text:find("the layout reverted it") ~= nil,
        "a reverted font was not reported as a revert")
end)

-- ---------------------------------------------------------------------------
-- The targets cross-reference verdict
-- ---------------------------------------------------------------------------

test("Diagnostics: a walk that never reached a spell does not blame the build", function()
    -- THE BUG THIS EXISTS FOR, and it is a diagnostic telling a lie rather than
    -- a display drawing one. In a pull an enemy's GUID and its creature ID are
    -- both secret, so `GetSourceDetail` is never called, so no spell is ever
    -- seen — and the verdict read that silence as "this build does not carry the
    -- caster". The same client answered with the caster name immediately once
    -- combat ended. A report that confidently names the wrong cause sends the
    -- fix to the wrong place, which is the one thing this file must not do.
    -- red under: `if withDetails == 0 then` as the only branch.
    local inst = T.load{ enable = true }
    local mocks = inst.mocks

    -- One enemy in the column, reachable by neither identifier — which is every
    -- enemy for the whole of a pull.
    mocks.setSession(1, mocks.Enum.DamageMeterType.EnemyDamageTaken, {
        combatSources = { {
            sourceGUID       = mocks.secret("Creature-0-0000-0-0-0001"),
            guid             = mocks.secret("Creature-0-0000-0-0-0001"),
            sourceCreatureID = mocks.secret(6001),
            creatureID       = mocks.secret(6001),
            name             = mocks.secret("Cleave Training Dummy"),
            totalAmount      = 1,
            sourceDisplayType = mocks.Enum.DamageMeterSourceDisplayType.Enemy,
        } },
        maxAmount = 1, totalAmount = 1, durationSeconds = 60,
    })
    inst.NS.Database.GetWindows()[1].data.sessionType = 1
    mocks.setRestricted(true)

    local text = report(inst)
    assertTrue(text:find("enemy column: 1 sources", 1, true) ~= nil,
        "the fixture never reached the targets section")
    assertFalse(text:find("this build does not", 1, true) ~= nil,
        "the report blamed the client for a field the restriction merely hid")
    assertTrue(text:find("re%-run out of combat") ~= nil,
        "and it must say what to do instead of stopping at the accusation")
end)

test("Diagnostics: the number probes expect what the SHIPPING ladder renders", function()
    -- These wants were written against a three-significant-figure ladder that
    -- modules/Format.lua has since retired on purpose, and they outlived it — so
    -- a live report flagged three correct figures as wrong. A column of
    -- expectations nobody maintains is worse than no column, because it trains
    -- the reader to ignore the marks that matter.
    -- red under: want = "4.75K" / "475.0K" / "1.41M".
    local inst = T.load{ enable = true }
    local text = report(inst)

    local section = text:match("%-%- number formatting %-%-(.-)\n[^\n]*%-%- visibility")
    assertTrue(section ~= nil, "the number formatting section is missing")
    assertFalse(section:find("<%-%- expected") ~= nil,
        "the shipping ladder's own output is flagged as unexpected:\n" .. section)
end)


--- An enemy column holding one source with the given display type.
local function enemyColumn(inst, displayType, class)
    local mocks = inst.mocks
    mocks.setSession(1, mocks.Enum.DamageMeterType.EnemyDamageTaken, {
        combatSources = { {
            sourceGUID        = "Creature-0-0000-0-0-0001",
            guid              = "Creature-0-0000-0-0-0001",
            sourceCreatureID  = 6001,
            creatureID        = 6001,
            name              = "Cleave Training Dummy",
            classFilename     = class,
            totalAmount       = 1,
            sourceDisplayType = displayType,
        } },
        maxAmount = 1, totalAmount = 1, durationSeconds = 60,
    })
    inst.NS.Database.GetWindows()[1].data.sessionType = 1
end

test("Diagnostics: the enemy column's display types are printed, not assumed", function()
    -- What the client files the enemy column under is a fact about the live
    -- client, so it is asked and the answer printed rather than assumed.
    -- red under: no display-type line in the targets section.
    local inst = T.load{ enable = true }
    enemyColumn(inst, inst.mocks.Enum.DamageMeterSourceDisplayType.Enemy)

    local text = report(inst)
    assertTrue(text:find("display types: 2 x1", 1, true) ~= nil,
        "the enemy column's display types are missing from the report")
end)

test("Diagnostics: an enemy column filed under None is described, not called a grid risk", function()
    -- MEASURED 2026-09-26, out of combat: all 28 sources of a live enemy column
    -- read `display types: 0 x28`, and the report then claimed "a mob with a
    -- class filename could now reach the grid". It could not. The grid never
    -- reads the EnemyDamageTaken column (modules/Aggregator.lua keeps only
    -- STAT_BY_KEY columns, and this one is off the catalog), so what the client
    -- files THIS column's sources under says nothing about a grid row. The line
    -- was an alarm on every out-of-combat report, over a client fact.
    -- red under: the old "an enemy is flagged None ... could now reach the grid".
    local inst = T.load{ enable = true }
    enemyColumn(inst, inst.mocks.Enum.DamageMeterSourceDisplayType.None)

    local text = report(inst)
    assertFalse(text:find("could now reach the grid", 1, true) ~= nil,
        "the report still calls the enemy column's None a grid risk")
    assertTrue(text:find("None (0), not Enemy (2)", 1, true) ~= nil,
        "the client's filing is not stated")
    assertTrue(text:find("the grid never reads this column", 1, true) ~= nil,
        "and the report does not say why it is harmless")
end)

test("Diagnostics: the enemies carrying a real player class are counted and named", function()
    -- What WOULD decide the risk. The aggregator admits an unowned None source
    -- that carries a class RAID_CLASS_COLORS knows (the delve companion rule),
    -- and enemies read None. So whether a mob's class filename is a player
    -- class is the one fact left standing between a mob and that rule, should a
    -- mob ever appear in a grid column. The report measures it rather than
    -- leaving it to be guessed.
    -- red under: no class on the per-enemy line, and no count.
    local inst = T.load{ enable = true }
    enemyColumn(inst, inst.mocks.Enum.DamageMeterSourceDisplayType.None, "MAGE")

    local text = report(inst)
    assertTrue(text:find("class=MAGE", 1, true) ~= nil,
        "the per-enemy line does not carry the class filename")
    assertTrue(text:find("enemies carrying a player class: 1 of 1", 1, true) ~= nil,
        "the classed enemies are not counted")

    enemyColumn(inst, inst.mocks.Enum.DamageMeterSourceDisplayType.None, nil)
    text = report(inst)
    assertTrue(text:find("enemies carrying a player class: 0 of 1", 1, true) ~= nil,
        "an enemy with no class was counted as classed")
end)

test("Diagnostics: the enemies the grid's unowned gate would admit are counted (issue #56)", function()
    -- The in-client check for #56: hit a PvP Training Dummy and the report must
    -- say the grid would NOT admit it, asked through the aggregator's own rule.
    -- red under: no admit count in the targets section.
    local inst = T.load{ enable = true }
    enemyColumn(inst, inst.mocks.Enum.DamageMeterSourceDisplayType.None, "WARRIOR")
    local text = report(inst)
    assertTrue(text:find("enemies the grid would admit as a row: 0 of 1", 1, true) ~= nil,
        "a classed None NPC was not reported as refused:\n" .. text)

    enemyColumn(inst, inst.mocks.Enum.DamageMeterSourceDisplayType.Ally, "WARRIOR")
    text = report(inst)
    assertTrue(text:find("enemies the grid would admit as a row: 1 of 1", 1, true) ~= nil,
        "an Ally source was not reported as admitted")
end)

-- Characterization (GI-MM-02): the targets walk's every line, pinned before
-- reportTargets was brought under CCN 15.

--- The one enemy's source detail, keyed by its plain GUID as the walk asks.
local function enemyDetail(inst, spells)
    local mocks = inst.mocks
    mocks.setSourceDetail(1, mocks.Enum.DamageMeterType.EnemyDamageTaken,
        "Creature-0-0000-0-0-0001", { combatSpells = spells, maxAmount = 0, totalAmount = 0 })
end

test("Diagnostics: a readable enemy whose detail is nil gets the detail-nil verdict", function()
    local inst = T.load{ enable = true }
    enemyColumn(inst, inst.mocks.Enum.DamageMeterSourceDisplayType.Enemy)
    local text = report(inst)
    assertTrue(text:find("[1] name=Cleave Training Dummy guid=plain creatureID=6001", 1, true) ~= nil, text)
    assertTrue(text:find("detail: nil", 1, true) ~= nil, text)
    assertTrue(text:find("enemies with a detail: 0 · with spells: 0 · spells carrying combatSpellDetails: 0",
        1, true) ~= nil, text)
    assertTrue(text:find("every source detail came back nil", 1, true) ~= nil, text)
    assertTrue(text:find("caster names seen: none readable", 1, true) ~= nil, text)
end)

test("Diagnostics: spells with no combatSpellDetails get the missing-field verdict", function()
    local inst = T.load{ enable = true }
    enemyColumn(inst, inst.mocks.Enum.DamageMeterSourceDisplayType.Enemy)
    enemyDetail(inst, { { spellID = 1, totalAmount = 5 }, "not a spell" })
    local text = report(inst)
    assertTrue(text:find("detail: yes, 1 spells", 1, true) ~= nil, text)
    assertTrue(text:find("no combatSpellDetails on any spell", 1, true) ~= nil, text)
end)

test("Diagnostics: a walk that reaches casters names them beside the roster", function()
    local inst = T.load{ enable = true }
    enemyColumn(inst, inst.mocks.Enum.DamageMeterSourceDisplayType.Enemy)
    enemyDetail(inst, {
        { spellID = 1, totalAmount = 5, combatSpellDetails = { unitName = "Alpha" } },
        { spellID = 2, totalAmount = 5, combatSpellDetails = { unitName = 7 } },
    })
    local text = report(inst)
    assertTrue(text:find("enemies with a detail: 1 · with spells: 1 · spells carrying combatSpellDetails: 2",
        1, true) ~= nil, text)
    assertTrue(text:find("caster names seen: Alpha", 1, true) ~= nil, text)
    assertFalse(text:find("came back nil", 1, true) ~= nil, "a verdict printed over a working walk")
    assertFalse(text:find("no combatSpellDetails", 1, true) ~= nil, "a verdict printed over a working walk")
    assertTrue(text:find("roster names:", 1, true) ~= nil, text)
end)

test("Diagnostics: an empty enemy column says no enemies and stops", function()
    local inst = T.load{ enable = true }
    local mocks = inst.mocks
    mocks.setSession(1, mocks.Enum.DamageMeterType.EnemyDamageTaken, {
        combatSources = {}, maxAmount = 0, totalAmount = 0, durationSeconds = 60,
    })
    inst.NS.Database.GetWindows()[1].data.sessionType = 1
    local text = report(inst)
    assertTrue(text:find("enemy column: 0 sources", 1, true) ~= nil, text)
    assertTrue(text:find("no enemies", 1, true) ~= nil, text)
    assertFalse(text:find("caster names seen", 1, true) ~= nil, "the walk ran over nothing")
end)

test("Diagnostics: a display-type check that could not run says so", function()
    -- `sourceDisplayType` is secret for the whole of a pull — measured on a live
    -- client, which printed `display types: <secret> x5` across a five-enemy
    -- column. With every entry unreadable the None check finds nothing and
    -- prints nothing, which reads exactly like "checked, all clear". A belt that
    -- silently did not run is worse than no belt.
    -- red under: printing the tally and falling through to the None check.
    local inst = T.load{ enable = true }
    enemyColumn(inst, inst.mocks.secret(2))
    inst.mocks.setRestricted(true)

    local text = report(inst)
    assertTrue(text:find("every display type is secret", 1, true) ~= nil,
        "a check that could not run passed itself off as a clean one")
end)

-- ---------------------------------------------------------------------------
-- The provider-order probe (issue #14)
-- ---------------------------------------------------------------------------
--
-- modules/Provider.lua rests on ONE unverified assumption: that `combatSources`
-- arrives already ranked by the stat that was asked for, descending. The whole
-- mid-pull grid is built on it — identity mode takes row identity from POSITION,
-- so if the order is wrong the grid is wrong, not merely the sort. Nothing in
-- Blizzard's documentation says it, and it has never been measured.
--
-- It is measurable HERE, out of combat, where the amounts are plain and `<` is
-- legal: walk each column in the order the API returned it and ask whether the
-- totals descend. The check cannot run mid-pull and says so rather than looking
-- calm, exactly like the display-type belt above it.

test("Diagnostics: the provider-order probe reports a RANKED column as ranked", function()
    local inst = T.load{ enable = true }
    -- The shipped default is Overall; the fixture seeds Current, and the probe
    -- reads whichever session the first window is pointed at.
    inst.NS.Database.GetWindows()[1].data.sessionType = 1
    inst.mocks.setSession(1, "*", {
        combatSources = {
            { sourceGUID = "Player-1-0000000A", name = "Alpha", totalAmount = 300 },
            { sourceGUID = "Player-1-0000000B", name = "Beta",  totalAmount = 200 },
            { sourceGUID = "Player-1-0000000C", name = "Gamma", totalAmount = 100 },
        },
        maxAmount = 300, totalAmount = 600,
    })

    local text = report(inst)
    assertTrue(text:find("provider order", 1, true) ~= nil, "the section must appear")
    assertTrue(text:find("ranked", 1, true) ~= nil,
        "a descending column is the assumption holding, and the probe must say so")
end)

test("Diagnostics: the probe NAMES the position where the order breaks", function()
    -- The decision this probe exists to print. An out-of-order column disproves
    -- the assumption outright, and the index is what turns "it is wrong" into
    -- something the fix can be written against.
    -- red under: reporting a bare yes/no with no index.
    local inst = T.load{ enable = true }
    -- The shipped default is Overall; the fixture seeds Current, and the probe
    -- reads whichever session the first window is pointed at.
    inst.NS.Database.GetWindows()[1].data.sessionType = 1
    inst.mocks.setSession(1, "*", {
        combatSources = {
            { sourceGUID = "Player-1-0000000A", name = "Alpha", totalAmount = 100 },
            { sourceGUID = "Player-1-0000000B", name = "Beta",  totalAmount = 900 },
        },
        maxAmount = 900, totalAmount = 1000,
    })

    local text = report(inst)
    assertTrue(text:find("NOT ranked", 1, true) ~= nil,
        "an ascending column disproves the assumption and must say so loudly")
    assertTrue(text:find("index 2", 1, true) ~= nil, "and name where it broke")
end)

test("Diagnostics: the probe REFUSES mid-pull rather than reporting a false all-clear", function()
    -- Comparing two secrets raises. A probe that quietly found no break while
    -- unable to compare anything would print exactly what a healthy column
    -- prints, which is the failure mode the display-type belt was written for.
    -- red under: dropping the CanCompare2 gate.
    local inst = T.load{ enable = true }
    -- The shipped default is Overall; the fixture seeds Current, and the probe
    -- reads whichever session the first window is pointed at.
    inst.NS.Database.GetWindows()[1].data.sessionType = 1
    inst.mocks.setSession(1, "*", {
        combatSources = {
            { sourceGUID = "Player-1-0000000A", name = "Alpha",
              totalAmount = inst.mocks.secret(100) },
            { sourceGUID = "Player-1-0000000B", name = "Beta",
              totalAmount = inst.mocks.secret(900) },
        },
        maxAmount = 900, totalAmount = 1000,
    })
    inst.mocks.setSecretsAccessible(false)

    local text = report(inst)
    assertTrue(text:find("cannot be checked", 1, true) ~= nil,
        "the probe has to admit it did not run")
    assertTrue(text:find("NOT ranked", 1, true) == nil,
        "and must not accuse the API on evidence it never gathered")
end)

-- ---------------------------------------------------------------------------
-- The secret sentinel (MultiMeters#58)
-- ---------------------------------------------------------------------------

test("Diagnostics: a secret renders as the library's sentinel, on both paths", function()
    -- `shown` and `probe` describe a secret rather than format it, and the
    -- display-types tally keys on what `shown` printed, so both must answer the
    -- one sentinel the namespace publishes.
    -- red under: a host-side sentinel that differs from NS.SECRET.
    for _, opts in ipairs({ { enable = true }, { enable = true, libFiles = {} } }) do
        local inst = T.load(opts)
        local Diag = inst.NS.Diagnostics
        local s    = inst.mocks.secret(1)
        assertEqual(Diag.shown(s), "<secret>")
        assertEqual(Diag.probe(function() return s end), "<secret>")
        assertEqual(Diag.shown(s), inst.NS.SECRET, "shown and the namespace disagree")
    end
end)

test("Diagnostics: the zero-reader SECRET alias is gone", function()
    -- No sibling probe read Diagnostics.SECRET; the sentinel is NS.SECRET.
    -- red under: re-publishing `Diagnostics.SECRET = SECRET`.
    local inst = T.load{ enable = true }
    assertEqual(inst.NS.Diagnostics.SECRET, nil)
end)

test("Diagnostics: the last-pass line says it is the rule's answer, and names a forced show", function()
    -- perf 20261210-130818, Action 1: `last pass #1: hidden (world)` was read as
    -- the window's state while a forced show kept it on screen.
    -- red under: reportLastPass printing the context answer as the window's state.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    NS.State.debug = true
    local window = NS.WindowManager.All()[1]
    window.config.visibility.world = false
    inst.mocks.setInstance(nil)
    window:Show()
    NS.Visibility:Evaluate()
    local text = report(inst)
    assertTrue(text:find("last pass #" .. tostring(window.id) .. ": rule hidden (world), overridden: shown (requested)",
        1, true) ~= nil, text)
end)

test("Diagnostics: the last-pass line names no override when General visibility Never hides the window", function()
    -- Review of PF-MM-01: overrideText applied forcedShow to the rule alone and
    -- reported `overridden: shown (requested)` for a window step 2 had hidden.
    -- red under: overrideText calling ApplyForcedShow on the rule's answer.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    NS.State.debug = true
    local window = NS.WindowManager.All()[1]
    window.config.visibility.world = false
    inst.mocks.setInstance(nil)
    window:Show()
    NS.SetByPath("master.visibility", "never")
    window:RefreshVisibility()
    assertFalse(window:IsShown(), "General visibility Never must win over the forced show")
    NS.Visibility:Evaluate()
    local text = report(inst)
    assertTrue(text:find("last pass #" .. tostring(window.id) .. ": rule hidden (world)", 1, true) ~= nil, text)
    assertTrue(text:find("overridden", 1, true) == nil, text)
end)
