-- tests/test_headercontrols.lua — modules/HeaderControls.lua, the window's own strip.
--
-- Two properties carry most of this file. The layout is INDEXED, so hiding one
-- control has to close the gap rather than leave a hole — that is the whole
-- reason the placement was rewritten and it is invisible from a screenshot. And
-- the art walks a three-rung ladder whose lower two rungs exist because this
-- addon has already shipped invisible controls twice; a test that only drives
-- the top rung would let either of those regress silently.

local T = _G.MULTIMETERS_TEST

local test        = T.test
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse

local CURRENT = 1
local ALPHA = "Player-1-0000000A"

--- A window with its controls attached.
local function scene(configure)
    local inst = T.load()
    local NS, mocks = inst.NS, inst.mocks

    mocks.setSession(CURRENT, "*", {
        combatSources = { { sourceGUID = ALPHA, name = "Alpha", totalAmount = 100 } },
        maxAmount = 100, totalAmount = 100,
    })

    local cfg = NS.Database.GetWindows()[1]
    cfg.data.sessionType = CURRENT
    cfg.visibility = { dungeon = true, raid = true, arena = true,
                       battleground = true, world = true,
                       hideWhenSolo = false, hideInVehicle = false }
    if configure then configure(cfg) end

    local window = NS.Window.New(cfg)
    window:RefreshVisibility()
    return inst, window, cfg
end

--- A scene with the hover reveal ON. It ships OFF since the header was matched
--- to Ka0s DPS Race's title bar (full-strength controls), so every case about
--- the reveal itself has to ask for it.
local function withReveal(cfg)
    cfg.frame.hoverReveal = true
end

--- Take this addon's OWN art away, so a case can reach the rungs beneath it.
---
--- With every texture loadable -- which is the mock's default and a live
--- client's usual state -- the first rung wins for every control, and the atlas
--- and ASCII rungs below it become unreachable in a test while remaining the
--- live behavior on any client missing the file. Both of those rungs exist
--- because this addon has already shipped invisible controls twice.
local ICON_PATH = "Interface\\AddOns\\MultiMeters\\libs\\LibKa0s\\media\\icons\\"
local function withoutOurArt(inst)
    for _, name in ipairs({ "close", "minimise", "expand", "lock", "unlock",
                            "settings", "segment", "reset", "export" }) do
        inst.mocks.setTextureLoadable(ICON_PATH .. name, false)
    end
end

--- The x offset a control was actually placed at, off the frame's right edge.
---
--- Read off the RECORDED point rather than off a getter: the mock's
--- GetLeft/GetRight answer a constant 0 for every frame, so a placement case
--- written against those would pass whatever the code did.
local function offsetOf(button)
    for _, p in ipairs(button.__points or {}) do
        if p.point == "RIGHT" then return p.x end
    end
    return nil
end

--- The y offset a control's MIDDLE was placed at, off the title band's middle
--- (R5-WIN: every header child is anchored by its middle to the band, at 0 for a
--- box that fits). A control is anchored RIGHT (its vertical middle), as Ka0s DPS
--- Race anchors its own, so this is the line the strip is centered on.
local function midOf(button)
    for _, p in ipairs(button.__points or {}) do
        if p.point == "RIGHT" then return p.y end
    end
    return nil
end

--- The y offset the title's middle was placed at: its first point, LEFT, on the band.
local function titleMid(window)
    local point, rel, _, _, y = window.frame.title:GetPoint(1)
    assertEqual(point, "LEFT", "the title is not anchored by its middle")
    assertEqual(rel, window.headerBand, "the title is not on the title band")
    return y
end

--- A band-relative middle `y` as an offset off the frame's top edge: the band starts the
--- edge's inset down and is TitleBandHeight tall.
local function offFrameTop(window, y)
    return -(window:HeaderInset() + window:TitleBandHeight() / 2) + y
end

-- ---------------------------------------------------------------------------
-- The registry
-- ---------------------------------------------------------------------------

test("HeaderControls: every control this addon builds is attached", function()
    local _, window = scene()
    for _, key in ipairs({ "minimize", "lock", "settings", "segment", "reset", "export" }) do
        assertTrue(window.controls[key] ~= nil, "missing control: " .. key)
        assertTrue(window.controls[key]:GetScript("OnClick") ~= nil,
            key .. " has no click")
    end
end)

test("HeaderControls: a control turned off is not placed at all", function()
    local _, window = scene(function(cfg) cfg.frame.showLock = false end)
    assertEqual(window.controls.lock:IsShown(), false)
end)

-- ---------------------------------------------------------------------------
-- The indexed layout
-- ---------------------------------------------------------------------------

test("HeaderControls: a hidden control YIELDS its slot", function()
    -- THE POINT OF THE REWRITE. The old placement was hand-computed offsets off a
    -- `dx` that its own comment admitted was not an accumulator, so turning one
    -- control off left a hole. Everything past the hidden one must move left by
    -- exactly one step, and everything before it must not move at all.
    -- red under: placing from a fixed per-control offset.
    -- Re-pinned at AD-86-MM to the rule's order and pitch: the gear now sits right of minimize
    -- (extras · settings · close), so it is the padlock that steps across, and one step is the
    -- shipped 18px slot plus HEADER.GAP's 6 (it was a 4px gap, a 22px pitch).
    local _, before = scene()
    local settingsAt = offsetOf(before.controls.settings)
    local lockAt     = offsetOf(before.controls.lock)
    local exportAt   = offsetOf(before.controls.export)

    local _, after = scene(function(cfg) cfg.frame.showMinimize = false end)
    assertEqual(offsetOf(after.controls.lock), lockAt + 24,
        "the padlock sits one slot further right once minimize goes")
    assertEqual(offsetOf(after.controls.export), exportAt + 24,
        "and so does everything past it")
    assertEqual(offsetOf(after.controls.settings), settingsAt,
        "the gear, right of the hidden control, moved")
end)

test("HeaderControls: hiding the LAST control moves nothing", function()
    -- The other half of the same property: a hole only closes to its right.
    local _, before = scene()
    local settingsAt = offsetOf(before.controls.settings)

    local _, after = scene(function(cfg) cfg.frame.showExport = false end)
    assertEqual(offsetOf(after.controls.settings), settingsAt)
end)

test("HeaderControls: the strip is CENTERED in the title bar", function()
    -- Centered on the title band a player SEES (R5-WIN): the band frame, flush inside
    -- the edge, which the tinted strip fills. Until round 5 the row was centered on
    -- the frame's top edge down to the bar's bottom while the strip hung at the
    -- padding, so the row sat 4 px above the strip's middle.
    -- red under: y = -(padding - 1), -(padding + (title - h)/2), or round 4's -15 off the frame.
    local _, window = scene(function(cfg)
        cfg.frame.padding = 6
        cfg.header.height = 26
        cfg.frame.controlSize = 16
    end)
    -- 6 padding + 26 bar - 2 = a 30 px band at the 1 px edge: its middle 16 down the frame.
    assertEqual(midOf(window.controls.settings), 0)
    assertEqual(offFrameTop(window, midOf(window.controls.settings)), -16)
end)

