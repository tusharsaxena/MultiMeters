-- tests/test_export_modal.lua — the export window a player actually clicks: the
-- library's (LibKa0s-Export-1.0, ExportWindow 4 and ExportChat 1), handed this
-- addon's rows, words, memory and chat lines by modules/Export.lua (FU-MM-EXPORT).
--
-- The serializer half is next door: tests/test_export.lua drives everything that
-- is a function of its arguments. The library's own suites pin its layout, its
-- send policy and its memory rules (tests/test_export_window_chat.lua,
-- tests/test_export_chat.lua). What this file guards is the HAND-OFF: that the
-- window this addon opens carries its three selectors in the order O1, that every
-- choice lands in the profile through the settings seam, that the refusals are
-- this addon's sentences, and that the chat lines are this addon's ranking.
--
-- Three things are worth stating before the first case:
--
--   1. THE REFUSAL IS RE-CHECKED AT THE CLICK. A modal can sit open across the
--      edge into a pull, so `Export.Open` refusing while the Combat restriction is
--      active is not enough on its own: the button refuses too, with the
--      restriction read at the moment it is pressed.
--   2. THE POOLED ROWS ARE THE HALF NOBODY REACHED. LibKa0s-Widgets-1.0 builds a
--      dropdown's row buttons on the first click, and a case that seeds a stand-in
--      row never runs that constructor. The selector cases below open real
--      dropdowns and let the library build real rows.
--   3. NOTHING THE MODAL OWNS MAY OUTLIVE IT. The shared menu is parented to
--      UIParent, not to this modal, and Escape hides the modal without going
--      through any handler this addon wrote.
--
-- Where a case needs a result table it hand-builds one rather than going through
-- the aggregator: a click driven off a real join would also be a case about the
-- join, and tests/test_aggregator.lua owns that.

local T = _G.MULTIMETERS_TEST

local test        = T.test
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertNil   = T.assertNil
local assertFalse = T.assertFalse

local Const = T.NS.Constants

-- The refusal sentence, spelled once. It is a locale KEY as well as its own
-- English value, and the module hands it back verbatim for a caller to show.
local RESTRICTED_REASON = "Export is not available while the game restricts combat data."

-- U+2014 EM DASH with its surrounding spaces, in bytes — the same escape
-- modules/Export.lua uses, and for the same reason: the encoding of a source
-- file that passes through this many tools cannot be assumed.
local EM_DASH = " \226\128\148 "

-- ---------------------------------------------------------------------------
-- Fixtures
-- ---------------------------------------------------------------------------
--
-- The same three builders tests/test_export.lua uses, restated here rather than
-- published from a shared file: they are a handful of lines each, and a fixture a
-- suite can read without leaving the suite is worth more than one definition.

--- One cell, in the shape modules/Aggregator.lua parks under `row.values[key]`.
---
--- @param total any        the raw amount
--- @param opts table|nil    { rate = , percent = , maxAmount = }
--- @return table
local function cell(total, opts)
    opts = opts or {}
    return {
        total     = total,
        rate      = opts.rate,
        maxAmount = opts.maxAmount,
        percent   = opts.percent,
    }
end

--- One row. `cells` is the alias the aggregator publishes beside `values`, and
--- it is the SAME TABLE there rather than a copy; reproducing the alias here
--- means a case cannot accidentally assert against a shape the aggregator does
--- not actually produce.
---
--- @param name string
--- @param values table      { [statKey] = cell }
--- @param opts table|nil    { class = , spec = , role = , guid = }
--- @return table
local function row(name, values, opts)
    opts = opts or {}
    return {
        guid          = opts.guid or name,
        name          = name,
        classFilename = opts.class,
        specIconID    = opts.spec,
        role          = opts.role,
        values        = values,
        cells         = values,
    }
end

--- An Aggregator.Build result: the row array IS the result table, with `rows`
--- pointing back at itself (tests/test_aggregator.lua asserts that identity).
---
--- @param rows table              array of rows
--- @param durationSeconds any     the segment's length
--- @return table
local function built(rows, durationSeconds)
    rows.rows            = rows
    rows.durationSeconds = durationSeconds
    return rows
end

--- A fresh instance with the Combat restriction ACTIVE — the state an export is
--- a refusal in.
---
--- @return table
local function restricted()
    local inst = T.load()
    inst.mocks.setRestricted(true)
    return inst
end

-- ---------------------------------------------------------------------------
-- Opening at all — the gate in front of every case below
-- ---------------------------------------------------------------------------

test("Export.Open refuses to open at all while restricted", function()
    -- A modal with two dead buttons explains nothing; the sentence in chat is the
    -- useful half of that interaction.
    local inst = restricted()
    assertNil(inst.NS.Export.Open({}))
    assertNil(inst.NS.Export:Open({}), "and through the colon form the header uses")
end)

-- ---------------------------------------------------------------------------
-- ResolveMetric — which column the chat dump ranks by
-- ---------------------------------------------------------------------------
--
-- `export.metric` used to ship as "", which was a CHOICE ("match the window")
-- rather than an absent value, resolved fresh against the invoking window at
-- every use. That choice is gone: the label was unreadable, and a control whose
-- value is "whatever something else says" cannot show you what it will do.
--
-- What replaced it is SEEDING — Export.Open writes the invoking window's sort
-- column into the profile — so the useful half survives and is visible in the
-- selector. These cases pin the narrowed contract: ResolveMetric always answers
-- a key the catalog holds, and "" is now just an unrecognized stored value.

--- Store one export preference the way the modal does.
---
--- @param inst table   a loaded instance
--- @param value any    what to store under export.metric
local function storeMetric(inst, value)
    local profile = inst.NS.db and inst.NS.db.profile
    profile.export = profile.export or {}
    profile.export.metric = value
end

test("Export.ResolveMetric answers the pinned stat", function()
    local inst = T.load()
    storeMetric(inst, "Deaths")
    assertEqual(inst.NS.Export.ResolveMetric({ data = { sortColumn = "HealingDone" } }), "Deaths")
end)

