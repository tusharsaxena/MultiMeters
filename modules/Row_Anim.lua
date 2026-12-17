-- modules/Row_Anim.lua
--
-- The row animations of issue #62, beyond #23's fill slide: a row SLIDES to its
-- new rank, a row that arrives FADES IN and one that leaves FADES OUT, and a cell
-- whose figure changed PULSES. Each has its own switch beside `bars.animate`
-- (Windows > Bars): `animateRank`, `animateFade`, `animatePulse`.
--
-- ---------------------------------------------------------------------------
-- WHAT MOVES, AND WHY IT IS THE FRAME AND NOT THE PLAYER
-- ---------------------------------------------------------------------------
--
-- A row widget is bound to a SLOT, never to a player: slot i reuses
-- pool.active[i] on every pass (modules/Window_Render.lua), and that rank
-- stability is what keeps a secret bar from flashing a transient four times a
-- second (tests/test_window.lua). So a rank change is drawn the other way round:
-- the widget at the player's NEW slot is translated back to where the player was
-- drawn last pass and glides home. The anchor never moves -- the row is placed
-- by config arithmetic exactly as before (rule R3) -- and nothing is ever read
-- back off a frame. The translation is two Translation animations in one group:
-- an instant jump to the old position, then the glide back to zero, so the group
-- ends with the frame exactly on its anchor.
--
-- ---------------------------------------------------------------------------
-- THE ROW KEY, AND WHAT IS NEVER COMPARED
-- ---------------------------------------------------------------------------
--
-- Out of combat a row is keyed on its GUID. Mid-pull the GUID is secret and the
-- aggregator builds the grid by identity (modules/Aggregator_Identity.lua): the
-- row key is then its plain `identityKey` (class, spec icon, is-it-me), and a key
-- that appears twice in the drawn slice -- two players of one class and spec --
-- animates for neither, because the addon cannot tell which of them moved. The
-- MOVEMENT itself comes from the order the aggregator handed over: a slot number
-- is compared, never a meter value. Only the pulse compares values, and only out
-- of combat, through core/Secrets.lua's `Changed`, which answers "no change" for
-- a secret rather than raising (R1).
--
-- A pass animates only against a COMPATIBLE predecessor: the same key kind, the
-- same scroll offset, the same layout, the same preview flag, and never a spell
-- breakdown. Entering combat swaps GUIDs for identity keys, and a scroll moves
-- every slot by one; without this gate either would read as every row leaving
-- and arriving at once.
--
-- ---------------------------------------------------------------------------
-- TIME, AND THE POOL
-- ---------------------------------------------------------------------------
--
-- Every animation is the shorter of Constants.ROW_ANIM.MAX_DURATION and
-- TICK_SHARE of the refresh throttle, so it is over before the next coalesced
-- pass. A pass the clock did not drive (a wheel scroll is gated out above, a
-- breakdown click is a different kind) can still land mid-slide, so a slide is
-- RETARGETED: the new start is the old slot's offset plus whatever the widget
-- that drew this player last pass still had left to travel.
--
-- The AnimationGroups are built lazily on the row and its cells and live as long
-- as the pooled row does -- the pool owns them, nothing creates one per pass.
-- A leaving player's fade plays on a FREE row (a "ghost"), which stays on the
-- free list throughout: the next Acquire that takes it ends the ghost first. At
-- HideAll and at Suspend (stand-down) every group in the pool is stopped and the
-- snapshot is forgotten.
--
-- LOAD-BEARING TOC POSITION: resolves NS.RowInternals.RowProto (modules/Row.lua)
-- and NS.WindowProto (modules/Window.lua) at FILE SCOPE, so it loads after both.

local _, NS = ...

local Const   = NS.Constants
local Secrets = NS.Secrets
local Row     = NS.Row

local RowProto    = NS.RowInternals.RowProto
local WindowProto = NS.WindowProto

local ANIM = Const.ROW_ANIM

local RowAnim = {}
NS.RowAnim = RowAnim