test("HeaderControls: the shipped bar is DPS Race's 30px, centered on its midline", function()
    -- Ka0s DPS Race and LootHistory: a 30px title bar, the title and the controls on
    -- its middle. Shipped here: 6 padding + 26 header.height - 2 = 30, so the
    -- title, the session line and every control share the band's middle and the
    -- drag strip covers the band. No line under it (R4-SEP).
    -- red under: header.height = 18 in defaults/Profile.lua (a 22px bar).
    local _, window, cfg = scene()
    assertEqual(cfg.header.height, 26)
    assertEqual(window:TitleBandHeight(), 30)
    assertEqual(titleMid(window), 0, "the title is off the midline")
    local point, rel, _, _, y = window.sessionLine:GetPoint(1)
    assertEqual(point, "RIGHT")
    assertEqual(rel, window.headerBand, "the session line is not on the band")
    assertEqual(y, 0, "the session line is off the midline")
    for _, key in ipairs({ "close", "minimize", "lock", "settings" }) do
        assertEqual(midOf(window.controls[key]), 0, key .. " is off the midline")
    end
    assertEqual(window.frame.divider, nil, "a line under the title bar (R4-SEP)")
    assertEqual(window.dragBar:GetHeight(), 30, "the drag strip stops short of the bar")
end)

test("HeaderControls: the strip and the title share one center line", function()
    -- Two placements of one row. The whole point of routing both through
    -- Window:TitleRowMid is that they cannot be centered differently.
    local _, window = scene(function(cfg)
        cfg.header.height = 24
        cfg.header.size = 14
        cfg.frame.controlSize = 18
    end)
    assertEqual(midOf(window.controls.settings), 0)
    assertEqual(titleMid(window), midOf(window.controls.settings),
        "the icons and the title are on different center lines")
end)

test("HeaderControls: a box is centered on the band's geometric middle, odd sizes included", function()
    -- The round 5 lead's call 6: centered on the band's middle with no per-size nudge.
    -- Until round 5 an odd box was floored half a pixel high to keep its edges whole;
    -- that nudge is gone with the frame-relative offsets it lived in.
    -- red under: TitleRowMid's floored gap off the frame's top edge.
    for _, c in ipairs({ { bar = 26, size = 18 }, { bar = 27, size = 18 },
                         { bar = 26, size = 17 }, { bar = 31, size = 23 } }) do
        local _, window = scene(function(cfg)
            cfg.header.height = c.bar
            cfg.frame.controlSize = c.size
        end)
        assertEqual(midOf(window.controls.settings), 0,
            ("bar %d, slot %d: off the band's middle"):format(c.bar, c.size))
    end
end)

test("HeaderControls: a custom header height still centers the whole row", function()
    -- Every allowed bar height against the slot sizes at both schema ends: the
    -- title, the session line and the strip each sit on the band's middle, and a
    -- box taller than the band and its edges hangs from the frame's top edge instead.
    -- red under: centering any one of the three against something but the band.
    for _, bar in ipairs({ 8, 18, 26, 37, 48 }) do
        for _, slot in ipairs({ 10, 18, 32 }) do
            local _, window, cfg = scene(function(c)
                c.header.height = bar
                c.frame.controlSize = slot
            end)
            local band = window:TitleBandHeight()
            assertEqual(band, cfg.frame.padding + bar - 2)
            local e = window:HeaderInset()
            local where = ("bar %d, slot %d"):format(bar, slot)
            local function centered(mid, h, what)
                if h > band + 2 * e then
                    assertEqual(offFrameTop(window, mid) + h / 2, 0, where .. ": " .. what .. " left the frame")
                else
                    assertEqual(mid, 0, where .. ": " .. what .. " is off the midline")
                end
            end
            centered(midOf(window.controls.settings), slot, "the strip")
            centered(titleMid(window), cfg.header.size, "the title")
            local _, _, _, _, sy = window.sessionLine:GetPoint(1)
            centered(sy, math.max(cfg.header.size + 4, 12), "the session line")
        end
    end
end)

test("HeaderControls: the shipped icon fills the title's own 12px box", function()
    -- Ka0s DPS Race centers a 12px icon in an 18px slot on the same line as its
    -- 12px title. Shipped here, the art is 18 * 0.72 floored = 12 -- the header
    -- font's size -- on a whole-pixel inset of 3, so the icon and the title are
    -- one 12px box on one midline. The old 16px slot drew an 11px icon 2.5px
    -- into its slot: half a pixel off the title's center line.
    -- COMPUTED (rule R3): the recorded anchors and the configured sizes, never
    -- a geometry read.
    -- red under: controlSize = 16 in defaults/Profile.lua.
    local _, window, cfg = scene()
    local slot = cfg.frame.controlSize
    local art  = window.controls.settings.tex.__w
    assertEqual(slot, 18)
    assertEqual(art, cfg.header.size, "the icon is not as tall as the title")
    local inset = (slot - art) / 2
    assertEqual(inset, math.floor(inset), "the icon sits on a half pixel")
    assertEqual(midOf(window.controls.settings), titleMid(window),
        "the icon and the title do not share a center line")
end)

test("HeaderControls: a control taller than its bar overflows DOWNWARD", function()
    -- Centering a 32px control in a 22px bar puts its top above the frame, where
    -- part of it is drawn outside the window.
    local _, window = scene(function(cfg)
        cfg.header.height = 18
        cfg.frame.controlSize = 32
    end)
    assertEqual(offFrameTop(window, midOf(window.controls.settings)) + 32 / 2, 0, "the top is not the frame's edge")
end)

--- The three numbers a control's icon is actually tinted with.
local function tintOf(button)
    local c = button.tex.__vertexColor
    return c[1], c[2], c[3]
end

test("HeaderControls: a control at rest takes the control color", function()
    -- The art ships white and is tinted by a MULTIPLY, so the shipped default --
    -- the collection's control gray, DPS Race's `Style.REST` -- is what the icons
    -- are drawn in, and they read as chrome rather than as a line of the header
    -- text. It is a picker, not a switch, so a profile can say otherwise: under
    -- Custom (the shipped mode is `skin` since MM-A1, Ka0s Default's `icon.tint`
    -- being the same gray; tests/test_skin_window.lua).
    local _, window = scene(function(cfg)
        cfg.header.color = { r = 1, g = 0.82, b = 0, a = 1 }
    end)
    local r, g, b = tintOf(window.controls.settings)
    assertEqual(r .. "," .. g .. "," .. b, "0.7,0.7,0.72")

    local _, tinted = scene(function(cfg)
        cfg.frame.controlColorMode = "custom"
        cfg.frame.controlColor = { r = 0.2, g = 0.4, b = 0.6, a = 1 }
    end)
    local tr, tg, tb = tintOf(tinted.controls.settings)
    assertEqual(tr .. "," .. tg .. "," .. tb, "0.2,0.4,0.6")
end)

test("HeaderControls: the shipped strip is DPS Race's: gray at rest, full strength", function()
    -- DPS Race's controls sit at `Style.REST` (0.7, 0.7, 0.72) at full alpha. Under the
    -- pointer they take Ka0s Default's `text.link` orange since smoke round 1 (SR-MM, the
    -- owner's ruling 4: every title-bar control in every window lights in the link color; it was
    -- `btn.hover` gold). The reveal ships off, so no control is faded.
    -- red under: hoverReveal = true or a white controlColor in the defaults.
    local _, window = scene()
    for _, key in ipairs({ "close", "minimize", "lock", "settings", "segment", "reset", "export" }) do
        local b = window.controls[key]
        assertEqual(b:GetAlpha(), 1, key .. " is faded at rest")
        local r, g, bl = tintOf(b)
        assertEqual(r .. "," .. g .. "," .. bl, "0.7,0.7,0.72", key .. " is not the rest gray")
    end
    window.controls.lock:_run("OnEnter")
    local r, g, b = tintOf(window.controls.lock)
    assertEqual(r .. "," .. g .. "," .. b, "1,0.5,0", "the text.link hover is gone")
end)