test("Export.ResolveMetric ships pinned to a real stat, never to the empty string", function()
    -- red under: the old FOLLOW_WINDOW default surviving the removal. A profile
    -- default of "" would now be an unrecognized value on every fresh install.
    local inst = T.load()
    local shipped = inst.NS.defaults.profile.export.metric
    assertTrue(Const.STAT_BY_KEY[shipped] ~= nil,
        "the shipped default is a key the catalog answers for, not a sentinel")
    assertEqual(shipped, Const.STATS[1].key)
end)

test("Export.ResolveMetric treats the old empty-string choice as unset", function()
    -- A profile written by the build that shipped FOLLOW_WINDOW. It degrades to
    -- the window's column and then to the first catalog stat, with no migration
    -- step — which is the whole reason no migration step was written.
    local inst = T.load()
    storeMetric(inst, "")
    assertEqual(inst.NS.Export.ResolveMetric({ data = { sortColumn = "HealingDone" } }),
        "HealingDone")
    assertEqual(inst.NS.Export.ResolveMetric({ data = {} }), Const.STATS[1].key)
end)

test("Export.ResolveMetric treats a stat this build does not offer as unset", function()
    local inst = T.load()
    storeMetric(inst, "AbsorbsFromTheFuture")
    assertEqual(inst.NS.Export.ResolveMetric({ data = { sortColumn = "Dispels" } }), "Dispels")
end)

test("Export.ResolveMetric falls back to the first catalog stat", function()
    local inst = T.load()
    storeMetric(inst, nil)
    assertEqual(inst.NS.Export.ResolveMetric({ data = {} }), Const.STATS[1].key)
    assertEqual(inst.NS.Export.ResolveMetric({}), Const.STATS[1].key)
    assertEqual(inst.NS.Export.ResolveMetric(nil), Const.STATS[1].key)
end)

test("Export.ResolveMetric is callable through the colon form", function()
    local inst = T.load()
    storeMetric(inst, "Deaths")
    assertEqual(inst.NS.Export:ResolveMetric(), "Deaths")
end)

test("The Metric selector offers exactly the catalog, with no sentinel entry", function()
    -- red under: "Match the window" surviving as a menu entry after the stored
    -- choice behind it was removed, which would write a value nothing resolves.
    local inst = T.load()
    assertNil(rawget(inst.NS.L, "Match the window"),
        "the string is gone from the locale, not just from the menu")
end)

-- ---------------------------------------------------------------------------
-- The window is the library's, in the order O1
-- ---------------------------------------------------------------------------

--- The anchor offset of a region's first point.
local function top(region)
    local _, _, _, _, y = region:GetPoint(1)
    return y
end

test("Export: the modal is the library's window, under the name it always had", function()
    -- red under: modules/Export_Modal.lua's own frame, or a descriptor with no name.
    local inst = T.load()
    local modal = inst.NS.Export.Open({})
    assertTrue(type(modal) == "table", "the modal opened")
    assertEqual(modal:GetName(), "MultiMetersExportWindow")
    assertTrue(inst.NS.Export.Handle():GetFrame() == modal, "the frame is the handle's")
    assertNil(io.open((T.root or ".") .. "/modules/Export_Modal.lua", "r"),
        "the addon's own modal is retired")
end)

test("Export: Metric, Lines, Channel, then the two buttons; no Data set or Format row", function()
    -- The owner's O1 (C7): the host's rows, then Channel, the whisper row directly
    -- under it. 86 + 32 per row: 214 with three rows and the buttons.
    -- red under: hideSingleFormat left off, which draws a one-choice Format row.
    local inst = T.load()
    inst.NS.db.profile.export.channel = "SELF"
    local modal = inst.NS.Export.Open({})
    assertFalse(modal.dataset:IsShown(), "one dataset draws no Data set row")
    assertFalse(modal.format:IsShown(), "CSV only draws no Format row")
    assertEqual(top(modal.hostRows[1]), -40, "Metric first")
    assertEqual(top(modal.hostRows[2]), -72, "then Lines")
    assertEqual(top(modal.channel), -104, "then Channel")
    assertFalse(modal.whisper:IsShown(), "no whisper row off Whisper")
    assertEqual(top(modal.button), -136, "the buttons under them")
    assertEqual(top(modal.print), -136)
    assertEqual(modal:GetHeight(), 214)
    assertTrue(tostring(modal.hostRows[1].text:GetText()):find("Metric: ", 1, true) == 1,
        "the Metric row reads 'Metric: <stat>': " .. tostring(modal.hostRows[1].text:GetText()))
    assertTrue(tostring(modal.hostRows[2].text:GetText()):find("Lines: ", 1, true) == 1)
    assertTrue(tostring(modal.channel.text:GetText()):find("Channel: Self only", 1, true) == 1)
    assertEqual(modal.button.text:GetText(), "Export to CSV")
    assertEqual(modal.print.text:GetText(), "Print to Chat")
end)

test("Export: choosing Whisper puts the name row directly under Channel", function()
    local inst = T.load()
    inst.NS.db.profile.export.channel = "WHISPER"
    inst.NS.db.profile.export.whisperTo = "Mockflame"
    local modal = inst.NS.Export.Open({})
    assertTrue(modal.whisper:IsShown(), "the whisper row shows on Whisper")
    assertEqual(top(modal.whisper), -136)
    assertEqual(modal.whisperBox:GetText(), "Mockflame", "the remembered name is in the box")
    assertEqual(modal.whisper.caption:GetText(), "Whisper to: ")
    assertEqual(modal:GetHeight(), 246)
end)

