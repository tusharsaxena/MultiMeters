-- tests/test_row_anim.lua — modules/Row_Anim.lua: the row animations of issue
-- #62 (the rank slide, the enter and leave fades, the change pulse).
--
-- Two halves, as the module has. The PURE half — the row key, the snapshot, a
-- slot's fate, the slide's start and the retarget — is asserted as arithmetic.
-- The window half is driven through WindowProto:Render with hand-built entries,
-- and read back off tests/mock_frame.lua's recorded AnimationGroups: which group
-- played, with which offset, and what was stopped. No clock runs; a case moves
-- time by setting a glide's progress or by calling a group's `_finish`.

local T = _G.MULTIMETERS_TEST

local test        = T.test
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local assertNil   = T.assertNil

--- A window with room for ten rows, two columns and every switch as given.
local function scene(configure)
    local inst = T.load()
    local NS = inst.NS
    local cfg = NS.Database.GetWindows()[1]
    cfg.frame.locked = true
    cfg.frame.height = 600
    cfg.rows.maxRows = 10
    cfg.columns = {
        { stat = "DamageDone", enabled = true },
        { stat = "Interrupts", enabled = true },
    }
    cfg.data.sortColumn = "DamageDone"
    if configure then configure(cfg) end
    local window = NS.Window.New(cfg)
    return inst, window, cfg
end

--- An aggregator-shaped entry for player `n`.
local function player(n, damage, opts)
    opts = opts or {}
    local cells = { DamageDone = { value = damage or (1000 - n) } }
    return {
        guid = opts.guid or string.format("Player-1-%08X", n),
        identityKey = opts.identityKey,
        name = "Mock" .. n, classFilename = "MAGE", role = "DAMAGER",
        isPlayer = false, values = cells, cells = cells,
    }
end

local function list(...)
    local out = {}
    for i, e in ipairs({ ... }) do out[i] = e end
    return out
end

local function slide(row) return row.__slide end
local function sliding(row) return row.__slide ~= nil and row.__slide.group:IsPlaying() end
local function fadingIn(row) return row.__fadeIn ~= nil and row.__fadeIn:IsPlaying() end

-- ---------------------------------------------------------------------------
-- The pure half
-- ---------------------------------------------------------------------------

test("Row anim: an animation finishes inside one refresh, capped at MAX_DURATION", function()
    local inst = T.load()
    local RowAnim, A = inst.NS.RowAnim, inst.NS.Constants.ROW_ANIM
    assertEqual(RowAnim.Duration(0.25), A.MAX_DURATION, "0.25 s throttle: the cap")
    assertTrue(math.abs(RowAnim.Duration(0.1) - 0.08) < 1e-9, "0.1 s throttle: 80% of it")
    assertTrue(RowAnim.Duration(0.05) < 0.05, "the throttle floor still finishes first")
end)

test("Row anim: the key is the GUID out of combat, the identity key mid-pull, nothing in a breakdown", function()
    local inst = T.load()
    local RowAnim, mocks = inst.NS.RowAnim, inst.mocks
    local e = player(1, 10, { identityKey = "MAGE_135846_false" })
    assertEqual(RowAnim.KeyOf(e, "guid"), e.guid)
    assertEqual(RowAnim.KeyOf(e, "ident"), "MAGE_135846_false")
    assertNil(RowAnim.KeyOf(e, "drill"))
    assertNil(RowAnim.KeyOf(player(2, 10, { guid = mocks.secret("Player-1-SECRET") }), "guid"),
        "a secret GUID never becomes a table key")
    assertEqual(RowAnim.KindOf({ identityMode = true }, false), "ident")
    assertEqual(RowAnim.KindOf({}, false), "guid")
    assertEqual(RowAnim.KindOf({}, true), "drill")
end)

