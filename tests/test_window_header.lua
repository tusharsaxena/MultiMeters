-- tests/test_window_header.lua — modules/Window_Header.lua: the title strip,
-- the column headers, and the segment selector (the sort is in
-- tests/test_window_header_sort.lua).
--
-- Peeled out of tests/test_window.lua alongside the module it mirrors. This is
-- the band across the top of a window and everything the player clicks in it:
-- the padlock and the gear, the title text and its two color modes, the
-- absence of any line under the title (R4-SEP), the header LINE that says which fight is on screen, the
-- per-column header buttons (the arrow that marks the sort is proved in the
-- sort file), the segment picker, the notice text, and the minimize collapse
-- that takes the whole body away and leaves this strip behind, with the fold's
-- mode word placed beside the name by alignment (TS-29, test-sim 2026-12-16).
--
-- The sort itself — which header wears the arrow, what a header click does to
-- the order, and the three rungs of the arrow ladder — was peeled into
-- tests/test_window_header_sort.lua (layout-§1); read that file's header before
-- reading an arrow failure. One thing here is worth knowing before reading a
-- failure: the column-header `place()` closure creates once and
-- dresses on every apply, and the cases at the bottom of this file pin that
-- boundary specifically: a header button is re-pointed and re-labeled, never
-- rebuilt, and a column that goes away is hidden rather than destroyed.
--
-- Rule R3 still binds every case here — no geometry is read back off a cell that
-- has held a meter value — but the cases that PROVE it by poisoning the getters
-- live in tests/test_window.lua with the render loop they drive.
--
-- THE FIXTURE IS DUPLICATED, DELIBERATELY. `scene()` and the group data under it
-- are copied from tests/test_window.lua rather than shared: ~50 lines are
-- cheaper to keep in three places than a fourth file every suite loads and
-- nobody proves anything about.


local T = _G.MULTIMETERS_TEST

local test        = T.test
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local assertNil   = T.assertNil

local CURRENT = 1

local ALPHA = "Player-1-0000000A"
local BETA  = "Player-1-0000000B"

local GROUP = {
    { guid = ALPHA, name = "Alpha", class = "PALADIN", role = "TANK"    },
    { guid = BETA,  name = "Beta",  class = "PRIEST",  role = "HEALER"  },
}

local function src(guid, total, opts)
    opts = opts or {}
    return {
        sourceGUID      = guid,
        name            = opts.name or guid,
        classFilename   = opts.class or "MAGE",
        totalAmount     = total,
        amountPerSecond = opts.rate or 1,
    }
end

--- A loaded instance, a group, a session, and ONE live window instance whose
--- config has been made unconditionally visible and locked.
---
--- Locked matters: an unlocked window implies preview mode (a player
--- positioning a window at a target dummy needs a full grid), and preview data
--- never touches the provider — which would make every case below vacuous.
local function scene(opts)
    opts = opts or {}
    local inst = T.load()
    local NS, mocks = inst.NS, inst.mocks

    mocks.setGroup(GROUP)
    NS.Roster.Refresh()
    mocks.setSession(CURRENT, "*", {
        combatSources = opts.sources or { src(ALPHA, 100), src(BETA, 50) },
        maxAmount     = 100,
        totalAmount   = 150,
    })
    mocks.setSessionDuration(CURRENT, 212)
    if opts.restricted then mocks.setRestricted(true) end

    local cfg = NS.Database.GetWindows()[1]
    cfg.frame.locked  = true
    cfg.visibility    = { dungeon = true, raid = true, arena = true,
                          battleground = true, world = true,
                          hideWhenSolo = false, hideInVehicle = false }
    cfg.data.sortMode = opts.sortMode or "provider"
    -- The shipped default is Overall; these fixtures seed the CURRENT session,
    -- so the window is pointed at it explicitly rather than every case having to
    -- seed two sessions to assert one thing.
    cfg.data.sessionType = CURRENT
    if opts.configure then opts.configure(cfg) end

    local window = NS.Window.New(cfg)
    window:RefreshVisibility()
    return inst, window, cfg
end

test("The header carries a lock and a gear, and the padlock shows the state", function()
    local inst, window, cfg = scene()

    -- The controls live on window.controls now, built by
    -- modules/HeaderControls.lua. Same widgets, same clicks, one owner.
    assertTrue(window.controls.lock ~= nil)
    assertTrue(window.controls.settings ~= nil)
    assertTrue(window.controls.lock:GetScript("OnClick") ~= nil)
    assertTrue(window.controls.settings:GetScript("OnClick") ~= nil)

    -- The padlock's art is whatever resolved: our own texture where the payload
    -- is there, an atlas where the client has one, an ASCII character where it
    -- has neither. Whatever the mechanism, the two states must not look
    -- identical — that is the only thing that makes it a state indicator.
    --
    -- THE TEXTURE PATH IS IN THE FINGERPRINT, and it was not. The collection
    -- ships BOTH halves of this one now (`lock` and `unlock`), so on the art rung
    -- the state is carried by which file is drawn; the atlas rung, which still
    -- has one asset, carries it by desaturating. Alpha carried it too until the
    -- dimming came out — brightness is not a state signal, and an unlocked
    -- padlock at 0.45 read as a half-broken icon beside six full-strength ones.
    -- Reading only the atlas and the alpha meant this case was measuring the one
    -- mechanism the shipped install does not use.
    local function art(button)
        return table.concat({
            tostring(button.tex:GetTexture()),
            tostring(button.tex:GetAtlas()),
            tostring(button.tex.__desaturated),
            tostring(button.glyph:GetText()),
        }, "/")
    end

    cfg.frame.locked = true
    inst.NS.HeaderControls:Apply(window)
    local lockedArt = art(window.controls.lock)

    cfg.frame.locked = false
    inst.NS.HeaderControls:Apply(window)
    assertFalse(art(window.controls.lock) == lockedArt,
        "an open padlock and a closed one must not draw the same art")
end)

test("The padlock toggles THIS window only", function()
    -- Per-window, unlike `/mm lock`, which moves every window at once. A player
    -- clicking a button attached to one window means that one.
    local inst, window, cfg = scene()
    assertTrue(inst.NS.WindowManager:Create("Second"))
    local other = inst.NS.Database.GetWindows()[2]
    other.frame.locked = true
    cfg.frame.locked = true

    window.controls.lock:_run("OnClick")
    assertEqual(cfg.frame.locked, false)
    assertEqual(other.frame.locked, true, "the other window did not move")
end)

test("No line under the title bar, and the title row sits where it did (R4-SEP)", function()
    -- The owner's 2026-11-03 sign-off: no window of any Ka0s addon draws a separator under its
    -- header, like the Ka0s Skin Tester's showroom. The window builds no `frame.divider` (which
    -- LibKa0s's ApplySkin would hide anyway) and the schema carries none of its four rows. The
    -- title, the session line and the control strip keep the shipped 30px bar's midline: since R5-WIN
    -- each is anchored by its middle to the title band at y 0, never against a texture.
    -- red under: re-creating frame.divider, or a schema row on window.header.divider*.
    local inst, window = scene()
    window:ApplyConfig()
    assertNil(window.frame.divider, "the window built a line under its title")
    if inst.NS.ApplySkin then inst.NS.ApplySkin(window.frame) end
    window:ApplyConfig()
    assertNil(window.frame.divider, "a re-skin brought a line under the title back")

    local _, titleRel, _, _, titleY = window.frame.title:GetPoint(1)
    local _, lineRel, _, _, lineY  = window.sessionLine:GetPoint(1)
    assertEqual(titleRel, window.headerBand, "the title is not on the title band")
    assertEqual(lineRel, window.headerBand, "the session line is not on the title band")
    assertEqual(window:TitleBandHeight(), 30, "the band is not the 30px bar")
    assertEqual(titleY, 0, "the title left the 30px bar's midline")
    assertEqual(lineY, 0, "the session line left the 30px bar's midline")

    for _, key in ipairs({ "divider", "dividerThickness", "dividerColor", "dividerColorMode" }) do
        assertNil(inst.NS.FindSchemaRow("window.header." .. key), "window.header." .. key .. " is still a row")
        assertNil(inst.NS.Database.GetWindows()[1].header[key], "a new window stored header." .. key)
    end
end)

-- ---------------------------------------------------------------------------
-- The header line
-- ---------------------------------------------------------------------------

