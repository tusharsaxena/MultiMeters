-- tests/test_confirm_combat.lua
--
-- The two settings-page confirmations refuse in combat through the library (options-ui-§2, "A host
-- confirmation is refused in combat too", standard v2.129.0; anti-pattern #132), from the LibKa0s
-- v1.130.0 re-vendor (Options minor 41, O.RefuseInCombat). A StaticPopup sits at DIALOG above the
-- page's combat cover, so a popup opened before a pull can be accepted during it, past every write
-- seam. Both halves are pinned: the press that opens the popup and the popup's OnAccept. Each case
-- checks what was STORED (the window count, the reset call), and the printed line is matched against
-- the library's own STRINGS.COMBAT_LOCKED_NOTICE so the host never prints a sentence of its own.

local T = _G.MULTIMETERS_TEST
local test = T.test
local assertEqual, assertTrue, assertFalse = T.assertEqual, T.assertTrue, T.assertFalse

--- In or out of combat, as the client reports it: InCombatLockdown is what the library's lock
--- reads (Options.lua's lib.__IsCombatLocked), and the mock drives it through the Combat restriction.
local function combat(inst, v)
    inst.mocks.setRestricted(v)
    inst.mocks.setInCombat(v)
end

--- A fresh instance with a second window, made active, and a recorder on StaticPopup_Show.
local function env()
    local inst = T.load()
    local NS = inst.NS
    assertTrue(NS.WindowManager:Create("Second"))
    local list = NS.Database.GetWindows()
    NS.State.SetActiveWindow(list[2].id)
    local shown = {}
    inst.mocks.StaticPopup_Show = function(key) shown[#shown + 1] = key end
    local notice = inst.mocks.LibStub("LibKa0s-Options-1.0").STRINGS.COMBAT_LOCKED_NOTICE
    local function notices()
        local n = 0
        for _, line in ipairs(inst.mocks.__chat) do
            if line:find(notice, 1, true) then n = n + 1 end
        end
        return n
    end
    return inst, NS, shown, notices
end

test("Confirm in combat: Delete window's accept is refused, and the window stays", function()
    -- red under: an OnAccept that deletes without asking O.RefuseInCombat (the popup opened out of
    -- combat and accepted in it), or one that prints its own sentence instead of the library's.
    local inst, NS, _, notices = env()
    combat(inst, true)
    inst.mocks.StaticPopupDialogs.MULTIMETERS_DELETE_WINDOW.OnAccept()
    assertEqual(#NS.Database.GetWindows(), 2, "the window was deleted mid-combat")
    assertEqual(notices(), 1, "the refusal is the library's gray notice, once")
    inst.mocks.StaticPopupDialogs.MULTIMETERS_DELETE_WINDOW.OnAccept()
    assertEqual(notices(), 1, "a second refusal in the same combat prints nothing more")
    assertEqual(#NS.Database.GetWindows(), 2)
end)

test("Confirm in combat: Reset all's accept is refused, and nothing resets", function()
    -- red under: an OnAccept that reaches RestoreAllDefaults during combat.
    local inst, NS, _, notices = env()
    local resets, real = 0, NS.Helpers.RestoreAllDefaults
    NS.Helpers.RestoreAllDefaults = function() resets = resets + 1 end
    combat(inst, true)
    inst.mocks.StaticPopupDialogs.MULTIMETERS_RESET_ALL.OnAccept()
    NS.Helpers.RestoreAllDefaults = real
    assertEqual(resets, 0, "Reset all settings ran mid-combat")
    assertEqual(#NS.Database.GetWindows(), 2, "the extra window was deleted mid-combat")
    assertEqual(notices(), 1, "the refusal is the library's gray notice, once")
end)

--- The first Button under `root` whose text is `label`.
local function button(root, label)
    for _, c in ipairs(root and root.children or {}) do
        if c.type == "Button" and (c.text == label or c.labelText == label) then return c end
        local hit = button(c, label)
        if hit then return hit end
    end
    return nil
end

--- Show page `key` out of combat, the way Blizzard does, and answer its ctx.
local function show(NS, key)
    local ctx = NS.Helpers.__panelFor(key)
    assertTrue(ctx ~= nil, "no " .. key .. " page registered")
    ctx.panel:Hide()
    ctx.panel:Show()
    return ctx
end

test("Confirm in combat: neither press opens its popup in combat", function()
    -- The press half. Both openers are library buttons (InlineButtonPair, and Master controls'
    -- closing pair), whose OnClick asks the same function O.RefuseInCombat publishes, so the press
    -- needs no host guard of its own. red under: either opener moved off a library button with no
    -- refusal, which would open the popup mid-pull.
    local inst, NS, shown = env()
    local L = NS.L
    local resetAll = button(show(NS, "general").scroll, L["Reset all settings"])
    local delete = button(show(NS, "windows").scroll, L["Delete window\226\128\166"])
    assertTrue(resetAll ~= nil, "the General page drew no Reset all settings button")
    assertTrue(delete ~= nil, "the Windows page drew no button named Delete window with the ellipsis options-ui-§21 asks for")
    combat(inst, true)
    resetAll:__fire("OnClick")
    delete:__fire("OnClick")
    assertEqual(#shown, 0, "a confirmation opened in combat: " .. table.concat(shown, ","))
    combat(inst, false)
    resetAll:__fire("OnClick")
    delete:__fire("OnClick")
    assertEqual(table.concat(shown, ","), "MULTIMETERS_RESET_ALL,MULTIMETERS_DELETE_WINDOW",
        "out of combat each press still asks")
end)

test("Confirm in combat: out of combat both accepts still act", function()
    -- red under: a guard that refuses outside combat too.
    local inst, NS = env()
    inst.mocks.StaticPopupDialogs.MULTIMETERS_DELETE_WINDOW.OnAccept()
    assertEqual(#NS.Database.GetWindows(), 1, "Delete window's accept no longer deletes")
    local resets, real = 0, NS.Helpers.RestoreAllDefaults
    NS.Helpers.RestoreAllDefaults = function() resets = resets + 1 end
    inst.mocks.StaticPopupDialogs.MULTIMETERS_RESET_ALL.OnAccept()
    NS.Helpers.RestoreAllDefaults = real
    assertEqual(resets, 1, "Reset all's accept no longer resets")
    assertFalse(inst.mocks.InCombatLockdown())
end)