test("HeaderControls: the control under the pointer takes the HOVER color", function()
    -- Hover is the only feedback a control gives, and the two colors are what
    -- makes it readable at a glance rather than a brightness a player has to
    -- compare against its neighbors.
    local _, window = scene()
    window.controls.settings:_run("OnEnter")

    -- Ka0s Default's `text.link`, the shipped `skin` mode's hover since SR-MM.
    local r, g, b = tintOf(window.controls.settings)
    assertEqual(r .. "," .. g .. "," .. b, "1,0.5,0")
    local nr, ng, nb = tintOf(window.controls.lock)
    assertEqual(nr .. "," .. ng .. "," .. nb, "0.7,0.7,0.72",
        "a control the pointer is not on changed color")

    window.controls.settings:_run("OnLeave")
    local br, bg, bb = tintOf(window.controls.settings)
    assertEqual(br .. "," .. bg .. "," .. bb, "0.7,0.7,0.72", "the hover color outlived the pointer")
end)

test("HeaderControls: both colors come from config", function()
    local _, window = scene(function(cfg)
        cfg.frame.controlColorMode, cfg.frame.controlHoverColorMode = "custom", "custom"
        cfg.frame.controlColor      = { r = 0, g = 0, b = 1, a = 1 }
        cfg.frame.controlHoverColor = { r = 0, g = 1, b = 0, a = 1 }
    end)
    window.controls.export:_run("OnEnter")
    local r, g, b = tintOf(window.controls.export)
    assertEqual(r .. "," .. g .. "," .. b, "0,1,0")
end)

test("HeaderControls: each color has its OWN color mode", function()
    -- Two modes rather than one, because hover and rest are two independent answers. A shared
    -- mode would make the pointer's color identical to the resting one for anybody who chose
    -- class, which is the one thing a hover color must never be.
    -- red under: a single `controlColorMode` key driving both, or reading the retired boolean.
    local inst, window = scene(function(cfg)
        cfg.frame.controlColor          = { r = 0, g = 0, b = 1, a = 1 }
        cfg.frame.controlHoverColor     = { r = 0, g = 1, b = 0, a = 1 }
        cfg.frame.controlColorMode      = "class"
        cfg.frame.controlHoverColorMode = "custom"
    end)
    -- Compared against the reader itself rather than against a literal: whose class it is, is
    -- the subject of another case, and hard-coding a hue here would only re-test the mock.
    local cr, cg, cb = inst.NS.PlayerClassRGB()
    assertTrue(cr ~= nil, "the scene has no readable class to color with")

    local r, g, b = tintOf(window.controls.settings)
    assertEqual(r .. "," .. g .. "," .. b, cr .. "," .. cg .. "," .. cb,
        "the resting color is not classed")

    window.controls.settings:_run("OnEnter")
    local hr, hg, hb = tintOf(window.controls.settings)
    assertEqual(hr .. "," .. hg .. "," .. hb, "0,1,0",
        "the resting mode classed the hover color too")
end)

test("HeaderControls: the hover mode classes the hover color and nothing else", function()
    -- The other direction, and the one the type change put at risk: `hovered and A or B` used
    -- to answer B whenever A was false, and a mode STRING is never falsy -- so the same idiom
    -- would now answer the hover mode always instead of the resting one always. Same trap,
    -- opposite direction.
    -- red under: collapsing the resting/hover branch back to that idiom.
    local inst, window = scene(function(cfg)
        cfg.frame.controlColor          = { r = 0, g = 0, b = 1, a = 1 }
        cfg.frame.controlHoverColor     = { r = 0, g = 1, b = 0, a = 1 }
        cfg.frame.controlColorMode      = "custom"
        cfg.frame.controlHoverColorMode = "class"
    end)
    local cr, cg, cb = inst.NS.PlayerClassRGB()
    assertTrue(cr ~= nil, "the scene has no readable class to color with")

    local r, g, b = tintOf(window.controls.settings)
    assertEqual(r .. "," .. g .. "," .. b, "0,0,1", "the hover mode classed the resting color")

    window.controls.settings:_run("OnEnter")
    local hr, hg, hb = tintOf(window.controls.settings)
    assertEqual(hr .. "," .. hg .. "," .. hb, cr .. "," .. cg .. "," .. cb,
        "the hover mode did not class the hover color")
end)

test("HeaderControls: both flags off is the shipped look, unchanged", function()
    -- Every existing window is this one, and neither flag ships on.
    local _, window = scene()
    local r, g, b = tintOf(window.controls.settings)
    assertEqual(r .. "," .. g .. "," .. b, "0.7,0.7,0.72")
end)

test("HeaderControls: control size comes from config", function()
    local _, window = scene(function(cfg) cfg.frame.controlSize = 24 end)
    assertEqual(window.controls.settings.__w, 24)
end)

test("HeaderControls: the width reserved equals the width occupied", function()
    -- These are two different computations of one number -- what the title
    -- reserves on its right, and where the leftmost control actually lands -- and
    -- if they are ever derived differently a title runs underneath a button.
    local _, window = scene()

    local leftmost = 0
    for _, key in ipairs({ "minimize", "lock", "settings", "segment", "reset", "export" }) do
        local x = offsetOf(window.controls[key])
        if x and x < leftmost then leftmost = x end
    end
    -- How far in from the frame's right edge the strip actually reaches: the
    -- leftmost control's offset plus its own width.
    local occupied = -leftmost + 18

    -- What the title reserves. This is the number that has to cover it.
    local reserved = window:HeaderRightInset()
    assertTrue(reserved >= occupied,
        "the title reserves " .. reserved .. " but the strip reaches " .. occupied)
    -- BOTH SIDES, or the name is a lie: under-reservation runs the title under a
    -- control, and arbitrary over-reservation truncates it for no reason. One
    -- padding of slack is the placement's own leading offset.
    assertTrue(reserved <= occupied + window.layout.padding * 2,
        "the title reserves " .. reserved .. " for a strip only " .. occupied .. " wide")
end)

test("HeaderControls: a stored header.show = false still draws the strip and reserves its room", function()
    -- The owner's ruling D3 (2026-12-14): the title bar can no longer be hidden, so nothing reads
    -- the retired key; migrations[29] prunes it, and a hand edit that puts it back changes nothing.
    -- red under: WidthUsed answering 0, or Apply hiding the controls, for `header.show == false`.
    local inst, window = scene(function(cfg) cfg.header.show = false end)
    assertTrue(inst.NS.HeaderControls.WidthUsed(window) > 0, "the strip reserves no room")
    assertTrue(window.controls.settings:IsShown(), "the settings control is hidden")
end)

-- ---------------------------------------------------------------------------
-- The art ladder
-- ---------------------------------------------------------------------------

test("HeaderControls: with no atlas the ASCII rung draws", function()
    -- The bottom rung, and it exists because Unicode glyphs shipped once and
    -- rendered as replacement boxes. It must never be unreachable.
    local inst, window = scene()
    withoutOurArt(inst)
    inst.mocks.setAtlases({})
    inst.NS.HeaderControls:Apply(window)

    assertFalse(window.controls.settings.tex:IsShown(), "no atlas resolved")
    assertTrue(window.controls.settings.glyph:IsShown(), "so the ASCII rung draws")
    assertTrue((window.controls.settings.glyph:GetText() or ""):match("^%w") ~= nil
        or window.controls.settings.glyph:GetText() == "*",
        "and it is an ASCII character, not a glyph the font may lack")
end)

test("HeaderControls: an atlas beats the ASCII rung", function()
    local inst, window = scene()
    withoutOurArt(inst)
    inst.mocks.setAtlases({ ["GM-icon-settings"] = true })
    inst.NS.HeaderControls:Apply(window)

    assertTrue(window.controls.settings.tex:IsShown(), "the atlas wins where it exists")
    assertFalse(window.controls.settings.glyph:IsShown())
end)

