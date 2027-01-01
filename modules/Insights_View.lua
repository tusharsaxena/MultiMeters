-- modules/Insights_View.lua
--
-- The Insights window (issue #61): a standalone window that explains one finished segment, drawn on
-- LibKa0s-Charts-1.0 from the plain model modules/Insights.lua builds. Cards first (group DPS and
-- HPS, the length, interrupts, dispels, deaths, avoidable damage, damage), then the same four cards
-- for Overall, then the sections: Shares (damage, healing and interrupts, a stacked bar each, one
-- segment per player in their class color), Utility vs output, Avoidable damage with its spells,
-- and Deaths with the killing blow.
--
-- A WINDOW OF ITS OWN, NOT A COMPANION (standalone-windows, *Settings is on every window but a
-- companion*; MM-A-48, the owner's ruling of 2026-12-31): it opens from a meter window's segment menu
-- (*Insights*) and from `/mm insights [window]`, starts on that window's segment, keeps a segment
-- picker of its own (Current, Overall and every stored segment) that never moves the meter window's,
-- and stays open when that window hides, so it carries the settings mark. It saves no position.
-- Escape and its close mark hide it, and so does its settings mark, which opens the panel under it.
--
-- IN COMBAT IT SAYS "Available after combat" AND COMPUTES NOTHING. Refresh asks Insights.Build,
-- which reads nothing while the restriction holds; the charts are released and the notice shows.
-- RESTRICTION_CHANGED, COMBAT_CHANGED, METER_SESSION and METER_RESET refresh an open window, so it
-- fills itself when the pull ends. The bus target is anonymous (core/Namespace.lua), so the stand-down drops it, and
-- core/LifecycleSetup.lua hides the window; Open refuses while the addon is stood down.
--
-- ONE REBUILD PER BURST (MM-REV). A pull's end is RESTRICTION_CHANGED followed by one
-- DAMAGE_METER_COMBAT_SESSION_UPDATED per stat type, and each rebuild is a full Aggregator.Build over
-- every stat (twice, with Overall) plus a spell breakdown per hit player. So the bus handlers only
-- book one refresh REFRESH_DELAY ahead (NS:ScheduleTimer, which the stand-down cancels) and the
-- burst lands as one rebuild; a hidden window books nothing.
--
-- TEST MODE AND A SIMULATION ARE MARKED UNDER THE TITLE BAR (test-sim 2026-12-14, TS-19;
-- preview-mode, *Where the strip sits*). The window draws the placeholder group under test mode and a
-- simulated segment in a session, so it builds the library's two strips exactly as the meter window
-- does (modules/Window_Frame.lua): amber for test mode, cyan for a session, docked under the title bar,
-- the picker and the body moved down by the shown strip's BodyOffset. The title carries no word (one
-- marker per mode). TEST_MODE_CHANGED and SIM_CHANGED place the strips and book a refresh, so an open
-- window never keeps the other mode's model. Nothing in this window minimizes.
--
-- No LibKa0s Charts (a degraded install): the window opens with its picker and says so.
--
-- THE FIRST OPEN IS SPLIT (PL-R-MultiMeters, perf audit W9). The open frame builds the window, the
-- model and the cards and shows the library's loading state where the sections go; the section
-- chrome (headers and list panels) is built and the sections drawn one frame later (a C_Timer.NewTimer 0),
-- which hides the loading state. Every later open draws whole in its own frame. A notice (combat, no
-- data) needs no sections, so it shows at once and builds no section chrome.

local addonName, NS = ...

local Insights = NS.Insights
local View = {}
NS.InsightsView = View

local Const = NS.Constants
local L     = NS.L
local MSG   = Const.MSG

local W      = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
local Charts = LibStub and LibStub("LibKa0s-Charts-1.0", true)

local FRAME_NAME = "MultiMetersInsights"
local WIDTH, HEIGHT = 600, 640
local TITLEBAR_H = 30
local PICKER_H, PICKER_W = 22, 260
local PAD = 10
local CARD_COLS, CARD_GAP = 4, 8
local WHEEL_STEP = 40
local DEATH_RIGHT_W = 150
local SEP = " \194\183 "
-- How long a bus message waits before the one refresh it books: long enough to gather a pull's
-- per-stat burst, short enough to read as immediate (MM-REV).
local REFRESH_DELAY = 0.2
-- The scale's range, the same as its row's (settings/Schema_General.lua).
local SCALE_MIN, SCALE_MAX = 0.5, 2

-- The picker's two synthetic values; a stored segment's value is its session id.
local CURRENT, OVERALL = "Current", "Overall"

-- The shown target and its model; module-level because the window is built once and reused.
local state = { sessionType = Const.SESSION_TYPE.Current, sessionID = nil, model = nil, reason = nil }
View.state = state

local frame

-- True while a coalesced refresh is booked (see the header's ONE REBUILD PER BURST).
local refreshPending = false

local function hasUI() return type(CreateFrame) == "function" end

-- ---------------------------------------------------------------------------
-- Words (pure)
-- ---------------------------------------------------------------------------

local function F() return NS.Format end

--- A plain amount as the meter writes it ("1.2M"), or an em dash for none.
local function amount(v)
    if v == nil then return "\226\128\148" end
    return F().Number(v)
end

--- A whole count.
local function count(v) return tostring(math.floor((v or 0) + 0.5)) end

--- The card figures, by key: the text and the hover.
local CARD_TEXT = {
    dps        = function(c) return amount(c.dps), L["Group damage per second: the damage done over the segment's length"] end,
    hps        = function(c) return amount(c.hps), L["Group healing per second: the healing done over the segment's length"] end,
    length     = function(c) return c.length and F().Duration(c.length) or "\226\128\148", L["The segment's length"] end,
    interrupts = function(c) return count(c.interrupts), L["Interrupts by the group"] end,
    dispels    = function(c) return count(c.dispels), L["Dispels by the group"] end,
    deaths     = function(c) return count(c.deaths), L["Deaths in the group"] end,
    avoidable  = function(c) return amount(c.avoidable), L["Avoidable damage the group took"] end,
    damage     = function(c) return amount(c.damage), L["Damage done by the group"] end,
}
View.CARD_TEXT = CARD_TEXT

local CARD_CAPTION = {
    dps = "Group DPS", hps = "Group HPS", length = "Length", interrupts = "Interrupts",
    dispels = "Dispels", deaths = "Deaths", avoidable = "Avoidable damage", damage = "Damage",
}
View.CARD_CAPTION = CARD_CAPTION

--- A segment's picker label: its name and length, or "Segment". A stored session's fields can be
--- secret mid-pull, so the join is protected the way the header's segment menu protects it.
local function segmentLabel(entry)
    local name = entry.name
    local Secrets = NS.Secrets
    if name == nil or (Secrets and not Secrets.CanAccess(name)) or type(name) ~= "string" then
        name = L["Segment"]
    end
    if entry.durationSeconds == nil then return name end
    local ok, out = pcall(function() return name .. "   " .. F().Duration(entry.durationSeconds) end)
    return ok and out or name
end

--- The picker's options: the stored segments newest first, then Current and Overall.
function View.SegmentOptions()
    local Provider = NS.Provider
    local out = {}
    for _, entry in ipairs(Provider and Provider.GetAvailableSessions() or {}) do
        if type(entry) == "table" and entry.sessionID ~= nil then
            out[#out + 1] = { value = entry.sessionID, label = segmentLabel(entry) }
        end
    end
    out[#out + 1] = { value = CURRENT, label = L["Current"] }
    out[#out + 1] = { value = OVERALL, label = L["Overall"] }
    return out
end

--- The picker value the shown target is.
function View.TargetValue()
    if state.sessionID ~= nil then return state.sessionID end
    return state.sessionType == Const.SESSION_TYPE.Overall and OVERALL or CURRENT
end

--- Point the view at a picker value (Current, Overall or a session id).
function View.Pick(value)
    if value == CURRENT then
        state.sessionType, state.sessionID = Const.SESSION_TYPE.Current, nil
    elseif value == OVERALL then
        state.sessionType, state.sessionID = Const.SESSION_TYPE.Overall, nil
    else
        state.sessionType, state.sessionID = Const.SESSION_TYPE.Current, value
    end
    local t = NS.OpenTimer and NS.OpenTimer("Insights pick", "transition")
    View.Refresh()
    if t then t:Done() end
end

--- Point the view at a session type and segment (nil for none) and redraw, or hide the window when
--- `hide`: the simulator's stop putting back what a session moved (test-sim 2026-12-14, TS-20).
function View.SetTarget(sessionType, sessionID, hide)
    state.sessionType = sessionType or Const.SESSION_TYPE.Current
    state.sessionID = sessionID
    if hide then View.Hide() else View.Refresh() end
end

--- The segment a meter window shows: its type and its pinned segment (nil for none).
function View.TargetOf(win)
    local cfg = type(win) == "table" and (win.config or win) or {}
    local data = cfg.data or {}
    local pinned = NS.Database and NS.Database.PinnedSegment and NS.Database.PinnedSegment(data)
    return data.sessionType or Const.SESSION_TYPE.Current, pinned
end

-- ---------------------------------------------------------------------------
-- The frame
-- ---------------------------------------------------------------------------

--- The settings mark's click. Insights is a strata above the client's settings panel and in the same
--- place, so it goes once the panel opens; combat refuses the panel (NS.OpenOptionsPanel says so),
--- and then Insights stays.
local function openSettings()
    local refused = InCombatLockdown and InCombatLockdown()
    if NS.OpenOptionsPanel then NS.OpenOptionsPanel() end
    if not refused then View.Hide() end
end

--- The dragging title bar with its settings and close marks.
local function makeTitleBar(f)
    local bar = CreateFrame("Frame", nil, f)
    bar:SetPoint("TOPLEFT", 1, -1)
    bar:SetPoint("TOPRIGHT", -1, -1)
    bar:SetHeight(TITLEBAR_H)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", function() f:StartMoving() end)
    bar:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    local caption = bar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    caption:SetPoint("CENTER")
    caption:SetText(Const.BRAND_SHORT .. SEP .. L["Insights"])
    f.title = caption
    local hb = W and type(W.HeaderButtons) == "function" and W.HeaderButtons(bar, {
        owner = addonName, frame = f, close = function() NS.FadeHide(f) end,
        settings = openSettings, settingsTip = L["Open settings"],
    }) or nil
    if hb then
        f.closeButton = hb.close
    elseif NS.MakeCloseButton then
        local close = NS.MakeCloseButton(bar, function() NS.FadeHide(f) end)
        if close then close:SetPoint("RIGHT", bar, "RIGHT", -6, 0) end
        f.closeButton = close
    end
    f.titleBar = bar
end

--- How far the shown strip pushes everything under the title bar down (0 with none shown).
local function stripOffset(f)
    for _, s in ipairs({ f.simStrip, f.testStrip }) do
        if s and s:IsShown() and s.BodyOffset then return s:BodyOffset() or 0 end
    end
    return 0
end

--- Anchor the picker, the scroll frame and the notice under the title bar and any shown strip.
local function placeBody(f)
    local off = stripOffset(f)
    if f.picker then
        f.picker:ClearAllPoints()
        f.picker:SetPoint("TOPLEFT", PAD, -(TITLEBAR_H + 6 + off))
    end
    local top = TITLEBAR_H + PICKER_H + 12 + off
    if f.scroll then
        f.scroll:ClearAllPoints()
        f.scroll:SetPoint("TOPLEFT", 0, -top)
        f.scroll:SetPoint("BOTTOMRIGHT", 0, PAD)
    end
    if f.notice then
        f.notice:ClearAllPoints()
        f.notice:SetPoint("TOP", f, "TOP", 0, -(top + 40))
    end
end

--- The test-mode and simulation strips (TS-19), the meter window's keys and docking. Born hidden.
local function makeStrips(f)
    if not (W and W.TestStrip) then return end
    local function relay() placeBody(f) end
    f.testStrip = W.TestStrip(f, {
        dock = "title", titleBar = f.titleBar, window = f, onOffset = relay,
        text = L["TEST MODE: placeholder numbers, not your fight. Combat ends it."],
        icon = NS.Icon and NS.Icon("info"), owner = NS.name,
        onEnd = function() NS.WindowManager:SetTestMode(false) end,
    })
    f.simStrip = W.TestStrip(f, {
        kind = "sim", dock = "title", titleBar = f.titleBar, window = f, onOffset = relay,
        text = L["SIM: a scripted fight, not your data. /mm sim stop ends it."],
        icon = NS.Icon and NS.Icon("info"), owner = NS.name, sim = NS.Sim,
    })
end

--- Show the strip the mode in force calls for (the sim strip while a session runs, else the test
--- strip under test mode, else none) and re-anchor the body under it.
function View.PlaceStrips()
    local f = frame
    if not f then return end
    local sim = (NS.Sim and NS.Sim:IsActive()) and true or false
    local test = (NS.State and NS.State.testMode) and true or false
    if f.simStrip then f.simStrip:SetShown(sim) end
    if f.testStrip then f.testStrip:SetShown(test and not sim) end
    placeBody(f)
end

local function makePicker(f)
    if not (W and W.Dropdown) then return end
    local dd = W.Dropdown(f, PICKER_W, { chevron = NS.Icon and NS.Icon("chevron-down"), owner = NS.name })
    dd:SetHeight(PICKER_H)
    dd.onSelect = function(v) View.Pick(v) end
    f.picker = dd
end

--- The scroll frame, its content, the notice, and the chart context with its chrome. placeBody
--- anchors the scroll frame and the notice.
local function makeBody(f)
    local scroll = CreateFrame("ScrollFrame", nil, f)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(WIDTH, 1)
    scroll:SetScrollChild(content)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta) View.Scroll(delta) end)
    f.scroll, f.content = scroll, content

    local notice = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    notice:SetWidth(WIDTH - PAD * 4)
    notice:SetWordWrap(true)
    f.notice = notice

    if not Charts then return end
    local ctx = Charts:New(content, { owner = NS.name, pool = NS.Pool,
        onReskin = function() View.Redraw() end })   -- the columns are fitted to the old font
    f.ctx = ctx
    f.cards, f.overallCards = {}, {}
    for _, key in ipairs(Insights.CARD_KEYS) do f.cards[key] = ctx:card(content, L[CARD_CAPTION[key]]) end
    for _, key in ipairs(Insights.OVERALL_CARD_KEYS) do
        f.overallCards[key] = ctx:card(content, L[CARD_CAPTION[key]])
    end
    f.overallDivider = ctx:sectionDivider(content, L["Overall"])
    -- The sections' chrome waits for their first draw (ensureSections); the first open shows the
    -- loading state in a box under the cards meanwhile (THE FIRST OPEN IS SPLIT, above).
    f.sectionsPending = true
    if W and W.LoadingState then
        f.waitBox = CreateFrame("Frame", nil, content)
        f.loading = W.LoadingState(f.waitBox, { owner = NS.name, anchor = "TOP" })
    end
end

--- The section headers and list panels, built on the first draw that has sections.
local function ensureSections(f)
    if f.headers then return end
    local ctx, content = f.ctx, f.content
    f.headers = {
        shares = ctx:sectionHeader(content, L["Shares"]),
        utility = ctx:sectionHeader(content, L["Utility vs output"]),
        avoidable = ctx:sectionHeader(content, L["Avoidable damage"]),
    }
    f.panels = {
        spells = ctx:listPanel(content, L["Avoidable spells"]),
        deaths = ctx:listPanel(content, L["Deaths"]),
    }
end

local function paint(f)
    local S = NS.Skin
    if not S then return end
    S.Shell(f, { noTopBar = true })
    S.Header(f, { bars = { f.titleBar } })
    S.TitleBar(f.titleBar, { text = f.title, place = true })
    S.Text(f.notice, "text.highlight")
end

local function ensureFrame()
    if frame then return frame end
    if not hasUI() then return nil end
    local f = CreateFrame("Frame", FRAME_NAME, UIParent, "BackdropTemplate")
    f:SetSize(WIDTH, HEIGHT)
    f:SetPoint("CENTER")
    -- DIALOG (LAYERS.STRATA.MODAL), TOPLEVEL and raised on every open, as the export modal is.
    f:SetFrameStrata(Const.LAYERS.STRATA.MODAL)
    f:SetToplevel(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    makeTitleBar(f)
    makePicker(f)
    makeBody(f)
    makeStrips(f)
    placeBody(f)
    paint(f)
    f:Hide()
    if W and W.CloseMenu then f:SetScript("OnHide", function() W.CloseMenu() end) end

    local bus = NS.NewBusTarget and NS.NewBusTarget()
    if bus then
        -- Each of these can change what a segment reads, so the model cache goes first
        -- (modules/Insights.lua, THE MODEL CACHE); the core handlers drop it too, open or not.
        local function refresh() Insights.Invalidate(); View.RefreshSoon() end
        bus:RegisterMessage(MSG.RESTRICTION_CHANGED, refresh)
        bus:RegisterMessage(MSG.METER_SESSION, refresh)
        bus:RegisterMessage(MSG.METER_RESET, refresh)
        -- TS-22: the gate also reads the player's combat, so its edges refill (or blank) the window
        -- where no restriction edge fires: a simulated pull.
        bus:RegisterMessage(MSG.COMBAT_CHANGED, refresh)
        -- TS-19: the mode's strip, and the other mode's model never left drawn.
        local function mode() View.PlaceStrips(); View.RefreshSoon() end
        bus:RegisterMessage(MSG.TEST_MODE_CHANGED, mode)
        bus:RegisterMessage(MSG.SIM_CHANGED, mode)
        bus:RegisterMessage(MSG.PROFILE_CHANGED, View.ApplyScale)
    end
    f.bus = bus

    if type(UISpecialFrames) == "table" then table.insert(UISpecialFrames, FRAME_NAME) end
    frame = f
    return f
end

--- Put the stored `insights.scale` on the window (General > Window), if it is built. Its own scale:
--- Master scale is the meter windows' and Tool window scale the library windows'. A frame's offsets are
--- in its own scale, so a dragged window's are converted and it stays where it was put.
function View.ApplyScale()
    if not (frame and frame.SetScale) then return end
    local want = NS.GetSetting and tonumber(NS.GetSetting("insights.scale")) or 1
    want = math.max(SCALE_MIN, math.min(SCALE_MAX, want))
    local old = frame.GetScale and frame:GetScale() or 1
    -- GetScale answers a 32-bit float, so two equal scales read a hair apart.
    if math.abs(old - want) < 0.001 then return end
    local point, rel, relPoint, x, y = frame:GetPoint(1)
    frame:SetScale(want)
    if point then
        frame:ClearAllPoints()
        frame:SetPoint(point, rel or UIParent, relPoint, (x or 0) * old / want, (y or 0) * old / want)
    end
end

--- The frame, building it on first ask (nil with no client).
function View.Frame() return ensureFrame() end

-- ---------------------------------------------------------------------------
-- Drawing
-- ---------------------------------------------------------------------------

--- A player's class color as a chart color, or nil.
local function classColor(p)
    local r, g, b = NS.ClassRGB(p.classFilename)
    if r == nil then return nil end
    return { r, g, b }
end

--- Lay `keys`' cards from `cards` out in rows of four from `y`; answers the cursor under them.
local function layoutCards(f, cards, keys, figures, y, w)
    local colW = (w - PAD * 2 - CARD_GAP * (CARD_COLS - 1)) / CARD_COLS
    local cardH = Charts.K.CARD_H
    for i, key in ipairs(keys) do
        local col, row = (i - 1) % CARD_COLS, math.floor((i - 1) / CARD_COLS)
        local card = cards[key]
        card.frame:ClearAllPoints()
        card.frame:SetPoint("TOPLEFT", f.content, "TOPLEFT", math.floor(PAD + col * (colW + CARD_GAP)),
            y - row * (cardH + CARD_GAP))
        card.frame:SetWidth(math.floor(colW))
        card.frame:Show()
        local value, tip = CARD_TEXT[key](figures)
        f.ctx:setCard(card, value, tip, math.floor(colW) - 12)
    end
    local rows = math.ceil(#keys / CARD_COLS)
    return y - rows * (cardH + CARD_GAP) - Charts.K.SECTION_GAP + CARD_GAP
end

--- One stacked bar per stat: each player's share, in their class color.
function View.ShareRows(model, ctx)
    local out = {}
    for _, key in ipairs({ "DamageDone", "HealingDone", "Interrupts" }) do
        local shares = Insights.Shares(model, key)
        if #shares > 0 then
            local segments = {}
            for i, s in ipairs(shares) do
                if i > Charts.K.MAX_STACK_SEGS then break end
                segments[#segments + 1] = {
                    frac = s.share, color = classColor(s.player) or ctx:paletteColor(i),
                    tip = { s.player.name, L[Const.STAT_BY_KEY[key].label] .. ": " .. amount(s.value)
                        .. SEP .. F().Percent(s.share * 100) },
                }
            end
            local total = model.totals[key]
            out[#out + 1] = { label = L[Const.STAT_BY_KEY[key].label],
                value = key == "Interrupts" and count(total) or amount(total), segments = segments }
        end
    end
    return out
end

--- Utility vs output: interrupts and dispels against the damage rank.
function View.UtilityRows(model)
    local list, out = Insights.Utility(model), {}
    local top = list[1] and list[1].utility or 1
    for _, u in ipairs(list) do
        out[#out + 1] = {
            label = u.player.name, color = classColor(u.player),
            sublabel = L["Damage rank %d"]:format(u.damageRank),
            frac = u.utility / top,
            value = L["%d int"]:format(u.interrupts) .. SEP .. L["%d disp"]:format(u.dispels),
        }
    end
    return out
end

--- Avoidable damage by player, largest first; the hover names their top spells.
function View.AvoidableRows(model)
    local list = Insights.Shares(model, "AvoidableDamageTaken")
    local out = {}
    local top = list[1] and list[1].value or 1
    for _, s in ipairs(list) do
        local tip = { s.player.name }
        for _, spell in ipairs(s.player.avoidSpells or {}) do
            tip[#tip + 1] = spell.name .. ": " .. amount(spell.amount)
        end
        out[#out + 1] = { label = s.player.name, color = classColor(s.player), frac = s.value / top,
            value = amount(s.value), tip = tip }
    end
    return out
end

-- The list panels' first page: Charts' list row ceiling, which renderListPanel draws no more than, so
-- a row past it is never built (perf audit W10). The model resolves the deaths' blows to the same page.
local function listMax() return Insights.DEATH_BLOWS end

--- The group's avoidable spells, ranked, as list rows (the panel's first page).
function View.SpellRows(model)
    local out = {}
    for i, g in ipairs(model.avoidSpells or {}) do
        if i > listMax() then break end
        out[#out + 1] = { name = g.name, right = amount(g.amount),
            tip = { g.name, L["%d players hit"]:format(g.players) .. SEP .. amount(g.amount) } }
    end
    return out
end

--- The deaths with their killing blows, as list rows (the panel's first page).
function View.DeathRows(model)
    local out = {}
    for i, d in ipairs(model.deaths or {}) do
        if i > listMax() then break end
        local blow = d.spell or ""
        if d.caster then blow = (blow ~= "" and (d.caster .. SEP .. blow)) or d.caster end
        if blow == "" then blow = L["unknown"] end
        out[#out + 1] = {
            name = L["%s, death %d"]:format(d.player.name, d.ordinal),
            nameColor = classColor(d.player), right = blow,
            tip = { d.player.name, L["Death %d"]:format(d.ordinal), L["Killing blow: %s"]:format(blow) },
        }
    end
    return out
end

local function hideChrome(f)
    for _, c in pairs(f.cards) do c.frame:Hide() end
    for _, c in pairs(f.overallCards) do c.frame:Hide() end
    f.overallDivider:Hide()
    for _, h in pairs(f.headers or {}) do h:Hide() end
    for _, p in pairs(f.panels or {}) do p:Hide() end
    if f.loading then f.loading:Hide() end
end

--- A list panel at `y` when it has rows; answers the cursor under it.
local function placePanel(f, key, rows, y, w, rightW)
    if #rows == 0 then return y end
    local h = f.ctx:renderListPanel(f.ctx:Pool(key), f.panels[key], rows, y, w - PAD * 2, PAD, rightW)
    return y - h - Charts.K.SECTION_GAP
end

-- How tall the loading box under the cards is on the first open.
local WAIT_H = 60

--- Draw the model from `y`: the cards, then the sections unless `cardsOnly`; answers the cursor under
--- the last thing drawn.
local function drawModel(f, model, w, cardsOnly)
    local ctx, K = f.ctx, Charts.K
    local y = layoutCards(f, f.cards, Insights.CARD_KEYS, model.cards, -PAD, w)
    if model.overall then
        f.overallDivider:ClearAllPoints()
        f.overallDivider:SetPoint("TOPLEFT", f.content, "TOPLEFT", PAD, y)
        f.overallDivider:SetWidth(w - PAD * 2)
        f.overallDivider:Show()
        y = layoutCards(f, f.overallCards, Insights.OVERALL_CARD_KEYS, model.overall, y - K.DIVIDER_H, w)
    end
    if cardsOnly then return y end
    ensureSections(f)
    y = ctx:renderStackedBarSection(ctx:Pool("shares"), f.headers.shares, View.ShareRows(model, ctx), y, w, PAD)
    y = ctx:renderBarSection(ctx:Pool("utility"), f.headers.utility, View.UtilityRows(model), y, w, PAD)
    y = ctx:renderBarSection(ctx:Pool("avoidable"), f.headers.avoidable, View.AvoidableRows(model), y, w, PAD)
    y = placePanel(f, "spells", View.SpellRows(model), y, w)
    return placePanel(f, "deaths", View.DeathRows(model), y, w, DEATH_RIGHT_W)
end

--- What the notice says for the shown state, or nil when the charts speak.
function View.NoticeText()
    if not Charts then return L["The Insights charts need LibKa0s."] end
    if state.reason then return state.reason end
    local model = state.model
    if not model or #model.players == 0 then return L["No data for this segment."] end
    return nil
end

--- What the redraw put on screen: the segment with its counts, or the notice shown instead
--- (debug-logging-§8, View open and recompute). Both shapes share ONE key of the console's change
--- gate, so a notice between two equal draws is a change and a repeated draw is not.
local function traceDraw(text)
    if not (NS.State and NS.State.debug) then return end
    local segment = NS.Database.SegmentWord(state.sessionType, state.sessionID)
    if text then
        NS.DebugChanged("insights", "Insights", "segment=%s notice: %s", segment, text)
        return
    end
    local model = state.model
    NS.DebugChanged("insights", "Insights", "segment=%s players=%d deaths=%d", segment,
        #model.players, #(model.deaths or {}))
end

--- Redraw the window: the picker always; the charts only when the model or the notice moved since the
--- last draw, or when `force` (an open: the skin may have moved while the window was hidden). A
--- refresh that answers the cached model (modules/Insights.lua, THE MODEL CACHE) releases nothing and
--- builds nothing (perf audit W10).
local function draw(f, force)
    local text = View.NoticeText()
    local same = not force and f.drawn ~= nil and f.drawn.model == state.model and f.drawn.text == text
    if f.picker then
        local options = View.SegmentOptions()
        f.picker:SetOptions(options)
        local value, label = View.TargetValue(), nil
        for _, o in ipairs(options) do if o.value == value then label = o.label end end
        f.picker:SetValue(value, label or L["Segment"])
    end
    if same then return end
    f.drawn = { model = state.model, text = text }
    traceDraw(text)
    if f.ctx then
        f.ctx:ReleaseAll()
        hideChrome(f)
    end
    if text then
        f.notice:SetText(text)
        f.notice:Show()
        f.content:SetHeight(1)
        return
    end
    f.notice:Hide()
    if f.sectionsPending and View.DeferSections(f) then
        local y = drawModel(f, state.model, WIDTH, true)
        if f.waitBox and f.loading then
            f.waitBox:ClearAllPoints()
            f.waitBox:SetPoint("TOPLEFT", f.content, "TOPLEFT", 0, y)
            f.waitBox:SetSize(WIDTH, WAIT_H)
            f.loading:Show()
        end
        f.content:SetHeight(math.max(1, -y + WAIT_H))
        View.Scroll(0)
        return
    end
    local y = drawModel(f, state.model, WIDTH)
    f.content:SetHeight(math.max(1, -y + PAD))
    View.Scroll(0)
end

--- Book the first open's section draw one frame ahead (THE FIRST OPEN IS SPLIT). Answers false, and
--- the caller draws whole now, on a client with no C_Timer.NewTimer. A booking already made stands,
--- until View.Hide cancels it.
function View.DeferSections(f)
    if f.sectionsBooked then return true end
    if not (C_Timer and C_Timer.NewTimer) then
        f.sectionsPending = false
        return false
    end
    f.sectionsBooked = true
    f.sectionsTimer = C_Timer.NewTimer(0, function()
        f.sectionsTimer = nil
        f.sectionsBooked = false
        if not (frame == f and NS.FadeShown(f)) or (NS.IsStoodDown and NS.IsStoodDown()) then return end
        f.sectionsPending = false
        local t = NS.OpenTimer and NS.OpenTimer("Insights sections", "transition")
        draw(f, true)
        if t then t:Done() end
    end)
    return true
end

--- The model for the shown target (out of Insights' cache when nothing moved) and a redraw, of the
--- charts only when the model moved or `force` (see draw). In combat it reads nothing.
--- @param force boolean|nil  redraw the charts even when the model is the one drawn (an open)
function View.Refresh(force)
    state.model, state.reason = Insights.Model(state.sessionType, state.sessionID)
    local f = frame
    if f then draw(f, force) end
    return state.model, state.reason
end

--- Draw an open window's model again, computing nothing: a new font or skin (makeBody's onReskin). A hidden
--- one draws at its next open.
function View.Redraw()
    if frame and NS.FadeShown(frame) then draw(frame, true) end
end

--- Book one refresh of an open window REFRESH_DELAY ahead; every ask until it runs joins it. A
--- hidden window books nothing, and a client with no timer refreshes at once.
function View.RefreshSoon()
    if not (frame and NS.FadeShown(frame)) or refreshPending then return end
    if type(NS.ScheduleTimer) ~= "function" then
        View.Refresh()
        return
    end
    refreshPending = true
    NS:ScheduleTimer(function()
        refreshPending = false
        if frame and NS.FadeShown(frame) then View.Refresh() end
    end, REFRESH_DELAY)
end

--- One mouse-wheel notch (`delta` > 0 scrolls up), clamped to the content.
function View.Scroll(delta)
    local f = frame
    if not (f and f.scroll) then return end
    local function num(x) return type(x) == "number" and x or 0 end
    local range = math.max(0, num(f.content:GetHeight()) - num(f.scroll:GetHeight()))
    local v = num(f.scroll:GetVerticalScroll()) - (delta or 0) * WHEEL_STEP
    f.scroll:SetVerticalScroll(math.max(0, math.min(range, v)))
end

-- ---------------------------------------------------------------------------
-- Open and hide
-- ---------------------------------------------------------------------------

--- Open Insights on a meter window's segment (`win` a Window instance or config; nil keeps the
--- last target). Refused, with a chat line and the same sentence in the log, while the addon is
--- stood down.
--- @return table|nil  the frame, or nil when it did not open
function View.Open(win)
    if NS.IsStoodDown and NS.IsStoodDown() then
        local line = NS.StandDownRefusal()
        if line and NS.Print then NS.Print(line) end
        if line and NS.Debug then NS.Debug("Insights", "refused: %s", line) end
        return nil
    end
    if win ~= nil then state.sessionType, state.sessionID = View.TargetOf(win) end
    -- [TIMING] (performance-§13): the frame, then the model and its draw.
    local t = NS.OpenTimer and NS.OpenTimer("Insights", "open")
    local f = ensureFrame()
    if t then t:Mark("frame") end
    View.ApplyScale()
    View.PlaceStrips()
    View.Refresh(true)
    if t then t:Mark("model and draw"); t:Done() end
    if not f then return nil end
    -- THE FADE (LibKa0s#98): in on open, or a fade-out under way reversed. Every show of this
    -- frame goes through the fader, the close mark's hide too (makeTitleBar).
    NS.FadeShow(f)
    f:Raise()
    return f
end

--- Hide the window with a fade-out (the stand-down's step, and a no-op before the first open).
function View.Hide()
    if frame then
        NS.FadeHide(frame)
        -- A section draw booked for the next frame goes with it, and stays owed to the next open.
        if frame.sectionsTimer then frame.sectionsTimer:Cancel() end
        frame.sectionsTimer, frame.sectionsBooked = nil, false
    end
    state.model = nil
    -- The stand-down cancels every AceTimer, a booked refresh included, so the guard reopens here.
    refreshPending = false
end

--- Whether the window is showing, LOGICALLY: false from the start of a fade-out (LibKa0s#98).
function View.IsShown()
    return frame ~= nil and NS.FadeShown(frame)
end
