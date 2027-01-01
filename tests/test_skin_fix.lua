-- tests/test_skin_fix.lua — the addon's own gaps on the skin (FS-MM-FIX, causes A1, A2, A3 and the
-- host parts of L4, L6, L8 and L9 of Ka0sAddonsCommonTasks docs/2026-11-01-FULL_SKINNING).
--
-- EACH CASE ON ITS OWN INSTANCE: a skin change is library session state.

local T = _G.MULTIMETERS_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local OWNER = "MultiMeters"

local function near(a, b) return type(a) == "number" and type(b) == "number" and math.abs(a - b) < 1e-3 end

local function sameColor(got, want, msg)
    for i = 1, #want do
        assertTrue(near(got[i], want[i]), ("%s: channel %d is %s, want %s"):format(msg, i,
            tostring(got[i]), tostring(want[i])))
    end
end

local function scene(configure, opts)
    local inst = T.load(opts or {})
    local NS = inst.NS
    local cfg = NS.Database.GetWindows()[1]
    cfg.columns = { { stat = "DamageDone", enabled = true } }
    cfg.data.sortColumn = "DamageDone"
    if configure then configure(cfg) end
    NS.WindowManager:Init()
    local window = NS.WindowManager.Get(cfg.id)
    window:ApplyConfig()
    local row = window:Acquire()
    row:ApplyLayout(window.layout)
    return inst, NS, window, row, cfg, inst.mocks.LibStub("LibKa0s-Skin-1.0", true)
end

local function statCell(row)
    for _, cell in pairs(row.cells) do
        if cell.key ~= "name" then return cell end
    end
end

-- ── A3: gloss ────────────────────────────────────────────────────────────────────────────────

--- A real StatusBar through the paint mock, as S.BarGloss needs, driven by the host's own pass.
local function glossBench(fromSkin)
    local inst, NS, window, row, _, Skin = scene(function(c) c.bars.textureFromSkin = fromSkin end)
    local restore = dofile("tests/_kit/mock_paint.lua")(inst.mocks)
    local cell = statCell(row)
    local bar = inst.mocks.CreateFrame("StatusBar", nil, window.frame)
    bar:SetStatusBarTexture("Interface\\Test\\Fill")
    cell.frame = bar
    cell.bg = bar:CreateTexture()
    return NS, window, cell, Skin, bar, restore
end

local function glossRegion(Skin, bar)
    local rec = Skin.painted[bar]
    return rec and rec.regions and rec.regions.gloss
end

test("Gloss: a cell draws the skin's gloss while its texture follows the skin", function()
    -- red under: no S.BarGloss call in ApplyBarSkin. Asserted drawn first, so the plain case below
    -- is not a pass on an empty bar.
    local _, window, cell, Skin, bar, restore = glossBench(true)
    Skin:SetChoice(OWNER, "ka0s", "glass")
    cell:ApplyBarSkin(window.config.bars)
    local g = glossRegion(Skin, bar)
    assertTrue(g ~= nil and g:IsShown(), "no gloss under Glass")
    Skin:SetChoice(OWNER, "ka0s", "ka0s")
    assertFalse(g:IsShown(), "Ka0s Default has no gloss")
    restore()
end)

test("Gloss: a bar with the player's own texture stays plain under Glass", function()
    -- red under: S.BarGloss called with no companion, which shines a player's texture.
    local _, window, cell, Skin, bar, restore = glossBench(false)
    Skin:SetChoice(OWNER, "ka0s", "glass")
    cell:ApplyBarSkin(window.config.bars)
    local g = glossRegion(Skin, bar)
    assertTrue(g == nil or not g:IsShown(), "a player's texture took the gloss")
    restore()
end)

test("Gloss: the tooltip's spell bars take it too, on their own companion", function()
    -- red under: lineStyle dropping the companion. The draw itself: tests/test_tooltip_lines.lua.
    local _, NS, _, _, cfg = scene()
    local style = NS.TooltipInternals.lineStyle(NS.TooltipInternals.tooltipConfig(cfg), nil)
    assertEqual(style.textureFromSkin, true)
    cfg.tooltip.barTextureFromSkin = false
    style = NS.TooltipInternals.lineStyle(NS.TooltipInternals.tooltipConfig(cfg), nil)
    assertEqual(style.textureFromSkin, false)
end)