test("Row anim: a duplicated key animates for neither copy, and is not new next pass", function()
    local inst = T.load()
    local RowAnim = inst.NS.RowAnim
    local rows = {
        { entry = player(1, 1, { identityKey = "MAGE_1_false" }) },
        { entry = player(2, 1, { identityKey = "PRIEST_2_false" }) },
        { entry = player(3, 1, { identityKey = "MAGE_1_false" }) },
    }
    local prev = RowAnim.FillSnapshot(RowAnim.NewSnapshot(), rows, 3, "ident", 0, 1, false)
    assertEqual(prev.keys[1], false)
    assertEqual(prev.keys[2], "PRIEST_2_false")
    assertEqual(prev.keys[3], false)
    assertEqual(prev.slotOf.MAGE_1_false, false)

    -- Next pass one mage is gone: the survivor is NOT an arrival (no fade), and the
    -- duplicate that vanished is not a leaver.
    local cur = RowAnim.FillSnapshot(RowAnim.NewSnapshot(), { rows[2], rows[1] }, 2, "ident", 0, 1, false)
    assertEqual((RowAnim.Fate(prev, cur, 2)), "none", "was ambiguous last pass: no fade")
    assertEqual((RowAnim.Fate(prev, cur, 1)), "move")
    assertFalse(RowAnim.Left(prev, cur, 1))
    assertFalse(RowAnim.Left(prev, cur, 3))
end)

test("Row anim: fates are read from SLOT NUMBERS, and the snapshot is reused in place", function()
    local inst = T.load()
    local RowAnim = inst.NS.RowAnim
    local a, b, c, d = { entry = player(1) }, { entry = player(2) }, { entry = player(3) }, { entry = player(4) }
    local snapA = RowAnim.NewSnapshot()
    local prev = RowAnim.FillSnapshot(snapA, { a, b, c }, 3, "guid", 0, 1, false)
    local cur = RowAnim.FillSnapshot(RowAnim.NewSnapshot(), { c, a, d }, 3, "guid", 0, 1, false)
    local fate, from = RowAnim.Fate(prev, cur, 1)
    assertEqual(fate, "move"); assertEqual(from, 3)
    fate, from = RowAnim.Fate(prev, cur, 2)
    assertEqual(fate, "move"); assertEqual(from, 1)
    assertEqual((RowAnim.Fate(prev, cur, 3)), "enter")
    assertTrue(RowAnim.Left(prev, cur, 2), "player 2 left")
    assertFalse(RowAnim.Left(prev, cur, 1))

    local keys = snapA.keys
    RowAnim.FillSnapshot(snapA, { b }, 1, "guid", 0, 1, false)
    assertTrue(snapA.keys == keys, "the same table, refilled")
    assertNil(snapA.keys[2], "the tail past n is cleared")
    assertNil(snapA.slotOf[player(1).guid], "the old keys are cleared")
end)

test("Row anim: a pass is animated only against a compatible one", function()
    local inst = T.load()
    local RowAnim = inst.NS.RowAnim
    local function snap(kind, offset, version, preview)
        return { kind = kind, offset = offset, version = version, preview = preview }
    end
    local base = snap("guid", 0, 1, false)
    assertTrue(RowAnim.Compatible(base, snap("guid", 0, 1, false)))
    assertFalse(RowAnim.Compatible(nil, base), "the first pass animates nothing")
    assertFalse(RowAnim.Compatible(base, snap("ident", 0, 1, false)), "entering combat")
    assertFalse(RowAnim.Compatible(base, snap("guid", 1, 1, false)), "a scroll")
    assertFalse(RowAnim.Compatible(base, snap("guid", 0, 2, false)), "a new layout")
    assertFalse(RowAnim.Compatible(base, snap("guid", 0, 1, true)), "test mode")
    assertFalse(RowAnim.Compatible(snap("drill", 0, 1, false), snap("drill", 0, 1, false)),
        "a breakdown never animates")
end)