test("HeaderControls: an unlocked padlock is drawn at the same weight as its neighbors", function()
    -- A window ships UNLOCKED, so the dimmed "off" half was the state the strip
    -- was in by default: one control at 0.45 beside six at full strength, which
    -- reads as a half-broken icon rather than as a state. The state is carried by
    -- the glyph (our art has both halves) and, on the atlas rung, by desaturation.
    -- red under: restoring the 0.45 alpha on any rung, in drawIcon or applyTint.
    local inst, window, cfg = scene()

    local function alphas()
        local out = {}
        for _, key in ipairs({ "close", "minimize", "lock", "settings", "segment", "reset", "export" }) do
            local b = window.controls[key]
            out[key] = b.tex:IsShown() and b.tex:GetAlpha() or b.glyph:GetAlpha()
        end
        return out
    end

    for _, locked in ipairs({ true, false }) do
        cfg.frame.locked = locked
        inst.NS.HeaderControls:Apply(window)
        local a = alphas()
        for key, value in pairs(a) do
            assertEqual(value, a.close,
                ("%s is drawn at a different weight to close, locked=%s"):format(key, tostring(locked)))
        end
        assertEqual(a.lock, 1, "the padlock is not at full strength, locked=" .. tostring(locked))
    end
end)

test("HeaderControls: the padlock's two states do not draw the same", function()
    -- One asset, two states. If they render identically the control stops being
    -- a state indicator, which is the only reason it is an icon rather than a
    -- word.
    local inst, window, cfg = scene()
    local function art()
        local b = window.controls.lock
        return table.concat({ tostring(b.tex:GetTexture()), tostring(b.tex:GetAtlas()),
                              tostring(b.tex.__desaturated), tostring(b.tex:GetAlpha()),
                              tostring(b.glyph:GetText()) }, "/")
    end

    cfg.frame.locked = true
    inst.NS.HeaderControls:Apply(window)
    local locked = art()

    cfg.frame.locked = false
    inst.NS.HeaderControls:Apply(window)
    assertFalse(art() == locked, "an open padlock and a closed one must differ")
end)

test("HeaderControls: minimize shows the opposite of the state it is in", function()
    local inst, window, cfg = scene()
    local function art()
        local b = window.controls.minimize
        return table.concat({ tostring(b.tex:GetTexture()), tostring(b.tex:GetAtlas()),
                              tostring(b.glyph:GetText()) }, "/")
    end

    cfg.frame.minimized = false
    inst.NS.HeaderControls:Apply(window)
    local expanded = art()

    cfg.frame.minimized = true
    inst.NS.HeaderControls:Apply(window)
    assertFalse(art() == expanded, "collapsed and expanded must not look the same")
end)

test("HeaderControls: a glyph is never given text before a font", function()
    -- This took the whole addon down once, before a single window existed:
    -- SetText on a FontString with no font raises. Attach must set no text.
    -- The mock raises on SetText before SetFont, exactly as the client does, so
    -- the whole assertion is that building a window does not throw. The earlier
    -- version wrapped that in two further checks which could not fail: T.load
    -- either returns an instance or raises, and scene() cannot hand back a nil
    -- window without having raised first.
    local ok, err = pcall(scene)
    assertTrue(ok, "building a window raised: " .. tostring(err))
end)

-- ---------------------------------------------------------------------------
-- Clicks
-- ---------------------------------------------------------------------------

test("HeaderControls: reset asks before it wipes anything", function()
    -- The dialog reaches OUTSIDE this addon -- it clears the data Blizzard's own
    -- meter is showing -- so the button must open it and reset nothing itself.
    -- red under: calling Provider.Reset from the click.
    local inst, window = scene()
    local asked
    inst.mocks.StaticPopup_Show = function(key) asked = key end
    inst.mocks.resetMeterCalls()

    window.controls.reset:_run("OnClick")
    assertEqual(asked, "MULTIMETERS_RESET_METER_DATA")
    assertTrue(inst.mocks.__meter.calls.ResetAllCombatSessions == nil,
        "the click reset the meter without asking")
end)

test("HeaderControls: the reset confirmation opens in the CENTER of the screen", function()
    -- A StaticPopup anchors into the popup stack, near the top of the screen --
    -- so the one dialog that asks before destroying data opened nowhere near
    -- where the player was looking when they clicked a header control.
    -- red under: a bare StaticPopup_Show.
    local inst, window = scene()
    local dialog = inst.mocks.__stubFrame and inst.mocks.__stubFrame("Frame")
        or CreateFrame("Frame")
    inst.mocks.StaticPopup_Show = function() return dialog end

    window.controls.reset:_run("OnClick")

    local point, _, relativePoint = dialog:GetPoint(1)
    assertEqual(point, "CENTER")
    assertEqual(relativePoint, "CENTER")
    assertEqual(dialog:GetNumPoints(), 1, "the stack's own anchor was left on the dialog")
end)

test("HeaderControls: minimize writes through the settings seam", function()
    -- Not by poking the config table: NS.SetByPath is what publishes
    -- CONFIG_CHANGED, and it is what the panel's own checkbox writes through, so
    -- a direct poke leaves the panel and the window disagreeing.
    -- red under: `frameCfg.minimized = not frameCfg.minimized`.
    local _, window, cfg = scene()
    assertFalse(cfg.frame.minimized and true or false)

    window.controls.minimize:_run("OnClick")
    assertEqual(cfg.frame.minimized, true)

    window.controls.minimize:_run("OnClick")
    assertEqual(cfg.frame.minimized, false)
end)

test("HeaderControls: the minimize control writes frame.minimized and draws the library's own art", function()
    -- The control, its setting and its stored path are spelled the US way; the ART stays
    -- `minimise`, because that is LibKa0s-Media-1.0's catalog key (media/icons/minimise.tga), a
    -- library field name this repository does not own.
    -- red under: the control still keyed `minimize`, or the art renamed to a file that does not exist.
    local inst, window, cfg = scene()
    local b = window.controls.minimize
    assertTrue(b ~= nil, "no control keyed minimize")
    assertTrue(tostring(b.tex:GetTexture()):find(ICON_PATH .. "minimise", 1, true) ~= nil,
        "the expanded window must draw the catalog's minimise art")

    b:_run("OnClick")
    assertEqual(cfg.frame.minimized, true, "the click did not write window.frame.minimized")
    inst.NS.HeaderControls:Apply(window)
    assertTrue(tostring(b.tex:GetTexture()):find(ICON_PATH .. "expand", 1, true) ~= nil,
        "the collapsed window must draw the catalog's expand art")
end)

test("HeaderControls: the lock button toggles this window only", function()
    local _, window, cfg = scene()
    local before = cfg.frame.locked and true or false
    window.controls.lock:_run("OnClick")
    assertFalse((cfg.frame.locked and true or false) == before)
end)

-- ---------------------------------------------------------------------------
-- Hover reveal
-- ---------------------------------------------------------------------------

test("HeaderControls: only the control under the pointer is revealed", function()
    -- The reveal used to be a property of the STRIP -- the pointer touching the
    -- title bar anywhere brought all seven up together, and the one actually
    -- under the pointer was told apart by a highlight drawn behind it. Six
    -- controls lighting up answers "the header is live"; what a player is asking
    -- is "which of these am I about to click".
    -- red under: a strip-wide alpha driven off dragBar.
    local _, window = scene(withReveal)
    local rest = window.controls.settings:GetAlpha()
    assertTrue(rest < 1, "the controls start faded")

    window.controls.settings:_run("OnEnter")
    assertEqual(window.controls.settings:GetAlpha(), 1)
    assertEqual(window.controls.lock:GetAlpha(), rest,
        "a control the pointer is not on came up too")

    window.controls.settings:_run("OnLeave")
    assertEqual(window.controls.settings:GetAlpha(), rest)
end)

