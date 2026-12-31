-- modules/Window_Placement.lua
--
-- Where ONE window sits, how big it is, whether it is locked, and whether it is
-- on screen at all — everything the player's hands and the visibility ladder do
-- to a window's frame, as opposed to what the refresh loop draws inside it.
--
-- ---------------------------------------------------------------------------
-- WHY THIS IS ITS OWN FILE
-- ---------------------------------------------------------------------------
--
-- modules/Window.lua was 2746 lines against layout-§1's 1500-line cap. Issue #29
-- names the seam that peeled modules/Window_Header.lua off it, and forbids
-- cutting inside the loop — the refresh contract, layout rule R3, the cached
-- config, frame construction, applying config, the row pool and the refresh, all
-- of which stayed whole. The header band alone does not get the remainder under
-- the cap, so this is a second cut along a line the file's own banners already
-- drew: `Show / hide` was one of them, and the position, size and lock block
-- above it is the other half of the same question — a window's placement and its
-- presence, neither of which is in that chain.
--
-- READING GEOMETRY BACK IS STILL FORBIDDEN, and this is the file that lives off
-- that rule. Rule R3 is stated in modules/Window.lua's own header and did not
-- move: SavePosition and SaveSize ask `inst.anchor`, the bare frame that has
-- never held a meter value, and never `inst.frame`. Only these functions moved.
--
-- The methods hang on the SAME `WindowProto` modules/Window.lua builds and
-- publishes as `NS.WindowProto`, resolved at FILE SCOPE — so this file MUST load
-- after modules/Window.lua, and the TOC says so at its line.

local _, NS = ...

local WindowProto = NS.WindowProto

-- ---------------------------------------------------------------------------
-- Stacking among peer windows (frame-layering-§3, §4)
-- ---------------------------------------------------------------------------

--- Put every explicitly leveled child back on its band over the art frame:
--- the header controls, the library's resize grip and each pooled row's overlay.
--- An explicit level does not follow a parent that moved, so whatever re-levels
--- the art frame calls this after it (frame-layering-§3, "re-assert what moves").
function WindowProto:ApplyLevels()
    local frame = self.frame
    if not frame then return end
    local LEVEL = NS.Constants.LAYERS.LEVEL
    if NS.HeaderControls then NS.HeaderControls:ApplyLevels(self) end
    -- The grip is the library's (LibKa0s-Core-1.0 draws it at GRIP_LEVEL over its
    -- parent, once, at creation); LEVEL.GRIP mirrors that number.
    if self.grip then self.grip:SetFrameLevel(frame:GetFrameLevel() + LEVEL.GRIP) end
    for _, row in ipairs(self.pool and self.pool.all or {}) do row:ApplyLevel() end
end

--- Bring this window in front of its overlapping peers. The art frame is toplevel,
--- but it takes no mouse (the cells and the title bar do), so a click never raises
--- it by itself: the drag start and the header-control click call this instead.
--- Nothing here is protected, so it is safe in combat.
function WindowProto:BringToFront()
    local frame = self.frame
    if not frame then return end
    frame:Raise()
    self:ApplyLevels()
end

--- Position from the STORED anchor. Never from the frame — see the file header.
function WindowProto:ApplyPosition()
    local pos = (self.config.frame or {}).position or {}
    self.anchor:ClearAllPoints()
    self.anchor:SetPoint(pos.point or "CENTER", UIParent,
        pos.relativePoint or "CENTER", pos.x or 0, pos.y or 0)
end

--- Persist where the user just dragged the window to.
---
--- GetPoint is called on the ANCHOR, which has never held a value and never will
--- — that is the entire reason it exists (see the file header). Reading it off
--- `self.frame` would work today and would become a Lua error the first time a
--- cell inside it received a secret.
function WindowProto:SavePosition()
    local point, _, relativePoint, x, y = self.anchor:GetPoint()
    local frameCfg = self.config.frame
    if not frameCfg then return end
    frameCfg.position = {
        point         = point or "CENTER",
        relativePoint = relativePoint or "CENTER",
        x             = x or 0,
        y             = y or 0,
    }
    if NS.State and NS.State.debug and NS.Debug then
        NS.Debug("Window", "%d moved to %s %d,%d", self.id, point or "CENTER",
            math.floor(x or 0), math.floor(y or 0))
    end
end