test("Row anim: the slide starts at the old slot, both growth directions, plus the residual", function()
    local inst = T.load()
    local RowAnim = inst.NS.RowAnim
    local down = { rowHeight = 20, rowSpacing = 2 }
    local up = { rowHeight = 20, rowSpacing = 2, growUp = true }
    -- Growing down, slot 3 is 44 px below slot 1: a row now at 1 that was at 3
    -- starts 44 px lower (negative y) and glides up.
    assertEqual(RowAnim.SlideStart(down, 3, 1, 0), -44)
    assertEqual(RowAnim.SlideStart(down, 1, 3, 0), 44)
    assertEqual(RowAnim.SlideStart(up, 3, 1, 0), 44)
    assertEqual(RowAnim.SlideStart(down, 3, 1, 5), -39, "a retarget adds what was left to travel")
    assertEqual(RowAnim.Residual(-44, 0), -44)
    assertEqual(RowAnim.Residual(-44, 0.5), -22)
    assertEqual(RowAnim.Residual(-44, 1), 0)
end)

test("Row anim: Secrets.Changed answers no change for a secret, a nil or an equal figure", function()
    local inst = T.load()
    local Secrets, mocks = inst.NS.Secrets, inst.mocks
    assertTrue(Secrets.Changed(1, 2))
    assertFalse(Secrets.Changed(2, 2))
    assertFalse(Secrets.Changed(nil, 2))
    mocks.setRestricted(true)
    assertFalse(Secrets.Changed(mocks.secret(1), mocks.secret(2)), "never compared, never raised")
    assertFalse(Secrets.Changed(1, mocks.secret(2)))
end)

-- ---------------------------------------------------------------------------
-- The window half
-- ---------------------------------------------------------------------------

test("Row anim: the first pass animates nothing", function()
    local _, window = scene()
    window:Render(list(player(1), player(2), player(3)))
    for _, row in ipairs(window.pool.active) do
        assertFalse(sliding(row)); assertFalse(fadingIn(row))
    end
end)

test("Row anim: a re-rank slides each row from its old slot, on the widget bound to its new one", function()
    local inst, window = scene()
    local p1, p2, p3 = player(1), player(2), player(3)
    window:Render(list(p1, p2, p3))
    local widgets = {}
    for i, row in ipairs(window.pool.active) do widgets[i] = row end

    window:Render(list(p3, p1, p2))
    local active = window.pool.active
    for i = 1, 3 do assertTrue(active[i] == widgets[i], "rank " .. i .. " keeps its widget") end
    local layout = window.layout
    local step = layout.rowHeight + layout.rowSpacing
    assertTrue(sliding(active[1]) and sliding(active[2]) and sliding(active[3]))
    local _, y1 = slide(active[1]).jump:GetOffset()
    local _, y2 = slide(active[2]).jump:GetOffset()
    assertEqual(y1, -2 * step, "player 3 jumps back to slot 3, two rows down")
    assertEqual(y2, step, "player 1 jumps back to slot 1, one row up")
    local _, back = slide(active[1]).glide:GetOffset()
    assertEqual(back, 2 * step, "and glides home, so the group ends on the anchor")
    assertEqual(slide(active[1]).glide:GetDuration(), inst.NS.RowAnim.Duration(window.throttle))
end)

test("Row anim: a slide caught mid-flight is RETARGETED from where it visibly is", function()
    local _, window = scene()
    local p1, p2, p3 = player(1), player(2), player(3)
    window:Render(list(p1, p2, p3))
    window:Render(list(p3, p1, p2))   -- p3 slides 3 -> 1
    local active = window.pool.active
    local step = window.layout.rowHeight + window.layout.rowSpacing
    -- A quarter of the way home: the widget at slot 1 still has -1.5 rows of its
    -- -2 to go, so player 3 is drawn half a row below slot 2.
    slide(active[1]).glide.__progress = 0.25

    window:Render(list(p1, p3, p2))   -- p3 moves 1 -> 2
    local _, y = slide(active[2]).jump:GetOffset()
    -- From slot 1 to slot 2 is one row up (+step), plus the -1.5 rows it still had.
    assertEqual(y, step - 1.5 * step, "the start is the old slot plus the residual")
    assertTrue(sliding(active[2]))
end)

