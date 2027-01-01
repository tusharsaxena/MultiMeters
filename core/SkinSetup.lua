local addonName, NS = ...

-- core/SkinSetup.lua — the LibKa0s-Skin-1.0 seam: which skin this addon wears (skinning-§3).
--
-- ── WHAT IT PUBLISHES ────────────────────────────────────────────────────────────────────────
--
--   NS.Skin                 the owner's facade, `Skin:For("MultiMeters")`: the painting vocabulary
--                           (Shell, TitleBar, Button, ...) and Token / Color / Resolve /
--                           OnLooksChanged. Every surface that draws reads its colors here.
--   NS.SKIN_TOKENS          this addon's owner tokens (skinning-§1, LibKa0s-Skin-1.0 minor 7):
--                           the colors it draws under Ka0s Default that no library token holds
--                           exactly, each with its Ka0s Default pixel and the library ROLE token
--                           every other skin draws it from (DECISIONS X1, X2, X12).
--   NS.DEFAULT_SKIN         the skin a new profile wears, `Skin:DefaultSkin()` read once at file
--                           load (skinning-§2): Ka0s Default on Retail, WoW Forever on the Forever
--                           client, "ka0s" without the library. defaults/Profile.lua names it.
--   NS.SkinChoice()         the stored (source, skin) pair, read through NS.GetSetting; "ka0s",
--                           NS.DEFAULT_SKIN before NS:InitDB has built the profile store.
--   NS.WriteSkinChoice(s,k,i,m) the write seam: every half through NS.SetByPath, the one seam
--                           `/mm set` and the panel already write through (options-ui-§1); `i`, the
--                           Scope's `{ panel, fonts }`, writes the two exceptions, and `m`, the Font
--                           and texture section's `{ font, texture }`, writes the two overrides, ""
--                           for false (the skin's own); its `outline`, when not nil, writes
--                           skin.outline (LibKa0s v1.82.0, D-06).
--   NS.ApplySkinIgnore(p,f) moves the applied exceptions: `Skin:SetIgnore`, live; no argument
--                           applies the stored pair, a nil half keeps that half.
--   NS.SkinOverride()       the stored overrides: font, texture, each an LSM key or false for the
--                           skin's own; false, false before NS:InitDB.
--   NS.ApplySkinOverride(f,t) moves the applied overrides: `Skin:SetOverride`, live; no argument
--                           applies the stored pair, a nil half keeps that half, false or "" clears.
--   NS.ApplySkinOutline(m)  moves the applied font outline: `Skin:SetOutline`, live; no argument
--                           applies the stored skin.outline (LibKa0s v1.82.0, Skin minor 9, D-06).
--   NS.SKIN_OUTLINE_VALUES  the outline row's values ("all", "hud", "off", with the Skin tab's
--   NS.SKIN_OUTLINE_SORT    words) and order, the library's OUTLINE_MODES.
--   NS.ApplySkinChoice(s,k) moves the applied skin: `Skin:SetChoice`, which resolves, repaints
--                           every frame recorded for this owner and THEN fires OnLooksChanged. No
--                           argument applies the stored pair (NS:OnInitialize, the profile
--                           events), and with it the stored exceptions, overrides and outline; a nil half
--                           keeps that half (each Skin tab row's onChange).
--   NS.SKIN_SOURCE_VALUES   the source row's values and order, and the skin row's (every registered
--   NS.SKIN_SOURCE_SORT     skin, in the library's order), in this addon's `values` / `sorting`
--   NS.SKIN_VALUES          row shape. settings/Schema_Skin.lua reads all four at file load.
--   NS.SKIN_SORT
--   NS.SKIN_TAB             the Skin tab's key, "Appearance": the schema group of the skin rows and
--                           the key O.AppearanceTab answers, so the library's tab takes the group's
--                           place on the General page's strip (settings/General.lua).
--   NS.SKIN_FALLBACK        the host copy of the Ka0s Default library tokens the degraded facade
--                           answers.
--   NS.SkinColor(name)      a color token as a call site writes it (three components when opaque),
--                           so a literal that became a token keeps its arity on Ka0s Default.
--   NS.SkinEscape(name)     a color token as a "|cffrrggbb" escape, rounded to the byte, so markup
--                           written as a literal keeps its bytes on Ka0s Default (|cff9d9d9d).
--   NS.SkinPanelStock()     true while this addon's settings pages draw the client's own look.
--   NS.SkinTitleFontKey(h)  the header strip's face: `font.title` while it follows the skin.
--   NS.SkinPanelColor(name) NS.SkinColor for a color this addon paints on its own settings pages:
--                           the stock (host copy) pixel while the owner ignores its settings panel.
--   NS.SkinWindowLooks(t)   the colors and escapes a meter window draws on its refresh path (the
--                           row wash, stripe, self edge and classless name, the session line's
--                           dim and TEST MODE escapes) and its chrome's `skin` modes read (the
--                           fill, the title, the title bar, the two control colors), resolved
--                           once into `t` on RefreshUpvalues.
--   NS.SKIN_LIVE            true on the live seam, false on the degraded arm: a chrome `skin` mode
--                           (and the window edge the Shell draws) follows only a live skin.
--   NS.SkinMediaKey(g,k,t)  the LSM key a HUD surface draws: the skin's token `t` while the group's
--                           `<k>FromSkin` companion is on, else the stored pick (skinning-§6).
--   NS.SkinFontFlags(v)     the flags a HUD surface hands SetFont from its stored flags `v`: From skin
--                           ("@skin") through S.FontFlags and the owner's Font outline, a pick as is,
--                           and nil for none ("NONE", or the empty string the library answers).
--   NS.SkinHudFontSize(n,f) the size a HUD surface draws from its stored size `n`: S.HudFontSize, the
--                           skin's HUD scale while the face follows the skin (`f`, its fontFromSkin),
--                           else `n` (D-09). The stored size is never rewritten.
--   NS.SkinBorderSize(n,f)  a border's thickness from its stored `n`: `bar.borderSize` while the style's
--                           companion `f` is on.
--   NS.SkinBorderShown(b)   whether a cell's outline shows: Show border (`bars.border`), in every
--                           skin; a skin's art styles only the outline that is on (SF-MM-2).
--   NS.SkinHudFont(fs,...)  S.HudFont for one HUD string, with one refilled opts table.
--   NS.SkinPaintAce(w)      an AceGUI widget this addon acquired itself, painted for this owner:
--   NS.SkinPaintAceTree(c)  `Skin:PaintAce` / `Skin:PaintAceTree` with the owner bound (the facade
--                           carries neither). Nothing while the owner ignores its settings panel;
--                           release restores stock.
--   NS.MaybeShowSkinPicker() the first-run skin picker (LibKa0s OptionsSkinPicker 1): O.SkinPicker
--                           while the profile's `skin.pickerSeen` is false and the addon stands up
--                           (owner ruling O3); held to the PLAYER_REGEN_ENABLED edge in combat.
--                           Answers the frame, or nil, "queued" behind another Ka0s addon's picker.
--   NS.HideSkinPicker()     takes a shown picker down (its pending preview put back) or out of the
--                           queue WITHOUT marking it seen: the stand-down, a profile that has seen
--                           it, and first on every profile event; drops a held combat start.
--   NS.ResumeSkinPicker()   the PLAYER_REGEN_ENABLED edge (core/MultiMeters.lua OnCombatChanged):
--                           shows a start combat held, once. That edge books it one frame on
--                           through NS.ResumeSkinPickerSoon(), whose timer HideSkinPicker cancels.
--   NS.SkinPickerSpec()     the spec MaybeShowSkinPicker hands O.SkinPicker.
--   NS.RunSkinVerb()        the reserved `/mm skin` verb's act (LibKa0s v1.82.0, O.SkinVerb, D-16):
--                           the picker a new profile shows, whatever skin.pickerSeen says. The
--                           library prints its own lines (combat on every call, queued,
--                           unavailable); without LibKa0s it prints the library-absent line.
--
-- ── WHERE IT LOADS ───────────────────────────────────────────────────────────────────────────
--
-- After core/CoreSetup.lua, whose NS.ApplySkin the degraded facade's Shell routes to and whose
-- NS.Print the reload line uses (both read at call time), and above every module that builds a
-- frame, so NS.Skin exists for all of them. settings/Schema_Skin.lua reads the value tables at
-- file load and is far below. Nothing here reads the profile at load: RegisterOwner calls `get`
-- once, before AceDB exists, and it answers Ka0s Default; the profile's pair is applied by
-- NS.ApplySkinChoice right after NS:InitDB (core/MultiMeters.lua) and on every profile event
-- (core/Database.lua's rebuild).
--
-- ── WHY A ROW'S onChange PASSES ONE HALF ─────────────────────────────────────────────────────
--
-- The Skin tab and another addon's "Copy to every Ka0s addon" both call Skin:SetChoice FIRST and
-- write the store after, one half at a time. A row reaction that re-applied the whole stored pair
-- would apply the half-written one in between: a second repaint, to a skin the player never
-- picked. Applying only the row's own half against the applied choice makes each write a no-op
-- (SetChoice is idempotent), so a pick is ONE effective SetChoice and one repaint, while a bare
-- `/mm set skin.skin obsidian` still repaints.

local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
local L = NS.L

local SOURCE_PATH, SKIN_PATH = "skin.source", "skin.skin"
local PANEL_PATH, FONTS_PATH = "skin.ignorePanel", "skin.ignoreFonts"
local FONT_PATH, TEXTURE_PATH = "skin.font", "skin.texture"
local OUTLINE_PATH = "skin.outline"
-- The source is the Ka0s skins on both clients; the skin a new profile wears is the client's
-- (skinning-§2): Skin:DefaultSkin(), Ka0s Default on Retail and WoW Forever on the Forever client,
-- read once here. Without the library, Ka0s Default, the only look the degraded facade can draw.
local SOURCE_DEFAULT = "ka0s"
NS.DEFAULT_SKIN = Skin and type(Skin.DefaultSkin) == "function" and Skin:DefaultSkin() or "ka0s"
local DEFAULT = NS.DEFAULT_SKIN

NS.SKIN_TAB = "Appearance"

-- The colors this addon draws under Ka0s Default that no library token holds exactly (the
-- rollout's MM-G1..G4). Each keeps today's pixel as its `default`, so Ka0s Default does not move
-- (DECISIONS X1), and follows the nearest library ROLE token, so every other skin draws it in its
-- own palette (X2). The names are this addon's namespace, `mm.`, never a library family (X12).
local DIM = 0x9d / 255
NS.SKIN_TOKENS = {
    -- The meter row's mouseover wash (modules/Row.lua): white at 0.15 where `list.hover` is gold.
    -- The meter row's alternating stripe (modules/Row.lua): white at 0.08, `list.stripe`'s own alpha.
    -- Both were white .10 and .05 until AD-82-MM: LibKa0s#82 and #84 hold a stripe 6 L* off the
    -- window and a hover 12 off it and 3 off a striped row (Skin version 18.1.28.10.19.19.1.1.18.4.9),
    -- and these stood 5.4 and 11.3 off Ka0s Default's window. White .15 is the other skins' hover
    -- alpha: 16.9 off the window and 8.0 off the stripe (tests/test_skinsetup.lua holds the floors).
    ["mm.rowHover"]  = { default = { 1, 1, 1, 0.15 }, follow = "list.hover" },
    ["mm.rowStripe"] = { default = { 1, 1, 1, 0.08 }, follow = "list.stripe" },
    -- The tooltip hint and overflow lines ("and N more", "Click for details", "No data yet"):
    -- 0.6 gray, between `gtip.muted` 0.5 and `gtip.subtle` 0.7.
    ["mm.tipHint"]   = { default = { 0.6, 0.6, 0.6, 1 }, follow = "gtip.muted" },
    -- The dim text inside the meter window (the session line's "restricted" notes, the notice's
    -- reason line), NS.GRAY |cff9d9d9d today.
    ["mm.dim"]       = { default = { DIM, DIM, DIM, 1 }, follow = "text.muted" },
    -- The red TEST MODE word in a window title (modules/Window_Header.lua), |cffff2020 today:
    -- `sem.modeTest` is 1, 0.15, 0.15, four levels off, so it keeps its own pixel (X1).
    ["mm.testWord"]  = { default = { 1, 0x20 / 255, 0x20 / 255, 1 }, follow = "sem.modeTest" },
    -- The SIM word in a MINIMIZED window's title while a /mm sim session runs (test-sim 2026-12-14,
    -- TS-21): the cyan of the library's sim strip (Widgets' STRIP_FILL.sim, opaque), following
    -- `sem.info`, the nearest role (0.3, 0.8, 1 under Ka0s Default).
    ["mm.simWord"]   = { default = { 0.35, 0.80, 1, 1 }, follow = "sem.info" },
    -- The export modal's status line (the library window's `statusRole`, modules/Export.lua):
    -- 0.9, 0.25, 0.25 where `sem.off`
    -- is 0.9, 0.3, 0.3.
    ["mm.warn"]      = { default = { 0.9, 0.25, 0.25, 1 }, follow = "sem.off" },
    -- The tooltip's spell bar backdrop, opacity included: black at 0.1 where `bar.bg` is 0.5.
    ["mm.tipBarBg"]  = { default = { 0, 0, 0, 0.10 }, follow = "bar.bg" },
    -- The meter's own drop shadow, on the title and the cells: this addon ships one where Ka0s
    -- Default's `hud.shadow` is none, so its 1, -1 in black stands there (NS.SkinHudFont).
    ["mm.hudShadow"] = { default = { 0, 0, 0, 1 }, follow = "hud.shadow" },
    -- The stripe and the "this row is you" edge a skin draws with both settings off (cause D4,
    -- rows.<key>FromSkin). Clear under Ka0s Default, which ships neither, so its pixels do not move.
    -- Clear is the look here, as a skin's border style of None is no border of its own.
    ["mm.skinStripe"]   = { default = { 1, 1, 1, 0 }, follow = "list.stripe" },
    ["mm.skinSelfEdge"] = { default = { 1, 0.82, 0, 0 }, follow = "text.accent" },
    -- The fill (and the class tint behind it) of a row with no color to mean: an NPC, an enemy, an
    -- unknown role, a statistic with no palette entry (modules/Row.lua's barColor). The slate gray
    -- under Ka0s Default, where `bar.fill` is the gold accent; every other skin's bar fill
    -- (SD-SK-MM.3 of Ka0sAddonsCommonTasks docs/2026-11-20-SKIN_DEFAULTS_AUDIT, the owner's R-2).
    ["mm.barNeutral"]   = { default = { 0.45, 0.45, 0.5, 1 }, follow = "bar.fill" },
}

-- The Ka0s Default library tokens the DEGRADED facade answers, copied from the library and limited
-- to the ones this addon reads. Both arms publish the table, so tests/test_skinsetup.lua can hold
-- each entry to the live library's Ka0s Default value: a copy that drifts goes red there. A surface
-- converted to a token adds the token here in the same change. The owner tokens are not copied:
-- the degraded facade answers their `default` from NS.SKIN_TOKENS, which is the same pixel.
NS.SKIN_FALLBACK = {
    ["win.bg"]     = { 0.06, 0.06, 0.08, 0.92 },
    ["win.border"] = { 0, 0, 0, 1 },
    ["win.inner"]  = { 0.24, 0.24, 0.27, 0.85 },
    ["title.text"] = { 1, 0.82, 0, 1 },
    ["title.bg"]   = { 0x1d / 255, 0x18 / 255, 0x05 / 255, 1 },
    ["icon.tint"]  = { 0.7, 0.7, 0.72, 1 },
    ["text.link"]  = { 1, 0.5, 0, 1 },
    ["divider"]    = { 0.24, 0.24, 0.27, 0.85 },
    ["text.highlight"] = { 1, 1, 1, 1 },
    ["text.heading"]   = { 1, 0.82, 0, 1 },
    ["text.accent"]    = { 1, 0.82, 0, 1 },
    ["text.disabled"]  = { 0.5, 0.5, 0.5, 1 },
    ["gtip.title"]     = { 1, 0.82, 0, 1 },
    ["gtip.value"]     = { 1, 1, 1, 1 },
}

--- A color token's components AS A CALL SITE WRITES THEM: r, g, b for an opaque color and r, g, b,
--- a otherwise (the library's own text and vertex rule), so a site that passed three components
--- before it read a token still passes three on Ka0s Default. nil for a token the skin leaves alone.
--- Read through NS.Skin at call time, so it answers the live skin, or the host copy degraded.
function NS.SkinColor(name)
    local r, g, b, a = NS.Skin.Color(name)
    if r == nil then return nil end
    if a == nil or a == 1 then return r, g, b end
    return r, g, b, a
end

--- A color token as a "|cffrrggbb" escape, each channel rounded to the nearest byte (0x9d/255 is
--- 9d), so markup a call site wrote as a literal keeps its bytes on Ka0s Default. nil for a token
--- the skin leaves alone.
function NS.SkinEscape(name)
    local r, g, b = NS.Skin.Color(name)
    if r == nil then return nil end
    local function byte(v) return math.floor(v * 255 + 0.5) end
    return ("|cff%02x%02x%02x"):format(byte(r), byte(g), byte(b))
end

--- A color token for a surface THIS ADDON paints on its own settings pages (the Columns editor's
--- labels, carried copy and glyph tip), as NS.SkinColor answers it, except while the owner ignores
--- its settings panel: then the stock pixel the page drew before skins, which is the host copy's
--- Ka0s Default value. The library's own panel widgets stand down the same way (Ka0sAddonsCommonTasks
--- 2026-10-30-SKIN_LIBRARY_FOLLOWUPS DECISIONS D-03, on `Skin:GetIgnore`'s public panel half), so
--- one page never mixes two looks. Read at call time; the page's re-render on the switch repaints it.
function NS.SkinPanelColor(name)
    if Skin and type(Skin.GetIgnore) == "function" and Skin:GetIgnore(addonName) == true then
        local c = NS.SKIN_FALLBACK[name]
        if c then
            if c[4] == nil or c[4] == 1 then return c[1], c[2], c[3] end
            return c[1], c[2], c[3], c[4]
        end
    end
    return NS.SkinColor(name)
end

--- True when this addon's settings pages draw the client's own look: the owner ignores its panel, or
--- there is no library to skin them. For art a page hands to a widget that S.Mark cannot reach.
function NS.SkinPanelStock()
    return not NS.SKIN_LIVE or not (Skin and type(Skin.GetIgnore) == "function")
        or Skin:GetIgnore(addonName) == true
end

-- The colors a meter window reads on its refresh path: field, token. A token the skin answers
-- nothing for falls back to its Ka0s Default pixel (the owner token's default, or the host copy).
local WINDOW_LOOKS = {
    rowHover  = "mm.rowHover",     -- the row's mouseover wash (modules/Row.lua)
    rowStripe = "mm.rowStripe",    -- the alternating stripe
    selfEdge  = "text.accent",     -- the "this row is you" edge (its alpha is the setting's)
    nameText  = "text.highlight",  -- a name with no class
    -- The chrome's `skin` modes (MM-A1, the owner's ruling R-3; modules/Window_Frame.lua's ApplyBorder,
    -- Window_Header.lua's title and title bar, HeaderControls.lua's tint).
    winBg        = "win.bg",       -- frame.backdropColorMode
    titleText    = "title.text",   -- header.colorMode, the title and the session line
    titleBg      = "title.bg",     -- header.bgColorFromSkin
    titleBgTop   = "title.bgTop",  -- its gradient's stops (R5-MM1): nil for a skin whose band is flat
    titleBgBottom = "title.bgBottom",
    controlRest  = "icon.tint",    -- frame.controlColorMode
    controlHover = "text.link",    -- frame.controlHoverColorMode (SR-MM: the library marks' hover)
    -- The HUD colors' companions (FS-MM-FLIP): a nil look is the stored swatch.
    hudText      = "hud.text",     -- text.colorFromSkin
    hudLabel     = "hud.label",    -- columnHeader.colorFromSkin
    barBorder    = "bar.border",   -- bars.borderColorFromSkin
    keptShadow   = "mm.hudShadow", -- the shadow the title and the cells keep (NS.SkinHudFont)
    headerBand   = "list.header.bg", -- columnHeader.bgColorFromSkin (cause A1)
    sortArrow    = "icon.arrow",   -- the sort arrow, while its label follows the skin (cause L8)
    closeRest    = "close.rest",   -- the close control under the Skin modes (cause L8)
    closeHot     = "close.hot",
    -- The rows' companions (cause D4): clear under Ka0s Default, which is "draw none".
    skinStripe   = "mm.skinStripe",
    skinSelfEdge = "mm.skinSelfEdge",
    -- The cell swatches' companions (SD-SK-MM.2, .4; the owner's R-2): the skin's bar fill under
    -- Custom while bars.customColorFromSkin is on, and `bar.bg` (its color only, bgAlpha stays,
    -- SF-MM-3) while bars.bgColorFromSkin is on. A nil look is the stored swatch.
    barFill      = "bar.fill",
    barBg        = "bar.bg",
    -- A classless row's fill (SD-SK-MM.3), resolved degraded too: its default is the old pixel.
    barNeutral   = "mm.barNeutral",
}

-- The ones that have a facade getter of their own (LibKa0s Options doc, Moving to this version).
local LOOK_GETTERS = { hudText = "HudTextColor", hudLabel = "HudLabelColor", barFill = "BarFillColor" }

-- A token a skin may set to none (`false`) where none is a look, not a gap: the title bar draws no
-- band, so its color is clear rather than Ka0s Default's pixel.
local CLEAR_WHEN_UNSET = { titleBg = true }

-- The chrome's fields, which only a LIVE skin answers: without the library there is no skin to
-- follow, so each is left nil and its `skin` mode falls back to the swatch beside it, the pre-skin
-- look (DEGRADED-11), as NS.SkinMediaKey falls back to the stored pick.
local CHROME_LOOKS = {
    winBg = true, titleText = true, titleBg = true, titleBgTop = true, titleBgBottom = true, controlRest = true, controlHover = true,
    hudText = true, hudLabel = true, barBorder = true, keptShadow = true, headerBand = true,
    sortArrow = true, closeRest = true, closeHot = true, skinStripe = true, skinSelfEdge = true,
    barFill = true, barBg = true,
}

--- True while the live seam owns this addon's skin (set at the foot of this file); false on the
--- degraded arm. The chrome's `skin` modes, and the window edge the Shell draws, need it.
NS.SKIN_LIVE = false

--- One look's color into `c` (kept, so a repaint allocates nothing): the skin's token, else clear
--- for a token whose none is a look (CLEAR_WHEN_UNSET), else its Ka0s Default pixel (the owner
--- token's default, or the host copy).
local function resolveLook(c, field, name)
    local r, g, b, a
    local getter = LOOK_GETTERS[field]
    if getter then r, g, b, a = NS.Skin[getter]() else r, g, b, a = NS.Skin.Color(name) end
    if r == nil and CLEAR_WHEN_UNSET[field] then
        r, g, b, a = 0, 0, 0, 0
    elseif r == nil then
        local owned = NS.SKIN_TOKENS[name]
        local d = owned and owned.default or NS.SKIN_FALLBACK[name]
        if not d then return nil end   -- nothing behind it: the surface's stored swatch stands
        r, g, b, a = d[1], d[2], d[3], d[4]
    end
    c = c or {}
    c[1], c[2], c[3], c[4] = r, g, b, a or 1
    return c
end

--- The colors and escapes a meter window draws on its refresh path, resolved ONCE into `into` (a
--- table it keeps and hands back, so a repaint allocates nothing). WindowProto:RefreshUpvalues
--- calls it, which ApplyConfig runs and WindowManager:Reskin re-runs on every OnLooksChanged, so
--- no row and no refresh pass reads a token (R2). Each color is { r, g, b, a }; `dim` and
--- `testWord` and `simWord` are the `mm.dim`, `mm.testWord` and `mm.simWord` escapes. The chrome's fields are nil without a
--- live skin (CHROME_LOOKS).
function NS.SkinWindowLooks(into)
    into = into or {}
    for field, name in pairs(WINDOW_LOOKS) do
        if CHROME_LOOKS[field] and not NS.SKIN_LIVE then
            into[field] = nil
        else
            into[field] = resolveLook(into[field], field, name)
        end
    end
    into.dim = NS.SkinEscape("mm.dim") or NS.GRAY
    into.testWord = NS.SkinEscape("mm.testWord") or ""
    into.simWord = NS.SkinEscape("mm.simWord") or ""
    return into
end

--- The LSM key a HUD surface draws for media key `key` of config group `group` (a window's `bars`,
--- `text`, `header`, `columnHeader`, or the tooltip's resolved config): the skin's `token` while the
--- group's `<key>FromSkin` companion is on and the skin answers one, else the stored pick
--- (skinning-§6). Through S.Resolve, which is override-aware: the Skin tab's own font or texture
--- wins over the skin's. The stored pick is never rewritten, so a companion turned off brings it
--- back. Degraded, the facade answers no HUD token and the stored pick stands: the pre-skin look.
--- The colors and shadows have their own companions since FS-MM-FLIP, read through NS.SkinWindowLooks,
--- Tooltip_Lines' lineStyle and NS.SkinHudFont. Read
--- on ApplyConfig and on a tooltip's build, never on the refresh path (R2). NOT S.BarTexture: it
--- reads a StatusBar's color back on every repaint, and a cell holds a secret (DECISIONS D6). S.BarGloss
--- is safe beside it: it reads no value or color off the bar, only the fill Texture to anchor to.
function NS.SkinMediaKey(group, key, token)
    if type(group) ~= "table" then return nil end
    local stored, S = group[key], NS.Skin
    if S and type(S.Resolve) == "function" then
        local v = S.Resolve(token, stored, group[key .. "FromSkin"] == true)
        if v ~= nil then return v end
    end
    return stored
end

--- The LSM key the header strip draws, its title and the fight name beside it: the skin's `font.title`
--- while the face follows the skin (cause L8), so one strip wears one face and a skin's title face
--- reaches it. Every other case is NS.SkinMediaKey's answer. `hud.font` answering nothing is Ignore
--- fonts, which `font.title` is not gated by, so it is read first.
function NS.SkinTitleFontKey(header)
    local stored = NS.SkinMediaKey(header, "font", "hud.font")
    if not NS.SKIN_LIVE or type(header) ~= "table" or header.fontFromSkin ~= true then return stored end
    if NS.Skin.Token("hud.font") == nil then return stored end
    return NS.Skin.Token("font.title") or stored
end

--- A border's thickness, from its stored one: the skin's `bar.borderSize` while `fromSkin`, the border
--- style's companion, is on (BorderGroup{ fromSkin = "bar" }: the style's companion governs it).
function NS.SkinBorderSize(stored, fromSkin)
    local S = NS.Skin
    if S and type(S.Resolve) == "function" then
        local v = S.Resolve("bar.borderSize", stored, fromSkin == true)
        if v ~= nil then return v end
    end
    return stored
end

--- True when a cell's outline shows (SF-MM-2, a recorded deviation): only while Show border is on, in
--- every skin. A skin's border style, real or None, restyles that outline and never draws one of its own.
function NS.SkinBorderShown(bars)
    if type(bars) ~= "table" then return false end
    return bars.border == true
end

-- One opts table and one shadow, refilled before every call: S.HudFont keeps neither, and a surface
-- that takes it runs per cell on every layout.
local hudFontOpts, ownShadow = {}, {}

--- A HUD string's face, size, flags and shadow, through S.HudFont, the only way a 12.0.7 client draws
--- a shadow. `flags` is NS.SkinFontFlags' answer, whose nil is none; S.FontFlags reads nil as From skin,
--- so it goes over as "". `stored` and `fromSkin` are the surface's shadow and its companion.
--- `kept`, on the two surfaces that ship a shadow where Ka0s Default's `hud.shadow` draws none, is
--- the cached look of the owner token that keeps it there: S.HudShadow's false draws that color at
--- 1, -1, as the stored arm. Every other skin's answer, and Ignore fonts' nil, are S.HudFont's own.
--- Read on ApplyConfig and on a tooltip's draw; a skin change reaches it through WindowManager:Reskin.
function NS.SkinHudFont(fs, face, size, flags, stored, fromSkin, kept)
    local S, o = NS.Skin, hudFontOpts
    o.face, o.size, o.flags = face, size, flags or ""
    o.shadow, o.shadowFromSkin = stored, fromSkin == true
    if kept and fromSkin == true and S.HudShadow() == false then
        ownShadow[1], ownShadow[2], ownShadow[3], ownShadow[4], ownShadow[5], ownShadow[6] =
            1, -1, kept[1], kept[2], kept[3], kept[4] or 1
        o.shadow, o.shadowFromSkin = ownShadow, false
    end
    return S.HudFont(fs, o)
end

--- The font flags a HUD surface draws with, from its stored flags (LibKa0s v1.82.0, ruling D-07):
--- From skin ("@skin", every flags row's default) resolves through S.FontFlags, which reads the
--- owner's Font outline (All text and HUD text only: OUTLINE; Off: none; Ignore fonts: OUTLINE); a
--- flag the player picked wins, as is. This addon stores "NONE" for none and SetFont wants nil, so
--- both "NONE" and the library's "" answer nil. The meter, its headers and its tooltip are HUD text,
--- so `where` is the default. Degraded, the facade's stub answers OUTLINE for From skin.
function NS.SkinFontFlags(stored)
    local v = stored
    if v == "NONE" then return nil end
    local S = NS.Skin
    if S and type(S.FontFlags) == "function" then v = S.FontFlags(v) end
    if v == nil or v == "" or v == "NONE" or v == "@skin" then return nil end
    return v
end

--- The size a HUD surface draws at, from its stored size (D-09): S.HudFontSize scales it by the
--- skin's HUD factor while the face follows the skin (`fromSkin`, the group's fontFromSkin), and
--- answers it as stored for the player's own face and under Ignore fonts. Read on ApplyConfig and
--- on a tooltip's build like the face, never on the refresh path; the stored value is never written.
function NS.SkinHudFontSize(size, fromSkin)
    local S = NS.Skin
    if S and type(S.HudFontSize) == "function" then return S.HudFontSize(size, fromSkin == true) end
    local n = tonumber(size)
    return (n and n > 0) and n or 12
end

-- The source row's values, and the skin row's: every registered skin, Ka0s Default first. Without
-- the library the one skin the degraded facade can draw.
NS.SKIN_SOURCE_VALUES = { ka0s = L["Ka0s skins"], eui = "EllesmereUI" }
NS.SKIN_SOURCE_SORT   = { "ka0s", "eui" }
NS.SKIN_VALUES, NS.SKIN_SORT = {}, {}
if Skin and type(Skin.Skins) == "function" then
    for _, def in ipairs(Skin:Skins()) do
        if NS.SKIN_VALUES[def.key] == nil then NS.SKIN_SORT[#NS.SKIN_SORT + 1] = def.key end
        NS.SKIN_VALUES[def.key] = def.label or def.key
    end
end
if #NS.SKIN_SORT == 0 then
    NS.SKIN_VALUES[DEFAULT], NS.SKIN_SORT[1] = "Ka0s Default", DEFAULT
end

-- The font outline modes (LibKa0s-Skin-1.0 minor 9's OUTLINE_MODES), with the Skin tab's words.
-- The same three on both arms: the store keeps the player's mode with or without the library.
NS.SKIN_OUTLINE_VALUES = { all = L["All text"], hud = L["HUD text only"], off = L["Off"] }
NS.SKIN_OUTLINE_SORT   = { "all", "hud", "off" }

--- A stored read, nil-safely: nil until the profile store exists.
local function stored(path)
    if not (NS.db and NS.GetSetting) then return nil end
    return NS.GetSetting(path)
end

--- The stored pair, lazily and nil-safely: Ka0s Default until the profile store exists.
function NS.SkinChoice()
    return stored(SOURCE_PATH) or SOURCE_DEFAULT, stored(SKIN_PATH) or DEFAULT
end

--- A stored override as the profile keeps it: the LSM key, or "" for the skin's own (false, nil, "").
local function storedKey(v)
    if type(v) == "string" and v ~= "" then return v end
    return ""
end

--- The write seam: every half through NS.SetByPath (validate, store, the [Set] line, onChange).
--- `ignore` is `{ panel, fonts }` and `media` `{ font = key|false, texture = key|false }`: the Skin
--- tab and another addon's copy hand them here after Skin:SetIgnore / Skin:SetOverride moved the
--- applied pair, so each row's onChange re-applies its own half as a no-op.
function NS.WriteSkinChoice(source, skin, ignore, media)
    if not (NS.db and NS.SetByPath) then return end
    if source ~= nil then NS.SetByPath(SOURCE_PATH, source) end
    if skin ~= nil then NS.SetByPath(SKIN_PATH, skin) end
    if type(ignore) == "table" then
        NS.SetByPath(PANEL_PATH, ignore.panel == true)
        NS.SetByPath(FONTS_PATH, ignore.fonts == true)
    end
    if type(media) == "table" then
        NS.SetByPath(FONT_PATH, storedKey(media.font))
        NS.SetByPath(TEXTURE_PATH, storedKey(media.texture))
        if media.outline ~= nil then NS.SetByPath(OUTLINE_PATH, media.outline) end
    end
end

--- The stored overrides, nil-safely: each an LSM key, or false for the skin's own; false, false
--- until the profile store exists.
function NS.SkinOverride()
    local font, texture = storedKey(stored(FONT_PATH)), storedKey(stored(TEXTURE_PATH))
    return font ~= "" and font or false, texture ~= "" and texture or false
end

--- The stored exceptions, nil-safely. Until the profile store exists, the shipped defaults.
local function storedIgnore()
    local panel, fonts = stored(PANEL_PATH), stored(FONTS_PATH)
    if panel == nil then panel = true end
    return panel == true, fonts == true
end

-- ── the first-run skin picker (O3, DECISIONS X6) ─────────────────────────────────────────────
--
-- WHEN. Once per UI session, two seconds after a login or a reload (NS:OnEnteringWorld, on the
-- AceTimer the stand-down cancels), after OnInitialize applied the stored skin; and again after
-- every profile event (core/Database.lua's rebuild), because a new, copied or reset profile carries
-- its own `pickerSeen`. Never while the addon stands down, and never in combat: a start in combat
-- is held for the PLAYER_REGEN_ENABLED edge core/MultiMeters.lua already owns (no other file
-- registers a game event, architecture-§4), one held start at most.
--
-- SEEN. The library calls `onClose` once per showing, by any route the player takes (Apply, its
-- close control, the gear, Escape), and once for a picker still queued behind another Ka0s addon's
-- when that addon's "Apply to all Ka0s addons" dismisses it unshown; that is the one write of
-- `pickerSeen`, through NS.SetByPath. A close this addon makes itself (NS.HideSkinPicker: the
-- stand-down, a profile event) is not the player's and writes nothing.
--
-- PREVIEW. A pick only previews; `set` (NS.WriteSkinChoice) runs only on Apply, the gear or Apply
-- to all, and the close control puts back the stored choice (the library's revert reads `get`).
--
-- THE EYE (R6-PV; LibKa0s OptionsSkinPicker 11, spec.preview). Test mode is the preview: it is
-- session state, writes nothing, and puts every meter window on screen with placeholder rows. The
-- library calls `enter("picker")` when the picker shows with no window on screen and test mode
-- off, the eye toggles it (`exit("eye")` / `enter("eye")`), and every close puts back the state the
-- picker opened on, then raises its DIALOG window over the meters. Each enter and exit is
-- WindowManager:SetTestMode, the switch `/mm test`, the General page's Test mode box and the
-- launcher share, so a start refused in combat or during a simulation prints its own line and the
-- box follows. The exit passes `keepShown = false`: the windows the preview put on screen go back
-- where the visibility rules put them, and a window that was hidden when the preview entered (one
-- the player closed with `/mm toggle`) is hidden again.

local PICKER_PATH = "skin.pickerSeen"
local pickerHeld = false   -- a start combat held for the PLAYER_REGEN_ENABLED edge
local resumeTimer          -- that edge's one-frame booking, canceled by NS.HideSkinPicker
local quietClose = false   -- true while NS.HideSkinPicker takes the picker down

local previewHidden = nil   -- the windows that were hidden when the preview entered test mode
local previewRehide = nil   -- the ones the last exit hid again, held for the seen write's re-run

--- The window manager, when it can switch test mode (absent in a partial install).
local function previewManager()
    local M = NS.WindowManager
    if M and M.SetTestMode and M.IsTest and M.All then return M end
    return nil
end

--- Enter the preview: test mode through the shared switch, noting the windows hidden before it.
--- @return boolean false when the window manager refused (combat, a simulation) or is absent
local function previewEnter()
    local M = previewManager()
    if not M then return false end
    local hidden = {}
    for _, inst in ipairs(M.All()) do
        if not inst:IsShown() then hidden[inst] = true end
    end
    if not M:SetTestMode(true) then return false end
    previewHidden = hidden
    return true
end

--- Hide again every window in `set` that is on screen (one the player had closed with `/mm toggle`,
--- which the visibility ladder would otherwise put back at its next re-run).
local function rehide(set)
    for inst in pairs(set or {}) do
        if inst:IsShown() then inst:Hide("preview") end
    end
end

--- Leave the preview: test mode off without the manual Show, and every window that was hidden when
--- the preview entered hidden again.
local function previewExit()
    local M = previewManager()
    if not M then return false end
    if not M:SetTestMode(false, { keepShown = false }) then return false end
    previewRehide, previewHidden = previewHidden, nil
    rehide(previewRehide)
    return true
end

local PREVIEW = {
    mode     = "test",
    enter    = previewEnter,
    exit     = previewExit,
    isActive = function() local M = previewManager(); return M ~= nil and M:IsTest() end,
    isShown  = function() local M = NS.WindowManager; return M ~= nil and M.AnyShown ~= nil and M:AnyShown() end,
}

--- The player's close: the picker seen, and nothing else. The library's put-back already wears the
--- stored choice, so the skin is not this callback's to move, and it has already put the preview
--- back by the time this runs.
local function pickerClosed()
    local again = previewRehide
    previewHidden, previewRehide = nil, nil
    if quietClose then return end
    if not (NS.db and NS.SetByPath) then return end
    NS.SetByPath(PICKER_PATH, true)
    -- The seen write re-runs the ladder, which shows a window `/mm toggle` hid; the close puts
    -- back the state the picker opened on, so the windows the preview's exit hid stay hidden.
    rehide(again)
end

function NS.SkinPickerSpec()
    return {
        owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice,
        -- The gear: O.OpenOptionsPanel("general"), then O.SelectTab("general", NS.SKIN_TAB), the
        -- Skin tab's key on the General page's strip (settings/General.lua).
        page = "general", tab = NS.SKIN_TAB,
        preview = PREVIEW, onClose = pickerClosed,
    }
end

--- True while this profile has not closed the picker and the addon stands up.
local function pickerDue()
    if not (NS.db and NS.GetSetting) then return false end
    if NS.IsStoodDown and NS.IsStoodDown() then return false end
    return NS.GetSetting(PICKER_PATH) == false
end

function NS.HideSkinPicker()
    pickerHeld = false
    if resumeTimer then
        resumeTimer:Cancel()
        resumeTimer = nil
    end
    local O = NS.Helpers
    if not (O and type(O.HideSkinPicker) == "function") then return end
    quietClose = true
    local ok, err = pcall(O.HideSkinPicker)
    quietClose = false
    if not ok then error(err, 0) end
end

--- The hold and its release (debug-logging-§8, Deferred work): a hold line with no release after it
--- is a picker still waiting, or one a stand-down or a seen profile dropped.
local function tracePicker(line)
    if NS.State and NS.State.debug and NS.Debug then NS.Debug("Skin", line) end
end

--- Show the picker when this profile has not seen it: answers O.SkinPicker's frame, or nil, "queued"
--- while another Ka0s addon's picker is up (it shows when that one closes), or nil.
function NS.MaybeShowSkinPicker()
    local O = NS.Helpers
    if not (O and type(O.SkinPicker) == "function") then return nil end
    if not pickerDue() then
        NS.HideSkinPicker()
        return nil
    end
    if InCombatLockdown and InCombatLockdown() then
        if not pickerHeld then tracePicker("picker held: in combat") end
        pickerHeld = true
        return nil
    end
    if pickerHeld then tracePicker("held picker released") end
    pickerHeld = false
    return O.SkinPicker(NS.SkinPickerSpec())
end

-- ── the one-time skin notice (LibKa0s OptionsSkinPicker minor 9, SG-L3) ────────────────────────
-- A release that wants every account to learn skins exist raises lib.SKIN_NOTICE_VERSION. The first
-- addon to ask in a session claims the notice and shows the picker; every other addon records the
-- version and stays quiet. The record is `db.global.skinNotice`, a number: account-wide, so a profile
-- switch never shows it twice. In combat nothing is claimed; it asks again every few seconds until
-- combat ends. The retry is the library's (LibKa0s v1.129.0, O.SkinNoticeArm, LIB-PCS-25): one
-- cancelable handle per notice, built on first ask, whose retry does nothing while this addon reads
-- stood down. The stand-down still cancels it (slash-commands-§7: a timer left armed to wake up and
-- find a flag is the shape that rule names, and this retry was its measured case);
-- core/LifecycleSetup.lua's standDown calls NS.CancelSkinNoticeRetry.
local notice             -- O.SkinNoticeArm's handle, built on the first ask

local function noticeGlobal()
    local d = NS.db or (NS.addon and NS.addon.db)
    return d and d.global or nil
end

local noticeStore = {
    get = function() local g = noticeGlobal(); return g and g.skinNotice or nil end,
    set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end,
}

--- One ask of the notice, through the library's handle. A stood-down addon shows nothing, but a
--- seen record still silences the rest (SG-L3): the handle's Ask answers nil, "standdown" and
--- records only. Answers O.SkinNotice's frame and reason, or nil, "unavailable".
function NS.MaybeShowSkinNotice()
    local O = NS.Helpers
    if not (O and type(O.SkinNoticeArm) == "function" and noticeGlobal()) then return nil, "unavailable" end
    notice = notice or O.SkinNoticeArm(NS.SkinPickerSpec, noticeStore, {
        isStoodDown = function() return NS.IsStoodDown ~= nil and NS.IsStoodDown() end,
    })
    return notice.Ask()
end

--- The stand-down's cancel for the combat retry above: nothing of it is left to wake.
function NS.CancelSkinNoticeRetry()
    if notice then notice.Cancel() end
end

local pickerFirstRun = NS.MaybeShowSkinPicker
function NS.MaybeShowSkinPicker()
    local frame, why = NS.MaybeShowSkinNotice()
    if frame or why == "queued" then return frame, why end
    return pickerFirstRun()
end

--- The reserved `/mm skin` verb's act: O.SkinVerb with the spec the first-run start builds, so it
--- shows the picker a new profile shows whatever skin.pickerSeen says. The dispatcher refuses it
--- while disabled (`skin` is not a LIVE_VERB); in combat the library prints its gray line on every
--- call. The Options stub answers nil, "absent", and this prints the library-absent line. Answers
--- the picker's frame, or nil and the reason.
function NS.RunSkinVerb()
    local O = NS.Helpers
    local win, why
    if O and type(O.SkinVerb) == "function" then
        win, why = O.SkinVerb(NS.SkinPickerSpec())
    else
        why = "absent"
    end
    if win == nil and why == "absent" and NS.Print then
        NS.Print(L["%s is unavailable. %s."]:format("/mm skin", NS.LIBKA0S_MISSING or ""))
    end
    return win, why
end

--- The combat edge: a start combat held shows now, once.
function NS.ResumeSkinPicker()
    if not pickerHeld then return nil end
    pickerHeld = false
    if pickerDue() then tracePicker("held picker released") end
    return NS.MaybeShowSkinPicker()
end

--- NS.ResumeSkinPicker one frame on, on a handle the stand-down cancels through NS.HideSkinPicker
--- (slash-commands-§7: a one-frame timer is armed too). At once on a client with no timer.
function NS.ResumeSkinPickerSoon()
    if resumeTimer then return end
    if not (C_Timer and C_Timer.NewTimer) then
        NS.ResumeSkinPicker()
        return
    end
    resumeTimer = C_Timer.NewTimer(0, function()
        resumeTimer = nil
        NS.ResumeSkinPicker()
    end)
end

-- ── the degraded arm ─────────────────────────────────────────────────────────────────────────

if not Skin then
    local function color(name)
        local c = NS.SKIN_FALLBACK[name] or (NS.SKIN_TOKENS[name] and NS.SKIN_TOKENS[name].default)
        if c then return c[1], c[2], c[3], c[4] or 1 end
    end
    local function noop() end
    local S = { owner = addonName, apiVersion = 3, FROM_SKIN = "@skin" }
    -- Every vocabulary name answers, and a primitive with no host meaning is a no-op that never
    -- raises. The list is LibKa0s-Skin-1.0's VOCAB; tests/test_skinsetup.lua holds this table to the
    -- live facade key for key.
    for _, name in ipairs({
        "Shell", "Panel", "Inset", "FadeRegions", "FadeNineSlice", "Button", "WhiteButtonLabel",
        "StateButtonLabel", "EditBox", "Checkbox", "Dropdown", "ScrollBar", "Tab", "SetTabSelection",
        "CloseButton", "PageButton", "SquareIcon", "SortHeaderBar", "Font", "White", "ApplyBarFill",
        "GetAccentColor", "GetPanelColor", "GetFont",
        "TitleBar", "Divider", "Footer", "Card", "Slider", "NavItem", "Drawer", "ListRow", "MenuFrame",
        "Tooltip", "Strip", "Cover", "Text", "ChartStyle", "BarStyle", "IconBorder", "GlowColor",
        "BarTexture", "Mark",
        -- LibKa0s v1.85.0: nil is each getter's degraded answer. The three colors answer nothing, so
        -- the stored color draws; HudShadow's nil is "the stored shadow stands". BarGloss: no skin,
        -- no gloss.
        "HudTextColor", "HudLabelColor", "BarFillColor", "HudShadow", "BarGloss", "HoverArt",
        -- LibKa0s v1.85.0 (round 5): no skin, no band. Band answers nil and Header places nothing.
        "Band", "Header",
    }) do S[name] = noop end

    S.Token = function(name)
        local def = NS.SKIN_TOKENS[name]
        return NS.SKIN_FALLBACK[name] or (def and def.default)
    end
    S.Color = color
    -- LibKa0s v1.129.0 (Skin minor 19, S.Escape): `text` in a token's color as an inline escape,
    -- the live facade's rule on the host copy (each channel clamped and rounded to the byte, alpha
    -- dropped), and tostring(text) alone for a token the copy leaves alone.
    S.Escape = function(token, text)
        local r, g, b = color(token)
        if type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then
            return tostring(text)
        end
        local function byte(v) return math.floor(math.min(1, math.max(0, v)) * 255 + 0.5) end
        return ("|cff%02x%02x%02x%s|r"):format(byte(r), byte(g), byte(b), tostring(text))
    end
    S.Resolve = function(kind, value, fromSkin)
        if fromSkin or value == S.FROM_SKIN then return S.Token(kind) end
        return value
    end
    S.OnLooksChanged = function(fn) return fn end   -- the skin never changes without the library
    S.IsEnabled = function() return false end
    S.GetStyle = function() return "ka0s:" .. DEFAULT end

    -- The window edge is CoreSetup's pre-library skin, byte for byte what a working install drew.
    S.Shell = function(frame) if NS.ApplySkin then NS.ApplySkin(frame) end end
    -- Text in a token's color: a role ("title", or a text.* role) or a token name.
    S.Text = function(fs, role)
        local name = role == "title" and "title.text" or tostring(role)
        local r, g, b, a = color(name)
        if r == nil then r, g, b, a = color("text." .. tostring(role)) end
        if r and fs and fs.SetTextColor then fs:SetTextColor(r, g, b, a) end
    end
    S.GetPanelColor = function() return color("win.bg") end
    S.GetFont = function() return STANDARD_TEXT_FONT end
    S.ChartStyle = function() return {} end
    S.BarStyle = function() return {} end
    -- LibKa0s v1.82.0 (Skin minor 9): never nil, because SetFont reads nil as no flags. A picked
    -- flag as is; From skin ("@skin") or nothing is the library's default mode, HUD text only, and
    -- every string this stub draws through here is HUD text: OUTLINE.
    S.FontFlags = function(v)
        if type(v) == "string" and v ~= S.FROM_SKIN then return v end
        return "OUTLINE"
    end
    -- The HUD size scale (D-09): no skin, no scale, so a positive stored size as is, else 12.
    S.HudFontSize = function(size)
        local n = tonumber(size)
        return (n and n > 0) and n or 12
    end
    -- LibKa0s v1.85.0 (SkinPaintExtras minor 9): a string a caller concatenates, so never nil. The
    -- same markup in the art's own color, there being no tint to read.
    S.MarkText = function(path, size)
        size = size or 14
        return ("|T%s:%d:%d|t"):format(path, size, size)
    end
    -- LibKa0s v1.85.0 (SkinPaintExtras minor 16): the stored three, or a player loses a border.
    S.BarBorder = function(style, show, size) return style, show, size end
    -- LibKa0s v1.85.0 (minor 14): the one vocabulary name that must draw, or a HUD string has no
    -- face. A 12.0.7 client draws no shadow set on a string, and a stub keeps no font object, so a
    -- stored shadow does not draw here (the Options document's section 7 accepts that).
    S.HudFont = function(fs, opts)
        opts = type(opts) == "table" and opts or {}
        local face = opts.face
        if type(face) ~= "string" or face == "" then face = STANDARD_TEXT_FONT end
        if type(face) ~= "string" then return nil end
        fs:SetFont(face, S.HudFontSize(opts.size), S.FontFlags(opts.flags))
        local on = opts.shadow and true or false
        fs:SetShadowColor(0, 0, 0, on and 1 or 0)
        fs:SetShadowOffset(on and 1 or 0, on and -1 or 0)
    end

    NS.Skin = S
    function NS.ApplySkinChoice() return false, false end
    function NS.ApplySkinIgnore() return false, false end
    function NS.ApplySkinOverride() return false end
    function NS.ApplySkinOutline() return false end
    -- Nothing to paint an AceGUI widget with: stock AceGUI, as the client draws it.
    function NS.SkinPaintAce() return false end
    function NS.SkinPaintAceTree() return 0 end
    return
end

-- ── the live seam ────────────────────────────────────────────────────────────────────────────

NS.Skin = Skin:For(addonName)
NS.SKIN_LIVE = true
Skin:RegisterOwner(addonName, {
    label  = NS.Constants.BRAND,
    get    = NS.SkinChoice,
    set    = NS.WriteSkinChoice,
    tokens = NS.SKIN_TOKENS,
    -- The one line the EllesmereUI provider writes when it refuses a facade, or an owner token the
    -- library refuses: the debug console, read at call time (core/DebugLogSetup.lua loads below).
    log    = function(line) if NS.Debug then NS.Debug("Skin", "%s", tostring(line)) end end,
})

-- The one line a reload request earns on the path that has no popup of its own (a profile event
-- leaving an EllesmereUI that painted this session). The Skin tab raises the library's popup for
-- its own picks.
local RELOAD_LINE = L["Reload your interface (/reload) to finish changing the skin."]

-- The AceGUI widgets (SkinAce.lua). NS.AceGUI is normally the Options instance's owner proxy, which
-- paints on Create already; PaintAce for the same owner repaints in place, so a host call after it
-- is harmless, and it is what paints a widget acquired any other way (AceConfigDialog's, on the
-- Profiles page). Each guards on the member, so a copy whose SkinAce secondary did not attach
-- paints nothing.
function NS.SkinPaintAce(widget)
    if type(Skin.PaintAce) ~= "function" then return false end
    return Skin:PaintAce(addonName, widget)
end

function NS.SkinPaintAceTree(container)
    if type(Skin.PaintAceTree) ~= "function" then return 0 end
    return Skin:PaintAceTree(addonName, container)
end

function NS.ApplySkinIgnore(panel, fonts)
    if type(Skin.SetIgnore) ~= "function" then return false, false end
    if panel == nil and fonts == nil then panel, fonts = storedIgnore() end
    local changed, reload = Skin:SetIgnore(addonName, panel, fonts)
    if reload and NS.Print then NS.Print(RELOAD_LINE) end
    return changed, reload
end

--- No argument applies the stored overrides; a nil half keeps that half, false or "" clears it
--- (the skin's own). A copy without SetOverride (a Skin major before minor 6) moves nothing.
function NS.ApplySkinOverride(font, texture)
    if type(Skin.SetOverride) ~= "function" then return false end
    if font == nil and texture == nil then font, texture = NS.SkinOverride() end
    return Skin:SetOverride(addonName, font, texture)
end

--- The applied font outline: Skin:SetOutline, live. No argument applies the stored mode; the
--- library reads an unknown mode as its OUTLINE_DEFAULT, "hud". A copy without SetOutline (before Skin minor 9) moves
--- nothing.
function NS.ApplySkinOutline(mode)
    if type(Skin.SetOutline) ~= "function" then return false end
    if mode == nil then mode = stored(OUTLINE_PATH) end
    return Skin:SetOutline(addonName, mode)
end

--- No argument applies the stored pair AND the stored exceptions, overrides and outline (NS:OnInitialize,
--- the profile events); a nil half keeps that half and leaves the rest alone (each Skin tab row).
function NS.ApplySkinChoice(source, skin)
    local whole = source == nil and skin == nil
    if whole then source, skin = NS.SkinChoice() end
    local changed, reload = Skin:SetChoice(addonName, source, skin)
    if reload and NS.Print then NS.Print(RELOAD_LINE) end
    if whole then
        NS.ApplySkinIgnore()
        NS.ApplySkinOverride()
        NS.ApplySkinOutline()
    end
    return changed, reload
end
