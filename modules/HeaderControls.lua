-- modules/HeaderControls.lua
--
-- Every control a window has, in one strip along the top of it.
--
-- ---------------------------------------------------------------------------
-- WHY THIS IS ITS OWN FILE
-- ---------------------------------------------------------------------------
--
-- The controls used to live in modules/Window.lua, which is the largest file in
-- this addon. Issue #6 adds two more of them, an indexed layout and a hover
-- reveal -- three hundred lines into the one file least able to take them.
--
-- The boundary is clean because a control only ever touches three things: the
-- frame it anchors to, the header's font and color, and the window's own
-- config. It never touches a cell, a bar or a row. So the seam is three calls,
-- and modules/Window.lua keeps its own geometry:
--
--   Window:Build()        -> HeaderControls:Attach(window)
--   Window:ApplyHeader()  -> HeaderControls:Apply(window)
--   Window:HeaderRightInset() -> HeaderControls.WidthUsed(window) + padding
--
-- `HeaderRightInset` deliberately STAYS on Window. It is the seam the title and
-- the session line already depend on, and moving it would touch two things this
-- change has no business touching. It simply stops counting buttons by hand.
--
-- ---------------------------------------------------------------------------
-- WHY THIS FILE MAY MEASURE, WHEN ALMOST NOTHING ELSE HERE MAY
-- ---------------------------------------------------------------------------
--
-- Rule R3: a frame handed a secret value has SECRET GEOMETRY, so layout is
-- computed from config and never read back off a frame. That rule is what makes
-- modules/Row.lua free of a single GetWidth.
--
-- These buttons never hold a meter value. They are config-driven from first
-- principles -- a size, a gap, an index -- so the header is one of the few
-- places in this addon where geometry is legal at all. It is still not read
-- back: `WidthUsed` is computed from the same constants the placement uses, so
-- the number the title reserves and the number the buttons occupy cannot drift.
-- Nothing here calls GetWidth, GetLeft or GetPoint, and a test enforces it.
--
-- ---------------------------------------------------------------------------
-- WHY THE ART LADDER HAS THREE RUNGS
-- ---------------------------------------------------------------------------
--
-- core/Compat.lua records two previous failures at this exact spot and BOTH
-- WERE SILENT. First these controls were drawn from texture paths that do not
-- exist -- a texture that fails to load draws nothing and raises nothing, so
-- the control was simply invisible. Then they were redrawn as Unicode glyphs
-- (the padlock, the gear), which are not in the game's default font and came
-- out as replacement boxes.
--
--   our TGA  ->  Blizzard atlas  ->  ASCII character
--
-- An addon-shipped texture can fail to load too, and it fails the same silent
-- way, so shipping our own art does not retire the ladder -- it becomes the
-- first rung of it. Do not delete the rungs behind it as dead code. They are
-- the record of what has already gone wrong twice.
--
-- ---------------------------------------------------------------------------
-- WHY THE LIBRARY BUILDS THE MARKS AND THIS FILE STILL PLACES THEM
-- ---------------------------------------------------------------------------
--
-- standalone-windows, *Title-bar controls* (v2.113.0, LibKa0s#86, AD-86-MM): every
-- window's marks read, left to right, its extras · settings · close, built by
-- LibKa0s-Widgets-1.0's `HeaderButtons`, the settings mark beside the close and
-- opening this addon's settings. So the library builds all seven: the four extras
-- in their order, its stock minimize mark (WidgetsHeader 5, MM-137), the settings
-- mark and the close (MakeCloseButton with this addon's folder, the one-wrapper
-- rule's sanctioned route). The answer is kept as
-- `window.headerButtons` and its buttons are `window.controls`.
--
-- It is built with `place = false`, and this file places the strip at the
-- library's own pitch (HEADER.PAD from the band's corner, HEADER.GAP apart),
-- because three player options re-lay it on every ApplyHeader and HeaderButtons
-- lays once: a mark switched off yields its slot, Control size sizes every slot,
-- and the row is centered on a title band whose height the player sets. The
-- colors, the reveal and the art ladder below are this file's too, painted over
-- the library's own paint by hooks that run after it. Recorded in
-- docs/ARCHITECTURE.md's deviation register.
--
-- Without the Widgets library (a degraded install) the same seven are plain
-- Buttons, in the same order, so the window can still be closed from its header.
--
-- TOC POSITION: after modules/Window.lua, which owns the frames these attach to.

local addonName, NS = ...

local HeaderControls = {}
NS.HeaderControls = HeaderControls

-- ---------------------------------------------------------------------------
-- Geometry
-- ---------------------------------------------------------------------------

-- The strip's pitch: the corner inset and the gap between two controls. The
-- library's HEADER (LibKa0s-Widgets-1.0, WidgetsHeader 1): 6 and 6, every Ka0s
-- title bar's (standalone-windows, *Title-bar controls*), read at call time, with
-- the same numbers for a load without the library. One gap rather than the
-- hand-matched seams an earlier placement carried, which is what an index-based
-- layout buys: spacing is derived, so it cannot drift per button. (It was 4 until
-- AD-86-MM moved the strip onto the library's pitch.)
local PAD_FALLBACK, GAP_FALLBACK = 6, 6

--- The Widgets major, or nil on a degraded install. Resolved at call time.
local function widgets()
    return LibStub and LibStub("LibKa0s-Widgets-1.0", true) or nil
end

--- The corner inset and the gap, from the library's HEADER.
local function pitch()
    local W = widgets()
    local H = W and W.HEADER
    if type(H) == "table" and type(H.PAD) == "number" and type(H.GAP) == "number" then
        return H.PAD, H.GAP
    end
    return PAD_FALLBACK, GAP_FALLBACK
end

-- How much of a control's slot the art actually fills. The slot is the click
-- target and the layout pitch; the icon is drawn centered inside it.
--
-- WHY THE TWO ARE NOT THE SAME NUMBER. The art ships as a solid 64px glyph that
-- reaches its own edges, so an icon drawn at the full slot has no breathing room
-- and reads a great deal heavier than the header text beside it -- which was the
-- first thing anyone said about it in game. A font glyph in an 18px button is
-- about this fraction of it, which is why LibKa0s' close never looked oversized
-- at the same size ours did. Insetting the art rather than shrinking the slot
-- keeps `controlSize` meaning what the schema says it means, keeps the click
-- target where a player's cursor expects it, and fixes the look for a profile
-- that already stored a size.
local ART_SCALE = 0.72

-- The texcoords of a control whose art reaches its own edges: all of it (see `crop` below).
local FULL_TEXTURE = { 0, 1, 0, 1 }

-- WHERE THE ART LIVES IS NOT THIS FILE'S BUSINESS ANY MORE. The 49 icons moved
-- into the LibKa0s payload (v1.9.0, `LibKa0s-Media-1.0`) so that every Ka0s addon
-- draws the same marks from one set of bytes, and core/MediaSetup.lua is the seam
-- that knows this addon's own folder name -- which is the one thing a vendored
-- library cannot work out for itself.
--
-- `NS.Icon` answers nil twice over: no library, or no such icon. Both mean the
-- same thing here, and the ladder below already knows what to do with it.

-- ---------------------------------------------------------------------------
-- The controls
-- ---------------------------------------------------------------------------
--
-- ORDER IS THE LAYOUT. Index 1 sits in the band's corner and every one after it
-- steps left by one slot, so this table read top to bottom is the strip read
-- right to left: close, settings, then the window's own extras. Read the other
-- way it is the rule's extras · settings · close, which is the order
-- HeaderButtons is handed (and answers as `order`, pinned by
-- tests/test_header_buttons.lua). The gear sat between the padlock and the
-- segment menu until AD-86-MM moved it beside the close.
--
-- `setting` is the config key under `window.frame` that shows or hides it.
-- `closeButton` is the odd one out and deliberately so: it predates the others
-- and renaming it to `showClose` for symmetry would migrate every stored profile
-- in exchange for a consistency nobody can see.
--
-- `art` / `atlas` / `ascii` are the three rungs. `state` marks a control whose
-- icon IS its state, resolved per draw rather than at attach.
local CONTROLS = {
    -- THE LIBRARY'S CLOSE AGAIN, AND STILL ONE OF THE SET. It was LibKa0s' close
    -- once, which ignored our art and `controlSize` and drew a multiplication sign
    -- while its six neighbors drew shipped icons, so it became a plain control on
    -- the ladder. Since AD-86-MM HeaderButtons builds it through MakeCloseButton
    -- (the one-wrapper rule's sanctioned route), and this file sizes it and walks
    -- the same ladder over it as over the other six, so the strip is still a set.
    { key = "close",    setting = "closeButton",   art = "close",
      atlas = { "common-icon-redx" },           ascii = "X" },
    -- Beside the close, as the rule puts it (AD-86-MM): HeaderButtons' settings mark.
    { key = "settings", setting = "showSettings",  art = "settings",
      atlas = { "GM-icon-settings", "common-icon-settings" }, ascii = "*" },
    -- TWO STATES, TWO CHARACTERS. The atlas rung distinguishes a two-state icon
    -- by desaturating it, but the ASCII rung has no such trick -- so a control
    -- whose icon IS its state needs a second character or the bottom rung draws
    -- the same thing both ways and the control stops meaning anything.
    -- `art` keeps the British spelling on purpose: it is LibKa0s-Media-1.0's
    -- catalog key (libs/LibKa0s/media/icons/minimise.tga), a library field
    -- name this repository does not own (localization-§5, waived per file and
    -- word in tests/prose_waivers.lua). The control and its setting are ours.
    { key = "minimize", setting = "showMinimize",  art = "minimise", state = true,
      atlas = { "common-icon-forwardarrow" },   ascii = "-", asciiAlt = "+" },
    -- Two characters, for the reason minimize has two: the atlas rung tells the
    -- states apart by desaturating, and the ASCII rung has no such trick.
    { key = "lock",     setting = "showLock",      art = "lock",     state = true,
      atlas = { "Garr_LockedBuilding" },        ascii = "#", asciiAlt = "-" },
    { key = "segment",  setting = "showSegment",   art = "segment",
      atlas = { "communities-icon-chat" },      ascii = "=" },
    { key = "reset",    setting = "showReset",     art = "reset",
      atlas = { "common-icon-undo" },           ascii = "@" },
    -- THE ONE CROPPED ART (R6-MM2, the owner's image 67). The house icons reach their own 64px
    -- edges; Phosphor's chat-text draws a 52 x 48 bubble inside a transparent margin (x 6..57, y
    -- 12..59 top-down), so drawn across the same box it read a size smaller than every neighbor.
    -- `crop` is the 52px square centered on that ink, as texcoords, so the bubble fills its box as
    -- the others fill theirs. Measured, not eyeballed: tests/test_header_glyph_size.lua reads the
    -- TGA and holds the drawn bubble to its neighbors' size in every skin.
    { key = "export",   setting = "showExport",    art = "ph:chat-text",
      crop = { 6 / 64, 58 / 64, 10 / 64, 62 / 64 },
      atlas = { "poi-scrollofresonance", "UI-HUD-MicroMenu-Questlog-Up" }, ascii = ">" },
}

--- Whether a control is switched on for this window.
---
--- Defaults to SHOWN for everything, so a profile stored before these settings
--- existed gets the whole strip rather than an empty header.
local function enabled(frameCfg, control)
    return frameCfg[control.setting] ~= false
end

--- A configured color as three numbers, defaulted.
---
--- Through `NS.RGBA` (LibKa0s' reader) because this collection persists colors
--- in BOTH a keyed and a positional shape and neither can be retired without
--- migrating everyone's SavedVariables. The hand-rolled branch under it is the
--- degraded install, where the library is not there to ask.
local function color(stored, dr, dg, db)
    local RGBA = NS.RGBA
    if RGBA then
        local r, g, b = RGBA(stored, dr, dg, db, 1)
        return r, g, b
    end
    if type(stored) == "table" then
        return stored.r or stored[1] or dr, stored.g or stored[2] or dg,
               stored.b or stored[3] or db
    end
    return dr, dg, db
end

--- The size one control is drawn at, from config.
local function controlSize(frameCfg)
    local size = frameCfg.controlSize
    if type(size) ~= "number" or size < 8 then return 18 end
    return size
end

--- How much horizontal room the strip occupies, in pixels.
---
--- COMPUTED, NEVER MEASURED. modules/Window.lua reserves exactly this much on
--- the right of the title and the session line, and if the two numbers were
--- arrived at differently they would eventually disagree and a title would run
--- underneath a button.
---
--- @param window table
--- @return number
function HeaderControls.WidthUsed(window)
    local cfg = window.config or {}
    local frameCfg = cfg.frame or {}
    if (cfg.header or {}).show == false then return 0 end

    -- COUNTED, NOT ASSUMED BUILT. Every control in the strip is now ours and
    -- every one is `controlSize` wide, so the reservation is one multiplication
    -- -- but it still counts only what `window.controls` actually holds when the
    -- window has been built, because a strip that reserves room for a button
    -- that is not there clips the title by that much for the life of a session.
    local size, shown = controlSize(frameCfg), 0
    local _, gap = pitch()
    local built = window.controls
    for i = 1, #CONTROLS do
        local control = CONTROLS[i]
        if enabled(frameCfg, control) and (not built or built[control.key]) then
            shown = shown + 1
        end
    end
    if shown == 0 then return 0 end
    return shown * size + (shown - 1) * gap
end

--- The strip's corner inset off the title band's right edge (HEADER.PAD).
---
--- Published for modules/Window_Header.lua's HeaderRightInset, which reserves the
--- strip's reach from the frame's edge: the band's inset, this, and WidthUsed.
---
--- @return number
function HeaderControls.CornerPad()
    local pad = pitch()
    return pad
end

-- ---------------------------------------------------------------------------
-- Art
-- ---------------------------------------------------------------------------

--- Draw one control's icon, walking the ladder until something takes.
---
--- @param button table    the control's frame
--- @param control table   its CONTROLS row
--- @param art string      which art name to use (a stateful control picks)
--- @param style table     { path, size, flags, r, g, b }
--- BRIGHTNESS IS NOT A STATE SIGNAL, and it used to be. The "off" half of a
--- two-state control was drawn at 0.45 alpha on every rung, which made the lock
--- visibly fainter than its six neighbors for the whole of the time a window was
--- unlocked -- and a window ships unlocked, so the strip read as having one
--- half-broken icon in it by default. The state is carried by the GLYPH on the
--- two rungs that have two glyphs (our art draws `lock` against `unlock`, the
--- ASCII rung draws `#` against `-`), and by DESATURATION on the atlas rung,
--- which has only one texture and no other way to say it. So `dimmed` still
--- reaches rung two, and no rung dims.
---
--- @param dimmed boolean  the "off" half of a two-state icon: desaturates the
---   atlas rung, which is the one rung with no second glyph to switch to
local function drawIcon(button, control, art, style, dimmed, ascii)
    local Compat = NS.Compat

    -- RUNG ONE: the library's texture, which is this collection's own art.
    local shipped = NS.Icon and NS.Icon(art)
    if shipped and Compat and Compat.FirstTexture then
        local path = Compat.FirstTexture(button.tex, shipped)
        if path then
            -- Tinted rather than recolored: the art ships WHITE precisely so a
            -- multiply lands on whatever the header's text color is, and the
            -- icons obey the same setting the rest of the header does.
            button.tex:SetVertexColor(style.r, style.g, style.b)
            -- Every draw names its texcoords, the full texture unless the control's art is
            -- padded (`crop`): SetTexture keeps the coords an earlier draw left behind.
            local c = control.crop or FULL_TEXTURE
            button.tex:SetTexCoord(c[1], c[2], c[3], c[4])
            button.tex:SetAlpha(1)
            button.tex:Show()
            button.glyph:Hide()
            -- Remembered for the diagnostics report, which cannot ask the
            -- texture: a live client may answer a file ID rather than the path.
            button.mmArt = path
            return "art"
        end
    end

    -- RUNG TWO: whatever atlas this client happens to carry.
    local atlas = Compat and Compat.FirstAtlas and Compat.FirstAtlas(control.atlas)
    if atlas then
        button.tex:SetAtlas(atlas)
        if button.tex.SetDesaturated then
            button.tex:SetDesaturated(dimmed and true or false)
        end
        button.tex:SetVertexColor(1, 1, 1)
        button.tex:SetAlpha(1)
        button.tex:Show()
        button.glyph:Hide()
        return "atlas"
    end

    -- RUNG THREE: a character every font has.
    button.glyph:SetFont(style.path, style.size, style.flags)
    button.glyph:SetTextColor(style.r, style.g, style.b)
    button.glyph:SetText(ascii or control.ascii)
    button.glyph:SetAlpha(1)
    button.glyph:Show()
    button.tex:Hide()
    return "ascii"
end

--- Which art and which state a control is in right now.
---
--- The two stateful controls draw their opposite when engaged, because the icon
--- IS the answer to the question a player is asking when they look at it: a
--- closed padlock means "this cannot be dragged", and a plus means "this will
--- open back up".
local function artFor(control, frameCfg)
    if control.key == "lock" then
        local locked = frameCfg.locked and true or false
        return locked and "lock" or "unlock", not locked,
               (locked and control.ascii or control.asciiAlt)
    end
    if control.key == "minimize" then
        local down = frameCfg.minimized and true or false
        return (down and "expand" or control.art), false,
               (down and control.asciiAlt or control.ascii)
    end
    return control.art, false, control.ascii
end

-- ---------------------------------------------------------------------------
-- Clicks
-- ---------------------------------------------------------------------------

--- Write one `window.frame.*` key through the settings seam.
---
--- `window.<key>` rather than `windows[n].frame.<key>`: NS.SetByPath resolves a
--- `window.` prefix against whichever window the panel has selected, and the
--- window a control was clicked on is by definition the one in front of the
--- player. Resolved at CALL time because settings/ loads after modules/.
local function write(window, key, value)
    local set = NS.SetByPath
    if not set then return end

    -- POINT THE SEAM AT THIS WINDOW FIRST. `window.`-prefixed paths resolve
    -- against ONE integer -- the active window id -- and NS.SetByPath takes only
    -- (path, value): a third argument is silently ignored. Without this line a
    -- click on window 2's minimize wrote to whichever window the settings panel
    -- was last left on, which is a control doing something to a window the
    -- player is not looking at.
    --
    -- This is the same mechanism the gear has always used to make the panel open
    -- on the window whose gear was clicked.
    if window.id and NS.State and NS.State.SetActiveWindow then
        NS.State.SetActiveWindow(window.id)
    end
    set("window.frame." .. key, value)
end

--- The same write, for the window's fold (WindowProto:BuildFold's `set`, MM-137): a fold the
--- library toggles persists `frame.minimized` exactly as the header's click does.
HeaderControls.WriteFrame = write

--- What each header control does, keyed by the control name the button carries.
---
--- One row per control, built ONCE at file load: a click is a lookup, not a walk
--- down a seven-way chain. An unknown control name is a silent no-op, but ONLY
--- because onClick checks the row before calling it -- a missing row is nil, and
--- calling it would raise. Every seam an arm needs is resolved inside the arm, at
--- call time, because settings/ and modules/ load in that order.
local ACTIONS = {
    close = function(window)
        -- WITH the reason: Window:Hide clears forcedShow only for "closed" and
        -- "toggled", and a bare Hide() leaves an explicit show standing, so the
        -- window comes back on the next settings edit.
        window:Hide("closed")
    end,

    minimize = function(window, frameCfg)
        -- THE CONFIG, NOT THE FOLD (MM-137). The window's LibKa0s fold lays the collapse from
        -- `frame.minimized` when this write's CONFIG_CHANGED re-applies the window, so the
        -- stored state is the one truth: a write the seam refuses leaves the window as it was.
        -- THROUGH THE WRITE SEAM, never by poking the config table. NS.SetByPath
        -- is what publishes CONFIG_CHANGED, and it is what the settings panel's
        -- own checkbox writes through -- so a button that wrote directly would
        -- leave the panel showing the opposite of what the window is doing until
        -- something else happened to refresh it.
        write(window, "minimized", not (frameCfg.minimized and true or false))
    end,

    lock = function(window, frameCfg)
        write(window, "locked", not (frameCfg.locked and true or false))
    end,

    settings = function(window)
        -- Point the panel at the window whose gear was clicked, so the pages
        -- that open are about THIS window rather than whichever one the picker
        -- was last left on. OpenOptionsPanel takes no arguments; the active id
        -- is how it is told which window it is about.
        if window.id and NS.State and NS.State.SetActiveWindow then
            NS.State.SetActiveWindow(window.id)
        end
        if NS.OpenOptionsPanel then NS.OpenOptionsPanel() end
    end,

    segment = function(window)
        if window.OpenSegmentMenu then window:OpenSegmentMenu() end
    end,

    reset = function()
        -- THE DIALOG ALREADY EXISTS, in settings/General.lua, and it carries the
        -- warning that actually matters: this reset reaches OUTSIDE the addon
        -- and wipes what Blizzard's own meter is showing, not just ours. A
        -- second copy of that sentence is a second place for it to go stale,
        -- and the more dangerous the warning the worse that is.
        -- Through settings/General.lua, which owns the dialog and centers it on
        -- the screen. Resolved at call time because settings/ loads after
        -- modules/; the bare StaticPopup_Show behind it is the degraded path,
        -- where an uncenterd confirmation still beats no confirmation.
        if NS.ShowResetMeterData then
            NS.ShowResetMeterData()
        else
            local show = _G.StaticPopup_Show
            if show then show("MULTIMETERS_RESET_METER_DATA") end
        end
    end,

    export = function(window)
        -- The WINDOW, not its config: Export.Open reads the instance to center
        -- its modal on the window it was opened from.
        local E = NS.Export
        if E and E.Open then E:Open(window) end
    end,
}

--- Dispatch one header-control click.
---
--- The two guards run BEFORE anything else: a button with no window or no
--- control name does nothing at all, and reading window.config.frame ahead of
--- them would raise on the very frame the guard exists to tolerate.
local function onClick(frame)
    local window = frame.mmWindow
    local control = frame.mmControl
    if not (window and control) then return end
    -- BEFORE the lookup, and unconditionally, because the if/elseif chain this
    -- table replaced read window.config.frame for EVERY name it was handed --
    -- an unrecognized one included. Behind the lookup instead, a window with no
    -- config would raise only for the names that have a row.
    local frameCfg = window.config.frame or {}
    -- The window you touch comes to the front of any it overlaps.
    if window.BringToFront then window:BringToFront() end

    local action = ACTIONS[control]
    if not action then return end
    action(window, frameCfg)
end

-- ---------------------------------------------------------------------------
-- Build
-- ---------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- Tooltips (smoke round 1, SR-MM; the owner's ruling 3)
-- ---------------------------------------------------------------------------
--
-- EVERY CONTROL SAYS WHAT A CLICK DOES, in one line above it: LibKa0s-Tooltip-1.0's
-- AttachTitleTip, which places it with PlaceAttached (above, flipped below only without room)
-- in this owner's `gtip.title`, exactly as the library's own title-bar marks do. The words are a
-- function, read on each hover, so the two state controls name the click they will make now
-- rather than the one they made when the strip was built. The close says what every library
-- close says (Tooltip.CloseTip), so two closes on one screen read alike.
--
-- HOOKED, never set: AttachTitleTip appends to OnEnter / OnLeave, so HookHover's reveal below
-- runs beside it in either order. A degraded install without the major draws no tooltip.

local TIP_WORDS = {
    settings = "Open settings",
    segment  = "Choose a segment",
    reset    = "Reset meter data",
    export   = "Export a segment to CSV or to chat",
}

--- What the control `key` on `window` says right now.
local function tipWords(window, key, Tip)
    local frameCfg = (window.config or {}).frame or {}
    local L = NS.L or {}
    if key == "close" then return Tip.CloseTip(addonName) end
    if key == "lock" then
        return frameCfg.locked and L["Unlock window"] or L["Lock window"]
    end
    if key == "minimize" then
        return frameCfg.minimized and L["Expand window"] or L["Minimize window"]
    end
    local words = TIP_WORDS[key]
    return words and L[words] or nil
end

--- Give one control its title-bar tooltip.
local function attachTip(button, window, key)
    local Tip = LibStub and LibStub("LibKa0s-Tooltip-1.0", true)
    if not (Tip and Tip.AttachTitleTip and Tip.CloseTip) then return end
    Tip.AttachTitleTip(button, function() return tipWords(window, key, Tip) end, addonName)
end

--- Give a mark the two regions the ladder draws on: `tex` for the art and the
--- atlas, `glyph` for the character. A mark the library built brings one of
--- them (its art texture, or its word / its close's multiplication sign), which
--- is taken over rather than doubled; the other is made here.
local function dress(button)
    button.tex = button.tex or button.icon
    if not button.tex then
        button.tex = button:CreateTexture(nil, "OVERLAY")
        -- CENTERED, NOT SetAllPoints. The art is inset inside its slot
        -- (ART_SCALE) and the size that inset produces is only known at layout
        -- time, so the texture is anchored once here and sized in Apply.
        button.tex:SetPoint("CENTER")
    end
    button.tex:Hide()
    button.glyph = button.glyph or button.label
    -- A word the library built was skin-fonted (Widgets' __skinFont records it with the skin),
    -- and a skin's replay would lay the skin's body face over the header font drawIcon sets.
    -- The glyph is this file's to font, so the record is dropped (AD-86-MM review).
    if button.label and button.glyph == button.label then
        local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
        if Skin and type(Skin.Untrack) == "function" then Skin:Untrack(button.label) end
    end
    if not button.glyph then
        button.glyph = button:CreateFontString(nil, "OVERLAY")
        button.glyph:SetAllPoints(button)
        button.glyph:SetJustifyH("CENTER")
    end
end

--- Build the seven marks with LibKa0s-Widgets-1.0's HeaderButtons, or nil
--- without it. `place = false`: this file places them (see the header).
---
--- MINIMIZE IS THE LIBRARY'S STOCK MARK (MM-137, LibKa0s#137, WidgetsHeader 5), not an extra:
--- `spec.minimize` builds it inward of settings, the slot it always had here, with the
--- `minimise` / `expand` faces and the "Minimize window" / "Expand window" tips the library turns
--- for it. Its click is this file's dispatch (`onClick`), so a click still brings the window to
--- the front and writes `frame.minimized` through the settings seam; the window's LibKa0s fold
--- (WindowProto:BuildFold, modules/Window_Placement.lua) lays the collapse from that write, and
--- its onFold turns the mark's face when the state changed. `shown` is not passed: Apply shows and hides every mark from
--- `showMinimize` and the header's own switch, as it does the extras.
local function buildWithLibrary(window, frame)
    local W = widgets()
    if not (W and type(W.HeaderButtons) == "function") then return nil end
    local extras = {}
    for i = #CONTROLS, 3, -1 do
        local control = CONTROLS[i]
        if control.key ~= "minimize" then
            extras[#extras + 1] = { key = control.key, icon = control.art, glyph = control.ascii,
                onClick = onClick }
        end
    end
    local L = NS.L or {}
    return W.HeaderButtons(frame, {
        owner = addonName, frame = window, place = false, extras = extras,
        minimize = {
            onClick = onClick,
            get = function() return ((window.config or {}).frame or {}).minimized and true or false end,
            tip = L["Minimize window"], expandTip = L["Expand window"],
        },
        -- The click dispatch itself, so the close's OnClick IS `onClick` (MakeCloseButton sets the
        -- function it is handed): the mark it fires on carries the window and the control name.
        close = onClick,
        -- This addon's own opener (a function, standalone-windows' "a window whose settings are its
        -- own page passes its own opener"): the dispatch's settings arm, which points the panel at
        -- THIS window before it opens. The meter is HUD furniture at MEDIUM and covers no panel,
        -- so nothing is hidden first.
        settings = function()
            local button = window.controls and window.controls.settings
            if button then onClick(button) end
        end,
        settingsTip = L["Open settings"] or "Open settings",
    })
end

--- THE STRIP IS RE-LAID AFTER THE LIBRARY'S OWN REPAINT (AD-86-MM review). Every HeaderButton
--- records a rest paint with Widgets (`icon.tint` on its art, the same for a word), re-run on each
--- of this owner's skin changes by ONE listener the library registers when the first mark is
--- built. WindowManager's Reskin listener is registered at file load, before it, and the skin
--- fires its listeners in registration order, so on a switch Reskin laid the player's Custom or
--- Class color and the library's paint then put `icon.tint` back over six of the seven marks.
--- This listener is registered once, after the first HeaderButtons call, so it runs after the
--- library's and re-lays every window's strip from its config. Without the library it is never
--- registered: no HeaderButton, no repaint to answer.
local relayHooked = false
local function hookRelay()
    if relayHooked then return end
    local S, WM = NS.Skin, NS.WindowManager
    if not (S and type(S.OnLooksChanged) == "function" and WM and type(WM.All) == "function") then
        return
    end
    relayHooked = true
    S.OnLooksChanged(function()
        for _, inst in ipairs(WM.All()) do
            if inst.controls then HeaderControls:Apply(inst) end
        end
    end)
end

--- Create every control on a window. Called once, from Window:Build.
function HeaderControls:Attach(window)
    local frame = window.frame
    if not frame then return end

    local hb = buildWithLibrary(window, frame)
    window.headerButtons = hb
    if hb then hookRelay() end
    window.controls = {}
    for i = 1, #CONTROLS do
        local control = CONTROLS[i]
        local button
        if hb then
            if control.key == "close" then button = hb.close
            elseif control.key == "settings" then button = hb.settings
            elseif control.key == "minimize" then button = hb.minimize
            else button = hb.extras[control.key] end
        end
        -- HeaderButtons' settings mark shows its own tooltip (`settingsTip`), and so does its
        -- minimize mark (the face the fold turns carries the words, MM-137); every other mark
        -- takes this file's, whose words follow the state.
        local libraryTip = (button ~= nil) and (control.key == "settings" or control.key == "minimize")
        if not button then
            button = CreateFrame("Button", nil, frame)
            button:SetScript("OnClick", onClick)
        end
        dress(button)

        button.mmWindow = window
        button.mmControl = control.key
        if not libraryTip then attachTip(button, window, control.key) end

        window.controls[control.key] = button
    end
end

-- ---------------------------------------------------------------------------
-- Level
-- ---------------------------------------------------------------------------

--- ABOVE THE DRAG BAR, EXPLICITLY. `dragBar` is an invisible mouse-enabled frame
--- spanning the whole title strip -- exactly the band these sit in -- and two
--- frames at one level compete for a click; the symptom is a button that works
--- sometimes, or only on part of itself. Stated against the WINDOW's level, never
--- the drag bar's (frame-layering-§3): the drag bar is on the chrome band, these
--- are on the controls band (LAYERS.LEVEL, core/Constants.lua). Called from Apply
--- and from WindowProto:ApplyLevels, which runs after every raise.
function HeaderControls:ApplyLevels(window)
    local controls, frame = window.controls, window.frame
    if not (controls and frame) then return end
    local LEVEL = NS.Constants.LAYERS.LEVEL
    for _, button in pairs(controls) do
        button:SetFrameLevel(frame:GetFrameLevel() + LEVEL.CONTROLS)
    end
end

-- ---------------------------------------------------------------------------
-- Layout
-- ---------------------------------------------------------------------------

--- Where the strip hangs: the frame it is anchored to, the title row's center
--- and the edge inset.
---
--- ONE CENTER FOR THE WHOLE TITLE ROW. modules/Window.lua owns it, because the
--- title and the session line are placed against the same number: the strip
--- used to be pinned a pixel under the frame padding, which put it 3px below
--- the text beside it and read as the icons hanging off the bottom of the bar.
--- Anchored by the MIDDLE (RIGHT) to the title band (R5-WIN, the round 5 lead's
--- call 6), at TitleRowMid's 0.
---
--- Off the BAND's corner at the library's pitch (AD-86-MM): HEADER.PAD in,
--- HEADER.GAP apart, as HeaderButtons lays every other Ka0s title bar. Without
--- the band (a frame built before it), the frame's edge inset stands in for the
--- band's.
--- @return table, number, number  band, y, edge inset
local function stripAnchor(window, size)
    local y = window.TitleRowMid and window:TitleRowMid(size) or 0
    local band = window.headerBand or window.frame
    local e = ((not window.headerBand) and window.HeaderInset) and window:HeaderInset() or 0
    return band, y, e
end

--- Place, draw and show every control. Called from Window:ApplyHeader.
function HeaderControls:Apply(window)
    local controls = window.controls
    if not controls then return end

    local cfg      = window.config
    local frameCfg = cfg.frame or {}
    local size     = controlSize(frameCfg)
    local visible  = ((cfg.header or {}).show ~= false)

    local style = HeaderControls.Style(window)
    HeaderControls:ApplyLevels(window)

    local band, y, e = stripAnchor(window, size)
    local pad, gap = pitch()
    local used = 0

    for i = 1, #CONTROLS do
        local control = CONTROLS[i]
        local button = controls[control.key]
        local on = enabled(frameCfg, control)

        if button then
            button:SetShown(visible and on)

            if visible and on then
                -- A HIDDEN CONTROL YIELDS ITS INDEX. `slot` counts what is
                -- actually drawn, so turning one off closes the gap rather than
                -- leaving a hole, and the controls past it move by exactly one
                -- step. That is the whole reason the placement is indexed.
                -- `used` accumulates the widths ACTUALLY placed rather than
                -- multiplying an index by one assumed size. Every control is the
                -- same width today, and this stays an accumulator anyway: it is
                -- the shape that survived a control that was not, and it costs
                -- one addition.
                local dx = -(e + pad + used)
                button:ClearAllPoints()
                button:SetPoint("RIGHT", band, "RIGHT", dx, y)
                button:SetSize(size, size)
                -- The art, inset inside the slot. Floored rather than rounded so
                -- a texture can never come out a pixel wider than the box it is
                -- centered in.
                local art = math.floor(size * ART_SCALE)
                button.tex:SetSize(art, art)
                used = used + size + gap
                -- The hit rect is grown past the art: 18px is a small target and
                -- the only thing behind these is a drag handle.
                if button.SetHitRectInsets then button:SetHitRectInsets(-3, -3, -3, -3) end

                local icon, dimmed, ascii = artFor(control, frameCfg)
                -- WHICH RUNG TOOK, remembered: the hover highlight recolors a
                -- control without redrawing it, and what may be recolored
                -- depends on whether it is our white art, a finished atlas icon
                -- or a character.
                button.mmRung = drawIcon(button, control, icon, style, dimmed, ascii)
            end
        end
    end

    HeaderControls.ApplyHoverAlpha(window)
end

--- One control's color, at rest or under the pointer.
---
--- TWO COLORS AND TWO COLOR MODES, because they are two independent answers: a
--- player who wants their class color under the pointer does not necessarily
--- want the whole strip in it at rest, and one shared mode would make hover and
--- rest the same color for anyone who chose class -- which is the one thing a
--- hover color must never be.
---
--- The LOCAL player's class, like every other header surface: the strip is about
--- the window rather than about any row in it, so yours is the only class it can
--- sensibly mean (modules/Window_Header.lua's headerColor says the same thing about the
--- title and the session line). A player whose class cannot be read keeps the
--- configured color, which is the honest answer rather than a fallback hue.
---
--- `skin`, THE SHIPPED MODE ON BOTH (MM-A1, DECISIONS D4), is the skin's
--- `icon.tint` at rest and `text.link` under the pointer (smoke round 1, SR-MM: the
--- library's own title-bar marks light in it; `btn.hover` until then), out of the window's
--- cached skinLooks (`looks`), so a hover reads no token. The close control takes
--- `close.rest` and `close.hot` there (cause L8, which overrules MM-A1's D4), as the
--- library's own closes do, so two closes on one screen answer one way.
---
--- @param frameCfg table
--- @param hovered boolean
--- @param looks table|nil  the window's skinLooks
--- @param isClose boolean|nil  this is the close control
--- @return number r, number g, number b
local function controlColor(frameCfg, hovered, looks, isClose)
    local r, g, b
    if hovered then
        r, g, b = color(frameCfg.controlHoverColor, 1, 0.82, 0)
    else
        -- The shipped rest gray (defaults/Profile.lua), for a config without one.
        r, g, b = color(frameCfg.controlColor, 0.7, 0.7, 0.72)
    end

    -- Spelled out rather than `hovered and A or B`, and the reason survived the type change: a
    -- mode string is never falsy, so the idiom would now answer the HOVER mode always instead of
    -- the resting one always. Same trap, opposite direction, still worth the four lines.
    local mode
    if hovered then
        mode = frameCfg.controlHoverColorMode
    else
        mode = frameCfg.controlColorMode
    end

    local field = hovered and "controlHover" or "controlRest"
    if isClose then field = hovered and "closeHot" or "closeRest" end
    local skin = mode == "skin" and looks and looks[field]
    if skin then return skin[1], skin[2], skin[3] end

    if mode == "class" and NS.PlayerClassRGB then
        local cr, cg, cb = NS.PlayerClassRGB()
        if cr then r, g, b = cr, cg, cb end
    end

    return r, g, b
end

--- The font and color every control draws with, resolved once per Apply.
---
--- Published so modules/Window.lua can hand over its own header font rather than
--- this file growing a second opinion about what the header looks like.
function HeaderControls.Style(window)
    local resolve = NS.HeaderStyle
    local style = resolve and resolve(window)
        or { path = nil, size = 12, flags = "", r = 1, g = 1, b = 1 }

    -- THE FONT IS THE HEADER'S, THE COLOR IS THE STRIP'S OWN. The ASCII rung is
    -- text and has no business being on a different face from the title, but the
    -- controls are chrome rather than a line of the header: they carry two
    -- colors, one at rest and one under the pointer, and neither is the color
    -- the header text is drawn in.
    local frameCfg = (window.config or {}).frame or {}
    style.r, style.g, style.b = controlColor(frameCfg, false, window.skinLooks)
    return style
end

-- ---------------------------------------------------------------------------
-- Hover
-- ---------------------------------------------------------------------------
--
-- ONE CONTROL AT A TIME. The reveal used to be a property of the STRIP: the
-- pointer touching the title bar anywhere brought all seven controls up
-- together, and the control actually under the pointer was told apart by a
-- highlight drawn behind it. That is two pieces of feedback answering one
-- question, and the loud one answered it wrong -- six controls lighting up says
-- "the header is live", when what a player wants to know is "which of these am I
-- about to click".
--
-- So the reveal IS the feedback now, and it is per control: the one under the
-- pointer comes up to full alpha and takes the hover color, and the other six
-- stay exactly as they were. There is no highlight behind it, because a control
-- that is the only bright thing in the strip needs nothing behind it to be
-- found.
--
-- THE HOOKS STAY ON BOTH. `dragBar` no longer drives the alpha, but it is still
-- hooked: a control sits five frame levels above it, so leaving a control for
-- the bar and leaving the header entirely are different events and only the
-- second one clears the hover.

--- A configured opacity, clamped, or its default.
---
--- Clamped rather than trusted: these arrive from a SavedVariables file a player
--- can hand-edit, and an alpha above 1 or below 0 is not a Lua error -- it is a
--- control the widget silently draws at the nearest legal value, which looks like
--- the setting not working.
local function alphaOf(value, fallback)
    if type(value) ~= "number" then return fallback end
    if value < 0 then return 0 end
    if value > 1 then return 1 end
    return value
end

--- The two opacities the strip is drawn at.
---
--- THE REVEAL DECIDES WHETHER THERE ARE TWO. With it on, a control not under the
--- pointer sits at `controlAlpha` and the one under it comes up to
--- `controlHoverAlpha` -- which is what the reveal IS, now that both ends of it
--- are the player's numbers rather than a hardcoded 0.25 and 1. With it off there
--- is nothing to fade, so every control sits at the hover value: that is the
--- setting that means "full strength" to a player who has just turned fading off,
--- and it keeps the shipped look identical to what it was before either slider
--- existed.
---
--- `controlAlpha` IS THEREFORE READ ONLY WHILE THE REVEAL IS ON, and it is
--- deliberately not disabled on the panel when it is off -- the same bargain
--- `bars.customColor` gets under a non-custom color mode. A player setting the
--- faded level before switching fading on is the normal order of operations, and
--- a grayed-out slider makes that a two-visit job.
---
--- @return number rest, number hover
local function stripAlphas(window)
    local frameCfg = (window.config or {}).frame or {}
    local hover = alphaOf(frameCfg.controlHoverAlpha, 1)
    if frameCfg.hoverReveal == false then return hover, hover end
    return alphaOf(frameCfg.controlAlpha, 0.25), hover
end

--- Color one control for its current hover state.
---
--- WHICHEVER REGION DREW IT. Our art and an atlas icon are both textures and
--- take a vertex multiply; the ASCII rung is text and takes a text color. The
--- rung is remembered at draw time (`button.mmRung`) so a hover can recolor a
--- control without walking the ladder again -- a hover fires far more often than
--- a config change, and re-resolving a texture path on every pointer move is
--- work nobody asked for.
local function applyTint(button, control, window, frameCfg)
    local hovered = (window.hoveredControl == control.key)
    local r, g, b = controlColor(frameCfg, hovered, window.skinLooks, control.key == "close")

    -- FULL BRIGHTNESS IN EITHER STATE. This used to re-dim the "off" half of a
    -- two-state icon to 0.45 on every hover pass, which is the other half of the
    -- change drawIcon records: a control says which state it is in by which
    -- GLYPH it draws, not by how bright it is, and an unlocked padlock has to sit
    -- at the same weight as the six controls beside it.
    --
    -- The REVEAL still fades the strip -- that is `button:SetAlpha` in
    -- ApplyHoverAlpha, on the button rather than on the region, and it is
    -- untouched by this.
    if button.mmRung == "ascii" then
        button.glyph:SetTextColor(r, g, b)
        button.glyph:SetAlpha(1)
    else
        button.tex:SetVertexColor(r, g, b)
        button.tex:SetAlpha(1)
    end
end

--- Push the current hover state onto every control.
---
--- Named for the reveal because that is what it started as, and kept that way
--- because modules/Window.lua calls it by this name on every header refresh.
function HeaderControls.ApplyHoverAlpha(window)
    local controls = window.controls
    if not controls then return end
    local rest, hover = stripAlphas(window)
    local frameCfg = (window.config or {}).frame or {}
    for i = 1, #CONTROLS do
        local control = CONTROLS[i]
        local button = controls[control.key]
        if button then
            button:SetAlpha((window.hoveredControl == control.key) and hover or rest)
            if button.mmRung then applyTint(button, control, window, frameCfg) end
        end
    end
end

--- Redraw one control's art and tint from config, without re-laying the strip.
---
--- For the minimize mark (MM-137): on a fold or an expand, the window's onFold turns the mark's
--- face with the library's own SetMinimized, which repaints it in the skin's `icon.tint`, then calls
--- this, so the player's control color and the ladder's rung come back on top.
--- A control that was never drawn (hidden, or the header off) is left alone.
---
--- @param window table
--- @param key string  a CONTROLS key
function HeaderControls.RedrawControl(window, key)
    local button = window.controls and window.controls[key]
    if not (button and button.mmRung) then return end
    local control
    for i = 1, #CONTROLS do
        if CONTROLS[i].key == key then control = CONTROLS[i] end
    end
    if not control then return end
    local frameCfg = (window.config or {}).frame or {}
    local icon, dimmed, ascii = artFor(control, frameCfg)
    button.mmRung = drawIcon(button, control, icon, HeaderControls.Style(window), dimmed, ascii)
    applyTint(button, control, window, frameCfg)
end

--- Wire the strip's hover. Called once, from Window:Build, after Attach.
function HeaderControls:HookHover(window)
    local bar = window.dragBar
    if not bar then return end

    -- THE CONTROLS CARRY THE REVEAL. Each one knows only itself: its enter names
    -- it as the hovered control and its leave un-names it, and nothing else in
    -- the strip moves either way. dragBar is hooked below only to record whether
    -- the pointer is still on the header at all.
    for i = 1, #CONTROLS do
        local button = window.controls and window.controls[CONTROLS[i].key]
        if button and button.HookScript then
            local key = CONTROLS[i].key
            button:HookScript("OnEnter", function()
                window.headerHovered = true
                window.hoveredControl = key
                HeaderControls.ApplyHoverAlpha(window)
            end)
            button:HookScript("OnLeave", function()
                window.headerHovered = bar.IsMouseOver and bar:IsMouseOver() or false
                -- ONLY IF IT IS STILL OURS. Frames leave in no guaranteed order,
                -- so a leave arriving after the next control's enter would clear
                -- a reveal that has already moved on.
                if window.hoveredControl == key then window.hoveredControl = nil end
                HeaderControls.ApplyHoverAlpha(window)
            end)
        end
    end

    -- HOOKSCRIPT, NOT SETSCRIPT. `dragBar` already carries OnDragStart and
    -- OnDragStop; GetScript answers only the FIRST handler while HookScript
    -- appends, so assigning here would silently replace the drag wiring and the
    -- window would stop being draggable with nothing to say why.
    local hook = bar.HookScript and "HookScript" or "SetScript"

    bar[hook](bar, "OnEnter", function(frame)
        local w = frame.mmWindow
        if not w then return end
        -- Recorded, not acted on: the pointer being on the bar is what a
        -- control's OnLeave asks about to tell "moved to the bar beside it" from
        -- "left the header". It no longer reveals anything by itself.
        w.headerHovered = true
    end)

    bar[hook](bar, "OnLeave", function(frame)
        local w = frame.mmWindow
        if not w then return end
        w.headerHovered = false
        -- THE HOVER IS NOT CLEARED HERE. A control sits five frame levels above
        -- the bar, so the pointer crossing from the bar onto a control fires this
        -- leave -- and on a live client it can arrive AFTER that control's enter.
        -- Clearing here took the reveal straight back off the control the player
        -- had just reached. Each control clears its own on its own leave, which
        -- is the only event that actually means "the pointer is off it".
        HeaderControls.ApplyHoverAlpha(w)
    end)
end
