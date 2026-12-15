-- settings/General.lua
--
-- The General page: the settings that are genuinely addon-wide rather than
-- per-window.
--
-- TWO TABS. **Master controls** is options-ui-§15's canonical set, first on this
-- page in every Ka0s addon and COMPOSED rather than written out
-- (settings/Schema.lua's MASTER_ROWS): enable, general visibility, master scale,
-- master alpha, lock frame, debug console, test mode -- then this addon's own
-- three, the minimap button and the two addon-wide data settings, and then the
-- two resets as a button pair. **Statistic colors** is the generated palette.
--
-- THE `General` TAB IS GONE and three of its four rows are that tail; the fourth,
-- Test mode, is a canonical row now (standard v2.47.0) and is composed. It was
-- four rows with nothing in common but "addon-wide", behind a click next to the
-- tab everybody opens -- the same argument that retired Data and Maintenance, one
-- tab later. §15 forbids reordering, renaming or splitting the canonical set, not
-- appending after it; the seven stay first and contiguous, which is what
-- tests/test_schema.lua pins. The page KEEPS its name: a page called General
-- holding the addon-wide settings is right, and it was only the tab inside it
-- that named nothing.
--
-- The page is thin on purpose. A window is an instance (design §6), so everything
-- a player thinks of as "a setting" belongs to one: width, columns, colors,
-- visibility. What is left over is the handful of things that cannot sensibly
-- differ between windows -- and the four `master.*` rows: visibility, the
-- addon-wide half of the scale and opacity the Frame page owns per window, and
-- Lock frame, a view over every window's own lock rather than a second one.
--
-- Two controls here — Test mode and the Debug console — are SESSION state that is
-- never written to SavedVariables. They are nonetheless SCHEMA ROWS, marked
-- `sessionOnly` and composed by LibKa0s' MasterControls (settings/Schema_Compose.lua
-- binds both), and this file renders NOTHING of its own for them.
--
-- THAT IS A CORRECTION, and it is worth stating because the wrong shape looked
-- reasonable. This page used to draw both bespoke, through
-- Helpers.SessionCheckbox, on the theory that session state is not a setting. The
-- schema then grew rows for the same two toggles so `/mm list` and `/mm set`
-- could reach them — which is right, and is what `sessionOnly` exists for — and
-- nobody removed the bespoke pair. The page rendered the schema AND its own
-- widgets, so the player saw "Preview mode" twice, "Debug console" twice, and two
-- separate "Debug" section headings.
--
-- The rule that prevents the repeat: if a control has a schema row, this file
-- does not draw it. A page renders the schema and its own NON-setting furniture
-- (the reset-everything button below), and nothing else.

local _, NS = ...

local L = NS.L

local PAGE = "general"


local H = NS.Helpers or {}