--- Persist the size the user just dragged out, from the size the OnSizeChanged
--- handler was HANDED rather than from a getter.
---
--- `frame.width` and `frame.height` ARE ROWS -- the Frame page's two sliders --
--- so the drag that ends on them is a schema-row write (architecture-§5), and it
--- goes through the seam as one batch addressed to THIS window by id: one
--- `[Set]` line per dimension, announced once, whichever window the settings
--- panel is pointed at.
--- Called from the library grip's onResizeStop only (Core.MakeResizable, wired
--- in BuildFrame), once per mouse-up that ends a resize; OnSizeChanged merely
--- remembers the size, so a drag costs one write however many frames it lasts.
function WindowProto:SaveSize()
    if not (self.config.frame and self.pendingWidth) then return end
    local width  = math.floor(self.pendingWidth + 0.5)
    local height = math.floor(self.pendingHeight + 0.5)
    self.pendingWidth, self.pendingHeight = nil, nil
    local wrote = NS.SetByPaths and NS.SetByPaths({
        { "window.frame.width",  width },
        { "window.frame.height", height },
    }, self.id)
    -- A write that landed was announced, and this window's CONFIG_CHANGED
    -- handler has already re-applied it; a second ApplyConfig here would be a
    -- second full re-apply of the same config. Only a write that did not happen
    -- (no seam, or a refusal) leaves the frame to be put back explicitly.
    if not wrote then self:ApplyConfig() end
    self:MarkDirty()
end

--- Refuse to be dragged smaller than the grid needs.
---
--- Enforced by the CLIENT through SetResizeBounds rather than by clamping in Lua
--- on every OnSizeChanged tick: the frame simply stops following the cursor, so
--- there is no fight between the drag and the clamp and no frame in which the
--- window is drawn at an illegal size.
---
--- Both minimums come off the layout, which is where they were computed from the
--- same arithmetic that placed the columns — so the size the window refuses to go
--- below and the size the grid needs cannot drift apart.
---
---   width   the name column, plus every stat column at Const.COLUMN_MIN_WIDTH,
---           plus the seams and the padding.
---   height  the title bar, the column-header strip and ONE row. A window with
---           room for no rows at all is a window showing nothing, which is not a
---           size anybody means to drag to.
function WindowProto:ApplyResizeBounds()
    local anchor = self.anchor
    if not (anchor and anchor.SetResizeBounds) then return end
    anchor:SetResizeBounds(self.layout.minWidth, self.layout.minHeight)
end

--- Lock / unlock.
---
--- THE CELLS ALWAYS OWN THE MOUSE. They used to own it only while the window was
--- locked, on the theory that an unlocked window should drag as one object — and
--- since a window ships UNLOCKED, the effect was that tooltips and drill-down did
--- not work at all until you happened to lock it. A meter whose numbers you
--- cannot hover is most of a meter missing, and nothing about an unlocked window
--- says that is why.
---
--- Dragging moved to the TITLE BAR instead, which is where a window is dragged
--- from in every other frame in the game, and which is a region no cell occupies.
--- So the two are no longer in competition and the lock governs exactly one
--- thing: whether that title bar responds.
---
--- SetMovable is deliberately left true throughout — flipping it is how a window
--- ends up permanently undraggable until a reload.
function WindowProto:ApplyLock()
    local locked = self.locked
    -- THE GRIP FOLLOWS THE LOCK THROUGH THE LIBRARY (LibKa0s v1.135.0, Core 22).
    -- The grip was built with `isLocked` reading `self.locked`, and every lock
    -- route (/mm lock, Master controls' Lock frame, a window's own Lock window, a
    -- profile switch, Reset all) lands here, so this is the one sync. The library
    -- also asks the fold (`grip.__folded`, WidgetsHeader 7), so `/mm lock off`
    -- cannot resurrect a grip over a collapsed window. Feature-detected: an older
    -- Core's grip has no Sync.
    local grip = self.grip
    if grip and grip.Sync then grip:Sync() end

    for _, row in ipairs(self.pool.all) do
        row:EnableCellMouse()
    end

    -- Written as a branch, not as `locked and nil or "LeftButton"`: that
    -- expression can never produce nil, because `or` takes over the moment the
    -- left side is falsy, so the "locked" case would still register the drag.
    if locked then
        self.dragBar:RegisterForDrag()
    else
        self.dragBar:RegisterForDrag("LeftButton")
    end
    -- MOUSE STAYS ON, ALWAYS. Locking is what `RegisterForDrag()` above does --
    -- an empty registration is what stops the drag -- and the mouse flag was only
    -- ever suppressing hover as a side effect. A locked window is exactly when a
    -- player wants the chrome to fade, so a mouse-disabled dragBar fires no
    -- OnEnter and modules/HeaderControls.lua's reveal is dead in its commonest
    -- case.
    self.dragBar:EnableMouse(true)
