-- core/MultiMeters.lua
--
-- The AceAddon bootstrap and the addon's single game-event listener.
--
-- Two jobs, and they are related. AceAddon promotes the private namespace that
-- core/Compat.lua and friends have been hanging fields on into the real addon
-- object, which is what gives NS its RegisterEvent / SendMessage / ScheduleTimer
-- methods. Having those, this file becomes the ONE place that listens to the
-- game: every event the addon cares about is registered here and fanned onto the
-- closed message bus (architecture-§4). No module registers a game event of its
-- own, so "the game said something" turns into "the addon knows" in exactly one
-- reviewable place.
--
-- TOC POSITION: second-to-last in the core block, after every one of the five
-- setup files and before core/Database.lua. It must follow core/CoreSetup.lua
-- in particular, because the NS.Print reclaim below repoints NS.Print at the
-- printer object that file published -- AceAddon's AceConsole embed stamps its
-- own :Print over NS.Print during NewAddon, and reclaiming works only because
-- NS.Print and NS.Util.print are the identical function object.

local addonName, NS = ...

-- AceAddon stamps its mixin methods onto NS in place. NS is the private
-- namespace WoW passes as the second vararg to every file, and the core/ files
-- loaded earlier have already hung Compat / Constants / State / Secrets /
-- Database onto this same table. After this call NS IS the addon object — there
-- is NO _G.MultiMeters rebind, and there never will be: the namespace stays
-- private (architecture-§1).
local addon = LibStub("AceAddon-3.0"):NewAddon(
    NS,
    addonName,
    "AceEvent-3.0",
    "AceTimer-3.0",
    "AceConsole-3.0")

-- NewAddon promotes the table it is handed, so `addon` IS `NS`. The field is
-- published anyway because the test harness and the perf descriptor both want a
-- name for "the AceAddon object" that does not assume the promotion happened in
-- place — a detail of AceAddon that could change under us.
NS.addon = addon