-- ---------------------------------------------------------------------------
-- The pure half: keys, snapshots, fates and offsets. No frame is touched.
-- ---------------------------------------------------------------------------

--- How long every row animation runs under `throttle`: the shorter of the cap and
--- TICK_SHARE of one refresh, so it finishes before the next coalesced pass.
--- @param throttle number|nil  the window's refresh interval, seconds
--- @return number
function RowAnim.Duration(throttle)
    local share = (throttle or 0.25) * ANIM.TICK_SHARE
    if share < ANIM.MAX_DURATION then return share end
    return ANIM.MAX_DURATION
end

--- Which key a pass is keyed on: "drill" (a breakdown, never animated), "ident"
--- (mid-pull, the aggregator's identity build) or "guid".
--- `identityMode` is a plain boolean the aggregator publishes on its result.
--- @return string
function RowAnim.KindOf(entries, isDrill)
    if isDrill then return "drill" end
    if entries and entries.identityMode then return "ident" end
    return "guid"
end

--- The plain key a row animates under, or nil when it has none.
---
--- An identity row's `identityKey` is a plain string by construction (it is built
--- only from fields proved plain). A GUID is keyed on only after IsSafeKey says a
--- secret string is not about to become a table key.
--- @return string|nil
function RowAnim.KeyOf(entry, kind)
    if entry == nil or kind == "drill" then return nil end
    if kind == "ident" then return entry.identityKey end
    local guid = entry.guid
    if guid ~= nil and Secrets.IsSafeKey(guid) then return guid end
    return nil
end

--- A blank snapshot. Two per window, swapped every pass, so a steady grid
--- allocates nothing.
function RowAnim.NewSnapshot()
    return { n = 0, keys = {}, entries = {}, slotOf = {} }
end