-- ── A1: the header band and the unit icon ────────────────────────────────────────────────────

test("A1: the column header strip wears the skin's band, under Custom, with its companion", function()
    -- red under: the band read from the swatch, or the companion reaching a per-statistic strip.
    local _, NS, window, _, cfg, Skin = scene()
    local r, g, b, a = NS.Skin.Color("list.header.bg")
    sameColor(window.headerBg.__colorTexture, { r, g, b, a }, "Ka0s Default's faint band")
    Skin:SetChoice(OWNER, "ka0s", "obsidian")
    r, g, b, a = NS.Skin.Color("list.header.bg")
    if r then sameColor(window.headerBg.__colorTexture, { r, g, b, a }, "obsidian's band") end
    cfg.columnHeader.bgColorFromSkin = false
    cfg.columnHeader.bgColor = { r = 0, g = 0, b = 1, a = 0.5 }
    window:ApplyConfig()
    sameColor(window.headerBg.__colorTexture, { 0, 0, 1, 0.5 }, "the swatch, companion off")
end)

test("A1: the unit icon wears the skin's icon border, with its companion", function()
    -- red under: no holder, a holder left up with no icon, or a border drawn with the row off.
    local _, NS, _, row, cfg = scene()
    local cell = row.nameCell
    local seen = 0
    local real = NS.Skin.IconBorder
    NS.Skin.IconBorder = function(target, o)
        seen = seen + 1
        assertEqual(o.fromSkin, true)
        assertEqual(target, cell.iconBorder or target)
    end
    cell.iconBorder = nil
    row:Update({ guid = "Player-1-0000000A", name = "Alpha", classFilename = "MAGE", values = {} }, 1)
    NS.Skin.IconBorder = real
    assertEqual(seen, 1)
    assertTrue(cell.iconBorder ~= nil)
    cell.icons.unit:Hide()
    cell:SyncIconBorder()
    assertFalse(cell.iconBorder:IsShown(), "a border with no icon in it")
    cell.icons.unit:Show()
    cell:SyncIconBorder()
    assertTrue(cell.iconBorder:IsShown())
    cfg.icons.borderFromSkin = false
    cell:SyncIconBorder()
    assertFalse(cell.iconBorder:IsShown(), "the companion off")
end)