-- ---------------------------------------------------------------------------
-- RECLAIM THE PRINTER
-- ---------------------------------------------------------------------------
--
-- AceConsole-3.0's mixin stamps its OWN `:Print` onto the namespace during the
-- NewAddon call above. Anything that then calls NS.Print gets AceConsole's
-- version: green `|cff33ff99...|r`, a trailing colon, and no cyan [MM] tag — no
-- error, and nothing anywhere to say the addon's printer was replaced
-- (architecture-§2, anti-pattern #36).
--
-- So we take the name back, immediately, on the line after NewAddon. NS.Print
-- and NS.Util.print must be the SAME FUNCTION OBJECT, not two wrappers that
-- happen to render alike: a wrapper would drift the moment one of them grew a
-- feature, and a test asserting `NS.Print == NS.Util.print` is the cheapest way
-- to keep the reclaim from being quietly undone by a future refactor.
--
-- The guard covers a broken install where core/CoreSetup.lua never ran; in that
-- case AceConsole's Print is worse than nothing but better than nil, so it is
-- left alone rather than replaced with a stub of our own.
if NS.Util and NS.Util.print then
    NS.Print = NS.Util.print
end

-- ---------------------------------------------------------------------------
-- Lifecycle
-- ---------------------------------------------------------------------------

function NS:OnInitialize()
    -- Builds the AceDB instance and normalizes the window registry. After this
    -- returns, NS.db is live — a contract every module relies on, and the reason
    -- it is first.
    self:InitDB()

    -- The skin the active profile names (core/SkinSetup.lua), right after the store exists: the
    -- owner registered at file load, before AceDB, and has worn Ka0s Default since. Before any
    -- window or settings page is built, so the first paint is already the profile's skin.
    if NS.ApplySkinChoice then NS.ApplySkinChoice() end

    -- The fade's durations (LibKa0s#98, General > Window): the library reads this profile's
    -- `general.*` keys at every show and hide, so a write or a profile switch takes at once.
    -- Before any window is shown, so the first show already fades at the profile's speed.
    if NS.RegisterFade then NS.RegisterFade() end

    -- THE `disabled` HOLD, re-taken from the stored path the moment there is a
    -- store to read it from (slash-commands-§7). Surviving a /reload is the
    -- entire point of that setting, and this is where it does: before OnEnable,
    -- so an addon the player switched off never registers anything in the first
    -- place rather than registering and being torn down a frame later.
    if NS.SyncEnabledHold then NS.SyncEnabledHold() end

    -- Idempotent after InitDB (which runs the same pass), and called explicitly
    -- so the lifecycle reads as the standard's four steps rather than relying on
    -- a side effect of the one above.
    self:RunMigrations()

    -- The launcher: the ONE LibDataBroker object, registered twice (launcher-§1). AFTER InitDB,
    -- and that ordering is a requirement rather than tidiness -- LibDBIcon stores the button's
    -- position in the table it is registered against, which is NS.db.global.minimap, and
    -- registering before AceDB has built the store would hand it a table that is thrown away.
    -- Idempotent, so a second call from a login handler is a no-op rather than a second button.
    if NS.Launcher and NS.Launcher.Register then NS.Launcher:Register() end

    -- The options surface: schema validation, the parent canvas category, and
    -- the queued page builders. Reached at call time because settings/ loads
    -- after core/.
    if NS.CreateOptionsPanel then NS.CreateOptionsPanel() end

    -- `/mm` and `/multimeters`. The dispatcher, the help renderer and the
    -- schema CLI are LibKa0s-Slash-1.0's, adopted in settings/Slash.lua; this is
    -- the registration seam.
    if NS.Slash and NS.Slash.Register then
        NS.Slash:Register()
    else
        -- The settings layer never loaded. Claim the verbs anyway and say so:
        -- swallowing `/mm` entirely looks like the addon is not installed, which
        -- sends the player looking in the wrong place.
        local function unavailable()
            local out = (NS.Util and NS.Util.print) or _G.print
            out("slash commands are unavailable — the settings layer failed to load")
        end
        self:RegisterChatCommand("mm", unavailable)
        self:RegisterChatCommand("multimeters", unavailable)
    end
end

-- EVERY GAME EVENT THIS ADDON LISTENS TO, as `{ event, handler }` pairs, in
-- registration order. One array rather than a block of RegisterEvent calls
-- because each entry is registered through NS.SafeRegisterEvent
-- (core/CoreSetup.lua, events-frames-taint-§1): an unknown event name RAISES on
-- the client, and a bare block loses every line after the one that raised —
-- here that is the meter events, which come last. Each entry now costs only
-- itself, and a refused name lands in NS.State.rejectedEvents, which
-- `/mm diagnostics` prints.
local EVENTS = {
    -- Lifecycle and context. PLAYER_ENTERING_WORLD covers login, /reload and
    -- every zone-in; ZONE_CHANGED_NEW_AREA covers the sub-zone moves that change
    -- an instance's visibility answer without a loading screen.
    { "PLAYER_ENTERING_WORLD",  "OnEnteringWorld" },
    { "GROUP_ROSTER_UPDATE",    "OnRosterUpdate" },
    { "ZONE_CHANGED_NEW_AREA",  "OnZoneChanged" },

    -- The secret-value transition signal. Registered even on a client without
    -- C_RestrictedActions rather than behind a version check that would have to
    -- be kept in step with the one in core/Secrets.lua. That is safe only
    -- because the registration is pcalled: an unknown name RAISES, it does not
    -- cost nothing, and on such a client the name is refused and recorded.
    { "ADDON_RESTRICTION_STATE_CHANGED", "OnRestrictionChanged" },

    -- The player's own state, for modules/Visibility.lua's rules. Registering
    -- them here rather than in that module is architecture-§4: one place where
    -- "the game said something" becomes "the addon knows". None of these carries
    -- state onto the bus, because the rules read their inputs live.
    --
    -- THESE EDGES ARE LOAD-BEARING, NOT AN OPTIMIZATION, and the first cut of
    -- the player-state rules shipped believing otherwise. There is no fallback
    -- poll: modules/Window_Render.lua's onUpdate refreshes DATA and never re-asks
    -- NS.ShouldShow, so a rule whose edge nothing announces takes effect on the
    -- next zone change, group change or settings write and never on its own. A
    -- missed edge here is a rule that looks broken.
    { "PLAYER_REGEN_DISABLED", "OnCombatChanged" },
    { "PLAYER_REGEN_ENABLED",  "OnCombatChanged" },

    { "PLAYER_MOUNT_DISPLAY_CHANGED", "OnPlayerStateChanged" },
    -- The vehicle pair. These arrived with the rest of the player-state block
    -- rather than with `hideInVehicle` itself, which shipped in 0.1.0 with no
    -- edge at all: the rule only ever took effect if a zone change happened to
    -- follow the player into the turret. They fire for EVERY unit, so the
    -- handler filters to the player.
    { "UNIT_ENTERED_VEHICLE",         "OnPlayerStateChanged" },
    { "UNIT_EXITED_VEHICLE",          "OnPlayerStateChanged" },
    { "UPDATE_SHAPESHIFT_FORM",       "OnPlayerStateChanged" },
    { "PLAYER_CAN_GLIDE_CHANGED",     "OnPlayerStateChanged" },
    { "PET_BATTLE_OPENING_START",     "OnPlayerStateChanged" },
    { "PET_BATTLE_CLOSE",             "OnPlayerStateChanged" },
    { "PLAYER_DEAD",                  "OnPlayerStateChanged" },
    { "PLAYER_ALIVE",                 "OnPlayerStateChanged" },
    { "PLAYER_UNGHOST",               "OnPlayerStateChanged" },

    -- Taking off and landing while staying mounted is its own edge, and the
    -- newest of the set: a client that does not have it raises on
    -- RegisterEvent. Losing it is survivable where losing the whole block is
    -- not: PLAYER_CAN_GLIDE_CHANGED still fires when the mount itself changes,
    -- which is the edge the skyriding rule actually turns on. It used to be the
    -- one PROBED entry; every entry is probed now.
    { "PLAYER_IS_GLIDING_CHANGED",    "OnPlayerStateChanged" },

    -- Feign Death, and nothing else on this event. It is the busiest thing this
    -- addon listens to — every cast by every unit in a raid — and it is
    -- registered because the meter reports a feign as a real death and there is
    -- no other edge that tells us it was one. See modules/Feign.lua.
    { "UNIT_SPELLCAST_SUCCEEDED", "OnSpellSucceeded" },

    -- System chat, for one line of it: the server's answer to a whisper aimed at
    -- a name nobody is playing. The export window (LibKa0s-Export-1.0, through
    -- modules/Export.lua) sends a chat dump one line at a time, so a mistyped whisper target is that error repeated once per line
    -- with no way to stop it — and the client is the last to know the name is
    -- bad, because only the server can say. See OnSystemMessage.
    { "CHAT_MSG_SYSTEM", "OnSystemMessage" },

    -- The meter itself.
    { "DAMAGE_METER_CURRENT_SESSION_UPDATED", "OnMeterUpdated" },
    { "DAMAGE_METER_COMBAT_SESSION_UPDATED",  "OnMeterSession" },
    { "DAMAGE_METER_RESET",                   "OnMeterReset" },
}

-- THE DISPATCH TABLE, `{ [event] = methodName }`, built once from EVENTS above
-- and never edited by hand: EVENTS stays the single source, and this is the
-- shape a lookup wants (MultiMeters#60, Sim host contract H3). OnEnable
-- registers every row with the ONE handler name "OnGameEvent", and
-- NS.DeliverEvent below reads this table to call what the client's per-event
-- registration used to call.
--
-- ONE ROW PER EVENT IS THE CONTRACT, so a second row for an event raises here,
-- at load, rather than silently shadowing the first handler: two methods for one
-- event would mean the table answers only one of them.
local HANDLER_BY_EVENT = {}
for i = 1, #EVENTS do
    local event, method = EVENTS[i][1], EVENTS[i][2]
    if HANDLER_BY_EVENT[event] then
        error("core/MultiMeters.lua: " .. event .. " has two EVENTS rows; one row per event is the dispatch contract", 2)
    end
    HANDLER_BY_EVENT[event] = method
end
NS.HANDLER_BY_EVENT = HANDLER_BY_EVENT

-- THE SIMULATOR HOST'S HOOK on the real event path, `function(event, ...) -> consumed`.
-- nil whenever no simulator session runs, which is always outside one. Only
-- modules/Sim.lua sets it, for the length of a session, so a real event that
-- would contradict the simulated world can be held back. It is consulted by
-- NS:OnGameEvent (the real path) ONLY; NS.DeliverEvent never asks it, because
-- the simulator's own deliveries arrive through that function.
NS.RealEventFilter = nil

function NS:OnEnable()
    -- THE LATCH DECIDES WHETHER REGISTRATIONS EXIST AT ALL (slash-commands-§7).
    -- AceAddon runs this cascade at load whether or not the player has the addon
    -- switched off, so without this the stand-down taken in OnInitialize would be
    -- undone one function call later. It is NOT a gate on a handler: no handler
    -- early-returns anywhere in this addon any more, and there is nothing
    -- registered for one to be called from. core/LifecycleSetup.lua's `standUp`
    -- calls this function again, and the latch is already up by then -- the hold
    -- set is mutated before the callback runs -- so the rebuild reads `false`
    -- here and registers from the settings AS THEY ARE NOW (performance-§6).
    if NS.IsStoodDown and NS.IsStoodDown() then return end

    -- Target stays `self`, so every entry is an AceEvent registration on the
    -- addon object and the stand-down's UnregisterAllEvents takes it down. The
    -- list is REPLACED rather than appended to, so a disable/enable cycle
    -- reports what this enable refused and nothing older.
    local rejected = {}
    if NS.State then NS.State.rejectedEvents = rejected end
    local register = NS.SafeRegisterEvent
    for i = 1, #EVENTS do
        register(self, EVENTS[i][1], "OnGameEvent", rejected)
    end
    -- A STATE line, written while logging is off at login: the console's at-enable
    -- queue holds it until logging is turned on (debug-logging-§8). A stand-up
    -- re-runs this with logging possibly on, and the queue then writes it at once.
    if #rejected > 0 and NS.DebugAtEnable then
        NS.DebugAtEnable("Init", "rejected events: %s", table.concat(rejected, ", "))
    end

    -- Seed the restriction mirror from the live state rather than assuming
    -- "inactive". A /reload taken mid-pull re-enables the addon inside an active
    -- restriction, and ADDON_RESTRICTION_STATE_CHANGED has already fired by then
    -- — there is no second edge to catch.
    if NS.State and NS.Secrets then
        NS.State.SetRestricted(NS.Secrets.IsRestricted())
    end
end

-- ---------------------------------------------------------------------------
-- Event fan-out
-- ---------------------------------------------------------------------------
--
-- Each handler does the minimum translation and republishes. None of them reads
-- a meter value, and none of them decides anything: the window's throttle
-- decides when to rebuild, and modules/Visibility.lua decides whether it should
-- be on screen at all. Keeping the decisions out of here is what lets a reader
-- treat this section as a wiring diagram.

local MSG = NS.Constants.MSG

--- Drop the Insights model cache (modules/Insights.lua, THE MODEL CACHE): a segment may read
--- differently after a meter, restriction or combat edge. A wipe of a small table that is empty in
--- combat, so the hot path below pays one table walk over nothing.
local function invalidateInsights()
    local I = NS.Insights
    if I and I.Invalidate then I.Invalidate() end
end

--- Is `event` one the client refused at the last enable? A linear scan: the
--- list is empty on a healthy client and a handful of names at worst.
local function wasRejected(event)
    local rejected = NS.State and NS.State.rejectedEvents
    if not rejected then return false end
    for i = 1, #rejected do
        if rejected[i] == event then return true end
    end
    return false
end

--- Deliver a game event to its handler, exactly as the client's per-event
--- registration would have: `NS[method](NS, event, ...)`.
---
--- Answers 0 and calls nothing when the dispatch table has no row for `event`,
--- or when the client refused the name at enable (it is in
--- NS.State.rejectedEvents, so the real path could never have reached the
--- handler either). Otherwise answers 1.
---
--- It does NOT consult NS.RealEventFilter. That is the simulator's hook on the
--- real path, and the simulator passes this function as its `deliver`, so its
--- own synthetic events must not be filtered by itself.
---
--- @param event string
--- @return integer delivered  1 when a handler ran, else 0
function NS.DeliverEvent(event, ...)
    local method = HANDLER_BY_EVENT[event]
    if not method or wasRejected(event) then return 0 end
    NS[method](NS, event, ...)
    return 1
end

--- THE ONE HANDLER every game event is registered with. The real path: ask
--- NS.RealEventFilter first -- the simulator host's hook, set only by
--- modules/Sim.lua while a session runs and consulted on this path only -- and
--- drop the event when it answers true; otherwise hand it to NS.DeliverEvent.
---
--- @param event string
function NS:OnGameEvent(event, ...)
    local f = NS.RealEventFilter
    if f and f(event, ...) then return end
    NS.DeliverEvent(event, ...)
end

-- Feign Death. Spelled here as well as in modules/Feign.lua because this handler
-- must not reach into a module to ask a question it can answer with a constant,
-- and because the module may be absent on a degraded load.
local FEIGN_DEATH_SPELL = 5384

-- THE [Event] TRACE (owner, 2026-09-29): one line per event that changes where
-- a window may show or what the meters may read — world entry, a zone or group
-- change, combat, and a restriction starting or stopping. Each names the event,
-- lockdown and the addon's restricted flag (NS.State.restricted, as it stands
-- when the line is written), then the event's own fields. Gated before anything
-- is read or concatenated (debug-logging-§4). The sink stringifies every
-- argument, so booleans go in raw, and the fields come last because only a
-- trailing `...` passes all of its values. Left out: the player-state block
-- (mount, vehicle, form, gliding, pet battle, death; owner ruling), and the
-- spellcast, system-message and DAMAGE_METER_* updates, which fire constantly.
-- A meter RESET is not one of those: it empties every window, so it is named.
local function traceEvent(event, fmt, ...)
    if not (NS.State and NS.State.debug) then return end
    NS.Debug("Event", "%s lockdown=%s restricted=%s" .. (fmt or ""), event,
        (InCombatLockdown and InCombatLockdown()) and true or false,
        NS.State.restricted and true or false, ...)
end

function NS:OnEnteringWorld(event, isLogin, isReload)
    traceEvent(event or "PLAYER_ENTERING_WORLD", " login=%s reload=%s",
        isLogin and true or false, isReload and true or false)
    self:SendMessage(MSG.ENTERING_WORLD, { isLogin = isLogin, isReload = isReload })
    -- The first-run skin picker (core/SkinSetup.lua), once per UI session: a login or a reload,
    -- never a zone-in. Two seconds in, off the login spike, on the AceTimer the stand-down cancels;
    -- it shows only on a profile that has not closed it, and holds through combat.
    if (isLogin or isReload) and self.ScheduleTimer then
        self:ScheduleTimer(function() if NS.MaybeShowSkinPicker then NS.MaybeShowSkinPicker() end end, 2)
    end
end

function NS:OnRosterUpdate(event)
    traceEvent(event or "GROUP_ROSTER_UPDATE")
    -- The roster cache is derived from a group that just changed shape, so it is
    -- dropped BEFORE the message goes out — a subscriber that rebuilds
    -- synchronously must not be handed the stale map.
    if NS.State then NS.State.WipeCache("Roster") end
    self:SendMessage(MSG.ROSTER_CHANGED)
end

function NS:OnZoneChanged(event)
    traceEvent(event or "ZONE_CHANGED_NEW_AREA")
    self:SendMessage(MSG.ZONE_CHANGED)
end

-- The events in the player-state block whose first argument is a UNIT TOKEN.
-- Everything else in that block either carries no argument or carries its own
-- payload, and must not be measured against "player" — see OnPlayerStateChanged.
local UNIT_STATE_EVENTS = {
    UNIT_ENTERED_VEHICLE = true,
    UNIT_EXITED_VEHICLE  = true,
}

-- Whether a deferred re-check is already booked.
local statePending = false

--- The deferred half of a player-state edge. A plain upvalue rather than a
--- closure per event, because the busy case is a burst of edges arriving in one
--- frame and each one allocating a closure it will not use.
local function settlePlayerState()
    statePending = false
    NS:SendMessage(MSG.PLAYER_STATE_CHANGED)
end

--- Forget that a settle pass was booked.
---
--- core/LifecycleSetup.lua's stand-down cancels the addon's AceTimers, and this
--- flag is the one piece of state that CancelAllTimers cannot reach. Left true,
--- it would be true forever: the callback that clears it has been canceled, so
--- the first player-state edge after the addon stands back up would see a
--- booking that will never arrive and never book another. The settle pass would
--- be silently dead for the rest of the session.
function NS.ResetStatePending()
    statePending = false
end

--- PLAYER_REGEN_DISABLED / PLAYER_REGEN_ENABLED — entered or left combat.
---
--- One message for both edges, carrying nothing. Which edge it was is not worth
--- publishing: the only subscriber reads UnitAffectingCombat("player") live, and
--- a payload here would be a second answer that can disagree with the first
--- across a death, where PLAYER_REGEN_ENABLED does not reliably fire.
---
--- THE ONE EDGE THIS HANDLER READS is the start of combat, and only to end test
--- mode (preview-mode): placeholder rows are not what a player wants to be
--- looking at once a pull starts. modules/WindowManager.lua owns the ending and
--- decides whether there is anything to end; it runs BEFORE the fan-out, so each
--- window's own combat re-check already sees the mode off.
---
--- @param event string|nil
function NS:OnCombatChanged(event)
    if event then traceEvent(event) end
    invalidateInsights()
    if event == "PLAYER_REGEN_DISABLED" then
        local M = NS.WindowManager
        if M and M.EndTestModeForCombat then M:EndTestModeForCombat() end
    elseif event == "PLAYER_REGEN_ENABLED" and NS.ResumeSkinPickerSoon then
        -- A first-run skin picker start combat held (core/SkinSetup.lua) shows once, a frame AFTER
        -- this one: the regen frame carries every addon's deferred combat work, and a build no
        -- player asked for never stacks on it (performance-§13). No timer: at once, as before.
        NS.ResumeSkinPickerSoon()
    end
    self:SendMessage(MSG.COMBAT_CHANGED)
end

--- Mounting, shapeshifting, gliding, boarding a vehicle, a pet battle opening or
--- closing, dying and coming back. All one message, because every one of them
--- asks its subscriber the same question — "re-check where this window is
--- allowed to be" — and splitting them would be ten messages with one handler
--- between them.
---
--- THE UNIT CHECK IS A FILTER, NOT A DECISION, which is what keeps this handler
--- inside the section's rule. UNIT_ENTERED_VEHICLE fires for every unit, so in a
--- raid it is one of the busier events this addon could listen to, and nothing
--- about another player's vehicle can change where THIS player's window belongs.
---
--- IT IS KEYED ON THE EVENT NAME, AND THAT IS NOT DEFENSIVENESS. Its first
--- version tested arg1 against "player" for every event in the block, which
--- silently swallowed both skyriding edges: PLAYER_CAN_GLIDE_CHANGED and
--- PLAYER_IS_GLIDING_CHANGED carry a BOOLEAN as arg1, not a unit token, so
--- `arg1 ~= "player"` was true and the handler returned. Ground mounts kept
--- working — PLAYER_MOUNT_DISPLAY_CHANGED carries no argument at all — which is
--- what made the bug look like it belonged to skyriding.
---
--- @param event string
--- @param arg1 string|boolean|nil  a unit token on the vehicle pair, otherwise
---                                 the event's own payload, otherwise nothing
function NS:OnPlayerStateChanged(event, arg1)
    if UNIT_STATE_EVENTS[event] and arg1 ~= "player" then return end

    self:SendMessage(MSG.PLAYER_STATE_CHANGED)

    -- And again once the client has settled. See Constants.PLAYER_STATE_SETTLE
    -- for why an edge is not the last word. One pass answers however many events
    -- arrived together — mounting fires several — so the guard is a plain flag
    -- rather than a timer handle to cancel.
    if statePending then return end
    statePending = true
    self:ScheduleTimer(settlePlayerState, NS.Constants.PLAYER_STATE_SETTLE)
end

--- UNIT_SPELLCAST_SUCCEEDED(unit, castGUID, spellID) — Feign Death only.
---
--- THE ONE HANDLER IN THIS SECTION THAT DECIDES SOMETHING, and it is worth
--- saying why the section's own rule is bent here rather than quietly broken.
--- The decision is "was this cast Feign Death", and there is nowhere else it
--- could be made: no other file may see a game event (architecture-§4), and
--- putting the raw event on the bus would republish every cast in the raid to
--- every subscriber to save one integer comparison.
---
--- So the body stays as small as the question allows — a nil check, one gated
--- comparison, an early return — because it runs on the busiest path here.
---
--- A SECRET SPELL ID IS NOT COMPARED. `spellID == 5384` raises on one, and the
--- honest answer when the comparison is refused is to record nothing: that
--- counts the feign as a death, which is exactly the behavior that shipped
--- before the filter existed and the safe direction to fail in.
---
--- The body is a file-local rather than the method itself so the handler below
--- can bracket it with ONE entry and ONE exit: six early returns each carrying
--- their own `Perf.Note` would be six places for the next edit to miss one.
local function noteFeignCast(unit, spellID)
    if unit == nil or spellID == nil then return end
    if not (NS.Secrets and NS.Secrets.CanCompare(spellID)) then return end
    if spellID ~= FEIGN_DEATH_SPELL then return end

    local F = NS.Feign
    if not (F and F.Note) then return end

    F.Note(NS.Compat.UnitGUID(unit), unit)
end

--- CHAT_MSG_SYSTEM -> modules/Export.lua, and NOTHING onto the bus.
---
--- The second handler in this file that does not republish, and it is here for
--- the same reason OnSpellSucceeded is: the event is chatty, exactly one file
--- cares, and the filter is a string match that belongs with the thing holding
--- the queue it cancels. Export answers a bare `false` when no chat dump is in
--- flight, which is every system message but a handful.
---
--- @param message string|nil
local function offerSystemMessage(message)
    local E = NS.Export
    if not (E and E.NoteSystemMessage) then return end
    E.NoteSystemMessage(message)
end

-- BOTH HANDLERS ARE MEASURED, AND ONLY MEASURED (MultiMeters-R-17). Each event
-- stays registered all session for one narrow use, and UNIT_SPELLCAST_SUCCEEDED
-- is the busiest thing this addon listens to. Whether either registration is
-- worth narrowing is a decision for a capture's numbers, so each carries its own
-- top-level bucket — `spellEvent` and `systemEvent` in core/PerfSetup.lua — with
-- the same call-time NS.Perf lookup and gated shape as the meterEvent brackets
-- below. The bracket covers the whole body, early returns included: the early
-- return is what nearly every cast in a raid takes, and it is the cost in question.

--- CHAT_MSG_SYSTEM(message). The body and its reasons are offerSystemMessage above.
function NS:OnSystemMessage(_, message)
    local Perf = NS.Perf
    local t0 = Perf and Perf.on and debugprofilestop()
    offerSystemMessage(message)
    if t0 then Perf.Note("systemEvent", debugprofilestop() - t0) end
end

--- UNIT_SPELLCAST_SUCCEEDED(unit, castGUID, spellID). The body and its reasons are
--- noteFeignCast above.
function NS:OnSpellSucceeded(_, unit, _castGUID, spellID)
    local Perf = NS.Perf
    local t0 = Perf and Perf.on and debugprofilestop()
    noteFeignCast(unit, spellID)
    if t0 then Perf.Note("spellEvent", debugprofilestop() - t0) end
end

--- ADDON_RESTRICTION_STATE_CHANGED(type, state).
---
--- The `Activating` state is the interesting one: it fires BEFORE enforcement
--- begins, and access is still permitted during this dispatch. It is therefore
--- the last moment a correct value-sort can be taken (design §5), which is why
--- the raw state is forwarded rather than collapsed to a boolean here.
function NS:OnRestrictionChanged(event, restrictionType, state)
    if NS.State and NS.Secrets then
        NS.State.SetRestricted(NS.Secrets.IsRestricted())
    end
    invalidateInsights()
    -- After the flag is refreshed, so `restricted=` is the answer this edge produced.
    traceEvent(event or "ADDON_RESTRICTION_STATE_CHANGED", " type=%s state=%s", restrictionType, state)
    self:SendMessage(MSG.RESTRICTION_CHANGED, { type = restrictionType, state = state })
end

-- The three DAMAGE_METER_* handlers are the addon's one hot path — a busy pull
-- fires the first of them far faster than anything needs to redraw — so each
-- carries the `meterEvent` bracket core/PerfSetup.lua declares. The bracket
-- measures the FAN-OUT, not the redraw: the SendMessage call inside it walks
-- every subscribed window's callback synchronously, which is the cost that scales
-- with window count at raid event rate. What each window then does on its own
-- throttle tick is the separate `refresh` bucket.
--
-- NS.Perf is resolved at CALL time, matching NS.ShouldShow below. core/PerfSetup.lua
-- does load before this file, so a load-time upvalue would in fact resolve -- but
-- it would also freeze the stub in place on a degraded install where the library
-- arrives late or is swapped by a test, and this handler is an event path rather
-- than a per-frame one. The lookup is one table index behind an `and`, which is
-- why it stays affordable here.

function NS:OnMeterUpdated()
    local Perf = NS.Perf
    local t0 = Perf and Perf.on and debugprofilestop()
    invalidateInsights()
    self:SendMessage(MSG.METER_UPDATED)
    if t0 then Perf.Note("meterEvent", debugprofilestop() - t0) end
end

--- DAMAGE_METER_COMBAT_SESSION_UPDATED(type, sessionID) — the only meter event
--- that carries a payload. Both values are plain, never secret: they identify a
--- session rather than describe one.
function NS:OnMeterSession(_, statType, sessionID)
    local Perf = NS.Perf
    local t0 = Perf and Perf.on and debugprofilestop()
    invalidateInsights()
    self:SendMessage(MSG.METER_SESSION, { type = statType, sessionID = sessionID })
    if t0 then Perf.Note("meterEvent", debugprofilestop() - t0) end
end

function NS:OnMeterReset(event)
    traceEvent(event or "DAMAGE_METER_RESET")
    local Perf = NS.Perf
    local t0 = Perf and Perf.on and debugprofilestop()
    -- Ahead of the wipe, which is what closes an open breakdown.
    local DrillDown = NS.DrillDown
    if DrillDown and DrillDown.TraceExitAll then DrillDown.TraceExitAll() end
    if NS.State then NS.State.WipeCache() end
    self:SendMessage(MSG.METER_RESET)
    if t0 then Perf.Note("meterEvent", debugprofilestop() - t0) end
end

-- ---------------------------------------------------------------------------
-- The show decision
-- ---------------------------------------------------------------------------
--
-- ONE ladder, published here, consulted by every window. It exists as a single
-- ordered function rather than as a set of conditions scattered through the
-- render path so that "why is my window not showing" has one answer with one
-- reading order — and so that suspend cannot be overridden from behind.
--
-- NS.Perf is read at CALL time rather than taken as a load-time upvalue. That is
-- the opposite of the rule for hot paths, and it is correct here for two
-- reasons: the seam may be re-published on a degraded or test install after this
-- file has loaded, so a load-time upvalue could freeze a stale stub; and this
-- ladder runs on context transitions (zone-in, roster change, settings change),
-- not per frame, so the lookup is not in a measured path.

--- Is the player fighting?
---
--- UnitAffectingCombat and never InCombatLockdown -- modules/Visibility.lua's rule,
--- restated here rather than reached for because that module is optional and this
--- ladder must answer without it. Lockdown is about whether SECURE writes are
--- legal, and as a proxy for "the player is fighting" it latches early and
--- releases late.
local function fighting()
    return NS.Compat.UnitAffectingCombat("player")
end

--- The addon-wide General visibility answer (options-ui-§15's Master controls tab),
--- as the ladder's own (ok, reason) pair.
---
--- FOUR VALUES, and three of them can refuse. `never` is the master switch said a
--- quieter way and answers `hidden`; the two combat values answer with the side of
--- the pull the player is standing on, in the same words modules/Visibility.lua's
--- per-window pair uses, so `/mm diagnostics` reads the same either way.
---
--- Its own function rather than four branches inside NS.ShouldShow: that ladder
--- sat one point under the complexity ceiling before this rule existed, and a
--- decision that is a whole setting of its own is a thing to name anyway.
---
--- @return boolean ok, string|nil reason
local function masterVisibilityAllows()
    local read = NS.MasterSetting
    local mode = read and read("visibility")

    if mode == "never" then return false, "hidden" end
    if mode == "inCombat" and not fighting() then return false, "out of combat" end
    if mode == "outOfCombat" and fighting() then return false, "in combat" end
    return true
end

--- Whether `window` should be on screen right now.
---
--- @param window table  a window config from the profile
--- @return boolean show, string reason  the reason names the step that decided,
---   which is what `/mm diagnostics` prints and what a test asserts on.
--- @return string|nil rule  with "shown", the context rule that let the window through
function NS.ShouldShow(window)
    -- STEP 0 — THE LATCH, and it now answers for BOTH reasons this addon can be
    -- inert: the player's master switch and a perf capture's suspended arm
    -- (slash-commands-§7, performance-§6). FIRST, because a stood-down addon must
    -- be inert at the SOURCE: nothing — a combat transition, a zone-in, a settings
    -- change — may re-show a window behind the switch's back. Hiding frames
    -- imperatively would not do it, because a hidden frame comes back.
    --
    -- THE MASTER ENABLE IS NO LONGER A SEPARATE RUNG, and its disappearance from
    -- this ladder is the point rather than a tidy-up. Reading the stored key
    -- here was this addon's DRAW GATE (anti-pattern #85): the frames went away and
    -- every one of its twenty-one game-event registrations stayed live. The stored
    -- path is now read in exactly one place — NS.SyncEnabledHold — and what it
    -- drives is the teardown, of which this step is the visible half.
    --
    -- The reason is still told apart, because a player reading `/mm diagnostics`
    -- wants to know WHICH switch is down.
    if NS.IsStoodDown and NS.IsStoodDown() then
        return false, NS.IsDisabled and NS.IsDisabled() and "disabled" or "suspended"
    end

    if type(window) ~= "table" then return false, "no window" end

    -- STEP 1 — test mode. A window in test mode shows regardless of context: the
    -- whole point is to lay a layout out wherever the player happens to be
    -- standing, which is rarely a place the visibility rules would allow.
    --
    -- ONE-WAY. It can force a window ON; it never forces one off — and that
    -- asymmetry is the whole of the fix for `/mm test` appearing to CLOSE the
    -- window. Turning test mode off simply stops forcing, and the ladder below
    -- decides as it always would; what it must not do is make "leave test mode"
    -- and "hide this window" the same keystroke.
    if NS.State and NS.State.testMode then return true, "test" end

    -- STEP 2 — General visibility, the ADDON-WIDE context answer, ahead of the
    -- per-window rules because it is the wider statement of the same thing.
    --
    -- BELOW TEST MODE, which is what keeps test mode usable: a player laying a
    -- window out at a target dummy under "Only in combat" would otherwise be
    -- looking at nothing, and step 1's one-way force is the documented way that is
    -- avoided for every other rule too. `never` is still not something an explicit
    -- `/mm toggle` may overrule -- see modules/Window_Placement.lua's UNFORCEABLE, which
    -- names its reason.
    local allowed, why = masterVisibilityAllows()
    if not allowed then return false, why end

    -- STEP 3 — context. modules/Visibility.lua owns the instance / solo /
    -- vehicle rules; it is consulted rather than reimplemented, and its absence
    -- (a partial install) fails OPEN so a broken module cannot make the addon
    -- look uninstalled.
    local Visibility = NS.GetModule and NS:GetModule("Visibility", true)
    local rule
    if Visibility and Visibility.Allows then
        local ok, reason = Visibility:Allows(window)
        if not ok then return false, reason or "context" end
        rule = reason
    end

    -- The third answer names the context that let it through, for the [Window] shown line.
    return true, "shown", rule
end