test("HeaderControls: the title bar itself reveals nothing", function()
    -- dragBar is still hooked -- a control's OnLeave asks it whether the pointer
    -- merely moved to the bar beside it -- but it no longer brings the strip up.
    local _, window = scene(withReveal)
    local rest = window.controls.settings:GetAlpha()
    window.dragBar:_run("OnEnter")
    for _, key in ipairs({ "minimize", "lock", "settings", "segment", "reset", "export" }) do
        assertEqual(window.controls[key]:GetAlpha(), rest, key .. " came up with the bar")
    end
end)

test("HeaderControls: the reveal moves rather than accumulating", function()
    -- A leave can arrive AFTER the next control's enter, and clearing the hover
    -- unconditionally on leave clears one that has already moved on.
    -- red under: window.hoveredControl = nil on every leave.
    local _, window = scene(withReveal)
    window.controls.settings:_run("OnEnter")
    window.controls.lock:_run("OnEnter")
    window.controls.settings:_run("OnLeave")

    assertEqual(window.controls.lock:GetAlpha(), 1, "the control under the pointer is not lit")
    assertTrue(window.controls.settings:GetAlpha() < 1,
        "the control the pointer left is still lit")
end)

test("HeaderControls: with the reveal off, hover is color alone", function()
    -- `hoverReveal` off means every control stays visible, which is the whole
    -- point of the setting -- so the hover color is the only thing left to say
    -- which one the pointer is on, and it still has to say it.
    local _, window = scene(function(cfg) cfg.frame.hoverReveal = false end)
    assertEqual(window.controls.export:GetAlpha(), 1)

    window.controls.export:_run("OnEnter")
    assertEqual(window.controls.export:GetAlpha(), 1, "the reveal-off strip moved")
    assertEqual(window.controls.lock:GetAlpha(), 1, "a control faded with the reveal off")
    local c = window.controls.export.tex.__vertexColor
    assertEqual(c[1] .. "," .. c[2] .. "," .. c[3], "1,0.5,0")   -- Ka0s Default's text.link (SR-MM)
end)

test("HeaderControls: both ends of the reveal are settings, and default to what was hardcoded", function()
    -- 0.25 at rest and 1 under the pointer were literals in restAlpha until they
    -- became these two rows, so the shipped values ARE the old behavior -- a
    -- window that never touches either slider must be drawn exactly as it was.
    -- The REVEAL ships off now (2026-10-24, to match DPS Race), so this case
    -- turns it on: the faded end still has to be 0.25 for anyone who does.
    -- red under: a default that is not the number it replaced.
    local _, window = scene(withReveal)
    window.controls.export:_run("OnEnter")

    assertEqual(window.controls.export:GetAlpha(), 1, "the hovered control is not at the hover value")
    assertEqual(window.controls.lock:GetAlpha(), 0.25, "a resting control is not at the rest value")
end)

test("HeaderControls: the two opacity sliders each move their own end", function()
    -- Two settings because they are two questions, exactly as the two color
    -- modes beside them are: how faint the strip sits, and how far the pointer
    -- lifts one control clear of it.
    -- red under: one slider driving both, or the hover value leaking into rest.
    local _, window = scene(function(cfg)
        cfg.frame.hoverReveal       = true
        cfg.frame.controlAlpha      = 0.6
        cfg.frame.controlHoverAlpha = 0.8
    end)

    assertEqual(window.controls.lock:GetAlpha(), 0.6)
    window.controls.lock:_run("OnEnter")
    assertEqual(window.controls.lock:GetAlpha(), 0.8)
    assertEqual(window.controls.export:GetAlpha(), 0.6, "a resting control took the hover value")
end)

test("HeaderControls: with the reveal off every control sits at the HOVER opacity", function()
    -- With fading off there is no faded state to have an opacity, so `controlAlpha`
    -- is not read at all -- and the value the strip sits at is the one a player
    -- who has just turned fading off means by "how visible are these", which is
    -- the hover end. Setting the rest slider to something absurd must not dim a
    -- strip that has opted out of dimming.
    -- red under: reveal-off falling through to controlAlpha, which would hide the
    -- whole strip for anyone who had set a low faded level and then switched off.
    local _, window = scene(function(cfg)
        cfg.frame.hoverReveal       = false
        cfg.frame.controlAlpha      = 0.05
        cfg.frame.controlHoverAlpha = 0.7
    end)

    for _, key in ipairs({ "close", "lock", "settings", "export" }) do
        assertEqual(window.controls[key]:GetAlpha(), 0.7, key .. " ignored the reveal-off rule")
    end
end)

test("HeaderControls: an out-of-range opacity is clamped, not passed through", function()
    -- These arrive from a SavedVariables file a player can hand-edit, and an alpha
    -- outside 0..1 is not an error -- the widget silently draws the nearest legal
    -- value, which reads as the setting not working.
    -- red under: handing frameCfg straight to SetAlpha.
    local _, window = scene(function(cfg)
        cfg.frame.hoverReveal       = true
        cfg.frame.controlAlpha      = -3
        cfg.frame.controlHoverAlpha = 42
    end)

    assertEqual(window.controls.lock:GetAlpha(), 0)
    window.controls.lock:_run("OnEnter")
    assertEqual(window.controls.lock:GetAlpha(), 1)
end)

test("HeaderControls: hover reveal off means always visible", function()
    local _, window = scene(function(cfg) cfg.frame.hoverReveal = false end)
    assertEqual(window.controls.settings:GetAlpha(), 1)
end)

test("HeaderControls: hooking hover does not unseat the drag", function()
    -- dragBar already carries OnDragStart/OnDragStop, and hover is hooked onto
    -- the SAME frame. The risk is a hook that replaces rather than appends.
    --
    -- Asserting the drag scripts are still present cannot catch that -- hover
    -- only ever touches OnEnter/OnLeave, so the drag survives even a plain
    -- SetScript and the assertion passes either way. What has to be pinned is
    -- that hover did not blow away a PRE-EXISTING handler on the slot it uses,
    -- so this puts one there first and checks it still runs.
    -- red under: SetScript in HookHover.
    local inst = T.load()
    local cfg = inst.NS.Database.GetWindows()[1]
    local window = inst.NS.Window.New(cfg)

    local ours = 0
    window.dragBar:HookScript("OnEnter", function() ours = ours + 1 end)
    inst.NS.HeaderControls:HookHover(window)

    window.dragBar:_run("OnEnter")
    assertEqual(ours, 1, "hover replaced a handler that was already on OnEnter")
    assertTrue(window.dragBar:GetScript("OnDragStart") ~= nil, "the drag was replaced")
end)

test("HeaderControls: a locked window can still reveal its controls", function()
    -- ApplyLock used to disable dragBar's mouse, and a mouse-disabled frame
    -- fires no OnEnter -- so the reveal was dead in the one case a player most
    -- wants it. Locking is gated by the empty RegisterForDrag, not by the mouse.
    -- red under: dragBar:EnableMouse(not locked).
    local _, window = scene(function(cfg) cfg.frame.locked = true end)
    assertEqual(window.dragBar.__mouseEnabled, true,
        "a locked window's title bar took no mouse, so it cannot hover")
end)