end

-- ---------------------------------------------------------------------------
-- Minimize: the window folded to its title bar (MM-137, LibKa0s#137)
-- ---------------------------------------------------------------------------
--
-- ONE LibKa0s FOLD PER WINDOW (LibKa0s-Widgets-1.0's `Fold`, WidgetsHeader 5). The
-- collapse was this addon's own until LibKa0s#137 moved it into the library, opt-in,
-- with Multi Meters as its first host. The fold owns the generic half: the body and
-- the column-header strip hidden, the grip hidden while folded and, on expand, kept
-- hidden while the window is locked (WidgetsHeader 7 reads the grip's own `isLocked`).
-- `onFold` below owns what is this window's alone, the minimize mark's face included.
--
-- THE MARK IS NOT ATTACHED TO THE FOLD. An attached fold turns the mark's face on
-- every lay, and every ApplyConfig lays: the library's SetMinimized repainted the
-- mark in the skin's `icon.tint`, and onFold then redrew it in the player's control
-- color, two paints of a mark HeaderControls:Apply had drawn right a moment before.
-- That doubled draw was the whole of the applyConfig regression in tests/perf.lua
-- (26668 to 27844 bytes/iter at 863591b). onFold turns the face itself, only when
-- the state changed (`changed`), which is also when the mark's tip must change.
--
-- APPLIED FROM CONFIG AT THE TAIL OF ApplyConfig, not from the click. Any
-- CONFIG_CHANGED re-runs ApplyConfig, which unconditionally restores the body's
-- anchors and the window's size -- so a collapse driven only from the button would
-- be silently undone by the next unrelated setting change. `frame.minimized` is the
-- one truth: the fold's `get` reads it, its `set` writes it through the settings
-- seam, and ApplyMinimized lays it (`fold:Apply()`).
--
-- `resize = false`: THE ANCHOR IS NOT RESIZED. Shrinking it fires onSizeChanged,
-- which writes pendingWidth/pendingHeight, and SaveSize persists whatever is pending
-- on the next resize-stop -- so a collapsed height would leak into `frame.height`
-- and the window would never come back to the size the player chose. The visible
-- frame is unpinned from the anchor's bottom instead and given the title bar's own
-- height; expanding re-pins it. That is `onFold`'s first job.
--
-- No secure children: the window folds in combat (`secure` is left unset).

--- Whether this window is collapsed: the fold's answer, or the stored flag where
--- there is no fold. `and true or false`, never `~= false`: a profile stored before
--- minimize existed has no key at all, and `~= false` would collapse every one.
local function isFolded(win)
    if win.fold then return win.fold:IsFolded() end
    return ((win.config or {}).frame or {}).minimized and true or false
end

--- A collapsed window's height: EXACTLY THE BAND AND ITS EDGES (R5-MM1), the
--- band plus the edge above and below it, so no strip of the window's fill shows
--- under a collapsed bar. The bar always draws (the owner's ruling D3), so there is
--- no header-less collapsed height.
local function collapsedHeight(win)
    return win:TitleBandHeight() + 2 * win:HeaderInset()
end

--- What the fold leaves to this window, run after every lay-out.
---
--- Four things hang below the title, not one: the body and the column-header strip
--- are the fold's `body`, the grip its `grip`, and the notice and the empty state are
--- hidden here -- Refresh re-shows the notice whenever there is nothing to draw, and
--- checks the same flag.
local function onFold(win, down, changed)
    local frame = win.frame
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", win.anchor, "TOPLEFT", 0, 0)
    if down then
        frame:SetPoint("TOPRIGHT", win.anchor, "TOPRIGHT", 0, 0)
        frame:SetHeight(collapsedHeight(win))
    else
        frame:SetPoint("BOTTOMRIGHT", win.anchor, "BOTTOMRIGHT", 0, 0)
    end
    -- The test-mode strip goes with the body and comes back on expand, if test mode
    -- still reserves it (PlaceTestStrip asks the same question). The mode word (the
    -- fold's marker, FF-3) shows exactly while the strip cannot, so a collapse or
    -- expand on any path re-runs ApplyTitle, which refreshes and places it.
    win:PlaceTestStrip()
    win:ApplyTitle()
    if down then
        if win.notice then win.notice:Hide() end
        if win.empty then win.empty:Hide() end
    end
    -- The mark's face and tip turn only on a change (see the header above). The
    -- library's SetMinimized repaints it in the skin's `icon.tint`, so this window's
    -- control color and art ladder go back over it. An unchanged lay leaves the mark
    -- as HeaderControls:Apply drew it earlier in the same ApplyConfig.
    local mark = win.foldMark
    if changed and mark then
        mark:SetMinimized(down)
        local HC = NS.HeaderControls
        if HC and HC.RedrawControl then HC.RedrawControl(win, "minimize") end
    end
end

--- Build this window's fold, once, after the body, the column-header strip and the
--- grip exist (the tail of BuildFrame), and keep the header's minimize mark for onFold.
--- Answers the fold, or nil on a load without LibKa0s-Widgets-1.0's `Fold`.
function WindowProto:BuildFold()
    if self.fold then return self.fold end
    local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
    if not (self.frame and W and type(W.Fold) == "function") then return nil end
    self.fold = W.Fold(self.frame, {
        host      = self,
        header    = collapsedHeight,
        body      = { self.body, self.headerFrame },
        grip      = self.grip,   -- no `gripShown`: the Core 22 grip knows its lock (R8B-GRIP)
        get       = function(win) return ((win.config or {}).frame or {}).minimized and true or false end,
        set       = function(win, down)
            local HC = NS.HeaderControls
            if HC and HC.WriteFrame then HC.WriteFrame(win, "minimized", down) end
        end,
        resize    = false,
        onFold    = onFold,
        -- THE FOLDED MODE MARKER (LibKa0s v1.134.0 WidgetsHeader 6, plan call C6, FF-3): while
        -- folded in test mode or a session, the fold says TEST MODE or SIM in the title bar, in
        -- the strip's own color (this addon's skin `strip.test` / `strip.sim`), and keeps both
        -- strips hidden; expanded the word goes and the strip is the marker (PlaceTestStrip).
        -- ApplyTitle refreshes it on every mode edge and lays it beside the name (PlaceFoldMarker,
        -- modules/Window_Header.lua). It replaced the title suffix ApplyTitle used to write.
        owner     = NS.name,
        marker    = {
            mode   = function(win) return win:FoldMode() end,
            word   = function(win, kind) return win:FoldWord(kind) end,
            anchor = self.frame.title,
            strips = { self.testStrip, self.simStrip },
            place  = function(fs, win) win:PlaceFoldMarker(fs) end,
        },
    })
    local mark = self.headerButtons and self.headerButtons.minimize
    if self.fold and mark and type(mark.SetMinimized) == "function" then self.foldMark = mark end
    return self.fold
end

--- Lay the collapse out from `frame.minimized`. Called at the tail of ApplyConfig.
---
--- The fold's Apply where there is one. On a load without the Widgets library the
--- same layout is laid by hand: the body, the column headers and the grip (which
--- the library would hide), then onFold.
function WindowProto:ApplyMinimized()
    local fold = self.fold or self:BuildFold()
    if fold then
        fold:Apply()
        return
    end
    local down = isFolded(self)
    if self.body then self.body:SetShown(not down) end
    if self.headerFrame then self.headerFrame:SetShown(not down) end
    if self.grip then self.grip:SetShown(not down and not self.locked) end
    onFold(self, down)
end

-- ---------------------------------------------------------------------------
-- Show / hide
-- ---------------------------------------------------------------------------

--- Consult the ladder and act on it.
---
--- The decision is NS.ShouldShow's — one ordered function, with perf suspend as
--- step 0 — and it is refused AT THE SOURCE: a window that must not show never
--- reaches the aggregator at all, rather than building rows and hiding them
--- afterwards (performance-§6).
--- Re-run the show ladder, honoring an explicit request.
---
--- `forcedShow` IS WHY CHANGING A SETTING NO LONGER CLOSES THE WINDOW.
---
--- The ladder is consulted on every CONFIG_CHANGED, and a window that is on
--- screen because the player asked for it — `/mm toggle`, or leaving test mode —
--- is not on screen because the ladder said so. So the first unrelated settings
--- edit re-ran the ladder, got "no" from a context rule, and hid the window. From
--- the player's side that is "the settings panel closes my meter", which is both
--- baffling and, as an explanation, wrong.
---
--- An explicit request therefore STICKS until the context genuinely changes — a
--- zone change or a login, which is when a context rule has something new to say.
--- It is deliberately not permanent: the visibility rules exist to follow you
--- between a dungeon and a city, and a flag that outlived that would quietly
--- disable the whole page.
---
--- AND IT OVERRIDES A CONTEXT RULE ONLY. It used to override the whole ladder,
--- which made the master enable do nothing: any window the player had ever shown
--- carried `forcedShow`, so unticking "Enable Multi Meters" re-ran the ladder, got
--- "disabled", and was overruled by a flag that means "I asked for this window in
--- this zone" — a far narrower statement than the one the master switch makes.
--- The same bug let a window come back from under a perf suspend, which step 0 of
--- the ladder exists specifically to forbid ("a suspended capture must be inert:
--- nothing may re-show a window behind suspend's back", performance-§6).
---
--- The reasons below are steps 0 and 2, which are the addon-wide answers. Matched
--- on the REASON rather than re-asking each source, because the ladder already
--- names the step that decided and a second reading of NS.Perf.suspended here is
--- a second place for the two to disagree.
local UNFORCEABLE = {
    ["suspended"] = true,   -- step 0: a suspended capture must be inert
    ["disabled"]  = true,   -- step 0: the master switch is not a context rule
    -- step 2: General visibility set to Never. The same statement the master
    -- switch makes, made on the same tab -- so an explicit "show this window" must
    -- not overrule it either. The dropdown's two COMBAT answers are deliberately
    -- absent: those ARE context rules and behave like the per-window pair.
    ["hidden"]    = true,
    ["no window"] = true,   -- not a decision at all -- there is nothing to show
}

--- The ladder's answer with this window's explicit show applied: what the window
--- actually does. RefreshVisibility acts on it, and the Visibility debug line and
--- `/mm diagnostics` print it beside the context rule's own answer, because a
--- rule that says `hide(world)` for a window the player showed is not a hidden
--- window (perf 20261210-130818, Action 1). One home for the override, so the
--- three cannot disagree about it; the two readers reach it through
--- EffectiveOverRule, which runs the full ladder first.
---
--- @param show boolean   the ladder's (or a context rule's) answer
--- @param reason string  the step that decided
--- @return boolean show, string reason
function WindowProto:ApplyForcedShow(show, reason)
    if not show and self.forcedShow and not UNFORCEABLE[reason] then
        return true, "requested"
    end
    return show, reason
end

--- The window's real outcome, set against a context rule's answer: the FULL
--- ladder (NS.ShouldShow, every step) with the explicit show applied, returned
--- only when it puts the window on a different side of the screen than the rule
--- did, and the rule's own answer otherwise. The Visibility debug line and the
--- `/mm diagnostics` last-pass line name an override from this, never from
--- ApplyForcedShow over the rule alone: that skipped ladder steps 0 and 2, so a
--- window General visibility Never (or the master switch) had hidden still read
--- `->show(requested)` while forcedShow outlived the hide.
---
--- @param show boolean   the context rule's answer
--- @param reason string  the rule that decided
--- @return boolean show, string reason
function WindowProto:EffectiveOverRule(show, reason)
    local s, r = show, reason
    if NS.ShouldShow then s, r = NS.ShouldShow(self.config) end
    s, r = self:ApplyForcedShow(s, r)
    if s == show then return show, reason end
    return s, r
end

--- The partner of Hide's line: a window that comes on screen says so, and why (debug-logging-§8, View
--- open). Called BEFORE the show, so a window already up writes nothing.
---
--- The ladder answers "shown" when no step hid the window, which says nothing here, so `rule`, the
--- context that let it through, is named instead, as the [Visibility] line names it.
local function traceShown(self, reason, rule)
    if not (NS.State and NS.State.debug) or self:IsShown() then return end
    if reason == "shown" then reason = rule or reason end
    NS.Debug("Window", "%d shown (%s)", self.id, reason or "requested")
end

function WindowProto:RefreshVisibility()
    local show, reason, rule = true, "shown", nil
    if NS.ShouldShow then show, reason, rule = NS.ShouldShow(self.config) end
    show, reason = self:ApplyForcedShow(show, reason)

    if show then
        -- LOGICAL, so a window fading out that the ladder now wants is shown again by reversing
        -- the fade, never left to finish its Hide (LibKa0s#98).
        if not self:IsShown() then
            traceShown(self, reason, rule)
            self.releaseOnHide = nil
            if self.anchor then self.anchor:Show() end
            NS.FadeShow(self.frame)
            self:MarkDirty()
            self.elapsed = self.throttle   -- draw on the next tick, not in 0.25s
        end
    else
        self:Hide(reason)
    end
    return show, reason
end

--- @param reason string|nil  why, for the log: "toggled", or nil for any other explicit request
--- @return boolean  false when the addon is stood down
function WindowProto:Show(reason)
    -- AN EXPLICIT SHOW NEVER OVERRIDES THE LATCH. This path shows the frame
    -- itself rather than asking NS.ShouldShow, so it has to ask the latch on its
    -- own: a disabled or perf-suspended addon puts nothing on screen, whoever
    -- asks (slash-commands-§7, performance-§6).
    if NS.IsStoodDown and NS.IsStoodDown() then return false end
    self:BuildFrame()
    traceShown(self, reason)
    -- An explicit request. See RefreshVisibility for why it is remembered.
    self.forcedShow = true
    -- THE ANCHOR GOES WITH THE BODY, both ways. It is the empty geometry frame
    -- the body is pinned to, it draws nothing, and it used to be shown once at
    -- BuildFrame and never hidden again -- which made it a frame the addon owns
    -- that survived a stand-down (slash-commands-§7: EVERY frame the addon owns is
    -- hidden). Invisible is not hidden, and a rule written about what is on screen
    -- is not the rule this one is.
    if self.anchor then self.anchor:Show() end
    -- THE FADE (LibKa0s#98): in from transparent to the window's opacity, or a fade-out under way
    -- reversed from the alpha it reached. Every show of this frame goes through the fader: a plain
    -- Show during a fade-out is invisible to it, and that fade-out would still end in a Hide.
    self.releaseOnHide = nil
    NS.FadeShow(self.frame)
    self:MarkDirty()
    -- THE SAME CLOCK NUDGE RefreshVisibility GIVES ITS OWN SHOW BRANCH, and it
    -- has to be repeated here because this path never goes through that one: it
    -- shows the frame itself. Without it `/mm toggle` put the chrome — the
    -- backdrop, the title bar, the column headers, all of which BuildFrame has
    -- already made — on screen in the same frame, and left the rows to the next
    -- throttle tick, up to a whole `data.throttle` away. A hidden frame runs no
    -- OnUpdate, so `elapsed` is frozen at whatever the hide left behind and the
    -- wait is neither fixed nor short. The window appeared to assemble itself in
    -- two stages.
    self.elapsed = self.throttle   -- draw on the next tick, not in 0.25s
    return true
end

--- Forget an explicit show request. Called on a real context change, which is
--- when the visibility rules have something new to say.
function WindowProto:ClearForcedShow()
    self.forcedShow = nil
end

function WindowProto:Hide(reason)
    if not self.frame then return end
    if self:IsShown() and NS.State and NS.State.debug then
        NS.Debug("Window", "%d hidden (%s)", self.id, tostring(reason or "?"))
    end
    -- A DELIBERATE hide cancels a deliberate show. Closing the window with the X
    -- or with `/mm toggle` and having it reappear on the next settings edit would
    -- be the same bug pointed the other way.
    if reason == "closed" or reason == "toggled" then self.forcedShow = nil end
    -- THE FADE (LibKa0s#98): out, then the real Hide. The rows stay while it fades and go at that
    -- Hide (BuildFrame's OnHide hook); a window already hidden, or one the fader hid at once (0 s,
    -- the fade off, no library), releases them here. The anchor draws nothing and goes at once.
    if self.frame:IsShown() then
        self.releaseOnHide = true
        NS.FadeHide(self.frame)
    end
    if self.anchor then self.anchor:Hide() end
    if not self.frame:IsShown() then
        self.releaseOnHide = nil
        self:HideAll()
    end
end

--- Whether the window is on screen, LOGICALLY: false from the moment a fade-out starts, though
--- the frame stays shown until the fade ends (LibKa0s#98, C5). Every toggle reads this, so a
--- second press during a fade-out reverses it rather than re-hiding.
function WindowProto:IsShown()
    return self.frame ~= nil and NS.FadeShown(self.frame)
end