test("R4-HUD: the unit icon's edge is the HUD's icon.border, black under Ka0s Default, never icon.outline", function()
    -- red under: the row icon edged through S.IconBorder without `hud = true`, so LibKa0s R4-L3's
    -- window outline (icon.outline, #4D4D57 under Ka0s Default) drew on the meter, which is the
    -- in-combat HUD (Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND4, R4_ADDENDUM_HUD_ICON_EDGE.md).
    local _, _, _, row, _, Skin = scene()
    local cell = row.nameCell
    cell.iconBorder = nil
    row:Update({ guid = "Player-1-0000000A", name = "Alpha", classFilename = "MAGE", values = {} }, 1)
    local rec = Skin.painted[cell.iconBorder]
    assertTrue(rec ~= nil, "the edge was not painted through the library")
    local function edges(key, want, label)
        Skin:SetChoice(OWNER, "ka0s", key)
        for _, side in ipairs({ "Top", "Bottom", "Left", "Right" }) do
            local tex = rec.regions["edge" .. side]
            assertTrue(tex ~= nil, label .. ": no " .. side .. " edge")
            sameColor(tex.__colorTexture, want, label .. ": " .. side)
        end
    end
    local outline = Skin:ResolveSkin("ka0s")["icon.outline"]
    assertTrue(not (near(outline[1], 0) and near(outline[2], 0) and near(outline[3], 0)),
        "Ka0s Default's window outline is not black, so this case can tell the two apart")
    edges("ka0s", { 0, 0, 0, 1 }, "Ka0s Default")
    for _, key in ipairs({ "glass", "ember", "midnight", "forever", "obsidian" }) do
        local want = Skin:ResolveSkin(key)["icon.border"]
        if want then edges(key, want, key) end
    end
    edges("ka0s", { 0, 0, 0, 1 }, "Ka0s Default again")
end)

-- ── A2: the segment picker ───────────────────────────────────────────────────────────────────

--- The picker opened through the real W.ContextMenu: the anchor, the rows, the opts and its answer.
local function openPicker(inst, window)
    local W = inst.mocks.LibStub("LibKa0s-Widgets-1.0", true)
    local real, got = W.ContextMenu, {}
    W.ContextMenu = function(anchor, rows, opts)
        got.anchor, got.rows, got.opts = anchor, rows, opts
        got.menu = real(anchor, rows, opts)
        return got.menu
    end
    local opened = window:OpenSegmentMenu()
    W.ContextMenu = real
    assertTrue(opened)
    return got
end

test("A2: the segment picker is the shared context menu, titled, the active entry marked", function()
    -- red under: MenuUtil, the client's stock menu, while the labels can be read, or W.Dropdown,
    -- which draws no title row.
    local inst, _, window = scene()
    inst.mocks.setAvailableSessions{ { sessionID = 4, name = "Guard", durationSeconds = 22 } }
    inst.mocks.__lastMenu = nil
    local got = openPicker(inst, window)
    assertTrue(inst.mocks.__lastMenu == nil, "the client's menu opened")
    assertTrue(got.menu ~= nil and got.menu:IsShown(), "no menu on screen")
    assertEqual(got.opts.owner, OWNER, "the menu must wear this addon's skin")
    local rows = got.rows
    assertEqual(#rows, 7, "the title, the segment, a divider, Current, Overall, a divider, Insights")
    assertEqual(rows[1].title, true)
    assertEqual(rows[1].label, inst.NS.L["Segment"])
    assertEqual(rows[2].label, "Guard   0:22")
    assertEqual(rows[2].value, 4)
    assertEqual(rows[3].divider, true)
    assertFalse(rows[2].isActive(), "the segment is not what the window shows")
    assertTrue(rows[5].isActive(), "the window's own session, marked")
end)

test("A2: a pinned segment is the marked row, and a window hidden closes the menu", function()
    -- red under: the mark read off the session type, or no OnHide close, which leaves the shared
    -- menu floating with no window under it.
    local inst, _, window = scene()
    inst.mocks.setAvailableSessions{ { sessionID = 4, name = "Guard", durationSeconds = 22 } }
    window:SetSegment(4)
    local got = openPicker(inst, window)
    assertTrue(got.rows[2].isActive(), "the pin, marked")
    assertFalse(got.rows[5].isActive(), "Overall is not what the window shows")
    assertEqual(window.segmentAnchor, got.anchor, "one anchor per window")
    window.frame:Hide()
    assertFalse(got.menu:IsShown(), "the menu outlived its window")
end)

test("V89A-MM: every segment row is a radio, and the shown one draws the menu's tick", function()
    -- red under: rows with isActive and no radio/selected (Widgets 22's shape), which draw no tick
    -- column at all, or a tick on the title or the divider.
    local inst, _, window = scene()
    inst.mocks.setAvailableSessions{ { sessionID = 4, name = "Guard", durationSeconds = 22 } }
    window:SetSegment(4)
    local got = openPicker(inst, window)
    local rows, buttons = got.rows, got.menu.buttons
    assertTrue(rows[1].radio == nil and rows[1].selected == nil, "the title is no radio")
    assertTrue(rows[3].radio == nil and rows[3].selected == nil, "the divider is no radio")
    for _, i in ipairs({ 2, 4, 5 }) do
        assertEqual(rows[i].radio, true, "row " .. i .. " keeps a tick column")
        assertEqual(type(rows[i].selected), "function", "row " .. i .. " is read on every paint")
        assertEqual(rows[i].selected(rows[i]), rows[i].isActive(), "row " .. i .. ": one predicate")
        assertTrue(buttons[i].__tick ~= nil and buttons[i].__tick:IsShown(), "row " .. i .. ": no tick column")
    end
    assertTrue(buttons[2].__tick:GetText() ~= "", "the pinned segment carries the tick")
    assertEqual(buttons[4].__tick:GetText(), "", "Current is not what the window shows")
    assertEqual(buttons[5].__tick:GetText(), "", "Overall is not what the window shows")
    assertTrue(buttons[1].__tick == nil or not buttons[1].__tick:IsShown(), "a tick column on the title")
    window.frame:Hide()

    window:SetSessionType(inst.NS.Constants.SESSION_TYPE.Overall)
    got = openPicker(inst, window)
    assertEqual(got.menu.buttons[2].__tick:GetText(), "", "the tick followed the pick off the segment")
    assertTrue(got.menu.buttons[5].__tick:GetText() ~= "", "and onto Overall")
end)

test("U-21: under the Combat restriction the picker is the skinned menu, a secret label measured never", function()
    -- The owner's U-21 (2026-11-20, narrowed): WidgetsDropdown minor 3 skips a secret label, so the
    -- in-combat fallback to the client's menu is gone. The segment's label answers secret here, as a
    -- stored session's duration makes it in the client (the library's own suite models it the same
    -- way: a string issecretvalue says is one, since this mock traps `..`, which the client allows).
    -- red under: the restriction branch back in OpenSegmentMenu (the client's menu opens), or
    -- WidgetsDropdown minor 2, whose menuWidth hands every label to its measure.
    local inst, _, window = scene()
    inst.mocks.setAvailableSessions{ { sessionID = 4, name = "Guard", durationSeconds = 22 } }
    local first = openPicker(inst, window)   -- builds the shared menu and its measure
    window.frame:Hide()                      -- and closes it again
    window.frame:Show()
    local measure = first.menu.measure
    assertTrue(measure ~= nil, "the shared menu built no measure: this case asserts nothing")
    local measured = {}
    local setText = measure.SetText
    measure.SetText = function(fs, t) measured[#measured + 1] = t; return setText(fs, t) end
    local SECRET = "Guard   0:22"
    local saved = inst.mocks.issecretvalue
    inst.mocks.issecretvalue = function(v) return v == SECRET or saved(v) end
    inst.mocks.setRestricted(true)
    inst.mocks.__lastMenu = nil
    local ok, got = pcall(openPicker, inst, window)
    inst.mocks.issecretvalue = saved
    measure.SetText = setText
    assertTrue(ok, "the picker raised mid-pull: " .. tostring(got))
    assertTrue(inst.mocks.__lastMenu == nil, "the client's menu opened mid-pull")
    assertEqual(got.rows[2].label, SECRET, "the segment's label")
    assertTrue(got.menu:IsShown(), "no menu on screen")
    assertEqual(got.opts.owner, OWNER, "the menu must wear this addon's skin")
    assertTrue(type(got.opts.width) == "number" and got.opts.width > 0, "no floor for the secret row")
    for _, t in ipairs(measured) do
        assertTrue(not tostring(t):find(SECRET, 1, true), "the secret label reached the measure")
    end
    assertTrue(#measured > 0, "nothing was measured: the plain rows must still be")
    window.frame:Hide()
end)

-- ── L6, L4: the Columns editor ───────────────────────────────────────────────────────────────

test("L6: the column glyph takes a Ka0s mark in the skin's tint, the stock art while the panel is ignored", function()
    -- red under: ReadyCheck art with the Scope cleared, or no stock arm.
    local inst, NS = scene()
    local calls = {}
    local real = NS.Skin.Mark
    NS.Skin.Mark = function(tex, opts) calls[#calls + 1] = { tex = tex, opts = opts } end
    local tex = { SetTexture = function(self, art) self.art = art end }
    NS.ColumnBlocksInternals.markGlyph(tex, true)
    NS.ColumnBlocksInternals.markGlyph(tex, false)
    NS.Skin.Mark = real
    assertEqual(calls[1].opts.art, NS.Icon("confirm"))
    assertEqual(calls[1].opts.token, "sem.good")
    assertEqual(calls[1].opts.panel, true)
    assertEqual(calls[2].opts.art, NS.Icon("close"))
    assertEqual(calls[2].opts.token, "sem.bad")
    calls[1].opts.stock(tex)
    assertEqual(tex.art, "Interface\\RaidFrame\\ReadyCheck-Ready")
    assertTrue(inst ~= nil)
end)

-- ── L8 ───────────────────────────────────────────────────────────────────────────────────────

test("L8: the sort arrow takes icon.arrow while the label follows the skin", function()
    -- red under: the tint inherited from the label.
    local _, NS, window, _, _, Skin = scene()
    Skin:SetChoice(OWNER, "ka0s", "obsidian")
    window:ApplyColumnHeaders()
    local r, g, b = NS.Skin.Color("icon.arrow")
    local found
    for _, button in ipairs(window.columnHeaders) do
        if button.arrowTex and button.arrowTex:IsShown() then found = button.arrowTex end
    end
    assertTrue(found ~= nil, "no arrow drawn")
    sameColor(found.__vertexColor, { r, g, b }, "the sort arrow")
end)

test("L8: the close control takes the close tokens under the Skin mode", function()
    -- red under: close wearing icon.tint and btn.hover.
    local _, NS, window = scene()
    local button = window.controls.close
    local r, g, b = NS.Skin.Color("close.rest")
    sameColor(button.tex.__vertexColor, { r, g, b }, "close at rest")
    button:_run("OnEnter")
    r, g, b = NS.Skin.Color("close.hot")
    sameColor(button.tex.__vertexColor, { r, g, b }, "close under the pointer")
    button:_run("OnLeave")
end)

test("L8: the meter-unavailable notice draws the Font outline", function()
    -- red under: flags typed as "".
    local _, _, window = scene()
    assertEqual(window.notice.__font.flags, "OUTLINE")
end)

test("L8: the window's resize grip names its skin owner", function()
    -- red under: MakeResizable with no owner, so the grip ignores icon.grip under every skin.
    local inst = T.load{}
    local NS = inst.NS
    local seen
    local real = NS.MakeResizable
    NS.MakeResizable = function(frame, opts) seen = opts; return real(frame, opts) end
    NS.WindowManager:Init()
    NS.MakeResizable = real
    assertEqual(seen and seen.owner, OWNER)
end)

test("L8: the Export whisper box is a skinned input", function()
    -- red under: S.Font alone, which paints neither input.text nor the focus edge.
    local inst = T.load{}
    local NS = inst.NS
    local seen = 0
    local real = NS.Skin.EditBox
    NS.Skin.EditBox = function(...) seen = seen + 1; return real(...) end
    NS.Export.Open(NS.WindowManager.All and NS.Database.GetWindows()[1])
    NS.Skin.EditBox = real
    assertTrue(seen >= 1, "the whisper box took no S.EditBox")
end)

-- ── L9 ───────────────────────────────────────────────────────────────────────────────────────

test("SF-MM-1: a new window's title is LEFT, and the skin's alignment is opt-in", function()
    -- red under: alignFromSkin shipped on, so a centered skin centered the title.
    local _, _, window, _, cfg = scene()
    assertEqual(cfg.header.alignFromSkin, false)
    assertEqual(window.frame.title.__justifyH, "LEFT")
end)

test("SF-MM-3: the bar background opacity is 15% and a skin does not move it", function()
    local _, _, _, _, cfg, Skin = scene()
    assertEqual(cfg.bars.bgAlpha, 0.15)
    Skin:SetChoice(OWNER, "ka0s", "azeroth")
    assertEqual(cfg.bars.bgAlpha, 0.15)
end)

test("SF-MM-5: the export button is Phosphor's chat-text", function()
    local _, _, window = scene()
    local path = window.controls.export.tex.__texture
    assertTrue(type(path) == "string" and path:find("chat%-text"), "export drew " .. tostring(path))
end)

test("SF-MM-4: the body clips its children so a drag never draws past the window", function()
    local _, _, window = scene()
    assertTrue(window.body.__clips == true, "the body does not clip")
end)

test("SG-MM-1: the column-header strip clips its children too, it sits outside the body", function()
    local _, _, window = scene()
    assertTrue(window.headerFrame.__clips == true, "the header strip does not clip")
end)

test("SG-MM-1: the strip's clip box is the window's width, not the columns' (anchored to both corners)", function()
    -- red under: SetSize(layout.rowWidth), a box as wide as the columns, which draws Deaths past the edge.
    local _, _, window = scene()
    local function corners()
        local seen = {}
        for i = 1, window.headerFrame:GetNumPoints() do
            local p, rel = window.headerFrame:GetPoint(i)
            seen[p] = rel
        end
        return seen
    end
    local c = corners()
    assertTrue(c.TOPLEFT == window.frame and c.TOPRIGHT == window.frame, "the strip is not anchored to both window corners")
    window:ApplyConfig()
    c = corners()
    assertTrue(c.TOPLEFT == window.frame and c.TOPRIGHT == window.frame, "a re-layout dropped the right corner")
end)

test("L9: the title takes the skin's alignment while its companion is on", function()
    -- red under: the stored LEFT past the companion.
    local _, NS, window, _, cfg = scene()
    cfg.header.alignFromSkin = true
    window:ApplyConfig()
    assertEqual(window.frame.title.__justifyH, NS.Skin.Token("title.align"))
    cfg.header.alignFromSkin = false
    cfg.header.align = "RIGHT"
    window:ApplyConfig()
    assertEqual(window.frame.title.__justifyH, "RIGHT")
end)

test("L9: the Export modal's rows start under the title band", function()
    -- The modal is LibKa0s-Export-1.0's window (FU-MM-EXPORT): its 30 px band and the rows'
    -- 40 px start are the library's grid. red under: a host row laid over the band.
    local inst = T.load{}
    local modal = inst.NS.Export.Open({})
    local _, _, _, _, y = modal.hostRows[1]:GetPoint(1)
    assertEqual(y, -40)
end)

-- ── Review pins: each case reads what was drawn, through the real path ──────────────────────

--- The first skin past Ka0s Default whose `pick(S)` answers true, chosen, or a failed case.
local function chooseSkin(NS, Skin, pick, what)
    for _, def in ipairs(Skin:Skins()) do
        if def.key ~= "ka0s" then
            Skin:SetChoice(OWNER, "ka0s", def.key)
            if pick(NS.Skin) then return def.key end
        end
    end
    assertTrue(false, "no skin " .. what)
end

--- A row with its config applied, as a settings change leaves it.
local function reapply(window, row)
    window:ApplyConfig()
    row:ApplyLayout(window.layout)
end

local PLAYER = { guid = "Player-1-0000000A", name = "Alpha", classFilename = "MAGE", isPlayer = true, values = {} }
PLAYER.cells = PLAYER.values

test("A1: turning Show icons off takes the border down through the settings path", function()
    -- red under: no SyncIconBorder in ApplyIcons, since SetPlayer returns early with the icons off.
    local _, _, window, row, cfg = scene()
    row:Update(PLAYER, 1)
    local cell = row.nameCell
    assertTrue(cell.iconBorder:IsShown(), "the border never came up, so this proves nothing")
    cfg.icons.showIcon = false
    reapply(window, row)
    row:Update(PLAYER, 1)
    assertFalse(cell.icons.unit:IsShown(), "the icon stayed")
    assertFalse(cell.iconBorder:IsShown(), "an empty border")
end)

test("A1: the companion off takes the border down with no new row drawn", function()
    -- red under: the border left up until the next SetPlayer.
    local _, _, window, row, cfg = scene()
    row:Update(PLAYER, 1)
    cfg.icons.borderFromSkin = false
    reapply(window, row)
    assertFalse(row.nameCell.iconBorder:IsShown(), "the companion off")
    cfg.icons.borderFromSkin = true
    reapply(window, row)
    assertTrue(row.nameCell.iconBorder:IsShown(), "the companion back on")
end)

test("D4: Ka0s Default draws no stripe and no self edge with both settings off", function()
    -- red under: the companions reading `mm.rowStripe` or `text.accent`, which moves its pixels.
    local _, _, _, row = scene()
    row:Update(PLAYER, 2)
    assertFalse(row.bg:IsShown(), "a stripe under Ka0s Default")
    assertFalse(row.selfHighlight:IsShown(), "an edge under Ka0s Default")
end)

test("D4: a skin draws its stripe and self edge with both settings off", function()
    -- red under: alternatingBackground or highlightSelf still the only gate.
    local _, NS, window, row, _, Skin = scene()
    Skin:SetChoice(OWNER, "ka0s", "obsidian")
    reapply(window, row)
    row:Update(PLAYER, 2)
    assertTrue(row.bg:IsShown(), "no stripe")
    sameColor(row.bg.__colorTexture, NS.Skin.Token("list.stripe"), "the stripe is the skin's list.stripe")
    assertTrue(row.selfHighlight:IsShown(), "no edge")
    local accent = NS.Skin.Token("text.accent")
    sameColor(row.selfHighlight.__colorTexture, { accent[1], accent[2], accent[3], 1 }, "the edge")
    row:Update(PLAYER, 1)
    assertFalse(row.bg:IsShown(), "an odd row")
end)

test("D4: each companion off gives its row back to its setting, under a skin", function()
    -- red under: a companion nothing reads.
    local _, _, window, row, cfg, Skin = scene()
    Skin:SetChoice(OWNER, "ka0s", "obsidian")
    cfg.rows.alternatingBackgroundFromSkin = false
    cfg.rows.highlightSelfFromSkin = false
    reapply(window, row)
    row:Update(PLAYER, 2)
    assertFalse(row.bg:IsShown(), "the stripe stayed")
    assertFalse(row.selfHighlight:IsShown(), "the edge stayed")
    cfg.rows.alternatingBackground = true
    cfg.rows.highlightSelf = true
    reapply(window, row)
    row:Update(PLAYER, 2)
    assertTrue(row.bg:IsShown(), "the setting draws it")
    assertTrue(row.selfHighlight:IsShown(), "the setting draws it")
end)

test("D4: without the library the companions draw nothing", function()
    -- red under: the looks answered by the degraded arm, or a nil look raising on the row.
    local _, _, _, row = scene(nil, { libFiles = {} })
    row:Update(PLAYER, 2)
    assertFalse(row.bg:IsShown(), "a stripe with no skin")
    assertFalse(row.selfHighlight:IsShown(), "an edge with no skin")
end)

test("L8: the header strip draws the skin's title face, and the player's without the companion", function()
    -- red under: hud.font under the title. Azeroth's title face is not its HUD face.
    local _, NS, window, _, cfg, Skin = scene()
    local faces = {}
    local real = NS.SkinHudFont
    NS.SkinHudFont = function(fs, face, ...)
        faces[fs] = face
        return real(fs, face, ...)
    end
    Skin:SetChoice(OWNER, "ka0s", "azeroth")
    assertFalse(NS.Skin.Token("font.title") == NS.Skin.Token("hud.font"), "the case is moot")
    local title = NS.WindowFontPath(NS.Skin.Token("font.title"))
    window:ApplyConfig()
    assertEqual(faces[window.frame.title], title)
    assertEqual(faces[window.sessionText], title, "the strip's second string left the title's face")

    Skin:SetIgnore(OWNER, nil, true)
    assertEqual(NS.Skin.Token("hud.font"), nil, "Ignore fonts is not on")
    window:ApplyConfig()
    assertEqual(faces[window.frame.title], NS.WindowFontPath(cfg.header.font), "Ignore fonts")
    Skin:SetIgnore(OWNER, nil, false)

    cfg.header.fontFromSkin = false
    window:ApplyConfig()
    NS.SkinHudFont = real
    assertEqual(faces[window.frame.title], NS.WindowFontPath(cfg.header.font), "the player's face")
end)

test("L8: the sort arrow draws its own look, not its label's", function()
    -- Every shipped skin's icon.arrow is its hud.label, so the cached look is moved apart by hand.
    -- red under: the arrow keeping the label's tint.
    local _, _, window = scene()
    window.skinLooks.sortArrow = { 0.1, 0.2, 0.3, 1 }
    window:ApplyColumnHeaders()
    local found
    for _, button in ipairs(window.columnHeaders) do
        if button.arrowTex and button.arrowTex:IsShown() then found = button.arrowTex end
    end
    assertTrue(found ~= nil, "no arrow drawn")
    sameColor(found.__vertexColor, { 0.1, 0.2, 0.3 }, "the sort arrow")
end)

test("D4: a skin's border art takes the class tint with Show border on", function()
    -- red under: the re-tint gated on something other than the drawn border.
    local inst, _, _, row, cfg, Skin = scene(function(c)
        c.bars.border, c.bars.borderColorMode = true, "class"
    end)
    Skin:RegisterSkin({ key = "probe", tokens = { ["bar.borderStyle"] = "Probe Edge" } })
    inst.mocks.__media.border["Probe Edge"] = [[Interface\ProbeEdge]]
    Skin:SetChoice(OWNER, "ka0s", "probe")
    local cell = statCell(row)
    local painted
    cell.frame.SetBackdropBorderColor = function(_, ...) painted = { ... } end
    cell:ApplyBorder(cfg.bars)
    assertTrue(cell.borderShown, "the skin's border did not show")
    painted = nil
    cell:ApplyEntryBorderColor({ classFilename = "MAGE" })
    assertTrue(painted ~= nil, "no re-tint")
    local c = inst.mocks.RAID_CLASS_COLORS.MAGE
    sameColor(painted, { c.r, c.g, c.b }, "the class color")
end)

test("D4: the tooltip's bar border thickness is the skin's real style's, the player's under None", function()
    -- red under: the stored size past the companion, or a skin's None taking the player's away.
    local _, NS, _, _, cfg, Skin = scene(function(c) c.tooltip.barBorderSize = 7 end)
    local tipConfig = NS.TooltipInternals.tooltipConfig
    assertEqual(NS.Skin.Token("bar.borderStyle"), "None")
    assertEqual(tipConfig(cfg).barBorderSize, 7, "a skin's None hands the stored thickness back")
    chooseSkin(NS, Skin, function(S)
        return S.Token("bar.borderStyle") ~= "None" and S.Token("bar.borderSize") ~= 7
    end, "a real style, off the stored 7")
    assertEqual(tipConfig(cfg).barBorderSize, NS.Skin.Token("bar.borderSize"))
    cfg.tooltip.barBorderStyleFromSkin = false
    assertEqual(tipConfig(cfg).barBorderSize, 7, "the player's own")
end)

test("D4: with no library the tooltip bar's backdrop is the player's color and opacity", function()
    -- red under: the degraded facade's owner default, 0,0,0,0.10, over the stored swatch.
    local _, NS, _, _, cfg = scene(function(c)
        c.tooltip.barBgColor, c.tooltip.barBgAlpha = { r = 0.2, g = 0.3, b = 0.4, a = 1 }, 0.6
        c.tooltip.barBgColorMode = "custom"
    end, { libFiles = {} })
    assertEqual(cfg.tooltip.barBgColorFromSkin, true, "the fixture needs the companion on")
    local style = NS.TooltipInternals.lineStyle(NS.TooltipInternals.tooltipConfig(cfg), nil)
    sameColor(style.barBgColor, { 0.2, 0.3, 0.4, 0.6 }, "the stored backdrop")
end)

test("L9: the Export modal's title reads the addon's name and Export", function()
    -- The band and the caption's place are the library window's S.Header (FU-MM-EXPORT; this
    -- addon's S.TitleBar `place` went with modules/Export_Modal.lua, and the library pins its
    -- own). red under: a view without its title, which reads the library's default.
    local inst = T.load{}
    local NS = inst.NS
    local modal = NS.Export.Open(NS.Database.GetWindows()[1])
    assertEqual(modal.title:GetText(), NS.Constants.BRAND_SHORT .. " \194\183 " .. NS.L["Export"])
end)

test("skin gate: every allow row names a cause of the run's SKIN_CAUSES.md, or MC", function()
    -- red under: an id such as FS-MM-01, which the kit's shape check takes and no document defines.
    local f = assert(io.open("tests/skin_facts.lua", "rb"))
    local src = f:read("*a")
    f:close()
    local count = 0
    for cause in src:gmatch('cause = "([^"]+)"') do
        count = count + 1
        assertTrue(cause == "MC" or cause:find("^[LDA]%d+$") ~= nil, cause .. " is no cause id")
    end
    assertTrue(count > 0, "the rows were read")
end)