test("HeaderControls: our own art is the FIRST rung", function()
    -- Custom art does not retire the ladder -- it goes in front of it. The two
    -- rungs behind are the record of two shipped failures, so the one thing that
    -- must be provable is which one won.
    -- red under: the atlas rung being tried first.
    local inst, window = scene()
    inst.mocks.setAtlases({ ["GM-icon-settings"] = true })
    inst.NS.HeaderControls:Apply(window)

    local tex = window.controls.settings.tex
    assertTrue(tex:IsShown())
    assertTrue((tostring(tex:GetTexture())):find("icons", 1, true) ~= nil,
        "the atlas won even though our own art loaded")
end)

test("HeaderControls: a missing TGA falls through to the atlas", function()
    -- An addon-shipped texture can fail to load, and it fails the SAME SILENT
    -- WAY as the two paths that failed before it: nothing drawn, nothing raised.
    -- red under: assuming our own art always resolves.
    local inst, window = scene()
    withoutOurArt(inst)
    inst.mocks.setAtlases({ ["GM-icon-settings"] = true })
    inst.NS.HeaderControls:Apply(window)

    local tex = window.controls.settings.tex
    assertTrue(tex:IsShown(), "nothing drew at all")
    assertEqual(tex:GetAtlas(), "GM-icon-settings")
end)

test("HeaderControls: a failed path is not left set under the next rung", function()
    -- FirstTexture mutates a real Texture to find out whether a file exists,
    -- because there is no query for one. On a miss it has to clear up after
    -- itself, or the failed path stays set underneath whatever draws next.
    -- red under: returning nil without clearing.
    local inst, window = scene()
    withoutOurArt(inst)
    inst.mocks.setAtlases({})
    inst.NS.HeaderControls:Apply(window)

    local tex = window.controls.settings.tex
    assertTrue(tex.__texture == nil,
        "the failed path was left on the texture: " .. tostring(tex.__texture))
end)

-- ---------------------------------------------------------------------------
-- What review found, and what now pins it
-- ---------------------------------------------------------------------------