-- ---------------------------------------------------------------------------
-- Reset everything
-- ---------------------------------------------------------------------------
--
-- Irreversible and wide: this is a PROFILE RESET, so it is the equivalent of
-- starting a brand-new profile. Every setting on every page goes back to the
-- shipped value, and the extra windows are DELETED rather than restyled — you
-- come back with one fresh window. Other profiles are untouched.
--
-- The popup says the destructive part out loud, because it is the part that
-- surprises: "reset settings" does not sound like "delete my three windows", and
-- an OnAccept that does something the text did not warn about is how a player
-- loses a layout they spent an evening on.
--
-- The body is Helpers.RestoreAllDefaults, and the button and `/mm resetall` both
-- open THIS popup through NS.ShowResetAll below, so they are ONE implementation:
-- the two cannot word the warning differently or drift into resetting different
-- things, and the Profiles veto (settings/OptionsSetup.lua's skipRestoreAll)
-- applies to both rather than to whichever path someone remembered.
--
-- REFUSED IN COMBAT AT THE ACCEPT (options-ui-§2, LibKa0s v1.130.0's O.RefuseInCombat). The
-- popup sits at DIALOG above the page's combat cover, so one opened before a pull can be
-- accepted during it, where no write seam sees it. The press is already refused: Master
-- controls' Reset all settings is a library button, whose click asks the same function. The
-- accept refuses for `/mm resetall` too, because a popup left open into a pull is the same
-- hazard whoever opened it; the verb itself still opens it, which is its own combat rule.
-- `H.RefuseInCombat and` keeps an older Options copy that wins LibStub from raising here.
StaticPopupDialogs["MULTIMETERS_RESET_ALL"] = {
    text         = L["Reset this profile to the addon defaults? Every setting goes back to its shipped value and your extra windows are DELETED \226\128\148 you come back with one fresh window, exactly as if you had made a new profile. Your other profiles are not affected."],
    button1      = L["Yes"],
    button2      = L["No"],
    timeout      = 0,
    whileDead    = true,
    hideOnEscape = true,
    OnAccept     = function()
        if H.RefuseInCombat and H.RefuseInCombat("reset", "all settings") then return end
        if H.RestoreAllDefaults then H.RestoreAllDefaults() end
    end,
}

--- Ask before resetting everything. THE one opener of the popup above: the
--- General page's button (settings/Schema_Compose.lua's onResetAll) and
--- `/mm resetall` (settings/Slash.lua) both call it, and nothing resets until
--- the player accepts. Left where Blizzard stacks it, unlike the meter-data
--- dialog below: it is opened from the settings panel or the chat box, not from
--- a window's header.
---
--- Answers the dialog frame, or nil when StaticPopup_Show is absent or every
--- popup slot is in use.
function NS.ShowResetAll()
    local show = _G.StaticPopup_Show
    if not show then return nil end
    return show("MULTIMETERS_RESET_ALL")
end

-- ---------------------------------------------------------------------------
-- Reset meter data
-- ---------------------------------------------------------------------------
--
-- NO BUTTON ON THIS PAGE, and the dialog is here anyway. The Data page carried
-- both and no longer exists; the button went with the page, because a reset that
-- wipes the sessions Blizzard's own meter is reading does not belong one click
-- from the addon's front door beside two resets that only touch this addon.
--
-- The DIALOG stays because it is still opened -- by the header's own reset
-- control (modules/HeaderControls.lua), which is the deliberate way to reach it:
-- you press it on the window whose numbers you are looking at, having seen them.
--
-- The rest of the Data page's story: its four sort and session rows are written
-- by the window's own controls and were deleted, and the two that were left --
-- Merge pets and Refresh interval -- are addon-wide now and render on this page,
-- under their own **Behavior** tab rather than on Master controls, whose set
-- options-ui-§15 fixes.
--
-- The dialog is declared at FILE LOAD rather than inside the builder, because
-- the header's own reset control opens it (modules/HeaderControls.lua) on an
-- install that has never opened the settings panel.

-- Clearing the sessions is irreversible and reaches OUTSIDE this addon —
-- C_DamageMeter.ResetAllCombatSessions wipes the data Blizzard's own meter is
-- showing too, not just ours. A player who meant "clear my window" and got
-- "clear the game's history" has no way back, so it confirms first.
StaticPopupDialogs["MULTIMETERS_RESET_METER_DATA"] = {
    text         = L["Clear every recorded combat session?"],
    button1      = L["Yes"],
    button2      = L["No"],
    timeout      = 0,
    whileDead    = true,
    hideOnEscape = true,
    OnAccept     = function()
        -- Through the PROVIDER, never straight at core/Compat.lua's shim.
        -- modules/Provider.lua is the only permitted caller of the meter shims
        -- (that is where the suspend-while-restricted state and the memo
        -- invalidation live), and it publishes Reset() for exactly this button.
        -- Resolved at call time: settings/ loads after modules/, so the lookup
        -- would work at load too, but a popup handler fires long after either.
        local Provider = NS.Provider
        if Provider and Provider.Reset then Provider.Reset() end
    end,
}

--- Open the reset confirmation, CENTERED ON THE SCREEN.
---
--- WHY IT IS NOT LEFT WHERE BLIZZARD PUTS IT. A StaticPopup is anchored into the
--- popup STACK -- centered horizontally, pinned near the top of the screen -- so
--- the one dialog in this addon that asks before it destroys data appeared
--- nowhere near where the player was looking when they clicked, which for a
--- header control is the middle of the screen at most. Re-anchoring is the
--- narrowest fix: the dialog is still Blizzard's, still `hideOnEscape`, still in
--- the stack it registered into.
---
--- The frame is repositioned and nothing else: a StaticPopup is not a protected
--- frame, so moving one taints no secure code path.
---
--- ONCE, AS IT IS SHOWN. Blizzard re-stacks every dialog when another popup opens
--- or closes, so a second popup arriving on top of this one can pull it back up
--- to the stack. That is accepted rather than fixed: following the stack means
--- hooking `StaticPopup_SetUpPosition` for a case -- two dialogs up at once --
--- that this addon can produce only by accident.
---
--- Answers the dialog frame, or nil when every popup slot is already in use --
--- which is a legitimate outcome of StaticPopup_Show and not an error here.
function NS.ShowResetMeterData()
    local show = _G.StaticPopup_Show
    if not show then return nil end

    local dialog = show("MULTIMETERS_RESET_METER_DATA")
    if dialog and dialog.SetPoint and _G.UIParent then
        dialog:ClearAllPoints()
        dialog:SetPoint("CENTER", _G.UIParent, "CENTER", 0, 0)
    end
    return dialog
end

-- ---------------------------------------------------------------------------
-- Builder
-- ---------------------------------------------------------------------------

local function Build(mainCategory)
    if not (Settings and Settings.RegisterCanvasLayoutSubcategory) then return nil end
    if not (H and H.CreatePanel) then return nil end

    -- The Defaults tooltip ENDS with the library's O.KEYBINDS_UNCHANGED (options-ui-§20): a page
    -- with a Keybindings tab beside its Defaults button says, before the click, that keys are not
    -- a setting it restores.
    --
    -- IT NAMES WHAT THE PRESS DOES BEYOND THIS PAGE (the 2026-12-09 settings rework, C-2;
    -- options-ui-§13, options-ui-§14). Lock frame's default is unticked and its `set` writes
    -- every window's own Lock window (Windows > Frame), so the press unlocks every window; Test
    -- mode and Sim mode are Master-controls rows and end with it; the minimap row is the
    -- applyDefault veto's (settings/OptionsSetup.lua). tests/test_options_tabs.lua measures
    -- each of those effects against these words. The Windows page's tooltip names the unlock too.
    local ctx = H.CreatePanel("MultiMetersGeneralPanel", L["General"], {
        pageKey         = PAGE,
        defaultsButton  = true,
        defaultsTooltip = L["Restore Master controls, Behavior, Statistic colors, Window and Skin to their shipped values. This unlocks every window and ends Test mode and Sim mode. Minimap button is kept."] .. " "
            .. (H.KEYBINDS_UNCHANGED or ""),
    })
    ctx.panel.defaultsOnClick = function() H.RestoreDefaults(PAGE, ctx) end

    -- THE MASTER CONTROLS TAB'S CLOSING BUTTON PAIR (options-ui-§15), drawn by the
    -- hook the composer HANDS BACK rather than by an InlineButtonPair written out
    -- here: the pair's text, its order and its blast radius are the library's, so
    -- nine addons cannot end up with nine wordings of "reset everything".
    --
    -- Reset position is PER-WINDOW in this addon -- it moves the window the Windows
    -- page has selected, and only that one -- and it is reached from the General
    -- page, which draws no banner and so names no window. Its tooltip says so
    -- through the composer's `resetPositionTooltip` (settings/Schema_Compose.lua),
    -- the one canonical text a host may replace (options-ui-§15).
    local function afterMaster(c)
        local tail = NS.MasterControlsAfterGroup
        if tail then tail(c) end
    end

    -- WHERE THESE COLORS ARE ACTUALLY WORN, said on the tab rather than left to
    -- eight tooltips. A grid of swatches with no sentence over it reads as "the
    -- color of this statistic", full stop -- and a player who sets Damage to
    -- green, looks at a class-colored grid and sees nothing change has been
    -- misled by the page, not by the setting.
    --
    -- BELOW the swatches, because afterGroup is the hook the library offers and
    -- there is no before-group counterpart. That is the right shape for a caveat
    -- anyway: the grid is what the tab is for, and this is the footnote on it.
    --
    -- The tooltip clause is not padding. The all-statistics list is the one
    -- surface that wears the palette UNCONDITIONALLY -- it is the only place all
    -- eight are on screen together, so the color is doing the work of telling
    -- them apart rather than answering a mode -- and a note that said "only when
    -- Per-statistic is set" without it would be wrong.
    local function afterStatColors(c)
        -- No spacer of this page's own above it: the last swatch row already ends in the flow
        -- engine's row gap (ROW_VSPACER), so the note sits one row gap under the grid, as a
        -- schema row's line would (LibKa0s#127; a host 10 here doubled it to 18).
        H.TextRow(c, L["These colors are worn wherever an element's color mode is set to Per-statistic \226\128\148 a cell's bar and its background (Windows > Bars > Bar), the numbers on it (Windows > Bars > Text), and the column header strip (Windows > Columns > Column header). The name tooltip's all-statistics list always uses them, whatever those modes say."])
        if H.Relayout then H.Relayout(c) end
    end

    H.SetRenderer(ctx, function(c)
        H.ClearScroll(c)
        -- The WHOLE page. Test mode and the debug console are schema rows on this
        -- page (settings/Schema.lua, `sessionOnly`), so rendering the schema
        -- renders them — drawing either one here as well is what produced the
        -- duplicate checkboxes and the duplicate "Debug" heading.
        --
        -- THE KEYBINDINGS TAB (options-ui-§20) is the strip's LAST: a host tab the library draws
        -- from NS.BINDINGS (core/LauncherSetup.lua), with no `before`, so it lands after every
        -- schema tab. It edits the client's key store, never the profile, which is why Defaults and
        -- Reset all settings leave it alone.
        --
        -- THE SKIN TAB (skinning-§3) is the library's own entry, O.AppearanceTab: the skin source,
        -- the nine skins, the Scope, the font and texture overrides and "Copy to every Ka0s
        -- addon...", drawn from LibKa0s-Skin-1.0 for the owner core/SkinSetup.lua registered. Its
        -- key is NS.SKIN_TAB, the group of the seven skipRender skin rows (settings/Schema_Skin.lua),
        -- so it takes that group's place in the strip: after Statistic colors and before
        -- Keybindings. `get` and `set` are the seam's read and write, so a pick lands through
        -- NS.SetByPath like every other setting; the tab calls Skin:SetChoice first, so the live
        -- repaint is the library's and the rows' onChange finds nothing left to apply.
        H.RenderTabbedSchema(c, PAGE, {
            [L["Master controls"]]   = afterMaster,
            [L["Statistic colors"]]  = afterStatColors,
        }, nil, {
            tabs = {
                H.AppearanceTab({
                    key = NS.SKIN_TAB, owner = NS.Skin and NS.Skin.owner,
                    get = NS.SkinChoice, set = NS.WriteSkinChoice,
                }),
                H.KeybindingsTab({ bindings = NS.BINDINGS }),
            },
        })
    end)

    return Settings.RegisterCanvasLayoutSubcategory(mainCategory, ctx.panel, L["General"])
end

if NS.RegisterOptionsPage then
    NS.RegisterOptionsPage(PAGE, L["General"], Build)
end