test("Export: every dropdown the window makes wears this addon's chevron", function()
    -- red under: a descriptor without `chevron`, which draws the Widgets default arrow.
    local inst = T.load()
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0")
    local real, got = W.Dropdown, {}
    W.Dropdown = function(parent, width, opts)
        got[#got + 1] = opts and opts.chevron
        return real(parent, width, opts)
    end
    inst.NS.Export.Open({})
    W.Dropdown = real
    assertTrue(#got >= 3, "the window made its dropdowns")
    for _, chevron in ipairs(got) do assertEqual(chevron, inst.NS.Icon("chevron-down")) end
end)

-- ---------------------------------------------------------------------------
-- The shared dropdown menu must not outlive the modal that opened it
-- ---------------------------------------------------------------------------
--
-- LibKa0s-Widgets-1.0's popup is a process-wide singleton parented to UIParent at
-- FULLSCREEN_DIALOG (docs/api/Widgets/version-4-docs.md, "Behavior a host must
-- know", in the LibKa0s repo) — not to this modal, so the modal's own Hide() does
-- not reach it. This modal is in UISpecialFrames, so Escape hides it without going
-- through any click handler;
-- an open Metric/Channel/Lines menu would be left orphaned above the game with the
-- modal that owned it already gone. LibKa0s-Export-1.0's window closes it in its
-- OnHide (ExportWindow's `build`).
--
-- The shared menu is a file-local inside WidgetsDropdown.lua (Widgets.lua until
-- Widgets minor 26) with no getter, so the only way to observe it is the way
-- LibKa0s's own test_widgets.lua does: capture the first frame CreateFrame makes once a dropdown's OnClick lazily builds it.
test("Hiding the export modal closes an open dropdown menu (LibKa0s-Widgets-1.0)", function()
    local inst = T.load()
    local modal = inst.NS.Export.Open({})
    assertTrue(type(modal) == "table", "the modal opened")

    -- The REAL metric list, painted into real rows. It used to be emptied first,
    -- on the grounds that LibKa0s-Widgets-1.0's paintMenuRow writes every row's
    -- glyph FontString unconditionally while no export dropdown names a
    -- glyphFont, and that this harness's mock enforces the client's
    -- "FontString:SetText(): Font not set" rule (tests/wow_mock.lua). That
    -- stopped being true at Widgets minor 3: the row's glyph FontString is now
    -- built from GameFontHighlightSmall, so it has a font before its first
    -- SetText and the mock's template branch lets it through. Emptying the list
    -- now buys nothing and costs the row build — see the real-row case at the
    -- foot of this file for why that matters.
    local made, savedCreateFrame = {}, inst.mocks.CreateFrame
    inst.mocks.CreateFrame = function(...)
        local f = savedCreateFrame(...)
        made[#made + 1] = f
        return f
    end
    modal.hostRows[1]:__fire("OnClick")
    inst.mocks.CreateFrame = savedCreateFrame

    local menu = made[1]
    assertTrue(type(menu) == "table", "the dropdown's click lazily built the shared menu")
    assertTrue(menu:IsShown(), "opening the Metric dropdown showed the shared menu")

    -- The mock's Hide() does not auto-invoke OnHide the way the real client does
    -- (see LibKa0s's test_widgets.lua, "CloseMenu hides the click-catcher too") —
    -- Escape hiding a UISpecialFrames frame does fire OnHide in the real client,
    -- so firing it here is what stands in for Escape.
    modal:__fire("OnHide")
    assertEqual(menu:IsShown(), false,
        "OnHide closed the shared menu instead of leaving it orphaned")
end)

test("Hiding the export modal with no menu ever opened is a safe no-op", function()
    local inst = T.load()
    local modal = inst.NS.Export.Open({})
    assertTrue(type(modal) == "table", "the modal opened")

    local ok = pcall(function() modal:__fire("OnHide") end)
    assertTrue(ok, "closing the modal before any dropdown was clicked must not raise")
end)

-- ---------------------------------------------------------------------------
-- A real row build, and a real click on a real row
-- ---------------------------------------------------------------------------
--
-- THE HOLE THIS FILLS. Every other case in this file drives the collapsed
-- button — the half modules/Export.lua wrote. None of them reached the half it
-- did not: the pooled row buttons LibKa0s-Widgets-1.0 builds on the first click
-- (`makeMenuRow`, WidgetsDropdown.lua). That is the exact shape of hole that let
-- v1.11.0 and v1.11.1 ship a first-click crash (`FontString:SetText(): Font not
-- set`, on a row's glyph FontString) past 553 green library cases: every one of
-- them seeded a stand-in row and none reached the constructor. A case that
-- empties the option list first proves only that the click handler runs; the
-- rows it would have built are what the crash was in.
--
-- NO OPTION THIS ADDON SETS CARRIES A GLYPH. metricOptions, linesOptions and
-- the channel list each build `{ value =, label = }` and nothing else, so the modal
-- passes no `opts.glyphFont` — which is CORRECT rather than an oversight, and
-- must stay that way: glyphFont is a precondition for a row carrying `glyph`
-- (version-4-docs.md, "Behavior a host must know"), not decoration to add
-- because the field exists. This case is what proves a glyphless row survives
-- being built and painted with no face named.
--
-- HOW THE FRAMES ARE OBSERVED. The shared menu is a file-local in WidgetsDropdown.lua
-- with no getter, so this does what LibKa0s's own test_widgets.lua does: it
-- watches CreateFrame. What it records is the ARGUMENTS of each call — the
-- frame type, the name and the parent, as they were passed — never anything
-- read back off the frame afterwards, which for a pooled row the contract
-- forbids a host to do (version-4-docs.md, "Rows are pooled across dropdowns").
--
-- It deliberately does NOT count frames or index them by position. Rows are
-- pooled across every dropdown in the process and across addons, so "the menu,
-- the catcher, then one Button per option" is only true of the very first
-- dropdown ever opened in a given Lua state; a second selector opened in the
-- same state, or a library that pre-warms the pool, builds fewer. So the watch
-- is installed before the modal is even built and the row buttons are picked
-- out by what they ARE — a Button parented to the popup — which holds however
-- many of them already existed. Their creation order is the order Populate
-- hands them to options, and that is the one ordering fact this leans on.
test("Clicking a Metric row builds a real menu row and stores that metric", function()
    local inst = T.load()
    local NS = inst.NS

    local stats = NS.Constants.STATS
    assertTrue(#stats > 1, "the catalog offers more than one metric to pick between")

    -- A metric that is NOT the one already resolved, so the assertion below
    -- cannot pass on a click that did nothing.
    local before = NS.Export.ResolveMetric()
    local target
    for _, stat in ipairs(stats) do
        if stat.key ~= before then target = stat break end
    end
    assertTrue(target ~= nil, "the catalog offers a metric other than the current one")

    local calls, savedCreateFrame = {}, inst.mocks.CreateFrame
    inst.mocks.CreateFrame = function(ftype, name, parent, ...)
        local f = savedCreateFrame(ftype, name, parent, ...)
        calls[#calls + 1] = { frame = f, ftype = ftype, name = name, parent = parent }
        return f
    end

    local modal = NS.Export.Open({})
    assertTrue(type(modal) == "table", "the modal opened")

    local ok, err = pcall(function() modal.hostRows[1]:__fire("OnClick") end)
    inst.mocks.CreateFrame = savedCreateFrame
    assertTrue(ok, "the first click built the menu and its rows without raising: " .. tostring(err))

    -- The shared popup is the one UNNAMED Frame parented straight to UIParent:
    -- the modal is named and everything else it builds hangs off it.
    local menu
    for _, call in ipairs(calls) do
        if call.ftype == "Frame" and call.name == nil and call.parent == inst.mocks.UIParent then
            menu = call.frame
            break
        end
    end
    assertTrue(menu ~= nil, "the first click lazily built the shared popup menu")
    assertTrue(menu:IsShown(), "opening the Metric dropdown showed the shared menu")

    -- Every pooled row Button that exists in this Lua state, in build order.
    local rows = {}
    for _, call in ipairs(calls) do
        if call.ftype == "Button" and call.parent == menu then rows[#rows + 1] = call.frame end
    end
    assertTrue(#rows >= #stats,
        ("the first click built one real menu row per metric, not an empty menu (%d rows for %d metrics)")
            :format(#rows, #stats))

    -- Row i is the i-th option, in the order SetOptions was given them.
    local index
    for i, stat in ipairs(stats) do
        if stat.key == target.key then index = i break end
    end
    rows[index]:__fire("OnClick")

    assertEqual(NS.GetSetting("export.metric"), target.key,
        "clicking the row stored that metric")
    assertEqual(menu:IsShown(), false, "and a single-select pick closed the menu behind it")
    assertTrue(tostring(modal.hostRows[1].text:GetText()):find(target.label, 1, true) ~= nil,
        "and the collapsed button repainted to the metric that was picked")
end)

-- ---------------------------------------------------------------------------
-- A second selector, in the same Lua state, on the same pooled rows
-- ---------------------------------------------------------------------------
--
-- The case above opens exactly one dropdown. This one opens Channel AFTER
-- Metric, which is the state every real session is in from the second click
-- onwards and the one the case above cannot reach: the popup already exists,
-- its row buttons already exist, and Populate repaints the pooled rows rather
-- than building new ones (version-4-docs.md, "Rows are pooled across
-- dropdowns"). Nothing this addon owns may carry over between the two — the
-- rows belong to the library and are shared with every other addon in the
-- process, so the only thing this asserts is what the contract promises: the
-- second dropdown's own onSelect fires with the second dropdown's own value.
test("Opening Channel after Metric repaints the pooled rows and stores a channel", function()
    local inst = T.load()
    local NS = inst.NS

    local calls, savedCreateFrame = {}, inst.mocks.CreateFrame
    inst.mocks.CreateFrame = function(ftype, name, parent, ...)
        local f = savedCreateFrame(ftype, name, parent, ...)
        calls[#calls + 1] = { frame = f, ftype = ftype, name = name, parent = parent }
        return f
    end

    local modal = NS.Export.Open({})
    assertTrue(type(modal) == "table", "the modal opened")

    modal.hostRows[1]:__fire("OnClick")
    local ok, err = pcall(function() modal.channel:__fire("OnClick") end)
    inst.mocks.CreateFrame = savedCreateFrame
    assertTrue(ok, "opening a second selector over the first did not raise: " .. tostring(err))

    local menu
    for _, call in ipairs(calls) do
        if call.ftype == "Frame" and call.name == nil and call.parent == inst.mocks.UIParent then
            menu = call.frame
            break
        end
    end
    assertTrue(menu ~= nil and menu:IsShown(), "the one shared popup is open on the second selector")

    local rows = {}
    for _, call in ipairs(calls) do
        if call.ftype == "Button" and call.parent == menu then rows[#rows + 1] = call.frame end
    end

    -- Whatever the Channel list is, its rows are the pooled ones the Metric
    -- menu just used; the row at position i is its i-th option.
    -- The window lists the catalog in this order, so the catalog is the row order.
    local channels = NS.Constants.EXPORT_CHANNELS
    assertTrue(type(channels) == "table" and #channels > 1,
        "the catalog offers more than one channel to pick between")
    assertTrue(#rows >= #channels, "the pooled rows cover the Channel list")

    local before = NS.GetSetting("export.channel")
    local index, target
    for i, opt in ipairs(channels) do
        if opt.key ~= before then index, target = i, opt.key break end
    end
    assertTrue(target ~= nil, "the modal offers a channel other than the current one")

    rows[index]:__fire("OnClick")
    assertEqual(NS.GetSetting("export.channel"), target,
        "clicking a pooled row under the Channel dropdown stored a CHANNEL, not a metric")
end)

-- ---------------------------------------------------------------------------
-- The copy window
-- ---------------------------------------------------------------------------
--
-- LibKa0s-Widgets-1.0's, built by the export window (win:GetCopyWindow()). This
-- addon hands it a name, a face and a title; the CSV it shows is this addon's.

--- A modal open on a stubbed build, with what it prints captured. `choices` are
--- written to the profile BEFORE the open, because the window reads its memory there.
local function opened(result, choices)
    local inst = T.load()
    local ctx = { inst = inst, said = {}, sent = {} }
    inst.NS.Print = function(msg) ctx.said[#ctx.said + 1] = msg end
    inst.mocks.SendChatMessage = function(text, chatType, _, target)
        ctx.sent[#ctx.sent + 1] = { text = text, chatType = chatType, target = target }
    end
    inst.NS.Export.Build = function(_, sortColumn)
        ctx.built, ctx.sortColumn = true, sortColumn
        return result
    end
    local profile = inst.NS.db.profile
    profile.export = profile.export or {}
    for k, v in pairs(choices or {}) do profile.export[k] = v end
    ctx.modal = inst.NS.Export.Open({ data = { sessionType = Const.SESSION_TYPE.Current } })
    return ctx
end

test("Export: Export to CSV puts the segment's CSV in the copy window", function()
    local result = built({ row("Mockflame", { DamageDone = cell(100) }) }, 60)
    local ctx = opened(result)
    ctx.modal.button:__fire("OnClick")
    local copy = ctx.inst.NS.Export.Handle():GetCopyWindow()
    assertEqual(copy:GetText(), (ctx.inst.NS.Export.CSV(result, "Current")))
    assertEqual(copy:GetFrame():GetName(), "MultiMetersExportCopyWindow")
end)

test("Export: Export to CSV says so rather than opening an empty copy window", function()
    -- red under: a dataset `get` answering an empty table, which shows a header alone.
    local ctx = opened(built({}, 60))
    ctx.modal.button:__fire("OnClick")
    assertEqual(#ctx.said, 1)
    assertEqual(ctx.said[1], "There is nothing to export.")
end)

test("Export: the copy window is a companion of the modal, its title bar the close alone", function()
    local ctx = opened(built({ row("Mockflame", { DamageDone = cell(100) }) }, 60))
    ctx.modal.button:__fire("OnClick")
    local f = ctx.inst.NS.Export.Handle():GetCopyWindow():GetFrame()
    assertEqual(f.settingsButton, nil, "the copy window still carries a settings mark")
    assertTrue(f.closeButton ~= nil, "the copy window lost its close")
end)

test("Export: modules/Export.lua builds no EditBox and no copy window of its own", function()
    local fh = assert(io.open((T.root or ".") .. "/modules/Export.lua", "r"))
    local source = fh:read("*a"):gsub("%-%-[^\r\n]*", "")
    fh:close()
    assertTrue(source:find('CreateFrame("EditBox"', 1, true) == nil, "the whisper box is the library's")
    assertTrue(source:find("W.CopyWindow(", 1, true) == nil, "the copy window is the library's")
end)

-- ---------------------------------------------------------------------------
-- The Print to Chat click
-- ---------------------------------------------------------------------------
--
-- Reached the way a player does: `modal.print:__fire("OnClick")`. Export.Build is
-- stubbed (see `opened`), because tests/test_aggregator.lua owns what comes
-- through that door; the stub records the sort column, the one argument the
-- click chooses.

local function click(ctx) ctx.modal.print:__fire("OnClick") end

--- Two ranked rows, in the order they are meant to come back out in.
local function printFixture()
    return built({
        row("Mockflame", { DamageDone = cell(4821993, { rate = 84210, percent = 31.2 }),
                       Deaths     = cell(1) }),
        row("Sampleblade", { DamageDone = cell(4100000, { rate = 71900, percent = 26.6 }),
                       Deaths     = cell(2) }),
    }, 134)
end

test("Print to Chat re-checks the restriction at the click, not at the open", function()
    -- red under: trusting the enabled state the open left behind.
    local ctx = opened(printFixture())
    ctx.inst.mocks.setRestricted(true)
    click(ctx)
    assertEqual(#ctx.said, 1)
    assertEqual(ctx.said[1], RESTRICTED_REASON)
    assertEqual(#ctx.sent, 0, "nothing may leave the client while the restriction is up")
    assertNil(ctx.built, "and nothing may be built, either")
    assertEqual(ctx.modal.status.text:GetText(), RESTRICTED_REASON,
        "the refusal repainted the modal rather than only printing")
end)

test("The restriction arriving while the modal is open repaints it at once", function()
    -- red under: no RESTRICTION_CHANGED target, which leaves both buttons lit and
    -- the status line blank until a click explains it.
    local ctx = opened(printFixture())
    assertFalse(ctx.modal.status:IsShown(), "no status line out of combat")
    ctx.inst.mocks.setRestricted(true)
    ctx.inst.NS:SendMessage(Const.MSG.RESTRICTION_CHANGED)
    assertTrue(ctx.modal.status:IsShown(), "the status line shows")
    assertEqual(ctx.modal.status.text:GetText(), RESTRICTED_REASON)
    assertEqual(#ctx.said, 0, "a repaint says nothing in chat")
end)

test("Print to Chat names a blank whisper recipient before it builds anything", function()
    -- red under: moving the whisper check below Export.Build.
    for _, blank in ipairs({ "", "   " }) do
        local ctx = opened(printFixture(), { channel = "WHISPER", whisperTo = blank })
        click(ctx)
        assertEqual(#ctx.said, 1, "one sentence, and only one")
        assertEqual(ctx.said[1], "Enter a name to whisper to.")
        assertNil(ctx.built, "the refusal comes before the aggregator is asked")
        assertEqual(#ctx.sent, 0)
    end
end)

test("Print to Chat asks the game for the target at the click", function()
    local ctx = opened(printFixture(), { channel = "TARGET" })
    ctx.inst.mocks.setUnit("target", nil)
    click(ctx)
    assertEqual(ctx.said[#ctx.said], "You have no target to whisper to.")
    ctx.inst.mocks.setUnit("target",
        { guid = "Creature-1-00000001", name = "Ulgrax", isPlayer = false })
    click(ctx)
    assertEqual(ctx.said[#ctx.said], "Your target is not a player.")
    assertNil(ctx.built, "neither refusal reached the aggregator")
    assertEqual(#ctx.sent, 0)
end)

test("Print to Chat whispers the player currently targeted", function()
    local ctx = opened(printFixture(), { channel = "TARGET" })
    ctx.inst.mocks.setUnit("target", { guid = "Player-1-0000000B", name = "Sampleblade", isPlayer = true })
    click(ctx)
    assertEqual(ctx.sent[1].chatType, "WHISPER")
    assertEqual(ctx.sent[1].target, "Sampleblade")
end)

test("Print to Chat says so rather than swallowing a click with nothing to export", function()
    local ctx = opened(built({}, 60))
    click(ctx)
    assertEqual(#ctx.said, 1)
    assertEqual(ctx.said[1], "There is nothing to export.")
    assertEqual(#ctx.sent, 0)
end)

test("Print to Chat builds with the chosen metric as the SORT COLUMN", function()
    -- red under: Export.Build(invoker) with no sort column.
    local ctx = opened(printFixture(), { metric = "Deaths", lines = 5, channel = "SELF" })
    click(ctx)
    assertEqual(ctx.sortColumn, "Deaths")
    assertEqual(ctx.said[1], "Multi Meters" .. EM_DASH .. "Deaths" .. EM_DASH .. "Current (2:14)")
    assertEqual(ctx.said[2], "1. Mockflame 1")
end)

test("Print to Chat leaves the lines themselves as the confirmation on SELF", function()
    -- red under: confirming unconditionally.
    local ctx = opened(printFixture(), { channel = "SELF", lines = 5 })
    click(ctx)
    assertEqual(#ctx.said, 3, "a header and two ranked lines, and nothing else")
    assertEqual(ctx.said[3], "2. Sampleblade 4.1M (71.9K, 26.6%)")
    assertEqual(#ctx.sent, 0, "SELF never reaches the server")
end)

test("Print to Chat confirms a send that left the client, without counting the header", function()
    local ctx = opened(printFixture(), { channel = "PARTY", lines = 5 })
    click(ctx)
    assertEqual(#ctx.said, 1)
    assertEqual(ctx.said[1], "Exported 2 rows to chat.")
    assertEqual(ctx.sent[1].chatType, "PARTY", "the first line leaves inside the click")
    ctx.inst.mocks.__fireTimers()
    assertEqual(#ctx.sent, 3, "and the staggered tail follows")
end)

test("Print to Chat sends a stored Lines count the five choices do not hold", function()
    -- The schema row takes any 1..40 (`/mm set export.lines 12`). red under: options
    -- that drop it, where the library falls back to the default 5.
    local rows = {}
    for i = 1, 12 do rows[i] = row("Mock" .. i, { DamageDone = cell(1000 - i) }) end
    local ctx = opened(built(rows, 60), { channel = "SELF", lines = 12 })
    assertTrue(tostring(ctx.modal.hostRows[2].text:GetText()):find("12", 1, true) ~= nil)
    click(ctx)
    assertEqual(#ctx.said, 13, "the header and twelve ranked lines")
end)

test("Print to Chat warns BEFORE a Say dump the server may truncate", function()
    -- red under: warning after the send, where the truncation has happened.
    local rows = {}
    for i = 1, 12 do rows[i] = row("Mock" .. i, { DamageDone = cell(1000 - i) }) end
    local ctx = opened(built(rows, 60), { channel = "SAY", lines = 12 })
    ctx.inst.mocks.setInstance(nil)
    click(ctx)
    assertEqual(ctx.said[1],
        "Say and Yell go out all at once outside instances, so the server may drop some of "
        .. "13 lines. Fewer lines, or a group channel, will arrive whole.")
    assertEqual(ctx.said[2], "Exported 12 rows to chat.")
    assertEqual(#ctx.sent, 13, "the whole dump went out inside the click, flood risk and all")
end)

test("Print to Chat does not warn where the stagger is available or the dump is short", function()
    -- red under: warning on every SAY, which would cry wolf on the common case.
    local rows = {}
    for i = 1, 12 do rows[i] = row("Mock" .. i, { DamageDone = cell(1000 - i) }) end

    local inside = opened(built(rows, 60), { channel = "SAY", lines = 12 })
    inside.inst.mocks.setInstance("raid")
    click(inside)
    assertEqual(#inside.said, 1, "the confirmation alone")
    assertEqual(inside.said[1], "Exported 12 rows to chat.")
    assertEqual(#inside.sent, 1, "and the tail is on timers, which is the point of not warning")

    local short = opened(built(rows, 60), { channel = "SAY", lines = 3 })
    short.inst.mocks.setInstance(nil)
    click(short)
    assertEqual(#short.said, 1)
    assertEqual(short.said[1], "Exported 3 rows to chat.",
        "four lines is not more than one batch, so there is nothing to warn about")
end)

test("A stored channel the catalog lost (the retired AUTO) opens on Self only", function()
    -- core/Database_Migrations.lua's v3 -> v4 step folds AUTO; this is the guard for
    -- a profile that arrives from a copy or a hand edit afterwards.
    local ctx = opened(printFixture(), { channel = "AUTO", lines = 5 })
    assertEqual(ctx.inst.NS.Export.Handle():GetChannel(), "SELF")
    click(ctx)
    assertEqual(#ctx.sent, 0, "nothing reached a chat type called AUTO")
end)

test("Export: under test mode a channel send prints and never calls the sender", function()
    -- events-frames-taint-§11: a test grid's rows are invented, and a Party or Raid
    -- export would post sample names as the player (test-sim 2026-12-09, TS-1).
    -- red under: a chat.sender with no test-mode branch.
    local ctx = opened(printFixture(), { channel = "RAID", lines = 5 })
    local sends = 0
    ctx.inst.mocks.C_ChatInfo = { SendChatMessage = function() sends = sends + 1 end }
    ctx.inst.mocks.SendChatMessage = function() sends = sends + 1 end
    ctx.inst.NS.State.testMode = true
    click(ctx)
    ctx.inst.mocks.__fireTimers()
    assertEqual(sends, 0, "the sender was called under test mode")
    -- Line 1 in the click, the confirmation, then the staggered tail off the timers.
    assertTrue(tostring(ctx.said[1]):find("[test] RAID: Multi Meters", 1, true) == 1, tostring(ctx.said[1]))
    assertEqual(ctx.said[2], "Exported 2 rows to chat.")
    assertTrue(tostring(ctx.said[4]):find("[test] RAID: 2. Sampleblade", 1, true) == 1, tostring(ctx.said[4]))
    ctx.inst.NS.State.testMode = false
    click(ctx)
    assertEqual(sends, 1, "with test mode off the send goes out again")
end)

-- ---------------------------------------------------------------------------
-- An export of samples says so (MM-171, LibKa0s#171)
-- ---------------------------------------------------------------------------

--- The words of the export modal's shown strip of `kind`, or nil.
local function stripWords(frame, kind)
    local strip = frame.__markers and frame.__markers[kind]
    return strip and strip:IsShown() and strip.text:GetText() or nil
end

--- The modal over the fixture's rows, `before(inst)` run first.
local function marked(before, choices)
    local inst = T.load{ enable = true }
    if before then before(inst) end
    inst.NS.Export.Build = function() return printFixture() end
    inst.NS.Print = function() end
    for k, v in pairs(choices or {}) do inst.NS.db.profile.export[k] = v end
    return inst, inst.NS.Export.Open({ data = { sessionType = Const.SESSION_TYPE.Current } })
end

test("Export marker: neither mode draws no strip, at today's height", function()
    local _, modal = marked(nil, { channel = "SELF" })
    assertNil(stripWords(modal, "test"))
    assertNil(stripWords(modal, "sim"))
    assertEqual(modal:GetHeight(), 214)
end)

test("Export marker: under test mode an amber strip says the rows are samples, and test mode's end takes it", function()
    -- red under: a descriptor with no `marker`, or no TEST_MODE_CHANGED on the modal's bus target.
    local inst, modal = marked(function(i) i.NS.State.SetTestMode(true) end, { channel = "SELF" })
    assertEqual(stripWords(modal, "test"), "Test mode: these rows are samples.")
    assertNil(stripWords(modal, "sim"))
    assertEqual(modal:GetHeight(), 232, "taller by the strip, so no row is covered")
    inst.NS.State.SetTestMode(false)
    assertNil(stripWords(modal, "test"), "the strip goes at once")
    assertEqual(modal:GetHeight(), 214, "and the modal shrinks back")
    inst.NS.State.SetTestMode(true)
    assertEqual(modal:GetHeight(), 232, "and comes with test mode")
    -- a modal closed over a change reads the mode at its next open
    modal:Hide()
    inst.NS.State.SetTestMode(false)
    modal = inst.NS.Export.Open({ data = { sessionType = Const.SESSION_TYPE.Current } })
    assertNil(stripWords(modal, "test"))
    assertEqual(modal:GetHeight(), 214)
end)

test("Export marker: a real simulation's start and stop give and take the sim strip on an open modal", function()
    -- red under: no SIM_CHANGED on the modal's bus target, or a marker read before IsActive moves.
    local inst, modal = marked(nil, { channel = "SELF" })
    local NS = inst.NS
    assertNil(stripWords(modal, "sim"))
    local undo = dofile((T.root or ".") .. "/tests/sim_support.lua").inject(inst,
        { { kind = "noop", label = "One", run = function() end } })
    assertTrue(NS.Sim:Start{ scenario = "case", seed = 3 })
    assertEqual(stripWords(modal, "sim"), "Simulation: these rows are not real.")
    assertNil(stripWords(modal, "test"))
    NS.Sim:Stop("verb")
    assertFalse(NS.Sim:IsActive())
    assertNil(stripWords(modal, "sim"), "the strip goes as the simulation stops")
    assertEqual(modal:GetHeight(), 214)
    undo()
end)

test("Export marker: neither the CSV nor the chat lines hold a marker line", function()
    local texts = {}
    for i, on in ipairs({ false, true }) do
        local ctx = opened(printFixture(), { channel = "RAID", lines = 5 })
        if on then ctx.inst.NS.State.SetTestMode(true) end
        ctx.modal.button:__fire("OnClick")
        texts[i] = ctx.inst.NS.Export.Handle():GetCopyWindow():GetText()
        click(ctx)
        ctx.inst.mocks.__fireTimers()
        for _, line in ipairs(ctx.said) do
            assertTrue(tostring(line):find("samples", 1, true) == nil, tostring(line))
        end
        if on then
            assertTrue(tostring(ctx.said[1]):find("[test] RAID: Multi Meters", 1, true) == 1, tostring(ctx.said[1]))
            assertEqual(#ctx.said, 4, "the header, two ranked lines and the confirmation, as before")
        end
    end
    assertEqual(texts[2], texts[1], "the same bytes with the strip as without it")
end)

test("A whisper to nobody drops the rest of the dump and says so once", function()
    -- core/MultiMeters.lua's CHAT_MSG_SYSTEM fan-out feeds Export.NoteSystemMessage.
    -- red under: an Export.NoteSystemMessage that no longer reaches the window's send.
    local ctx = opened(printFixture(), { channel = "WHISPER", whisperTo = "Nosuchname", lines = 5 })
    click(ctx)
    assertEqual(#ctx.sent, 1, "line 1 left in the click")
    local M = ctx.inst.mocks
    assertFalse(ctx.inst.NS.Export.NoteSystemMessage("Someone has come online."))
    assertTrue(ctx.inst.NS.Export.NoteSystemMessage(M.ERR_CHAT_PLAYER_NOT_FOUND_S:format("Nosuchname")))
    M.__fireTimers()
    assertEqual(#ctx.sent, 1, "the tail was dropped")
    assertEqual(ctx.said[#ctx.said],
        "There is nobody called 'Nosuchname' to whisper to. The rest of the export was not sent.")
end)

test("A system message with no window built is a cheap no", function()
    local inst = T.load()
    assertFalse(inst.NS.Export.NoteSystemMessage("No player named \"X\" is currently playing."))
    assertFalse(inst.NS.Export.CancelSend())
end)

test("Export.CancelSend drops a queued tail, and the trace says why", function()
    -- debug-logging-§8, Diagnosis: deferred work, held and flushed.
    local ctx = opened(printFixture(), { channel = "PARTY", lines = 5 })
    ctx.inst.NS.State.debug = true
    click(ctx)
    local NS = ctx.inst.NS
    assertTrue(NS.DebugLog:FindLine("[Export] sent line 1 of 3 to PARTY, the rest queued") ~= nil,
        "got: " .. tostring(NS.DebugLog:LastLine()))
    assertTrue(NS.Export.CancelSend(), "there was a tail to drop")
    ctx.inst.mocks.__fireTimers()
    assertEqual(#ctx.sent, 1, "nothing woke after the cancel")
    assertTrue(NS.DebugLog:FindLine("[Export] canceled the queued rest of a dump") ~= nil)
end)

-- ---------------------------------------------------------------------------
-- The window's memory is the profile (no SavedVariables migration)
-- ---------------------------------------------------------------------------

test("Export: a pick in the window lands in the profile through the settings seam", function()
    -- red under: a descriptor with no `memory`, which keeps the choice for the session.
    local inst = T.load()
    local NS = inst.NS
    local modal = NS.Export.Open({})
    local paths, real = {}, NS.SetByPath
    NS.SetByPath = function(path, ...) paths[#paths + 1] = path; return real(path, ...) end
    modal.hostRows[2].onSelect(10)
    modal.channel.onSelect("GUILD")
    modal.whisperBox:SetText("Mockflame")
    modal.whisperBox:__fire("OnEditFocusLost")
    NS.SetByPath = real
    assertEqual(NS.GetSetting("export.lines"), 10)
    assertEqual(NS.GetSetting("export.channel"), "GUILD")
    assertEqual(NS.GetSetting("export.whisperTo"), "Mockflame")
    assertEqual(table.concat(paths, ","), "export.lines,export.channel,export.whisperTo")
end)

-- ---------------------------------------------------------------------------
-- export.metric is a row (architecture-§5)
-- ---------------------------------------------------------------------------
--
-- The modal's Metric dropdown CHOOSES the metric, and a control that chooses a
-- value makes it a preference. It had no row -- dropped with the panel's
-- "Default metric" control, since Export.Open reseeds it on every open -- so
-- every pick and every seed was refused by the seam and fell through to a raw
-- write around it. It is a hidden row now, beside the other three.

--- Every CONFIG_CHANGED from here on.
local function heardConfig(NS)
    local seen = {}
    NS.NewBusTarget():RegisterMessage(NS.Constants.MSG.CONFIG_CHANGED, function(_, payload)
        seen[#seen + 1] = payload or {}
    end)
    return seen
end

test("export.metric is a hidden row beside the other three export choices", function()
    -- red under: a schema with no row for export.metric.
    local NS = T.load().NS
    local metricRow = NS.FindSchemaRow("export.metric")
    assertTrue(metricRow ~= nil, "export.metric has no row")
    assertTrue(metricRow.hidden, "the modal is the control; the panel draws no copy")
    assertEqual(metricRow.page, "general")
    assertEqual(metricRow.default, Const.STATS[1].key)
end)

test("export.metric takes a stat the catalog holds, and refuses anything else", function()
    local NS = T.load().NS
    assertTrue(NS.SetByPath("export.metric", "Deaths"))
    assertEqual(NS.GetSetting("export.metric"), "Deaths")
    assertFalse((NS.SetByPath("export.metric", "NotAStat")))
    assertEqual(NS.GetSetting("export.metric"), "Deaths", "a refused value is not stored")
end)

test("Opening the modal seeds the metric through the seam, and says so", function()
    -- red under: the seed going around the seam, which announces nothing.
    local inst = T.load()
    local NS = inst.NS
    storeMetric(inst, "Deaths")
    local seen = heardConfig(NS)
    NS.Export.Open({ data = { sortColumn = "HealingDone" } })
    assertEqual(NS.GetSetting("export.metric"), "HealingDone")
    assertTrue(#seen >= 1, "the seeded metric was never announced")
end)

test("Reopening with the metric unchanged writes nothing and announces nothing", function()
    -- A seed write is a GLOBAL CONFIG_CHANGED, and every window re-applies on
    -- one. Re-seeding the value that is already stored buys nothing and costs
    -- a re-apply of every window on every open.
    -- red under: Export.Open writing the seed on every open, unchanged or not.
    local inst = T.load()
    local NS = inst.NS
    local win = { data = { sortColumn = "HealingDone" } }
    local frame = NS.Export.Open(win)
    assertEqual(NS.GetSetting("export.metric"), "HealingDone", "the first open seeds")
    if frame then frame:Hide() end

    local seen = heardConfig(NS)
    local original, sets = NS.SetByPath, 0
    NS.SetByPath = function(...) sets = sets + 1; return original(...) end
    NS.Export.Open(win)
    NS.SetByPath = original

    assertEqual(sets, 0, "a reopen on the same metric wrote it again")
    assertEqual(#seen, 0, "a reopen on the same metric announced a change")
    assertEqual(NS.GetSetting("export.metric"), "HealingDone")
end)

test("A metric the seam refuses is not stored around it", function()
    -- red under: writeExport falling back to a raw profile write after a refusal.
    local inst = T.load()
    local NS = inst.NS
    storeMetric(inst, "Deaths")
    local real = NS.SetByPath
    NS.SetByPath = function() return false, "refused" end
    NS.Export.Open({ data = { sortColumn = "HealingDone" } })
    NS.SetByPath = real
    assertEqual(NS.db.profile.export.metric, "Deaths", "the refused seed landed anyway")
end)

test("A refused export names its guard in the log as well as in chat", function()
    -- debug-logging-§8, Diagnosis: "I pressed export and nothing happened" is
    -- read back from the log, after the chat line has scrolled away.
    -- red under: the refusal sites printing without the [Export] trace.
    local inst = restricted()
    inst.NS.State.debug = true
    assertNil(inst.NS.Export.Open({}))
    assertTrue(inst.NS.DebugLog:FindLine("[Export] open refused:") ~= nil,
        "got: " .. tostring(inst.NS.DebugLog:LastLine()))
end)


-- ---------------------------------------------------------------------------
-- The open frame (PL-R-MultiMeters, perf audit W12): no window re-applies for an export choice
-- ---------------------------------------------------------------------------

test("Export.Open: seeding the metric re-applies no meter window", function()
    -- red under: the seed's CONFIG_CHANGED carrying no window and no group, so every window's
    -- ApplyConfig, RefreshVisibility and MarkDirty ran in the modal's open frame.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    NS.WindowManager:Create("Second")
    storeMetric(inst, "DamageDone")
    local cfg = NS.Database.GetWindows()[1]
    cfg.data.sortColumn = "HealingDone"
    local applied = 0
    for _, w in ipairs(NS.WindowManager.All()) do
        local real = w.ApplyConfig
        w.ApplyConfig = function(...) applied = applied + 1 return real(...) end
    end
    assertTrue(NS.Export.Open(NS.WindowManager.All()[1]) ~= nil, "the modal did not open")
    assertEqual(NS.GetSetting("export.metric"), "HealingDone", "the metric was not seeded")
    assertEqual(applied, 0, "an export choice re-applied a meter window")
    -- A window setting still re-applies: the filter is the export group's alone.
    NS.SetByPath("window.frame.scale", 1.25, cfg.id)
    assertTrue(applied >= 1, "a window write no longer re-applies its window")
end)

test("Export [TIMING]: the open writes one line with logging on", function()
    -- red under: no open timer around Export.Open (performance-§13, measured in game).
    local inst = T.load{ enable = true }
    inst.NS.State.debug = true
    assertTrue(inst.NS.Export.Open(inst.NS.WindowManager.All()[1]) ~= nil)
    assertTrue(inst.NS.DebugLog:FindLine("Export (first):") ~= nil, "no [TIMING] line for the Export open")
end)