test("HeaderControls: a click writes to the window it was clicked ON", function()
    -- THE WORST BUG IN THE FIRST CUT. `window.`-prefixed paths resolve against
    -- ONE integer -- the active window id -- and NS.SetByPath takes only
    -- (path, value), so the third argument this passed was silently ignored.
    -- Clicking minimize on the second window wrote to whichever one the settings
    -- panel had last been left on: a control changing a window the player is not
    -- even looking at.
    -- red under: calling SetByPath without setting the active window first.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    NS.WindowManager:Create("Second")
    local cfgs = NS.Database.GetWindows()
    assertTrue(#cfgs >= 2, "the fixture needs two windows")

    local first  = NS.Window.New(cfgs[1])
    local second = NS.Window.New(cfgs[2])

    -- Point the panel at the FIRST window, then click the SECOND window's button.
    NS.State.SetActiveWindow(cfgs[1].id)
    second.controls.minimize:_run("OnClick")

    assertEqual(cfgs[2].frame.minimized, true, "the clicked window did not change")
    assertFalse(cfgs[1].frame.minimized and true or false,
        "the click landed on the window the PANEL had selected, not the one clicked")
    assertTrue(first ~= nil)
end)

test("HeaderControls: the gear points the panel at its own window", function()
    -- Same mechanism, and the reason it exists: the pages that open must be
    -- about THIS window rather than whichever the picker was last left on.
    -- red under: OpenOptionsPanel called without setting the active id.
    local inst = T.load{ enable = true }
    local NS = inst.NS
    NS.WindowManager:Create("Second")
    local cfgs = NS.Database.GetWindows()
    local second = NS.Window.New(cfgs[2])

    NS.State.SetActiveWindow(cfgs[1].id)
    second.controls.settings:_run("OnClick")
    assertEqual(NS.State.activeWindowId, cfgs[2].id)
end)

test("HeaderControls: the padlock's ASCII rung differs between states", function()
    -- The atlas rung tells two states apart by desaturating. The ASCII rung has
    -- no such trick, so it needs a second character -- and without one a client
    -- with no atlas drew the identical padlock locked and unlocked.
    -- red under: one `ascii` for both states.
    local inst, window, cfg = scene()
    withoutOurArt(inst)
    inst.mocks.setAtlases({})

    cfg.frame.locked = true
    inst.NS.HeaderControls:Apply(window)
    local lockedChar = window.controls.lock.glyph:GetText()

    cfg.frame.locked = false
    inst.NS.HeaderControls:Apply(window)
    assertFalse(window.controls.lock.glyph:GetText() == lockedChar,
        "the ASCII padlock reads the same locked and unlocked")
end)

test("HeaderControls: the strip fits at every size the schema allows", function()
    -- Every control is `controlSize` wide and the pitch is accumulated from what
    -- was actually placed, so no size the slider can produce may overlap two
    -- controls or leave a hole between them.
    -- red under: dx = -(padding + index * (size + GAP)) with a mixed-width strip.
    for _, size in ipairs({ 10, 14, 18, 24, 32 }) do
        local inst, window = scene(function(cfg) cfg.frame.controlSize = size end)
        local placed = {}
        -- Right to left, the strip's order since AD-86-MM (extras · settings · close).
        for _, key in ipairs({ "close", "settings", "minimize", "lock",
                               "segment", "reset", "export" }) do
            local b = window.controls[key]
            if b and b:IsShown() then
                placed[#placed + 1] = { x = offsetOf(b), w = size, key = key }
            end
        end
        for i = 2, #placed do
            local right, left = placed[i - 1], placed[i]
            -- Right-to-left: each control's own right edge must clear the
            -- previous one's left edge, with the gap intact: HEADER.GAP's 6 since
            -- AD-86-MM (re-pinned from 4).
            local gap = (-left.x) - ((-right.x) + right.w)
            assertEqual(gap, 6,
                ("size %d: %s to %s gap was %d"):format(size, right.key, left.key, gap))
        end
        assertTrue(inst ~= nil)
    end
end)

test("HeaderControls: a degraded install still gets its close button", function()
    -- The close button used to be LibKa0s', whose degraded stub answers nil, so
    -- a window on a degraded install had no way to be closed from its own header
    -- and WidthUsed had to guess whether the button existed. It is ours now: the
    -- strip is the same seven controls with or without the library.
    -- red under: building index 0 through NS.MakeCloseButton.
    local inst = T.load()
    inst.NS.MakeCloseButton = function() return nil end
    local window = inst.NS.Window.New(inst.NS.Database.GetWindows()[1])

    assertTrue(window.controls.close ~= nil, "the header lost its close button")
    -- Seven controls at the shipped 18, six gaps of HEADER.GAP's 6 (re-pinned from 4, AD-86-MM).
    assertEqual(inst.NS.HeaderControls.WidthUsed(window), 7 * 18 + 6 * 6)
end)

test("HeaderControls: the close button closes the window", function()
    -- It stopped being LibKa0s' widget, and with it went the onClick LibKa0s
    -- wired. The one thing the control has to do is the one thing that moved.
    local _, window = scene()
    window.controls.close:_run("OnClick")
    assertFalse(window.frame:IsShown(), "the close button did not close the window")
end)

test("HeaderControls: the art is drawn INSIDE its slot, not across it", function()
    -- The art ships as a solid glyph that reaches its own edges. Drawn at the
    -- full slot it read far heavier than the header text beside it, which is
    -- what the first look at it in game said.
    -- red under: button.tex:SetAllPoints(button).
    local _, window = scene(function(cfg) cfg.frame.controlSize = 20 end)
    local tex = window.controls.settings.tex
    assertTrue(tex.__w > 0 and tex.__w < 20,
        "the icon is drawn at " .. tostring(tex.__w) .. " in a 20px slot")
end)

test("HeaderControls: a control keeps its reveal as the pointer arrives", function()
    -- The controls sit FIVE FRAME LEVELS ABOVE the drag bar so they win the
    -- click, which also means the pointer arriving on one LEAVES the bar. The
    -- bar's own leave must not undo the control's enter, whichever order the two
    -- events arrive in.
    -- red under: dragBar's OnLeave clearing window.hoveredControl unconditionally.
    local _, window = scene(withReveal)
    window.dragBar:_run("OnEnter")

    -- The pointer crosses from the bar onto a control, leave first.
    window.dragBar:_run("OnLeave")
    window.controls.settings:_run("OnEnter")
    assertEqual(window.controls.settings:GetAlpha(), 1,
        "the control did not come up as the pointer reached it")

    -- And in the other order, which is what a live client actually sends.
    window.controls.settings:_run("OnLeave")
    window.controls.lock:_run("OnEnter")
    window.dragBar:_run("OnLeave")
    assertEqual(window.controls.lock:GetAlpha(), 1,
        "the bar's leave took the control's reveal with it")
end)

test("HeaderControls: the segment button opens the same menu the session line does", function()
    -- Two routes to one menu. The button is the discoverable one; the label
    -- stays clickable because that is muscle memory.
    -- red under: a dead branch in onClick.
    local _, window = scene()
    local opened = 0
    window.OpenSegmentMenu = function() opened = opened + 1 end

    window.controls.segment:_run("OnClick")
    assertEqual(opened, 1, "the segment button opened nothing")
end)

test("HeaderControls: the export button hands Export the WINDOW", function()
    -- Not its config: Export.Open reads the instance to place its modal over the
    -- window it was opened from, and a config table has no frame to measure.
    -- red under: E:Open(window.config).
    local inst, window = scene()
    local got
    inst.NS.Export.Open = function(a, b) got = (a == inst.NS.Export) and b or a end

    window.controls.export:_run("OnClick")
    assertTrue(got == window, "export was handed something other than the window")
end)

test("HeaderControls: the gear opens the panel", function()
    local inst, window = scene()
    local opened = 0
    inst.NS.OpenOptionsPanel = function() opened = opened + 1 end

    window.controls.settings:_run("OnClick")
    assertEqual(opened, 1, "the gear opened nothing")
end)

-- ---------------------------------------------------------------------------
-- The click chain, arm by arm
-- ---------------------------------------------------------------------------
--
-- `onClick` is one seven-way `elseif` on `frame.mmControl` and issue #38 will
-- fold it into a module-level dispatch table. Nothing in the chain shares state
-- with anything else in it, which is exactly why a table can replace it -- and
-- exactly why a mis-keyed row, a dropped guard or a reordered pair of calls
-- would go unnoticed. The cases below pin each arm's OWN outcome, the two guards
-- in front of the chain, and the two orderings the comments call load-bearing,
-- so the fold has something to be checked against.

--- The handler itself, so a case can drive it with a synthetic frame that no
--- control on any window would ever produce.
local function clickHandler(window)
    return window.controls.close:GetScript("OnClick")
end

--- Record every write through the settings seam instead of performing it.
---
--- Returns the log. Nothing reaches the config table while this is installed,
--- which is what lets a case tell "wrote through the seam" apart from "poked the
--- table and happened to end up with the same value".
local function recordWrites(inst)
    local writes = {}
    inst.NS.SetByPath = function(path, value)
        writes[#writes + 1] = { path = path, value = value }
        return true
    end
    return writes
end

test("HeaderControls: a click with no window, or no control, does nothing", function()
    -- The two guards in front of the chain. They are cheap and they look
    -- redundant -- every button this file builds carries both fields -- but the
    -- handler is a plain function on a frame, and a dispatch table that is
    -- indexed before the guards run would raise on the first nil instead of
    -- returning. Silently doing nothing is the pinned behavior.
    -- red under: `ACTIONS[frame.mmControl](frame.mmWindow, ...)` ahead of the guards.
    local inst, window = scene()
    local onClick = clickHandler(window)
    local writes = recordWrites(inst)
    assertTrue(window.frame:IsShown(), "the fixture window starts hidden")

    onClick({})
    onClick({ mmWindow = window })
    onClick({ mmControl = "close" })

    assertTrue(window.frame:IsShown(), "a guarded click reached an arm anyway")
    assertEqual(#writes, 0, "a guarded click wrote through the settings seam")
end)

test("HeaderControls: a control name the chain does not know is a silent no-op", function()
    -- The chain has no `else`, so an unrecognized name falls out of the bottom
    -- and nothing happens. A lookup table has to answer the same way: a missing
    -- key is a name this file does not serve, not an error to raise at a player.
    -- red under: an ACTIONS lookup called without checking the row exists.
    local inst, window = scene()
    local onClick = clickHandler(window)
    local writes = recordWrites(inst)

    local ok, err = pcall(onClick, { mmWindow = window, mmControl = "notacontrol" })
    assertTrue(ok, "an unknown control name raised: " .. tostring(err))
    assertTrue(window.frame:IsShown(), "an unknown control name reached an arm")
    assertEqual(#writes, 0)
end)

test("HeaderControls: the two toggles name the EXACT settings paths", function()
    -- The path string IS the contract -- NS.SetByPath resolves it against the
    -- schema index and answers `Setting not found` for anything else, silently
    -- from a click's point of view. `window.frame.minimized` and
    -- `window.frame.locked`, and the value written is a BOOLEAN rather than
    -- whatever truthy thing was stored.
    -- red under: a table row spelling `windows.frame.minimized`.
    local inst, window, cfg = scene()
    local writes = recordWrites(inst)

    window.controls.minimize:_run("OnClick")
    window.controls.lock:_run("OnClick")

    assertEqual(#writes, 2)
    assertEqual(writes[1].path, "window.frame.minimized")
    assertEqual(writes[1].value, true)
    assertEqual(writes[2].path, "window.frame.locked")
    assertEqual(writes[2].value, true)
    assertFalse(cfg.frame.minimized and true or false,
        "the click poked the config table as well as writing through the seam")
end)

test("HeaderControls: a toggle inverts what is STORED, as a boolean", function()
    -- `not (frameCfg.locked and true or false)` rather than `not frameCfg.locked`,
    -- so a profile holding a truthy non-boolean -- which SavedVariables can carry
    -- across a schema change -- still writes `false` rather than `nil`. A schema
    -- row that validates booleans refuses nil, and the toggle would stop working
    -- for exactly the profiles that most needed it to.
    -- red under: `write(window, "locked", not frameCfg.locked)`.
    local inst, window, cfg = scene()
    local writes = recordWrites(inst)

    cfg.frame.locked = "yes"
    cfg.frame.minimized = true
    window.controls.lock:_run("OnClick")
    window.controls.minimize:_run("OnClick")

    assertEqual(writes[1].value, false, "a truthy stored value did not invert to false")
    assertEqual(writes[2].value, false)
end)

test("HeaderControls: a toggle points the seam at this window BEFORE it writes", function()
    -- ORDER, not merely presence. `window.`-prefixed paths resolve against the
    -- ONE active window id, so a write that lands before the id is set lands on
    -- whichever window the panel was last left on -- the bug the "clicked ON"
    -- case above pins by outcome. This pins the mechanism, because a dispatch
    -- table is exactly the shape in which the two lines get swapped.
    -- red under: set(...) ahead of NS.State.SetActiveWindow.
    local inst, window = scene()
    local log = {}
    local realSet = inst.NS.State.SetActiveWindow
    inst.NS.State.SetActiveWindow = function(id)
        log[#log + 1] = "active:" .. tostring(id)
        return realSet(id)
    end
    inst.NS.SetByPath = function(path) log[#log + 1] = "write:" .. tostring(path) end

    window.controls.lock:_run("OnClick")

    assertEqual(log[1], "active:" .. tostring(window.id))
    assertEqual(log[2], "write:window.frame.locked")
end)

test("HeaderControls: with no settings seam a toggle changes nothing and raises nothing", function()
    -- NS.SetByPath is resolved at CALL time because settings/ loads after
    -- modules/, and on a load that never got there it is simply absent. The
    -- click must return quietly rather than erroring in a player's face every
    -- time they reach for the padlock.
    -- red under: an ACTIONS row calling NS.SetByPath unguarded.
    local inst, window, cfg = scene()
    inst.NS.SetByPath = nil

    local ok, err = pcall(function() window.controls.minimize:_run("OnClick") end)
    assertTrue(ok, "a click with no settings seam raised: " .. tostring(err))
    assertFalse(cfg.frame.minimized and true or false,
        "the click fell back to poking the config table")
end)

test("HeaderControls: the gear sets the active window BEFORE it opens the panel", function()
    -- OpenOptionsPanel takes no arguments: the active id is the only way it is
    -- told which window it is about, so a panel opened first opens on the wrong
    -- one and then corrects itself -- or does not.
    -- red under: OpenOptionsPanel() ahead of SetActiveWindow.
    local inst, window = scene()
    local log = {}
    local realSet = inst.NS.State.SetActiveWindow
    inst.NS.State.SetActiveWindow = function(id)
        log[#log + 1] = "active"
        return realSet(id)
    end
    inst.NS.OpenOptionsPanel = function() log[#log + 1] = "open" end

    window.controls.settings:_run("OnClick")

    assertEqual(log[1], "active")
    assertEqual(log[2], "open")
    assertEqual(#log, 2, "the gear did something else as well")
end)

test("HeaderControls: the gear still points the panel when there is no panel", function()
    -- The two halves of the gear arm are independently guarded: settings/ may be
    -- absent, and the id must still be set so that whatever opens the panel
    -- later opens it on the right window.
    -- red under: one `if` around both calls.
    local inst, window = scene()
    inst.NS.OpenOptionsPanel = nil

    local ok, err = pcall(function() window.controls.settings:_run("OnClick") end)
    assertTrue(ok, "the gear raised with no panel to open: " .. tostring(err))
    assertEqual(inst.NS.State.activeWindowId, window.id)
end)

test("HeaderControls: reset PREFERS the centered dialog over the bare popup", function()
    -- Two arms, and the order between them is the whole point: settings/General.lua
    -- owns the dialog and centers it, and the bare StaticPopup_Show behind it is
    -- the degraded path only. A refactor that reached for the global first would
    -- pass every existing case -- the same dialog opens -- while quietly losing
    -- the centering the "opens in the CENTER" case above was written for.
    -- red under: testing _G.StaticPopup_Show ahead of NS.ShowResetMeterData.
    local inst, window = scene()
    local centered, bare = 0, 0
    inst.NS.ShowResetMeterData = function() centered = centered + 1 end
    inst.mocks.StaticPopup_Show = function() bare = bare + 1 end

    window.controls.reset:_run("OnClick")

    assertEqual(centered, 1, "the reset did not go through settings/General.lua")
    assertEqual(bare, 0, "the reset also fired the degraded popup")
end)

test("HeaderControls: with settings/ absent the reset falls back to the bare popup", function()
    -- The degraded arm, and the exact key it names: an uncenterd confirmation
    -- still beats no confirmation, and a StaticPopup_Show handed the wrong name
    -- shows NOTHING -- which is a reset button that silently does not ask.
    -- Cleared AFTER the window is built, which is also what pins that the seam is
    -- resolved at call time rather than captured at attach.
    -- red under: an ACTIONS row holding NS.ShowResetMeterData in an upvalue.
    local inst, window = scene()
    inst.NS.ShowResetMeterData = nil
    local asked = {}
    inst.mocks.StaticPopup_Show = function(key) asked[#asked + 1] = key end

    window.controls.reset:_run("OnClick")

    assertEqual(#asked, 1)
    assertEqual(asked[1], "MULTIMETERS_RESET_METER_DATA")
end)

test("HeaderControls: reset with no popup API at all raises nothing", function()
    -- The bottom of the ladder. StaticPopup_Show is read off _G every time
    -- precisely because a client that has not finished loading it is a real
    -- state, and the button must be inert rather than fatal there.
    -- red under: `_G.StaticPopup_Show("MULTIMETERS_RESET_METER_DATA")`.
    local inst, window = scene()
    inst.NS.ShowResetMeterData = nil
    inst.mocks.StaticPopup_Show = nil

    local ok, err = pcall(function() window.controls.reset:_run("OnClick") end)
    assertTrue(ok, "the reset raised with no popup API: " .. tostring(err))
end)

test("HeaderControls: segment and export are opened ON the window, or not at all", function()
    -- Both arms are method calls -- `window:OpenSegmentMenu()` and `E:Open(window)`
    -- -- and both are guarded because either seam can be missing on a partial
    -- load. A dispatch table row that dropped the colon would hand the menu the
    -- wrong self and Export a nil window, neither of which raises here.
    -- red under: `window.OpenSegmentMenu()` / `E.Open(window)`.
    local inst, window = scene()
    local menuSelf
    window.OpenSegmentMenu = function(self) menuSelf = self end
    local openSelf, openArg
    inst.NS.Export.Open = function(self, arg) openSelf, openArg = self, arg end

    window.controls.segment:_run("OnClick")
    window.controls.export:_run("OnClick")
    assertTrue(menuSelf == window, "the segment menu was opened on something else")
    assertTrue(openSelf == inst.NS.Export, "Export.Open was not called on Export")
    assertTrue(openArg == window, "Export was handed something other than the window")

    -- And with both seams gone, which is a degraded load rather than a bug.
    window.OpenSegmentMenu = nil
    inst.NS.Export = nil
    local ok, err = pcall(function()
        window.controls.segment:_run("OnClick")
        window.controls.export:_run("OnClick")
    end)
    assertTrue(ok, "a click with the seam absent raised: " .. tostring(err))
end)

test("HeaderControls: close hides the window AS a deliberate close", function()
    -- The reason string is not decoration. Window:Hide clears `forcedShow` only
    -- for "closed" and "toggled", so a close that passed no reason would leave
    -- the explicit show standing and the window would come back on the next
    -- settings edit -- the X undone by something the player did not connect to it.
    -- red under: `window:Hide()`.
    local _, window = scene()
    window:Show()
    assertTrue(window.forcedShow and true or false, "the fixture did not force a show")

    window.controls.close:_run("OnClick")

    assertFalse(window.frame:IsShown())
    assertFalse(window.forcedShow and true or false,
        "the close left the forced show standing")
end)

test("HeaderControls: only the two toggles write to the settings seam", function()
    -- The arms do not share state, and this is what says so: driving all seven
    -- controls must produce exactly two writes. A dispatch table that keyed a row
    -- twice, or fell through to a shared default, shows up here as a third write
    -- or a missing one and nowhere else.
    -- red under: an ACTIONS table with a duplicated or misspelled key.
    local inst, window = scene()
    window.OpenSegmentMenu = function() end
    inst.NS.OpenOptionsPanel = function() end
    inst.NS.ShowResetMeterData = function() end
    inst.NS.Export.Open = function() end
    local writes = recordWrites(inst)

    for _, key in ipairs({ "close", "minimize", "lock", "settings",
                           "segment", "reset", "export" }) do
        window.controls[key]:_run("OnClick")
    end

    assertEqual(#writes, 2, "the strip wrote to the settings seam an unexpected number of times")
    assertEqual(writes[1].path, "window.frame.minimized")
    assertEqual(writes[2].path, "window.frame.locked")
end)