test("The header folds its parts with `..`, and survives a secret piece", function()
    -- Two of the pieces this line can carry come out of NS.Format having been
    -- built from a secret, and a formatted secret is itself secret. `..` is legal
    -- on one; table.concat is the one string operation that RAISES on one -- it
    -- is literally the probe core/CoreSetup.lua uses to detect a secret at all.
    -- red under: joining the line rather than folding it.
    local _, window = scene{ restricted = true, preview = true }
    window:ApplyConfig()
    window:Refresh()

    local line = window.sessionText:GetText()
    assertEqual(type(line), "string")
    assertTrue(#line > 0, "the line said nothing at all")
end)

test("The header line says which fight, and stays out of the way otherwise", function()
    -- The DURATION and the TOTAL were checkboxes and are still gone: the duration
    -- belongs to the segment the picker already names, and the total is a figure
    -- the column under it holds per player.
    --
    -- The segment NAME came back. It was dropped on the argument that it repeated
    -- the window's own title -- true of a window still called "Overall", and false
    -- the moment the player pins a stored segment or renames the window.
    -- red under: putting the duration or the total back into UpdateHeaderText.
    local _, window = scene()
    window:ApplyConfig()
    window:Refresh()

    local line = window.sessionText:GetText() or ""
    assertEqual(line, "Current", "the header names the fight this window is showing")
end)

test("Show segment off leaves the header line blank again", function()
    -- The whole point of it being a setting: a player who keeps the strip tidy
    -- gets the header back the way it was before the line returned.
    -- red under: UpdateHeaderText adding the label unconditionally.
    local _, window, cfg = scene()
    cfg.frame.showSegmentText = false
    window:ApplyConfig()
    window:Refresh()

    assertEqual(window.sessionText:GetText() or "", "",
        "an unticked Show segment must leave nothing behind")
end)

test("The segment name sits LAST, nearest the picker that changes it", function()
    -- The line is right-aligned and the picker is the control immediately to its
    -- right, so the two read as one thing rather than as a caption and an
    -- unrelated button. A notice that fires at the same time goes to its left.
    -- red under: adding the label before RestrictedNotice.
    local _, window = scene{ restricted = true, sortMode = "value" }
    window:ApplyConfig()
    window:Refresh()

    local line = window.sessionText:GetText() or ""
    local notice = line:find("restricted", 1, true)
    local label  = line:find("Current", 1, true)
    assertTrue(notice ~= nil, "got: " .. line)
    assertTrue(label ~= nil, "got: " .. line)
    assertTrue(notice < label, "the segment name must be the rightmost piece, got: " .. line)
end)

test("The restricted notice COUNTS the rows it could not tell apart — #22", function()
    -- ISSUE #22'S REMAINING HALF. Widening the identity key and pairing rows by
    -- position were both measured dead on a live client (see the issue), so the
    -- blanks are permanent and the only thing left to fix is that the player has
    -- no way to learn WHY most of a raid grid is empty. "some rows cannot be told
    -- apart" said it was happening; it never said how much, and at raid size the
    -- answer was most of the grid.
    -- red under: a notice that names no number.
    local _, window = scene{
        restricted = true,
        sortMode   = "value",
        sources    = {
            src(ALPHA, 100, { class = "MAGE" }),
            src(BETA,   50, { class = "MAGE" }),
            src("Player-1-0000000C", 25, { class = "PRIEST" }),
        },
    }
    window:ApplyConfig()
    window:Refresh()

    -- Under R4 (2026-11-23) every other player's row waits, collided or not: three
    -- rows, none of them the local player's, so all three.
    local line = window.sessionText:GetText() or ""
    assertTrue(line:find("restricted", 1, true) ~= nil, "got: " .. line)
    assertTrue(line:find("3 of 3", 1, true) ~= nil,
        "the notice must name how many rows are affected, got: " .. line)
    assertTrue(line:find("blank till combat ends", 1, true) ~= nil,
        "and why they are, got: " .. line)
end)

test("The restricted notice stays a bare word when NOTHING is withheld", function()
    -- A count of zero is not a thing to say. A window whose only column is the sort
    -- column withholds no cell at all (R4), and a notice that talked about blank rows
    -- would be describing a problem the player does not have.
    local _, window = scene{
        restricted = true,
        sortMode   = "value",
        sources    = {
            src(ALPHA, 100, { class = "MAGE" }),
            src(BETA,   50, { class = "PRIEST" }),
        },
        configure  = function(cfg)
            local keep
            for _, column in ipairs(cfg.columns) do
                if column.stat == cfg.data.sortColumn then keep = column end
            end
            cfg.columns = { keep }
        end,
    }
    window:ApplyConfig()
    window:Refresh()

    local line = window.sessionText:GetText() or ""
    assertTrue(line:find("restricted", 1, true) ~= nil, "got: " .. line)
    assertNil(line:find(" of ", 1, true),
        "an unambiguous grid must not carry a count, got: " .. line)
end)

test("The header says the grid was built the restricted way", function()
    -- REPLACES THE FROZEN-SORT NOTICE. The rows have not stopped reordering —
    -- they are the engine's own live ranking. What the player is owed is why a
    -- CELL can be empty: mid-pull the other columns are matched to those rows by
    -- class and spec, because `sourceGUID` is secret and cannot be joined on.
    local _, window = scene{ restricted = true, sortMode = "value" }
    window:ApplyConfig()
    window:Refresh()

    assertTrue(window.sessionText:GetText():find("restricted", 1, true) ~= nil,
        "got: " .. tostring(window.sessionText:GetText()))
end)

test("The header names AMBIGUITY when two rows cannot be told apart", function()
    -- Two players of one class AND one spec: the identity key cannot separate
    -- them, so their secondary cells are left empty rather than filled with a
    -- number that might be the other one's. That is a visible absence and it
    -- needs a reason on the line.
    --
    -- THIS CASE USED TO ASSERT "told apart" and now asserts the count. The
    -- wording changed with issue #22: the old line said the ambiguity was
    -- happening and never how much of the grid it cost, which at raid size was
    -- most of it. The assertion follows the information, not the phrasing.
    local _, window, cfg = scene{
        restricted = true,
        sources = { src(ALPHA, 100, { class = "MAGE" }), src(BETA, 50, { class = "MAGE" }) },
    }
    cfg.header.showSessionName = true
    window:ApplyConfig()
    window:Refresh()

    local line = window.sessionText:GetText() or ""
    assertTrue(line:find("2 of 2", 1, true) ~= nil, "got: " .. line)
    assertTrue(line:find("blank till combat ends", 1, true) ~= nil, "got: " .. line)
end)

test("The notice names the waiting rows in one sentence, whatever their share (R4)", function()
    -- Issue #22 split the sentence at a quarter of the grid. Under R4 the count is
    -- every other player's row, so the cause is one fact and the sentence is one.
    -- red under: the old "share a class and spec" wording below a quarter.
    local _, window = scene()
    local rows = {}
    for i = 1, 9 do rows[i] = {} end
    window.aggregate = { identityMode = true, ambiguous = true, ambiguousRows = 2, rows = rows }
    local few = window:RestrictedNotice(false)
    assertTrue(few:find("2 of 9 blank till combat ends", 1, true) ~= nil, "got: " .. few)
    window.aggregate.ambiguousRows = 8
    local many = window:RestrictedNotice(false)
    assertTrue(many:find("8 of 9 blank till combat ends", 1, true) ~= nil, "got: " .. many)
end)

test("The header line carries no 'Test' while the strip shows (the strip is the marker)", function()
    -- preview-mode's *Where the strip sits* (MUST, v2.110.0): the title bar carries no mode word
    -- while the strip shows. This case pinned the session-line `Test` beside the strip (owner-marked
    -- 2026-10-23, under v2.87.0's SHOULD NOT); it now pins the v2.110.0 rule (AD-88-MM review).
    -- red under: UpdateHeaderText adding L["Test"] without asking whether the strip shows.
    local inst, window = scene()
    inst.NS.State.SetTestMode(true)
    window:Refresh()
    assertTrue(window.testStrip:IsShown(), "the strip is the marker")
    local line = window.sessionText:GetText() or ""
    assertTrue(line:find("Test", 1, true) == nil, "the session line repeated the strip: " .. line)
    -- Where no strip can show the line keeps its word: tests/test_window.lua, no Widgets library.
end)

test("Test data never reaches the provider", function()
    local inst, window = scene()
    inst.NS.State.SetTestMode(true)
    inst.mocks.resetMeterCalls()
    window:Refresh()

    assertEqual(inst.mocks.__meter.calls.GetCombatSessionFromType or 0, 0)
    assertTrue(#window.pool.active > 2, "and the grid is full, which is the point")
end)

test("UNLOCKING A WINDOW NO LONGER TURNS TEST DATA ON", function()
    -- The first bug reported against the addon. A fresh install ships unlocked,
    -- so the very first login showed placeholder rows, and no amount of
    -- unchecking "Preview mode" cleared them — the lock was forcing it back on.
    -- Three controls each did two things; each now does one.
    -- red under: `return State.testMode or not self.locked`.
    local inst, window, cfg = scene()
    cfg.frame.locked = false
    window:ApplyConfig()

    assertFalse(window:IsTest(), "an unlocked window shows REAL data")
    inst.mocks.resetMeterCalls()
    window:Refresh()
    assertTrue((inst.mocks.__meter.calls.GetCombatSessionFromType or 0) > 0,
        "and therefore reads the meter")
end)

-- ---------------------------------------------------------------------------
-- The segment selector
-- ---------------------------------------------------------------------------

--- A scene whose client is holding two stored segments.
local function withSegments(opts)
    opts = opts or {}
    local inst, window, cfg = scene(opts)
    inst.mocks.setAvailableSessions{
        { sessionID = 4, name = "Bribed Guard", durationSeconds = 22 },
        { sessionID = 5, name = "Bribed Guard", durationSeconds = 17 },
    }
    return inst, window, cfg
end

--- Open the skinned segment menu and answer the rows it was handed.
local function openRows(inst, window)
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0", true)
    local real, rows = W.ContextMenu, nil
    W.ContextMenu = function(_, r) rows = r end
    local opened = window:OpenSegmentMenu()
    W.ContextMenu = real
    assertTrue(opened, "the menu must actually open")
    return rows
end

--- Pick a row of the skinned segment menu, as a click on it does.
local function pickSegmentRow(rows, n)
    rows[n].onClick(rows[n].value, rows[n])
end

test("Segment menu: a title, stored segments first, a divider, Current/Overall, then Insights", function()
    -- The reason to open this menu at all is almost always to look back at a
    -- fight that just ended, so the fights come first.
    local inst, window = withSegments()
    local rows = openRows(inst, window)
    assertEqual(#rows, 8)
    assertEqual(rows[1].title, true, "the row naming the menu")
    assertEqual(rows[1].label, inst.NS.L["Segment"])
    assertEqual(rows[4].divider, true)
    assertEqual(rows[5].label, inst.NS.L["Current"])
    assertEqual(rows[6].label, inst.NS.L["Overall"])
    -- Issue #61: a divider, then the Insights action on this window's segment.
    assertEqual(rows[7].divider, true)
    assertEqual(rows[8].label, inst.NS.L["Insights"])
end)

test("Segment menu: without the library the client's menu keeps its title and divider", function()
    -- The one install the client's menu still serves (the owner's U-21 took it off the restriction).
    -- red under: the fallback dropped, which leaves a library-less click with no menu at all.
    local inst, window = withSegments()
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0", true)
    local real = W.ContextMenu
    W.ContextMenu = nil
    local opened = window:OpenSegmentMenu()
    W.ContextMenu = real
    assertTrue(opened, "the menu must actually open")

    local menu = inst.mocks.__lastMenu
    local kinds = {}
    for _, e in ipairs(menu.entries) do kinds[#kinds + 1] = e.kind end
    assertEqual(table.concat(kinds, ","), "title,button,button,divider,button,button,divider,button")
    menu:Nth("button", 2).callback()
end)

test("Segment menu: an entry is labeled with its name AND its duration", function()
    local inst, window = withSegments()
    assertEqual(openRows(inst, window)[2].label, "Bribed Guard   0:22")
end)

test("Segment menu: picking a segment pins it and marks the window dirty", function()
    local inst, window, cfg = withSegments()
    local rows = openRows(inst, window)
    window.dirty = false

    pickSegmentRow(rows, 3)
    assertEqual(cfg.data.sessionID, 5, "the SECOND stored segment, not the first")
    assertEqual(window.dirty, true, "a pinned segment has to redraw to take effect")
end)

test("Segment menu: picking Current CLEARS the pin", function()
    -- Picking "Current" out of a menu that is showing a stored fight means "stop
    -- showing that fight". Leaving the id set would make the choice do nothing.
    -- red under: SetSessionType writing sessionType without clearing sessionID.
    local inst, window, cfg = withSegments()
    window:SetSegment(4)

    pickSegmentRow(openRows(inst, window), 5)

    assertEqual(cfg.data.sessionID, inst.NS.Constants.NO_SEGMENT)
    assertEqual(cfg.data.sessionType, inst.NS.Constants.SESSION_TYPE.Current)
end)

test("Segment menu: with no menu API the click is refused, not an error", function()
    local inst, window = withSegments()
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0", true)
    local real = W.ContextMenu
    W.ContextMenu = nil   -- no library: the one install the client's menu still serves
    inst.mocks.MenuUtil = nil
    local opened = window:OpenSegmentMenu()
    W.ContextMenu = real
    assertFalse(opened)
end)

test("Segment: a pinned segment is READ, not merely stored", function()
    -- The whole point. red under: an aggregator that ignores pass.sessionID,
    -- which would leave the header claiming a segment while the grid showed the
    -- live pull.
    local inst, window, cfg = withSegments()
    inst.mocks.setSession(4, "*", {
        combatSources = { src(ALPHA, 999) }, maxAmount = 999, totalAmount = 999,
    })
    cfg.data.sessionID = 4
    inst.mocks.resetMeterCalls()

    window:Refresh()
    assertEqual(inst.mocks.__meter.calls.GetCombatSessionFromID ~= nil, true,
        "the pinned segment was never read")
end)

test("Segment: the header names the pinned segment rather than lying `Current`", function()
    local _, window, cfg = withSegments()
    cfg.data.sessionID = 4
    assertEqual(window:SessionLabel(false), "Bribed Guard   0:22")

    cfg.data.sessionID = 0
    assertEqual(window:SessionLabel(false), "Current",
        "and with no pin it goes back to naming the session type")
end)

test("Segment: a stale pin is dropped on the next refresh", function()
    -- sessionID is persisted, so a window can come back from a reload or a meter
    -- reset still pointed at a segment the client has discarded. A stale id does
    -- not error — it silently reads an empty session, which looks like a broken
    -- addon.
    -- red under: removing the DropStaleSegment call from Refresh.
    local _, window, cfg = withSegments()
    cfg.data.sessionID = 99

    window:Refresh()
    assertEqual(cfg.data.sessionID, 0, "a segment the client no longer holds must be forgotten")
end)

test("Segment: a LIVE pin survives the staleness check", function()
    local _, window, cfg = withSegments()
    cfg.data.sessionID = 5
    window:Refresh()
    assertEqual(cfg.data.sessionID, 5)
end)

test("Segment: with no provider the pin is left alone rather than rewritten", function()
    -- No provider is a broken install, not a stale segment. Dropping the pin
    -- there would quietly rewrite the player's setting because of our load order.
    local inst, window, cfg = withSegments()
    cfg.data.sessionID = 4
    inst.NS.Provider = nil
    window:DropStaleSegment()
    assertEqual(cfg.data.sessionID, 4)
end)

test("Segment: the session line takes NO mouse", function()
    -- It used to be a 220px Button so its text could be right-justified inside
    -- it, which put an invisible click target across the middle of the header: it
    -- glowed red on hover and opened the segment menu from a patch of empty title
    -- bar. The strip's segment control is the visible route to the same menu.
    -- red under: CreateFrame("Button") with an OnClick and a highlight texture.
    local _, window = withSegments()
    assertTrue(window.sessionLine ~= nil)
    assertTrue(window.sessionLine.GetScript == nil
        or window.sessionLine:GetScript("OnClick") == nil,
        "the session line is clickable again")
    assertTrue(window.sessionLine.__highlightTexture == nil,
        "the session line still carries a hover highlight")
    -- The text still rides on it: a line positioned separately from the frame it
    -- is justified inside drifts the first time either moves.
    assertEqual(window.sessionText.__allPoints, window.sessionLine)
end)

-- ---------------------------------------------------------------------------
-- Sorting from the column headers
-- ---------------------------------------------------------------------------

test("Column headers are BUTTONS carrying the full stat label, left-aligned", function()
    -- A player reading "AVD" has to remember what it stood for. The header is
    -- read far less often than the numbers under it, so the space is worth it.
    local inst, window = scene{ configure = function(c)
        c.columns = {
            { stat = "DamageDone", enabled = true },
            { stat = "AvoidableDamageTaken", enabled = true },
        }
    end }
    local L = inst.NS.L

    local name, damage, avoidable = window.columnHeaders[1], window.columnHeaders[2],
        window.columnHeaders[3]
    assertEqual(name.text:GetText(), L["Player"])
    assertEqual(damage.text:GetText(), L["Damage"], "the full label, not DMG")
    assertEqual(avoidable.text:GetText(), L["Avoidable"],
        "the one stat whose full label does not fit a column")
    assertEqual(damage.text:GetJustifyH(), "LEFT")
    assertTrue(damage:GetScript("OnClick") ~= nil, "a header has to be clickable to sort")
end)

test("Test mode: the strip is the marker; the fold's TEST MODE word only when minimized", function()
    -- OWNER_SCOPE 2026-10-23: the amber strip under the title says TEST MODE, so
    -- the title saying it too was the same word twice. The word stays only where
    -- the strip cannot be seen: a minimized window (the strip goes with the body),
    -- where it is the fold's mode marker (LibKa0s v1.134.0 WidgetsHeader 6, plan call C6,
    -- FF-3), in the strip's own color; and a load without the Widgets library
    -- (tests/test_window.lua), where the title still carries it.
    -- red under: no `spec.marker` on the window's fold, a marker whose mode ignores test mode,
    -- or a title that still carries the word beside the marker.
    local inst, window, cfg = scene()
    local NS = inst.NS
    local function inTitle()
        return window.frame.title:GetText():find("TEST MODE", 1, true) ~= nil
    end
    local function hasWord()
        return window.fold:MarkerShown()
    end
    assertTrue(window.fold ~= nil, "the window has a fold")
    assertFalse(hasWord())

    inst.NS.State.SetTestMode(true)
    assertTrue(window.testStrip ~= nil and window.testStrip:IsShown(), "the strip is the marker")
    assertFalse(hasWord(), "the title repeated the strip's word")
    assertFalse(inTitle())

    -- ApplyMinimized ALONE, with the config written directly. The minimize
    -- control writes through NS.SetByPath, whose CONFIG_CHANGED re-runs
    -- ApplyConfig -> ApplyHeader -> ApplyTitle before ApplyMinimized is reached,
    -- which would hide a missing ApplyTitle call in ApplyMinimized itself.
    cfg.frame.minimized = true
    window:ApplyMinimized()
    assertFalse(window.testStrip:IsShown(), "the strip goes with the body")
    assertTrue(hasWord(), "a minimized window in test mode must still say so")
    local marker = window.fold:Marker()
    assertEqual(marker:GetText(), NS.L["TEST MODE"], "the word")
    assertFalse(inTitle(), "the word is the fold's, never the title's")
    local r, g, b, a = marker:GetTextColor()
    local tr, tg, tb = NS.Skin.Color("strip.test")
    assertTrue(math.abs(r - tr) < 1e-6 and math.abs(g - tg) < 1e-6 and math.abs(b - tb) < 1e-6 and a == 1,
        "and it must be the test strip's own color, at full strength")

    cfg.frame.minimized = false
    window:ApplyMinimized()
    assertTrue(window.testStrip:IsShown(), "the strip returns on expand")
    assertFalse(hasWord(), "the word goes when the strip returns")

    -- The same round trip through the minimize control, the player's route.
    window.controls.minimize:_run("OnClick")
    assertEqual(cfg.frame.minimized, true)
    window:ApplyConfig()
    assertTrue(hasWord(), "collapsed from the control, test mode on")
    window.controls.minimize:_run("OnClick")
    assertEqual(cfg.frame.minimized, false)
    window:ApplyConfig()
    assertFalse(hasWord(), "expanded from the control")

    inst.NS.State.SetTestMode(false)
    assertFalse(hasWord())
    window.controls.minimize:_run("OnClick")
    window:ApplyConfig()
    assertFalse(hasWord(), "no word when test mode is off, minimized")
end)

test("Test mode: the fold's word sits beside the name by alignment, and follows a rename", function()
    -- TS-29 (docs/test-sim/2026-12-16/): PlaceFoldMarker lays the word after the name for LEFT and
    -- CENTER and before it for RIGHT, at the name's width plus the 12 px gap, so it never runs under
    -- the controls; WIN-65 walks the same steps in game. The same holds for SIM in a session.
    -- red under: a PlaceFoldMarker that anchors to the title's span regardless of its justify.
    local WANT = { LEFT = { "LEFT", "LEFT", 1, 0 }, CENTER = { "LEFT", "CENTER", 0.5, 0 },
                   RIGHT = { "RIGHT", "RIGHT", -1, 0 } }
    local function check(window, cfg, word, tag)
        for _, align in ipairs({ "LEFT", "CENTER", "RIGHT" }) do
            cfg.header.align = align
            window:ApplyConfig()
            assertTrue(window.fold:MarkerShown(), tag .. align .. ": the word shows")
            local marker, title = window.fold:Marker(), window.frame.title
            assertEqual(marker:GetText(), word, tag .. align .. ": the word")
            local w = title:GetStringWidth()
            assertTrue(type(w) == "number" and w > 0, tag .. align .. ": the name has a width")
            local p, rel, rp, x = marker:GetPoint(1)
            local want = WANT[align]
            assertEqual(p, want[1], tag .. align .. ": the marker's point")
            assertTrue(rel == title, tag .. align .. ": anchored to the title")
            assertEqual(rp, want[2], tag .. align .. ": the title's point")
            local gap = align == "RIGHT" and -12 or 12
            assertTrue(math.abs(x - (want[3] * w + gap)) < 1e-6,
                ("%s%s: x %s, want %s"):format(tag, align, tostring(x), tostring(want[3] * w + gap)))
        end
        cfg.header.align = "LEFT"
        local before = window.frame.title:GetStringWidth()
        cfg.name = cfg.name .. " With A Longer Name"
        window:ApplyConfig()
        local after = window.frame.title:GetStringWidth()
        assertTrue(after > before, tag .. "the rename widened the name")
        local _, _, _, x = window.fold:Marker():GetPoint(1)
        assertTrue(math.abs(x - (after + 12)) < 1e-6, tag .. "the word followed the rename")
    end

    local inst, window, cfg = scene()
    inst.NS.State.SetTestMode(true)
    cfg.frame.minimized = true
    check(window, cfg, inst.NS.L["TEST MODE"], "test ")
    inst.NS.State.SetTestMode(false)

    local sinst = T.load{ enable = true }
    local S = dofile((T.root or ".") .. "/tests/sim_support.lua")
    local undo = S.inject(sinst, { { kind = "noop", label = "One", run = function() end } })
    assertTrue(sinst.NS.Sim:Start{ scenario = "case", seed = 3 }, "the session did not start")
    local sw = sinst.NS.WindowManager.All()[1]
    sw.config.frame.minimized = true
    check(sw, sw.config, sinst.NS.L["SIM"], "sim ")
    sinst.NS.Sim:Stop()
    undo()
end)

test("A stored header.show = false draws the title bar anyway, test strip and all", function()
    -- The owner's ruling D3 (2026-12-14): the title bar can no longer be hidden. Nothing reads
    -- the retired key (migrations[29] prunes it), so the title, the band and the drag strip draw.
    -- red under: ApplyTitle or ApplyHeaderStrip still hiding on `header.show == false`.
    local inst, window = scene{ configure = function(c) c.header.show = false end }
    inst.NS.State.SetTestMode(true)
    assertTrue(window.testStrip ~= nil and window.testStrip:IsShown())
    assertTrue(window.frame.title:IsShown(), "the title is hidden")
    assertTrue(window.headerBG:IsShown(), "the title bar's background is hidden")
    assertTrue(window.dragBar:IsShown(), "the drag strip is hidden")
    assertEqual(window:TitleBandHeight(), 30, "the band is not the shipped 30px")
end)

test("Building a window sets no text on a fontless FontString", function()
    -- THE BUG THAT BROKE THE LOAD. A FontString has no font until SetFont is
    -- called, and SetText on one answers `FontString:SetText(): Font not set` —
    -- at BuildFrame, which took the whole addon down before a single window
    -- existed. The harness models the client's rule now, so this case is the
    -- whole build path run under it.
    -- red under: SetText on a glyph in Attach, before the first Apply.
    local inst = T.load()
    local cfg = inst.NS.Database.GetWindows()[1]

    local ok, err = pcall(inst.NS.Window.New, cfg)
    assertTrue(ok, "building a window raised: " .. tostring(err))

    -- And the glyphs did get their text, once they had a font to draw it with.
    local window = inst.NS.Window.New(cfg)
    inst.NS.HeaderControls:Apply(window)
    -- One of the two draws, never neither: an atlas if the client has one, an
    -- ASCII character if it does not.
    assertTrue(window.controls.settings.tex:IsShown() or window.controls.settings.glyph:IsShown(),
        "the gear must draw something")
    assertTrue(window.controls.lock.tex:IsShown() or window.controls.lock.glyph:IsShown(),
        "and the padlock too")
end)

test("Header art falls back to ASCII on a client with none of the atlases", function()
    -- THE TWO FAILURES THIS GUARDS. Texture paths that do not exist draw nothing
    -- and raise nothing; Unicode glyphs the game font lacks draw a replacement
    -- box. Both were shipped, and both were invisible to every test, because the
    -- art was named at authoring time and never asked about.
    -- red under: SetAtlas / SetText with no existence check.
    local inst = T.load()
    -- Our own art goes first in the ladder, so it has to be taken away before
    -- the rung under test is reachable at all. tests/test_headercontrols.lua
    -- covers the ladder in full; this case stays because it is the one that
    -- names the two failures the ladder exists for.
    inst.mocks.setTextureLoadable(
        "Interface\\AddOns\\MultiMeters\\libs\\LibKa0s\\media\\icons\\settings", false)
    inst.mocks.setAtlases({})          -- a client with no matching atlas at all
    local window = inst.NS.Window.New(inst.NS.Database.GetWindows()[1])
    inst.NS.HeaderControls:Apply(window)

    assertFalse(window.controls.settings.tex:IsShown(), "no atlas resolved")
    assertTrue(window.controls.settings.glyph:IsShown(), "so the ASCII fallback draws")
    local text = window.controls.settings.glyph:GetText()
    assertTrue(text ~= nil and text ~= "", "and it is not empty")
end)

test("Header art prefers an atlas where the client has one", function()
    local inst = T.load()
    inst.mocks.setAtlases({ ["GM-icon-settings"] = true })
    local window = inst.NS.Window.New(inst.NS.Database.GetWindows()[1])
    inst.NS.HeaderControls:Apply(window)

    assertTrue(window.controls.settings.tex:IsShown(), "the atlas wins when it exists")
    assertFalse(window.controls.settings.glyph:IsShown())
end)

test("Column headers take their own font, not the cells'", function()
    -- They used to borrow the font PATH and size from `text` and the outline and
    -- color from `header`, so changing the cell font silently restyled the
    -- headers and nothing could make the strip differ from the numbers beneath.
    -- red under: reading textCfg.font / textCfg.size in ApplyColumnHeaders.
    local _, window = scene{ configure = function(c)
        c.text.size = 9
        c.columnHeader.size = 21
        c.columnHeader.outline = "THICKOUTLINE"
    end }
    window:ApplyColumnHeaders()

    local _, size, flags = window.columnHeaders[1].text:GetFont()
    assertEqual(size, 21, "the header took the cell text size")
    assertEqual(flags, "THICKOUTLINE", "the header took its outline from somewhere else")
end)

test("Column headers have their own color and background", function()
    -- The strip has never had a backdrop, so the setting is new capability and
    -- defaults transparent — an existing window must look identical.
    -- red under: tinting from header.color, or no headerBg texture at all.
    local _, window = scene{ configure = function(c)
        c.header.color = { r = 0, g = 1, b = 0, a = 1 }
        c.columnHeader.color = { r = 1, g = 0, b = 0, a = 1 }
        c.columnHeader.colorFromSkin = false   -- the player's own color, off the skin
        c.columnHeader.bgColor = { r = 0, g = 0, b = 1, a = 0.5 }
        -- The player's own band, off the skin. Until smoke round 1 (SR-L4) this case passed on Ka0s
        -- Default's white `list.header.bg` by coincidence, its blue channel being 1 as well; the band
        -- is black .35 now, so the swatch is only drawn with the companion off.
        c.columnHeader.bgColorFromSkin = false
    end }
    window:ApplyColumnHeaders()

    local r, g = window.columnHeaders[1].text:GetTextColor()
    assertEqual(r, 1, "the header label took the title strip's color")
    assertEqual(g, 0, "the header label took the title strip's color")

    local bg = window.headerBg.__colorTexture
    assertTrue(bg ~= nil, "the header strip has no backdrop texture")
    assertEqual(bg[3], 1, "the backdrop did not take the configured color")
end)

test("Per-statistic mode leaves the Player header white, not the sort column's color", function()
    -- The Player column labels the NAMES, not a statistic, so there is no stat
    -- color for it to take. It was taking one anyway: its fallback resolved
    -- through windowStat() -- the sort column -- so "Player" came out red on a
    -- damage-sorted window and changed color whenever the sort moved.
    -- red under: `button.text:SetTextColor(hr, hg, hb, ha)` for the name column.
    local inst, window, cfg = scene{ configure = function(c)
        c.columnHeader.colorMode = "stat"
    end }
    cfg.data.sortColumn = "DamageDone"
    window:ApplyColumnHeaders()

    local byKey = {}
    for _, button in ipairs(window.columnHeaders or {}) do byKey[button.mmKey] = button end

    local nr, ng, nb = byKey["name"].text:GetTextColor()
    assertEqual(nr, 1, "the Player header must be white in per-statistic mode")
    assertEqual(ng, 1, "the Player header must be white in per-statistic mode")
    assertEqual(nb, 1, "the Player header must be white in per-statistic mode")

    -- The stat columns still take their own colors, which is the whole feature.
    local dr, dg, db = byKey["DamageDone"].text:GetTextColor()
    local want = inst.NS.Constants.STAT_COLORS["DamageDone"]
    assertEqual(dr, want[1], "the Damage header lost its own statistic color")
    assertEqual(dg, want[2], "the Damage header lost its own statistic color")
    assertEqual(db, want[3], "the Damage header lost its own statistic color")
end)

test("The Player header's sort arrow is white too, in per-statistic mode", function()
    -- Sorting by name puts the arrow on the Player header, where it was drawn
    -- from the same stat-resolved fallback the label was -- so the arrow stayed
    -- red over a label that is no longer red.
    -- red under: the arrow branches reading `hr, hg, hb` instead of the
    -- per-header color.
    local _, window = scene{ configure = function(c)
        c.columnHeader.colorMode = "stat"
    end }
    window:SortByColumn("name")
    window:ApplyColumnHeaders()

    local nameButton
    for _, button in ipairs(window.columnHeaders or {}) do
        if button.mmKey == "name" then nameButton = button end
    end
    assertTrue(nameButton ~= nil, "the Player header must exist as a button")

    local r, g, b
    if nameButton.arrowTex:IsShown() then
        local c = nameButton.arrowTex.__vertexColor
        assertTrue(c ~= nil, "the shown arrow texture was never tinted")
        r, g, b = c[1], c[2], c[3]
    else
        r, g, b = nameButton.arrow:GetTextColor()
    end
    assertEqual(r, 1, "the Player header's sort arrow must match its white label")
    assertEqual(g, 1, "the Player header's sort arrow must match its white label")
    assertEqual(b, 1, "the Player header's sort arrow must match its white label")
end)

-- ---------------------------------------------------------------------------
-- Minimize (issue #6)
-- ---------------------------------------------------------------------------
--
-- Review found this had ZERO behavioral coverage: ApplyMinimized could be made
-- a no-op and the suite stayed green, on the headline addition of the change.
-- Everything below is a property somebody would notice in game and nothing
-- offline was checking.

test("Minimize hides everything below the title bar", function()
    -- Four things hang there, not one. The body carries the rows, but the
    -- column-header strip, the notice and the grip are parented to the FRAME --
    -- so hiding the body alone leaves three of them drawn over a collapsed
    -- window.
    -- red under: hiding self.body and nothing else.
    local _, window, cfg = scene()
    cfg.frame.minimized = true
    window:ApplyConfig()

    assertEqual(window.body:IsShown(), false, "the rows are still there")
    if window.headerFrame then
        assertEqual(window.headerFrame:IsShown(), false, "the column headers are still there")
    end
    if window.grip then assertEqual(window.grip:IsShown(), false, "the grip is still there") end
end)

test("Minimize actually shrinks the window", function()
    -- Hiding the children left a full-height empty frame sitting there, which is
    -- not what "collapse to the title bar" means to anyone looking at it.
    -- red under: hiding children without changing the frame's height.
    local _, window, cfg = scene()
    window:ApplyConfig()

    -- Expanded, the visible frame takes its height by being pinned to BOTH
    -- corners of the anchor -- it is never explicitly sized, which is why its
    -- recorded height is 0 and cannot be the thing asserted on.
    local function pinnedToBottom(frame)
        for _, p in ipairs(frame.__points or {}) do
            if p.point == "BOTTOMRIGHT" then return true end
        end
        return false
    end
    assertTrue(pinnedToBottom(window.frame), "expanded, the frame spans the anchor")

    cfg.frame.minimized = true
    window:ApplyConfig()
    assertFalse(pinnedToBottom(window.frame),
        "collapsed, the frame must stop spanning the anchor")
    assertTrue((window.frame.__h or 0) > 0, "and take the title bar's height instead")

    cfg.frame.minimized = false
    window:ApplyConfig()
    assertTrue(pinnedToBottom(window.frame), "expanding re-pins it")
end)

test("Minimize leaves the STORED height alone, so expanding restores it", function()
    -- The anchor is deliberately not resized: doing so fires onSizeChanged,
    -- which writes pendingWidth/pendingHeight, and SaveSize persists whatever is
    -- pending on the next resize-stop -- so a collapsed height would leak into
    -- frame.height and the window would never come back to the size chosen.
    -- red under: collapsing by resizing self.anchor.
    local _, window, cfg = scene()
    local stored = cfg.frame.height

    cfg.frame.minimized = true
    window:ApplyConfig()
    assertEqual(cfg.frame.height, stored, "the collapse rewrote the stored height")

    cfg.frame.minimized = false
    window:ApplyConfig()
    assertEqual(cfg.frame.height, stored)
    assertEqual(window.body:IsShown(), true, "expanding did not bring the rows back")
end)

test("A collapsed window does not aggregate or render", function()
    -- THE COST CLAIM, and it needed two clauses rather than one. ShouldPoll
    -- covers the polling half of the tick; onUpdate takes an early branch on
    -- `dirty`, and every meter message sets that flag -- so without the guard in
    -- Refresh the whole aggregate-and-render ran for a hidden body all fight.
    -- red under: removing either clause.
    local inst, window, cfg = scene()
    cfg.frame.minimized = true
    window:ApplyConfig()

    local built = 0
    local realBuild = inst.NS.Aggregator.Build
    inst.NS.Aggregator.Build = function(...) built = built + 1 return realBuild(...) end

    window:MarkDirty()
    window:Refresh()
    assertEqual(window:ShouldPoll(), false, "a collapsed window still polls")
    assertEqual(built, 0, "a collapsed window still aggregated")

    inst.NS.Aggregator.Build = realBuild
end)

test("A collapsed window keeps the notice hidden", function()
    -- Refresh puts the "waiting for combat data" line back whenever there is
    -- nothing to draw, so hiding it once at collapse time was not enough.
    local _, window, cfg = scene()
    cfg.frame.minimized = true
    window:ApplyConfig()
    window:Refresh()
    assertEqual(window.notice:IsShown(), false, "the notice came back over a collapsed window")
    assertFalse(window.empty ~= nil and window.empty:IsShown(), "the empty state came back over a collapsed window")
end)

-- The grip has two authors, the lock (ApplyLock) and the collapse, and whichever runs last
-- wins, so both ask the same question. Pinned before the collapse moved onto LibKa0s' fold
-- (MM-137, LibKa0s#137), so the handover keeps its behavior on the library's helper.

test("Minimize and the lock agree on the grip, whichever runs last", function()
    -- red under: ApplyLock showing the grip for an unlocked window without asking about the
    -- collapse, or an expand showing it without asking about the lock.
    local _, window, cfg = scene()
    cfg.frame.locked = false
    window:ApplyConfig()
    assertTrue(window.grip ~= nil, "the window has no grip to hand over")
    assertEqual(window.grip:IsShown(), true, "an unlocked, expanded window shows its grip")

    cfg.frame.minimized = true
    window:ApplyConfig()
    assertEqual(window.grip:IsShown(), false, "a collapse leaves the grip")
    window:ApplyLock()
    assertEqual(window.grip:IsShown(), false, "the lock's pass brought the grip back over a collapse")

    cfg.frame.locked = true
    cfg.frame.minimized = false
    window:ApplyConfig()
    assertEqual(window.grip:IsShown(), false, "expanding a locked window showed its grip")
    window:ApplyMinimized()
    assertEqual(window.grip:IsShown(), false, "a second expand pass showed a locked window's grip")
end)

test("Minimize keeps the window's anchor and top edge where they were", function()
    -- The collapse unpins the frame from the anchor's bottom, never from its top: the title bar
    -- must not move. red under: a fold resizing the anchor, or re-pinning from the bottom.
    local _, window, cfg = scene()
    window:ApplyConfig()
    local w, h = window.anchor:GetSize()
    cfg.frame.minimized = true
    window:ApplyConfig()
    local w2, h2 = window.anchor:GetSize()
    assertEqual(w2, w, "the collapse resized the anchor's width")
    assertEqual(h2, h, "the collapse resized the anchor's height")
    local top = false
    for _, p in ipairs(window.frame.__points or {}) do
        if p.point == "TOPLEFT" then top = true end
    end
    assertTrue(top, "the collapsed frame lost its top-left pin")
end)

-- ---------------------------------------------------------------------------
-- The header's four text controls
-- ---------------------------------------------------------------------------

test("Header ships GameFontNormal spelled out: 12px, flags From skin, a 1/-1 shadow", function()
    -- Ka0s DPS Race's title bar draws its title in GameFontNormal (Friz Quadrata,
    -- 12px, unoutlined, shadowed) and the two headers are compared side by side.
    -- The size was always 12; the OUTLINE is what made this one read larger.
    -- Since LibKa0s v1.82.0 (ruling D-07) the flags ship From skin: the Skin tab's Font outline,
    -- All text by default, outlines the title; Off gives back the unoutlined GameFontNormal.
    -- red under: header.outline not "@skin" or header.shadow = false in defaults/Profile.lua.
    local _, window, cfg = scene()
    assertEqual(cfg.header.size, 12)
    assertEqual(cfg.header.outline, "@skin")
    for _, fs in ipairs({ window.frame.title, window.sessionText }) do
        assertEqual(fs.__font.size, 12, "the header line is not 12px")
        assertEqual(fs.__font.flags, "OUTLINE", "From skin under All text is not outlined")
        assertEqual(fs.__shadow[1], 1, "the header line has no shadow")
        assertEqual(fs.__shadow[2], -1)
    end
end)

test("Header shadow reaches every line of the strip", function()
    -- The cell text has had a shadow all along and the other three surfaces had
    -- not, so a player styling a window had to discover which of the four had
    -- grown which control. All four carry the same four now.
    -- red under: setting the header font without its shadow.
    local _, window, cfg = scene()
    cfg.header.shadow = true
    cfg.header.shadowFromSkin = false   -- the player's own shadow, off the skin
    window:ApplyConfig()

    assertEqual(window.frame.title.__shadow[1], 1, "the title has no shadow")
    assertEqual(window.frame.title.__shadow[2], -1)
    assertEqual(window.sessionText.__shadow[1], 1, "the session line has no shadow")

    cfg.header.shadow = false
    window:ApplyConfig()
    assertEqual(window.frame.title.__shadow[1], 0, "the shadow did not come off")
end)

test("Column header shadow is its OWN setting, not the header's", function()
    -- The two strips are separate groups precisely so they can differ; a shared
    -- shadow would undo half of that.
    -- red under: reading header.shadow for the column labels.
    local _, window, cfg = scene()
    cfg.header.shadow       = false
    cfg.columnHeader.shadow = true
    cfg.header.shadowFromSkin, cfg.columnHeader.shadowFromSkin = false, false   -- off the skin
    window:ApplyConfig()

    local button = window.columnHeaders and window.columnHeaders[1]
    assertTrue(button ~= nil, "no column header was built")
    assertEqual(button.text.__shadow[1], 1)
    assertEqual(window.frame.title.__shadow[1], 0,
        "the title took the column strip's shadow")
end)

test("The header's text answers its modes, and the custom one is the picker", function()
    -- Custom reads the picker exactly as it did before there was a dropdown. The
    -- shipped mode is `skin` since MM-A1 (the skin's `title.text`,
    -- tests/test_skin_window.lua); a player who sets Custom gets the swatch.
    -- red under: custom reading anything but the swatch.
    local inst, window, cfg = scene()
    inst.mocks.RAID_CLASS_COLORS.PALADIN = { r = 0.41, g = 0.8, b = 0.94 }
    cfg.header.colorMode = "custom"
    cfg.header.color    = { r = 0.2, g = 0.4, b = 0.6, a = 1 }
    cfg.data.sortColumn = "HealingDone"
    window:ApplyConfig()

    local c = window.frame.title.__textColor
    assertEqual(c[1], 0.2, "the title took something other than the picker")
    assertEqual(c[2], 0.4)
    assertEqual(c[3], 0.6)
    assertEqual(c[4], 1, "the configured alpha must survive")

    assertEqual(window.sessionText.__textColor[1], c[1],
        "the title and the session line are one header and must not differ")
end)

test("The header's text takes the CLASS color, keeping the configured alpha", function()
    -- The title used to be the one thing on the strip that could not wear a class
    -- color, while the controls and the divider beside it both could -- so it was
    -- the odd one out rather than the principled one. It is still the LOCAL
    -- player's class, because that is the only class a window-wide strip can mean.
    --
    -- The ALPHA comes off the swatch, the same rule every other surface keeps: a
    -- class color carries none of its own, and inventing one would mean the
    -- opacity changed when the mode did.
    -- red under: a class title drawn at 1.0 while the swatch says 0.35, or the
    -- session line beside it disagreeing with the title.
    local inst, window, cfg = scene()
    inst.mocks.RAID_CLASS_COLORS.PALADIN = { r = 0.41, g = 0.8, b = 0.94 }
    cfg.header.color     = { r = 0.2, g = 0.4, b = 0.6, a = 0.35 }
    cfg.header.colorMode = "class"
    window:ApplyConfig()

    local c = window.frame.title.__textColor
    assertEqual(c[1], 0.41, "the title ignored the class color")
    assertEqual(c[4], 0.35, "the configured alpha did not survive the mode")
    assertEqual(window.sessionText.__textColor[1], 0.41,
        "the session line did not follow the title into class color")
end)

test("The header's text mode offers skin, class and custom, and NOT per-statistic", function()
    -- The one half of the old refusal that stands. "Per statistic" could only ever
    -- paint this the SORT column's color -- already on screen in that column's own
    -- header and in its arrow -- and the title bar is one strip over the whole
    -- window rather than a thing belonging to a column. Same argument that took
    -- the mode off the title bar's BACKGROUND.
    -- `skin` joined in MM-A1 (the skin's title color, DECISIONS D16).
    -- red under: widening this row to the three-mode set every cell surface answers.
    local inst = T.load()
    local row  = inst.NS.FindSchemaRow("window.header.colorMode")
    assertTrue(row ~= nil, "the title text has no color mode row")

    local keys = {}
    for _, k in ipairs(row.sorting) do keys[#keys + 1] = k end
    table.sort(keys)
    assertEqual(table.concat(keys, ","), "class,custom,skin")
end)

test("The header color survives a sort change, having nothing to do with it", function()
    -- The old `stat` mode made the title bar change color whenever the sort
    -- moved, which is a relationship the title bar does not have.
    local _, window, cfg = scene()
    cfg.header.color    = { r = 0.2, g = 0.4, b = 0.6, a = 1 }
    cfg.data.sortColumn = "HealingDone"
    window:ApplyConfig()
    local before = window.frame.title.__textColor[1]

    cfg.data.sortColumn = "DamageDone"
    window:ApplyConfig()
    assertEqual(window.frame.title.__textColor[1], before,
        "the title bar is not about the sorted column")
end)

test("The window NAME takes the header's color", function()
    -- The title used to be left to the library's skin, so the Header text group
    -- styled every part of the strip except the one word a player thinks of as
    -- the header: font, size, outline and shadow all came from that group and
    -- only the color did not.
    -- red under: dropping the SetTextColor from ApplyTitle, or letting ApplySkin
    -- run after it.
    local inst, window, cfg = scene()
    inst.mocks.RAID_CLASS_COLORS.PALADIN = { r = 0.41, g = 0.8, b = 0.94 }

    cfg.header.colorMode = "custom"   -- the swatch; the shipped `skin` is test_skin_window.lua's
    cfg.header.color = { r = 0.2, g = 0.4, b = 0.6, a = 1 }
    window:ApplyConfig()

    local c = window.frame.title.__textColor
    assertEqual(c[1], 0.2, "the title ignored the header color")
    assertEqual(c[3], 0.6)
    assertEqual(c[1], window.sessionText.__textColor[1],
        "the title and the session line are one header and must not differ")
end)

test("Column header class color is the local player's too", function()
    -- The strip labels the grid rather than any row in it, so it takes the same
    -- reading the title bar does.
    -- red under: the two strips disagreeing about whose class they mean.
    local inst, window, cfg = scene()
    inst.mocks.RAID_CLASS_COLORS.PALADIN = { r = 0.41, g = 0.8, b = 0.94 }
    cfg.columnHeader.colorMode = "class"
    window:ApplyConfig()

    local button = window.columnHeaders and window.columnHeaders[1]
    assertTrue(button ~= nil, "no column header was built")
    assertEqual(button.text.__textColor[1], 0.41)
end)

test("A profile written before minimize existed is not collapsed", function()
    -- `~= false` would collapse every stored profile on upgrade, because none of
    -- them has the key at all.
    -- red under: `local down = frameCfg.minimized ~= false`.
    local _, window, cfg = scene()
    cfg.frame.minimized = nil
    window:ApplyConfig()
    assertEqual(window.body:IsShown(), true, "an upgraded profile came back collapsed")
end)

-- ---------------------------------------------------------------------------
-- The column-header place() closure, pinned for the split (issue #43)
-- ---------------------------------------------------------------------------
--
-- 133 lines and CCN 18, and the split it is headed for is create-once/dress —
-- the same seam LibKa0s' TabStrip was cut along. The cases above cover the label,
-- the colors, and tests/test_window_header_sort.lua covers which header wears the
-- arrow; these cover the create/dress boundary itself, the placement and the
-- mutually-exclusive backgrounds. The arrow's placement and the two lower rungs
-- of its ladder moved to tests/test_window_header_sort.lua with the peel.

test("Header buttons are created ONCE per index and re-pointed, never rebuilt", function()
    -- The invariant the split has to preserve: a settings change costs no frames.
    -- WoW never truly frees one, so a header strip that rebuilt itself on every
    -- ApplyConfig would leak a button per column per settings change, all session.
    -- red under: a `newHeaderButton` called unconditionally rather than on the miss.
    local inst, window, cfg = scene{ configure = function(c)
        c.columns = {
            { stat = "DamageDone",  enabled = true },
            { stat = "HealingDone", enabled = true },
        }
    end }

    local first = {}
    for i, button in ipairs(window.columnHeaders) do first[i] = button end
    assertTrue(#first >= 3, "the fixture needs the name column and two stat columns")

    local framesBefore = #inst.mocks.__frames
    cfg.columnHeader.size = 21
    cfg.columnHeader.colorMode = "stat"
    window:ApplyColumnHeaders()
    window:ApplyColumnHeaders()

    assertEqual(#inst.mocks.__frames, framesBefore,
        "dressing a header must not build one")
    for i, button in ipairs(first) do
        assertTrue(window.columnHeaders[i] == button, "header " .. i .. " was rebuilt")
    end
end)

test("A column that goes away HIDES its header; it does not destroy it", function()
    -- The tail loop, `#layout.columns + 2` onward. These are pooled for the life
    -- of the window like every other widget here, so turning a column off and on
    -- again has to hand back the SAME button rather than a new one.
    -- red under: a tail loop that starts at + 1 (which would hide the last live
    -- header) or one that drops the surplus on the floor.
    local _, window, cfg = scene{ configure = function(c)
        c.columns = {
            { stat = "DamageDone",  enabled = true },
            { stat = "HealingDone", enabled = true },
            { stat = "Interrupts",  enabled = true },
        }
    end }
    local third = window.columnHeaders[4]
    assertTrue(third ~= nil and third:IsShown(), "the fixture must draw three stat columns")

    cfg.columns[3].enabled = false
    window:ApplyConfig()
    assertTrue(window.columnHeaders[4] == third, "the surplus header was thrown away")
    assertFalse(third:IsShown(), "and a column that is off must not still label the grid")
    assertTrue(window.columnHeaders[3]:IsShown(), "the last LIVE header is still drawn")

    cfg.columns[3].enabled = true
    window:ApplyConfig()
    assertTrue(window.columnHeaders[4] == third, "and it comes back rather than being rebuilt")
    assertTrue(third:IsShown())
end)

test("Every header sits exactly over the column it labels, from the same layout", function()
    -- Both are read off the ONE layout table, which is what makes a header
    -- incapable of drifting from the cells under it. A dress helper handed its own
    -- copy of the arithmetic is exactly how that drift starts.
    local _, window, cfg = scene{ configure = function(c)
        c.columns = {
            { stat = "DamageDone", enabled = true },
            { stat = "Interrupts", enabled = true },
        }
    end }
    cfg.frame.width = 620
    window:ApplyConfig()
    local layout = window.layout

    local function placedAt(button)
        assertEqual(button:GetNumPoints(), 1, "a re-pointed header carries exactly one point")
        local point, relativeTo, relativePoint, x, y = button:GetPoint(1)
        assertEqual(point, "TOPLEFT")
        assertEqual(relativePoint, "TOPLEFT")
        assertTrue(relativeTo == window.headerFrame, "headers hang off the strip, not the window")
        assertEqual(y, 0)
        return x
    end

    assertEqual(placedAt(window.columnHeaders[1]), layout.nameColumn.x)
    assertEqual(window.columnHeaders[1]:GetWidth(), layout.nameColumn.width)
    for i, col in ipairs(layout.columns) do
        local button = window.columnHeaders[i + 1]
        assertEqual(placedAt(button), col.x, "header " .. i .. " is off its column")
        assertEqual(button:GetWidth(), col.width)
        assertEqual(button:GetHeight(), layout.headerHeight)
        assertEqual(button.text:GetWidth(), col.width,
            "the label fills its column, which is what makes LEFT alignment read")
    end
end)

test("The Player header is a Button like every other, not a label with a gap beside it", function()
    -- It is the one header that labels no statistic, and it was once the one that
    -- could be sorted by without saying so. Being the same widget type as the rest
    -- is what keeps it clickable and what a split must not quietly change.
    local _, window = scene()
    local name = window.columnHeaders[1]

    assertEqual(name:GetObjectType(), "Button")
    assertEqual(name.mmKey, "name")
    assertTrue(name:GetScript("OnClick") ~= nil)
    assertTrue(name.mmWindow ~= nil, "the handler reaches its window off the button")
    assertEqual(name:GetObjectType(), window.columnHeaders[2]:GetObjectType())
end)

test("The strip background and the per-column ones are mutually exclusive, both ways", function()
    -- BOTH ARE WRITTEN EVERY PASS. A player switching modes would otherwise keep
    -- whichever they left behind, drawn underneath the one they chose — and the
    -- per-column texture is the only one that can carry a stat color, while the
    -- strip texture is the only one that can carry a class color.
    -- red under: a dress helper that only ever SHOWS a background.
    local inst, window, cfg = scene{ configure = function(c)
        c.columns = { { stat = "DamageDone", enabled = true } }
        c.columnHeader.bgColorMode = "stat"
        c.columnHeader.bgColor = { r = 0, g = 0, b = 1, a = 1 }
    end }
    window:ApplyColumnHeaders()

    local nameButton, damage = window.columnHeaders[1], window.columnHeaders[2]
    assertFalse(window.headerBg:IsShown(), "per-column mode stands the strip texture down")
    assertTrue(damage.bg:IsShown(), "and paints one rectangle per column instead")
    assertFalse(nameButton.bg:IsShown(),
        "the Player column is not a statistic and has no stat color to take")

    local want = inst.NS.Constants.STAT_COLORS["DamageDone"]
    local got = damage.bg.__colorTexture
    assertTrue(got ~= nil, "the per-column texture was never given a color")
    assertEqual(got[1], want[1])
    assertEqual(got[2], want[2])
    assertEqual(got[3], want[3])

    -- And back. This is the half that was left behind.
    cfg.columnHeader.bgColorMode = "custom"
    window:ApplyColumnHeaders()
    assertTrue(window.headerBg:IsShown(), "the strip texture must come back")
    assertFalse(damage.bg:IsShown(), "and the per-column one must go")
end)

-- ---------------------------------------------------------------------------
-- The test-mode strip (MultiMeters#59, LibKa0s#48)
-- ---------------------------------------------------------------------------

--- The y offset of a region's first point.
local function pointY(region)
    local _, _, _, _, y = region:GetPoint(1)
    return y
end

test("Test mode: strip docked under the title band, column headers and body pushed down by 18", function()
    -- red under: anchoring the headerFrame or the body from padding + titleHeight alone.
    -- AD-88-MM (preview-mode's *Where the strip sits*, Widgets minor 27): the library docks the
    -- strip directly under the title band (it was the host's, at top + 2 with a 22 reserve), and
    -- everything below moves down by TEST_STRIP.HEIGHT, the strip's BodyOffset.
    local inst, window = scene()
    local layout = window.layout
    local top = layout.padding + layout.titleHeight

    inst.NS.State.SetTestMode(true)
    assertTrue(window.testStrip:IsShown())
    local _, rel, relPoint, _, y = window.testStrip:GetPoint(1)
    assertTrue(rel == window.headerBand, "docked to the title band")
    assertEqual(relPoint, "BOTTOMLEFT")
    assertEqual(y, 0)
    assertEqual(window.testStrip:BodyOffset(), 18)
    -- Flush under the strip: the band's bottom edge (its inset plus its height) plus the strip's
    -- BodyOffset. The old pin was top + 18, which left a gap or an overlap of (2 - inset) px.
    local stripBottom = window:HeaderInset() + window:TitleBandHeight() + window.testStrip:BodyOffset()
    assertEqual(pointY(window.headerFrame), -stripBottom)
    assertEqual(pointY(window.body), -(stripBottom + layout.headerHeight))

    inst.NS.State.SetTestMode(false)
    assertFalse(window.testStrip:IsShown())
    assertEqual(pointY(window.headerFrame), -top)
    assertEqual(pointY(window.body), -(top + layout.headerHeight))
end)


test("Minimized: the strip hides and comes back on expand", function()
    -- red under: ApplyMinimized leaving the strip out of what it hides, or a toggle that shows
    -- it over a collapsed window.
    local inst, window, cfg = scene()
    inst.NS.State.SetTestMode(true)

    cfg.frame.minimized = true
    window:ApplyMinimized()
    assertFalse(window.testStrip:IsShown())
    inst.NS.State.SetTestMode(false)
    inst.NS.State.SetTestMode(true)
    assertFalse(window.testStrip:IsShown(), "a toggle must not draw it over a collapsed window")

    cfg.frame.minimized = false
    window:ApplyMinimized()
    assertTrue(window.testStrip:IsShown())
end)

test("A player edge wider than 2 px: the column headers sit flush under the strip, uncovered", function()
    -- AD-88-MM review: the docked strip hangs off the band's bottom edge (inset + band height), and
    -- the headers used to sit at padding + titleHeight + 18, so a 4 px edge let the strip cover their
    -- top 2 px and the skin's 1 px edge left a 1 px gap. red under: headerTop from padding +
    -- titleHeight + the reserve instead of from the band's bottom plus the strip's BodyOffset.
    local inst, window, cfg = scene()
    inst.mocks.__media.border["Grid Edge"] = [[Interface\GridEdge]]
    cfg.frame.borderColorMode = "custom"
    cfg.frame.borderStyle, cfg.frame.borderSize = "Grid Edge", 4
    window:ApplyConfig()
    assertEqual(window:HeaderInset(), 4, "the band sits inside the player's 4 px edge")
    inst.NS.State.SetTestMode(true)
    local stripBottom = 4 + window:TitleBandHeight() + window.testStrip:BodyOffset()
    assertEqual(pointY(window.headerFrame), -stripBottom, "flush under the strip, none of it covered")
    assertEqual(pointY(window.body), -(stripBottom + window.layout.headerHeight))
    inst.NS.State.SetTestMode(false)
end)

test("The headers and the body follow the strip's own show and hide (onOffset)", function()
    -- Widgets 27's documented seam: the host moves its body by strip:BodyOffset(), told on each show
    -- and hide through `onOffset`. red under: a dock with no onOffset, or a relay that reads the
    -- layout's reserve instead of the strip's BodyOffset.
    local inst, window = scene()
    local layout = window.layout
    local top = layout.padding + layout.titleHeight
    inst.NS.State.SetTestMode(true)
    local docked = pointY(window.headerFrame)
    assertTrue(docked < -top, "the headers moved down for the strip")

    window.testStrip:Hide()
    window.testStrip:__fire("OnHide")
    assertEqual(pointY(window.headerFrame), -top, "the strip hid, so its room comes back")
    assertEqual(pointY(window.body), -(top + layout.headerHeight))

    window.testStrip:Show()
    window.testStrip:__fire("OnShow")
    assertEqual(pointY(window.headerFrame), docked, "the strip showed, so the headers move down again")
    inst.NS.State.SetTestMode(false)
end)

test("Expanding a test-mode window through ApplyConfig lays the headers under the strip", function()
    -- The player's route (the minimize control, then CONFIG_CHANGED's ApplyConfig): the strip must be
    -- shown before ApplyConfig lays the headers and the body, or they sit where the strip draws.
    -- red under: ApplyConfig placing the chrome before PlaceTestStrip.
    local inst, window, cfg = scene()
    inst.NS.State.SetTestMode(true)
    local docked = pointY(window.headerFrame)
    window.controls.minimize:_run("OnClick")
    window:ApplyConfig()
    assertFalse(window.testStrip:IsShown())
    window.controls.minimize:_run("OnClick")
    assertEqual(cfg.frame.minimized, false)
    window:ApplyConfig()
    assertTrue(window.testStrip:IsShown())
    assertEqual(pointY(window.headerFrame), docked)
    inst.NS.State.SetTestMode(false)
end)