--- Fill `snap` from the rows drawn this pass.
---
--- `keys[s]` is the key drawn at slot s, or false when the row has none or its
--- key is duplicated in the slice. `slotOf[key]` is the slot, or false for a
--- duplicated key -- kept as false rather than cleared, so the next pass can
--- tell "this player was here but could not be told apart" (no fade) from "this
--- player is new" (fade in).
---
--- @param snap table     from NewSnapshot, overwritten in place
--- @param active table   the row objects by slot (each carries `.entry`)
--- @param n number       how many slots were drawn
function RowAnim.FillSnapshot(snap, active, n, kind, offset, version, preview)
    local keys, entries, slotOf = snap.keys, snap.entries, snap.slotOf
    for key in pairs(slotOf) do slotOf[key] = nil end
    for i = n + 1, snap.n do keys[i], entries[i] = nil, nil end
    snap.n, snap.kind, snap.offset = n, kind, offset
    snap.version, snap.preview = version, preview and true or false
    for s = 1, n do
        local row = active[s]
        local entry = row and row.entry
        entries[s] = entry
        local key = RowAnim.KeyOf(entry, kind)
        if key == nil then
            keys[s] = false
        else
            local seen = slotOf[key]
            if seen == nil then
                slotOf[key], keys[s] = s, key
            else
                -- A DUPLICATE: neither copy animates (the issue's constraint).
                if seen then keys[seen] = false end
                slotOf[key], keys[s] = false, false
            end
        end
    end
    return snap
end

--- Whether `cur` may be animated against `prev`. See the header: a different key
--- kind, scroll offset, layout or preview flag is a different list, not a change
--- to this one.
--- @return boolean
function RowAnim.Compatible(prev, cur)
    if prev == nil or cur == nil then return false end
    if cur.kind == "drill" or prev.kind ~= cur.kind then return false end
    return prev.offset == cur.offset and prev.version == cur.version
        and prev.preview == cur.preview
end

--- What happens at slot `s` of `cur`: "enter", "move" (with the slot it came
--- from), "stay" (with its own slot) or "none" (no key, or a duplicate).
--- @return string fate, number|nil fromSlot
function RowAnim.Fate(prev, cur, s)
    local key = cur.keys[s]
    if not key then return "none", nil end
    local p = prev.slotOf[key]
    if p == nil then return "enter", nil end
    if p == false then return "none", nil end
    if p == s then return "stay", p end
    return "move", p
end

--- Whether a player drawn at `prev` slot `p` is gone from `cur` entirely.
--- A duplicate key (false on either side) is never a leaver.
--- @return boolean
function RowAnim.Left(prev, cur, p)
    local key = prev.keys[p]
    return key and cur.slotOf[key] == nil or false
end

--- The vertical start offset for a row now at `toSlot` that was drawn at
--- `fromSlot`, plus `residual`, the distance the widget that drew it there still
--- had to travel. Config arithmetic only (R3): Row.OffsetFor is a pure function
--- of the slot and the row config.
--- @return number  pixels, in the frame's own y direction
function RowAnim.SlideStart(layout, fromSlot, toSlot, residual)
    local d = Row.OffsetFor(layout, toSlot) - Row.OffsetFor(layout, fromSlot)
    if layout.growUp then d = -d end
    return d + (residual or 0)
end

--- How far a slide that started `startDy` away still has to go at `progress`
--- (0..1, the glide's smoothed progress).
--- @return number
function RowAnim.Residual(startDy, progress)
    return startDy * (1 - (progress or 0))
end

--- Whether the change pulse may compare values on this pass: out of combat only,
--- never on an identity pass (whose values are secret by definition).
--- @return boolean
function RowAnim.PulseAllowed(entries)
    if entries and entries.identityMode then return false end
    if _G.InCombatLockdown and _G.InCombatLockdown() then return false end
    return not Secrets.IsRestricted()
end

--- One cell's figure out of either row shape, as modules/Row.lua reads it.
--- Only nil is tested here; the comparison is Secrets.Changed's.
local function figure(entry, key)
    local source = entry and (entry.cells or entry.values)
    local c = source and source[key]
    if c == nil then return nil end
    local v = c.value
    if v == nil then v = c.total end
    return v
end
RowAnim.Figure = figure

-- ---------------------------------------------------------------------------
-- The row's groups, built on first use and kept with the pooled row
-- ---------------------------------------------------------------------------

local function slideOf(row)
    local s = row.__slide
    if s then return s end
    local group = row.frame:CreateAnimationGroup()
    local jump = group:CreateAnimation("Translation")
    jump:SetOrder(1)
    jump:SetDuration(0)
    local glide = group:CreateAnimation("Translation")
    glide:SetOrder(2)
    glide:SetSmoothing("OUT")
    s = { group = group, jump = jump, glide = glide, dy = 0 }
    row.__slide = s
    return s
end

local function alphaGroup(region, from, to)
    local group = region:CreateAnimationGroup()
    local a = group:CreateAnimation("Alpha")
    a:SetFromAlpha(from)
    a:SetToAlpha(to)
    return group, a
end

--- A leaving player's ghost has finished fading: hand the row back blank.
local function ghostDone(group)
    local row = group.mmRow
    if row and row.__ghost then
        row.__ghost = nil
        row:Release()
    end
end

local function stop(group)
    if group and group:IsPlaying() then group:Stop() end
end

--- How far this row's running slide still has to travel, or 0.
function RowProto:SlideResidual()
    local s = self.__slide
    if not (s and s.group:IsPlaying()) then return 0 end
    return RowAnim.Residual(s.dy, s.glide:GetSmoothProgress())
end

--- Slide in from `dy` pixels away over `duration`; a slide too short to see is a snap.
function RowProto:Slide(dy, duration)
    local s = slideOf(self)
    stop(s.group)
    if dy < ANIM.MIN_SLIDE_PX and dy > -ANIM.MIN_SLIDE_PX then
        s.dy = 0
        return
    end
    s.dy = dy
    s.jump:SetOffset(0, dy)
    s.glide:SetOffset(0, -dy)
    s.glide:SetDuration(duration)
    s.group:Play()
end

function RowProto:StopSlide()
    local s = self.__slide
    if s then stop(s.group) end
end

function RowProto:FadeIn(duration)
    local g = self.__fadeIn
    if not g then
        local a
        g, a = alphaGroup(self.frame, 0, 1)
        g.mmAnim = a
        self.__fadeIn = g
    end
    stop(g)
    g.mmAnim:SetDuration(duration)
    g:Play()
end

function RowProto:StopFade()
    stop(self.__fadeIn)
end

--- Turn this FREE row into a leaving player's ghost: their last entry, at their
--- last slot, mouse off, fading out. It stays on the free list.
function RowProto:Ghost(window, entry, slot, duration)
    local g = self.__fadeOut
    if not g then
        local a
        g, a = alphaGroup(self.frame, 1, 0)
        g.mmAnim, g.mmRow = a, self
        g:SetScript("OnFinished", ghostDone)
        self.__fadeOut = g
    end
    stop(g)
    self:StopSlide()
    self:StopFade()
    window:PlaceRow(self, slot)
    self:Update(entry, slot)
    -- A ghost is a picture of someone who left: no tooltip, no click into them.
    self.frame:EnableMouse(false)
    self.nameCell.frame:EnableMouse(false)
    for _, cell in pairs(self.cells) do cell.frame:EnableMouse(false) end
    self.__ghost = true
    g.mmAnim:SetDuration(duration)
    g:Play()
end

--- End a ghost because the row is being drawn again. Update follows, so the row
--- is not blanked here.
function RowProto:EndGhost()
    self.__ghost = nil
    stop(self.__fadeOut)
end

--- The change pulse's flash: the skin's `text.highlight`, through the facade. nil on a facade that
--- answers no color, and the cell then does not pulse rather than flash a typed white.
local function pulseColor()
    local r, g, b
    if NS.SkinColor then r, g, b = NS.SkinColor("text.highlight") end
    return r, g, b
end

--- Pulse every live cell whose figure differs from `prevEntry`'s.
function RowProto:PulseChanged(prevEntry, duration)
    if prevEntry == nil then return end
    local entry = self.entry
    local r, g, b = pulseColor()
    if r == nil then return end
    local live = self.liveCells
    for i = 1, #live do
        local cell = live[i]
        if Secrets.Changed(figure(prevEntry, cell.key), figure(entry, cell.key)) then
            local p = cell.__pulse
            if not p then
                local tex = cell.frame:CreateTexture(nil, "ARTWORK", nil, 7)
                tex:SetAllPoints(cell.frame)
                tex:SetAlpha(0)
                local group = tex:CreateAnimationGroup()
                local up = group:CreateAnimation("Alpha")
                up:SetOrder(1)
                up:SetFromAlpha(0)
                up:SetToAlpha(ANIM.PULSE_ALPHA)
                local down = group:CreateAnimation("Alpha")
                down:SetOrder(2)
                down:SetFromAlpha(ANIM.PULSE_ALPHA)
                down:SetToAlpha(0)
                p = { tex = tex, group = group, up = up, down = down }
                cell.__pulse = p
            end
            -- The flash is the skin's `text.highlight` (white under Ka0s Default), set at
            -- every fire, so a skin switch reaches the next pulse with no listener.
            p.tex:SetColorTexture(r, g, b, 1)
            stop(p.group)
            p.up:SetDuration(duration / 2)
            p.down:SetDuration(duration / 2)
            p.group:Play()
        end
    end
end

--- Stop everything this row is playing. A ghost is handed back blank.
function RowProto:StopAnims()
    self:StopSlide()
    self:StopFade()
    stop(self.__fadeOut)
    for _, cell in pairs(self.cells) do
        local p = cell.__pulse
        if p then stop(p.group) end
    end
    if self.__ghost then
        self.__ghost = nil
        self:Release()
    end
end

-- ---------------------------------------------------------------------------
-- The window's pass
-- ---------------------------------------------------------------------------

--- Play one slot's fate on the widget bound to it. `opts` is the window's reused
--- table of this pass's switches, duration, layout and residuals.
local function playSlot(row, s, fate, from, prev, opts)
    if fate == "move" then
        row:StopFade()
        if opts.rank then
            row:Slide(RowAnim.SlideStart(opts.layout, from, s, opts.residual[from] or 0), opts.duration)
        else
            row:StopSlide()
        end
        if opts.pulse then row:PulseChanged(prev.entries[from], opts.duration) end
    elseif fate == "stay" then
        -- Anything still playing here was started for this same player.
        if opts.pulse then row:PulseChanged(prev.entries[from], opts.duration) end
    elseif fate == "enter" then
        row:StopSlide()
        if opts.fade then row:FadeIn(opts.duration) else row:StopFade() end
    else
        row:StopSlide()
        row:StopFade()
    end
end

--- Stop every group in the pool (free rows and ghosts included) and, unless
--- `keepSnapshot`, forget the last pass so the next one animates nothing.
--- Called at HideAll and at Suspend, the stand-down.
function WindowProto:StopRowAnims(keepSnapshot)
    local all = self.pool and self.pool.all
    if all then
        for i = 1, #all do all[i]:StopAnims() end
    end
    if not keepSnapshot then self.__animPrev = nil end
end

--- The window's reused table under `key`, made on first use.
local function reusedTable(self, key)
    local t = self[key]
    if not t then t = {}; self[key] = t end
    return t
end

--- Each active widget's slide residual (0 with rank animation off), into the
--- window's reused residual table.
local function readResiduals(self, active, rank)
    local residual = reusedTable(self, "__animResidual")
    for i = 1, #active do residual[i] = rank and active[i]:SlideResidual() or 0 end
    return residual
end

--- Play the slot animations for the pass just drawn into pool.active[1..drawn].
--- Runs BEFORE ReleaseSurplus, so a retarget can still read the residual of a
--- widget past `drawn`. Answers whether a leaver fade is owed, for
--- AnimateLeavers to play after the surplus is parked.
---
--- @return boolean
function WindowProto:AnimateRows(entries, drawn, offset, isDrill, preview)
    local bars = self.config.bars or {}
    local rank, fade = bars.animateRank == true, bars.animateFade == true
    local pulse = bars.animatePulse == true
    if not (rank or fade or pulse) then
        if self.__animPrev then self:StopRowAnims() end
        return false
    end

    local active = self.pool.active
    local prev = self.__animPrev
    local cur = RowAnim.FillSnapshot(self.__animSpare or RowAnim.NewSnapshot(), active, drawn,
        RowAnim.KindOf(entries, isDrill), offset, self.layoutVersion, preview)
    self.__animPrev, self.__animSpare = cur, prev

    if not RowAnim.Compatible(prev, cur) then
        if prev then self:StopRowAnims(true) end
        return false
    end

    local duration = RowAnim.Duration(self.throttle)
    local layout = self.layout
    pulse = pulse and RowAnim.PulseAllowed(entries)

    -- Every residual is read BEFORE anything restarts: the widget at the old slot
    -- may be the one about to be re-aimed.
    local residual = readResiduals(self, active, rank)

    local opts = reusedTable(self, "__animOpts")
    opts.rank, opts.fade, opts.pulse = rank, fade, pulse
    opts.duration, opts.layout, opts.residual = duration, layout, residual
    for s = 1, cur.n do
        local fate, from = RowAnim.Fate(prev, cur, s)
        playSlot(active[s], s, fate, from, prev, opts)
    end
    return fade
end

--- Fade out every player drawn last pass and gone from this one, each on a free
--- row of the pool. A pool with no free row to spare skips the rest: a ghost is
--- never worth growing the pool for.
function WindowProto:AnimateLeavers()
    local cur, prev = self.__animPrev, self.__animSpare
    if not (cur and prev) then return end
    local free = self.pool.free
    local duration = RowAnim.Duration(self.throttle)
    local used = 0
    for p = 1, prev.n do
        if RowAnim.Left(prev, cur, p) then
            used = used + 1
            local row = free[used]
            if not row then return end
            row:Ghost(self, prev.entries[p], p, duration)
        end
    end
end