test("Row anim: an arrival fades in; a row that kept its place is left alone", function()
    local _, window = scene()
    local p1, p2 = player(1), player(2)
    window:Render(list(p1, p2))
    window:Render(list(p1, p2, player(3)))
    local active = window.pool.active
    assertTrue(fadingIn(active[3]), "player 3 is new")
    assertFalse(fadingIn(active[1])); assertFalse(sliding(active[1]))
    assertEqual(active[3].__fadeIn.mmAnim.__from, 0)
end)

test("Row anim: a leaver fades out on a FREE row, mouse off, then goes back blank", function()
    local inst, window = scene()
    local p1, p2, p3 = player(1), player(2), player(3)
    window:Render(list(p1, p2, p3))
    window:Render(list(p1, p3))

    local ghost
    for _, row in ipairs(window.pool.free) do if row.__ghost then ghost = row end end
    assertTrue(ghost ~= nil, "player 2's ghost")
    assertTrue(ghost.entry == p2, "drawn with the leaver's last entry")
    assertTrue(ghost.frame:IsShown())
    assertFalse(ghost.frame:IsMouseEnabled(), "a ghost takes no mouse")
    assertTrue(ghost.__fadeOut:IsPlaying())
    local _, _, _, _, y = ghost.frame:GetPoint(1)
    assertEqual(-y, inst.NS.Row.OffsetFor(window.layout, 2), "at the slot it left")
    assertEqual(#window.pool.active, 2, "a ghost never joins the slot array")

    ghost.__fadeOut:_finish()
    assertNil(ghost.__ghost)
    assertNil(ghost.entry, "back to the pool holding no player")
    assertFalse(ghost.frame:IsShown())
end)

test("Row anim: a ghost the pool hands out again ends first and is drawn normally", function()
    local _, window = scene()
    local p1, p2, p3 = player(1), player(2), player(3)
    window:Render(list(p1, p2, p3))
    window:Render(list(p1))
    local ghosts = 0
    for _, row in ipairs(window.pool.free) do if row.__ghost then ghosts = ghosts + 1 end end
    assertEqual(ghosts, 2)

    -- Five new players: the pool hands back free rows, ghosts among them.
    window:Render(list(p1, player(4), player(5), player(6), player(7), player(8)))
    for _, row in ipairs(window.pool.active) do
        assertNil(row.__ghost, "a drawn row is never a ghost")
        assertTrue(row.frame:IsMouseEnabled(), "and has its mouse back")
    end
end)

test("Row anim: mid-pull, a duplicated class and spec neither slides nor fades", function()
    local _, window = scene()
    local function ident(n, key) return player(n, 10, { guid = "rank_" .. n, identityKey = key }) end
    local a, b, c = ident(1, "MAGE_1_false"), ident(2, "MAGE_1_false"), ident(3, "PRIEST_2_false")
    local first = list(a, b, c); first.identityMode = true
    window:Render(first)
    local second = list(c, b, a); second.identityMode = true
    window:Render(second)
    local active = window.pool.active
    assertFalse(sliding(active[2]), "an ambiguous mage does not move")
    assertFalse(sliding(active[3]))
    assertTrue(sliding(active[1]), "the priest is unique, so it slides")
end)

test("Row anim: entering combat swaps keys and animates nothing", function()
    local _, window = scene()
    window:Render(list(player(1), player(2)))
    local mid = list(player(2, 1, { guid = "rank_1", identityKey = "PRIEST_2_false" }),
                     player(1, 1, { guid = "rank_2", identityKey = "MAGE_1_false" }))
    mid.identityMode = true
    window:Render(mid)
    for _, row in ipairs(window.pool.active) do
        assertFalse(sliding(row)); assertFalse(fadingIn(row))
    end
    for _, row in ipairs(window.pool.free) do assertNil(row.__ghost) end
end)

test("Row anim: each switch governs its own animation, and all off builds nothing", function()
    local _, window, cfg = scene(function(c)
        c.bars.animateRank, c.bars.animateFade, c.bars.animatePulse = false, false, false
    end)
    local p1, p2 = player(1), player(2)
    window:Render(list(p1, p2))
    window:Render(list(p2, p1, player(3)))
    for _, row in ipairs(window.pool.all) do
        assertNil(row.__slide, "no group is created while every switch is off")
        assertNil(row.__fadeIn)
    end

    cfg.bars.animateFade = true
    window:Render(list(p1, p2))
    window:Render(list(p2, p1, player(3)))
    local active = window.pool.active
    assertFalse(sliding(active[1]), "the rank slide is still off")
    assertTrue(fadingIn(active[3]), "the fade is on")
end)

test("Row anim: the pulse is off by default and lights only the cell whose figure changed", function()
    local inst, window, cfg = scene()
    assertEqual(cfg.bars.animatePulse, false, "off by default")
    assertEqual(cfg.bars.animateRank, true)
    assertEqual(cfg.bars.animateFade, true)

    cfg.bars.animatePulse = true
    local function at(dmg) return player(1, dmg) end
    window:Render(list(at(100)))
    window:Render(list(at(150)))
    local row = window.pool.active[1]
    local damage = row.cells.DamageDone
    assertTrue(damage.__pulse ~= nil and damage.__pulse.group:IsPlaying(), "DamageDone changed")
    local interrupts = row.cells.Interrupts
    assertTrue(interrupts.__pulse == nil, "Interrupts had no figure either pass")

    damage.__pulse.group:_finish()
    window:Render(list(at(150)))
    assertFalse(damage.__pulse.group:IsPlaying(), "an unchanged figure does not pulse")

    -- Mid-pull the figures are secret: no comparison, no pulse, no error.
    inst.mocks.setRestricted(true)
    local s1 = player(1); s1.cells.DamageDone.value = inst.mocks.secret(1)
    local s2 = player(1); s2.cells.DamageDone.value = inst.mocks.secret(2)
    window:Render(list(s1))
    window:Render(list(s2))
    assertFalse(damage.__pulse.group:IsPlaying())
end)

test("Row anim: HideAll and Suspend stop every group and forget the last pass", function()
    local _, window = scene()
    local p1, p2, p3 = player(1), player(2), player(3)
    window:Render(list(p1, p2, p3))
    window:Render(list(p3, p1))
    assertTrue(sliding(window.pool.active[1]))

    window:Suspend()
    for _, row in ipairs(window.pool.all) do
        assertFalse(sliding(row)); assertFalse(fadingIn(row))
        assertNil(row.__ghost, "a ghost is handed back at stand-down")
    end
    assertNil(window.__animPrev, "the next pass animates nothing")

    window:Render(list(p1, p2, p3))
    window:Render(list(p2, p1))
    window:HideAll()
    for _, row in ipairs(window.pool.all) do
        assertFalse(sliding(row))
        assertNil(row.__ghost)
        assertNil(row.entry)
    end
end)

test("Schema: every row animation names the scenario that plays it", function()
    -- test-sim 2026-12-14, TS-25 (preview-mode, *Kept current*, Coverage: a feature only a scenario
    -- draws names that scenario on its setting). Test mode is static, so these rows say where to look.
    -- red under: descriptions that name no scenario.
    local NS = T.load().NS
    local want = { ["window.bars.animateRank"] = true, ["window.bars.animateFade"] = true,
        ["window.bars.animatePulse"] = true }
    local seen = 0
    for _, row in ipairs(NS.Schema) do
        if want[row.path] then
            seen = seen + 1
            assertTrue(type(row.desc) == "string" and row.desc:find("/mm sim start ranks", 1, true) ~= nil,
                row.path .. "'s description names no scenario")
        end
    end
    assertEqual(seen, 3, "the three row-animation rows")
end)
