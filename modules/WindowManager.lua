-- modules/WindowManager.lua
--
-- The window REGISTRY: create, delete, rename, duplicate, copy-settings-from,
-- and the one instance of modules/Window.lua that stands behind each stored
-- config. core/Database.lua owns the shape of a window config and the array it
-- lives in; this file owns the live objects and every runtime mutation of the
-- list. The one other writer is the load pass, core/Database.lua's SeedWindows.
--
-- WHY A REGISTRY AT ALL. A window is an instance, not a singleton (design §6):
-- there are no global display settings, so "the meter" is however many
-- independently configured grids the player has made. Something has to hold
-- them, keep the settings panel's picker and the slash CLI agreeing about which
-- is which, and make sure a copy is a DEEP copy — two windows sharing one
-- sub-table is the classic profile-aliasing bug, where editing window 2's bar
-- color silently edits window 1's.
--
-- THE SOLE SENDER of Ka0s_MultiMeters_WindowsChanged (architecture-§4). That
-- message means the registry changed SHAPE — a window created, deleted, renamed
-- or duplicated — and is deliberately distinct from CONFIG_CHANGED, which is a
-- setting moving inside a window that already exists. The settings panel
-- rebuilds its picker off the first and merely refreshes off the second.
--
-- ---------------------------------------------------------------------------
-- IDENTIFYING A WINDOW
-- ---------------------------------------------------------------------------
--
-- Two callers address windows two ways and both are right. The settings panel
-- holds an ID (stable, never reused, and what the window-relative schema paths
-- resolve against). `/mm window delete Raid` holds a NAME, because that is what
-- a player can type. So every public entry point below takes EITHER, through
-- Resolve() — a number is an id, a string is a name — rather than making the
-- CLI look an id up first and pass one it never wanted to know about.

local _, NS = ...

local Const = NS.Constants
local MSG   = Const.MSG
local L     = NS.L

-- An AceAddon module rather than a plain table: core/PerfSetup.lua's suspend and
-- resume hooks reach it through NS:GetModule, and the standard's module idiom is
-- what a reader of a sibling addon expects.
--
-- PUBLISHED EXPLICITLY on the line after. NewModule writes the module into
-- AceAddon's own registry and NOWHERE else — it does not hang it on NS — so the
-- flat name every caller outside this file uses (settings/Slash.lua,
-- settings/Frame.lua, settings/Windows.lua, settings/Schema.lua and
-- settings/OptionsSetup.lua all read NS.WindowManager) has to be assigned here.
-- Without it every one of those call sites finds nil and silently does nothing,
-- which is the entire window-management surface going quiet with no error to say
-- so. modules/Provider.lua, modules/Roster.lua and modules/Aggregator.lua all
-- publish themselves the same way.
local M = NS:NewModule("WindowManager", "AceEvent-3.0")
NS.WindowManager = M

-- The live instances, keyed by window id. NOT an array: the ORDER is
-- db.profile.windows' order, which is the user's, and duplicating it here would
-- give the addon two answers to "which window is third".
local instances = {}

-- THE LOGIN BUILD IS STEPPED (PL-R-MultiMeters, perf audit rank 3; performance-§13, never stacked on
-- the login frame). OnEnable builds the first window in the registry; every other window waits here,
-- `pending[id] = true`, and a LibKa0s-Stepper-1.0 stepper builds one a frame after. A window build is
-- one unit (a frame tree of about 130 frames, 4-6 ms offline), so a step is one window and is not
-- split further. Anything that asks for a pending window (Get, All, the list report) builds it at
-- once, so no caller ever sees a configured window missing. A synchronous Init (a profile swap, the
-- stand-up) builds every pending window, a delete drops it, and the stand-down cancels the stepper.
-- Combat does not pause it: a /reload mid-pull still puts every window up.
local pending = {}
local Stepper = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
local loginStepper

--- The live instance for `cfg`, building it now when it is still waiting for its login step.
local function ensure(cfg)
    local inst = instances[cfg.id]
    if inst or not pending[cfg.id] then return inst end
    pending[cfg.id] = nil
    local t = NS.OpenTimer and NS.OpenTimer("Window build", "open")
    inst = NS.Window.New(cfg)
    instances[cfg.id] = inst
    if t then t:Done() end
    return inst
end

-- The config groups a copy can be filtered to. This list is the settings panel's
-- "Settings to copy" dropdown and the deep-copy filter at once, so a group added
-- to defaults/Profile.lua's template and not to this list simply never copies —
-- which is why it is written beside the template's own group order.
local COPY_GROUPS = {
    "frame", "header", "rows", "bars", "text",
    "icons", "tooltip", "visibility", "columns", "data",
}

local COPY_GROUP_SET = {}
for _, key in ipairs(COPY_GROUPS) do COPY_GROUP_SET[key] = true end

M.COPY_GROUPS = COPY_GROUPS

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

--- Recursive deep copy. File-local and deliberately not shared with
--- core/Database.lua's: this one is the reason copy-settings-from is safe, and a
--- reader auditing that claim should find it in the same file as the claim.
local function deepcopy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = deepcopy(x) end
    return out
end

local function windows()
    return NS.Database and NS.Database.GetWindows() or {}
end

--- The ONE WINDOWS_CHANGED emitter.
--- @param id number|nil     the window the action was about
--- @param action string     "created" | "deleted" | "renamed" | "copied" | "reset"
local function announce(id, action)
    if NS.State and NS.State.debug and NS.Debug then
        NS.Debug("Windows", "%s id=%s (%d total)", action, tostring(id), #windows())
    end
    if NS.SendMessage then
        NS:SendMessage(MSG.WINDOWS_CHANGED, { windowId = id, action = action })
    end
end

-- ---------------------------------------------------------------------------
-- Lookup
-- ---------------------------------------------------------------------------

--- Find a window config by id or by name.
---
--- Names are compared case-INSENSITIVELY but stored exactly as typed: a window
--- name is user data, and folding it on the way in would rename something the
--- player did not rename. Folding it on the way out is just being forgiving
--- about what they type into chat.
---
--- @param key number|string|nil
--- @return table|nil config, number|nil index
function M.Resolve(key)
    if key == nil then return nil, nil end

    if type(key) == "number" then
        return NS.Database.FindWindow(key)
    end

    local wanted = tostring(key):lower()
    for i, w in ipairs(windows()) do
        if tostring(w.name or ""):lower() == wanted then return w, i end
    end

    -- A number typed into chat arrives as a string. Trying the id second rather
    -- than first means a window literally named "2" still wins its own name.
    local asId = tonumber(key)
    if asId then return NS.Database.FindWindow(asId) end
    return nil, nil
end

--- The live instance for a window, by id or name.
--- @return table|nil
function M.Get(key)
    local cfg = M.Resolve(key)
    return cfg and ensure(cfg) or nil
end

--- Every live instance, in the registry's order (which is the user's).
--- @return table  array of window instances
function M.All()
    local out = {}
    for _, cfg in ipairs(windows()) do
        local inst = ensure(cfg)
        if inst then out[#out + 1] = inst end
    end
    return out
end

--- The shipped name for a brand-new window: "Multi Meters #4".
---
--- The number is a ONE-UP COUNT of the windows that exist, not the window id.
--- Ids are minted monotonically and never reused, so naming off one would have
--- a player who makes and deletes a window five times land on "#6" for their
--- second window. Counting instead means the number always matches what the
--- picker shows — and the loop only ever moves it when the player has already
--- renamed something onto that exact name.
local function defaultName()
    local n = #windows() + 1
    while M.Resolve(NS.Database.WindowName(n)) do n = n + 1 end
    return NS.Database.WindowName(n)
end

--- The error for a window key that resolved to nothing. A nil key is the
--- settings panel with nothing picked, and a blank one is `/mm window delete`
--- with no name typed (doWindow's tail is "", not nil): both answer "nothing
--- is selected". Any other key is a name or index the caller typed, and the
--- answer names it back rather than blaming the panel.
--- @param key any
--- @return string
local function unknownWindow(key)
    if key == nil or tostring(key):match("^%s*$") then
        return L["No window is selected."]
    end
    return L["No window named '%s'."]:format(tostring(key))
end

--- A name no existing window is using, derived from `base`.
--- An empty base is not an error: it is the caller asking for the default,
--- which is what settings/Windows.lua's "New window" button and `/mm window
--- new` with no name both do.
---
--- `selfId` is the window being renamed, if any. Resolve folds case, so
--- without it renaming "Raid" to "raid" would find ITSELF and store "raid 2";
--- a hit on the window that owns the name is not a collision.
--- @param base string|nil
--- @param selfId number|nil
local function uniqueName(base, selfId)
    base = tostring(base or ""):match("^%s*(.-)%s*$")
    if base == "" then return defaultName() end
    local function taken(name)
        local cfg = M.Resolve(name)
        return cfg ~= nil and (selfId == nil or cfg.id ~= selfId)
    end
    if not taken(base) then return base end
    local n = 2
    while taken(base .. " " .. n) do n = n + 1 end
    return base .. " " .. n
end

-- ---------------------------------------------------------------------------
-- Lifecycle
-- ---------------------------------------------------------------------------

--- One login step: build the next pending window in the registry's order. Answers true when none
--- is left (a pending id with no config left is dropped).
local function buildStep()
    for _, cfg in ipairs(windows()) do
        if pending[cfg.id] then
            ensure(cfg)
            return next(pending) == nil
        end
    end
    for id in pairs(pending) do pending[id] = nil end
    return true
end

--- How many windows still wait for their login step (tests/perf_budgets.lua reads it).
function M.PendingCount()
    local n = 0
    for _ in pairs(pending) do n = n + 1 end
    return n
end

--- Arm the login stepper over whatever is pending; with no Stepper library, build it all now.
local function stepPending()
    if next(pending) == nil then return end
    if Stepper and Stepper.New then
        loginStepper = loginStepper or Stepper:New{
            name = "login windows", step = buildStep, combat = "run",
            debug = function(tag, message) if NS.Debug then NS.Debug(tag, "%s", message) end end,
        }
        if loginStepper:Start() then return end
    end
    for _, cfg in ipairs(windows()) do ensure(cfg) end
end

--- Build one instance per stored config, and drop any instance whose config is
--- gone. Idempotent, and the single path taken on login, on a profile swap and
--- after any registry change — so there is one answer to "which windows exist
--- right now" rather than one per entry point.
---
--- `stepped` (login only, from OnEnable): build the first window now and the
--- rest one a frame after (THE LOGIN BUILD IS STEPPED, above). Without it every
--- window, pending ones included, is built now.
--- @param stepped boolean|nil
function M:Init(stepped)
    local seen = {}

    for i, cfg in ipairs(windows()) do
        seen[cfg.id] = true
        local inst = instances[cfg.id]
        if inst then
            -- A profile swap hands us a DIFFERENT table with the same id. The
            -- instance is re-pointed rather than rebuilt: tearing down a frame
            -- to build an identical one is churn the player sees as a flicker.
            inst:SetConfig(cfg)
        elseif stepped and i > 1 then
            pending[cfg.id] = true
        else
            pending[cfg.id] = true
            ensure(cfg)
        end
    end

    for id, inst in pairs(instances) do
        if not seen[id] then
            inst:Destroy()
            instances[id] = nil
        end
    end
    for id in pairs(pending) do
        if not seen[id] then pending[id] = nil end
    end
    if stepped then stepPending() end
end

function M:OnEnable()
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
    -- The registry is built from the profile, so it cannot be built before
    -- core/Database.lua has one. OnEnable runs after OnInitialize's InitDB.
    -- Stepped: the first window now, the rest one a frame after (THE LOGIN BUILD).
    self:Init(true)

    -- A profile swap replaces every config table in the registry, so the whole
    -- set is rebuilt. CONFIG_CHANGED is NOT handled here: each window subscribes
    -- to it on its own bus target and re-applies itself, which is what keeps a
    -- twenty-window profile from re-applying nineteen windows for one edit.
    self:RegisterMessage(MSG.PROFILE_CHANGED, function()
        self:Init()
        self:RefreshAll()
    end)
end

-- ---------------------------------------------------------------------------
-- Registry mutation
-- ---------------------------------------------------------------------------

--- Create a window with the shipped defaults.
--- @param name string|nil
--- @return boolean ok, string|nil err
function M:Create(name)
    local id = NS.Database.NextWindowId()
    local cfg = NS.DefaultWindow(id, uniqueName(name))
    NS.Database.EnsureWindowShape(cfg)

    local list = windows()
    list[#list + 1] = cfg
    local t = NS.OpenTimer and NS.OpenTimer("Window build", "open")
    instances[id] = NS.Window.New(cfg)
    if t then t:Done() end

    announce(id, "created")
    if NS.Print then NS.Print(L["Window '%s' created."]:format(cfg.name)) end
    return true
end

--- Delete a window.
---
--- THE LAST WINDOW IS NOT DELETABLE. An addon whose entire user interface is its
--- windows has nothing left to be — no way back short of the settings panel the
--- player just lost their handle on — so the refusal is explicit and named.
--- The safety net behind it is core/Database.lua's SeedWindows, which re-seeds a
--- default whenever the registry is found empty for any other reason.
---
--- @param key number|string
--- @return boolean ok, string|nil err
function M:Delete(key)
    local cfg, index = M.Resolve(key)
    if not cfg then return false, unknownWindow(key) end

    local list = windows()
    if #list <= 1 then return false, L["The last window cannot be deleted."] end

    local name = cfg.name
    local id = cfg.id
    table.remove(list, index)

    local inst = instances[id]
    if inst then inst:Destroy() end
    instances[id] = nil
    pending[id] = nil

    -- The settings panel's window-relative schema paths resolve against the
    -- active window; leaving it pointed at a deleted id would make every row on
    -- every page read nil.
    if NS.State and NS.State.activeWindowId == id then
        NS.State.SetActiveWindow(list[1] and list[1].id or nil)
    end

    announce(id, "deleted")
    if NS.Print then NS.Print(L["Window '%s' deleted."]:format(tostring(name))) end
    return true
end

--- Rename a window. The new name is stored exactly as typed.
---
--- THE CHECK IS THE REGISTRY'S AND THE WRITE IS THE SEAM'S. `window.name` is a
--- lookup key AND a row (the Windows page's name box), and architecture-§5 settles
--- which wins: the row. So this keeps the one thing the row cannot do -- making
--- the name unique -- and hands the write to NS.SetByPath, addressed to this
--- window by id, where it is validated, logged and announced like any other.
--- @return boolean ok, string|nil err
function M:Rename(key, newName)
    local cfg = M.Resolve(key)
    if not cfg then return false, unknownWindow(key) end
    newName = tostring(newName or ""):match("^%s*(.-)%s*$")
    if newName == "" then return false, L["A window name cannot be empty."] end

    local ok, err = NS.SetByPath("window.name", uniqueName(newName, cfg.id), cfg.id)
    if not ok then return false, err end
    local inst = instances[cfg.id]
    if inst then inst:ApplyConfig() end

    announce(cfg.id, "renamed")
    return true
end

--- Copy a window whole, into a new one.
--- @return boolean ok, string|nil err
function M:Duplicate(key)
    local src = M.Resolve(key)
    if not src then return false, unknownWindow(key) end

    local id = NS.Database.NextWindowId()
    local cfg = deepcopy(src)
    cfg.id = id
    cfg.name = uniqueName(src.name)
    -- A duplicate that lands exactly on top of its original looks like nothing
    -- happened. Offsetting it is the cheapest way to show the player there are
    -- now two.
    if cfg.frame and cfg.frame.position then
        cfg.frame.position.x = (cfg.frame.position.x or 0) + 24
        cfg.frame.position.y = (cfg.frame.position.y or 0) - 24
    end
    NS.Database.EnsureWindowShape(cfg)

    local list = windows()
    list[#list + 1] = cfg
    instances[id] = NS.Window.New(cfg)

    announce(id, "created")
    return true
end

--- The set of config groups a copy is filtered to, or nil for "everything".
---
--- Accept both shapes a caller might hold: an array of keys (the CLI, a test) or
--- a set (the panel's multi-select). Neither is converted at the call site,
--- because a caller that has to know which one this wants is a caller that will
--- one day get it wrong. Anything that is neither a string nor a table is the
--- unfiltered case, and answers nil rather than an empty set — "no filter" and
--- "a filter that selects nothing" are opposite instructions.
---
--- @param groups string|table|nil
--- @return table|nil
local function requestedGroups(groups)
    if type(groups) == "string" then
        -- The settings panel's group dropdown hands over ONE key, because that
        -- is what its control holds. Accepting the bare string rather than
        -- making the panel wrap it keeps the wrapping — and the chance of
        -- wrapping it wrong — out of the caller.
        return COPY_GROUP_SET[groups] and { [groups] = true } or {}
    end
    if type(groups) ~= "table" then return nil end

    local wanted = {}
    for k, v in pairs(groups) do
        local key = (type(k) == "number") and v or (v and k or nil)
        -- A key this build does not know is DROPPED rather than copied blindly:
        -- it would put a group into the target that EnsureWindowShape has no
        -- template for and nothing ever reads.
        if key and COPY_GROUP_SET[key] then wanted[key] = true end
    end
    return wanted
end

-- What a copy never carries, though it sits inside a copied group. Where the
-- window sits is not a setting: a copied `frame` group would drop the target
-- exactly on top of the source, which reads as "the copy did nothing".
local UNCOPIED = { ["window.frame.position"] = true }

--- The seam writes that copy one group's ROWS from `src`, appended to `writes`.
---
--- Read through NS.GetSetting with the source's id and written back through the
--- seam with the target's, so every value the copy lands is validated, deep
--- copied on the way in and reacted to exactly as if the player had set it
--- (architecture-§5: a copy-from that touches rows goes through the helper even
--- when the registry is the caller). `columns` is one whole-array row, so it
--- goes as one write and is normalized there.
---
--- @param src table
--- @param key string   a COPY_GROUPS key
--- @param writes table
local function groupWrites(src, key, writes)
    if key == "columns" then
        writes[#writes + 1] = { "window.columns", src.columns }
        return
    end
    local prefix = "window." .. key .. "."
    for _, row in ipairs(NS.Schema) do
        if row.path:sub(1, #prefix) == prefix then
            local value = NS.GetSetting(row.path, src.id)
            if value ~= nil then writes[#writes + 1] = { row.path, value } end
        end
    end
end

--- Copy what NO row addresses inside a group, leaf by leaf.
---
--- The only such leaf is `frame.position`, which the copy never carries. The
--- sort, the session type and the pinned segment used to be copied here too;
--- they are rows since issue #50 and go through the seam in groupWrites. A leaf
--- is skipped the moment a row names it, which is why neither move needed an
--- edit here.
---
--- @param src table
--- @param dst table
--- @param path string  the `window.`-relative path of `src`
local function copyUnaddressed(src, dst, path)
    for k, v in pairs(src) do
        local p = path .. "." .. tostring(k)
        if not (NS.FindSchemaRow(p) or UNCOPIED[p]) then
            if type(v) == "table" then
                if type(dst[k]) ~= "table" then dst[k] = {} end
                copyUnaddressed(v, dst[k], p)
            else
                dst[k] = v
            end
        end
    end
end

--- The COPY_GROUPS keys a copy from `src` will actually carry.
local function groupsToCopy(src, wanted)
    local keys = {}
    for _, key in ipairs(COPY_GROUPS) do
        if (not wanted or wanted[key]) and src[key] ~= nil then keys[#keys + 1] = key end
    end
    return keys
end

--- Copy settings from one window onto another.
---
--- ARGUMENT ORDER IS (source, target), matching `/mm window copy <source>
--- <target>` and the English of the panel's "Copy settings from" control.
---
--- `groups` is nil for everything, or ONE group key, or a set / array of them
--- ("frame", "header", "rows", "bars", "text", "icons", "tooltip", "visibility",
--- "columns", "data"). Filtering is what makes this worth having: copying one
--- window's COLUMNS onto another while leaving its position and its visibility
--- rules alone is the actual request behind "copy settings from".
---
--- THE ROWS GO THROUGH THE SEAM, as ONE batch addressed to the target by id
--- (NS.SetByPaths): validated before anything lands, deep-copied on the way in,
--- announced once. A source value a row refuses stops the whole copy and names
--- the row, rather than leaving a target that matches neither window. No group
--- is ever assigned whole, so two windows can never end up sharing a sub-table.
---
--- The target's IDENTITY is never copied: id and name stay the target's, or the
--- registry would end up with two windows claiming to be the same one.
---
--- @param source number|string
--- @param target number|string
--- @param groups string|table|nil
--- @return boolean ok, string|nil err
function M:CopyFrom(source, target, groups)
    local src = M.Resolve(source)
    local dst = M.Resolve(target)
    if not src then return false, unknownWindow(source) end
    if not dst then return false, unknownWindow(target) end
    if src == dst then return true end

    local wanted = requestedGroups(groups)
    local keys = groupsToCopy(src, wanted)

    local writes = {}
    for _, key in ipairs(keys) do groupWrites(src, key, writes) end
    -- A BULK copy (debug-logging-§10), so the seam logs one flow line naming
    -- both windows and the row count instead of a `[Set]` line per row.
    local ok, err = NS.SetByPaths(writes, dst.id,
        ("copy from '%s' to '%s'"):format(tostring(src.name), tostring(dst.name)))
    if not ok then return false, err end

    for _, key in ipairs(keys) do
        if key ~= "columns" and type(src[key]) == "table" then
            if type(dst[key]) ~= "table" then dst[key] = {} end
            copyUnaddressed(src[key], dst[key], "window." .. key)
        end
    end
    local copied = #keys

    NS.Database.EnsureWindowShape(dst)

    local inst = instances[dst.id]
    if inst then inst:SetConfig(dst) end

    announce(dst.id, "copied")
    if NS.Print then
        NS.Print(L["Copied %s from '%s'."]:format(
            wanted and tostring(copied) .. " groups" or L["Everything"]:lower(),
            tostring(src.name)))
    end
    return true
end

-- ---------------------------------------------------------------------------
-- Bulk operations
-- ---------------------------------------------------------------------------

--- Re-apply config and re-run the show ladder for every window. The path a
--- profile swap and a "reset all defaults" both take.
function M:RefreshAll()
    for _, inst in ipairs(M.All()) do
        inst:ApplyConfig()
        inst:RefreshVisibility()
        inst:MarkDirty()
    end
end

--- Re-apply every window over a new skin: the listener below. Skin:SetChoice (and
--- an override change) repaints every frame recorded for this owner and THEN fires
--- OnLooksChanged; the window's Shell replay rewrites its backdrop, title font and
--- divider, so each live window re-runs ApplyConfig to lay the player's edge, fill,
--- header and notice over the new skin, and is marked dirty so the next pass redraws
--- its header text in the new token escapes. Visibility is not touched: a skin is
--- not a reason for a window to appear or go.
function M:Reskin()
    for _, inst in ipairs(M.All()) do
        inst:ApplyConfig()
        inst:MarkDirty()
    end
end

if NS.Skin and NS.Skin.OnLooksChanged then
    NS.Skin.OnLooksChanged(function() M:Reskin() end)
end

--- Mark every window dirty without re-applying anything. What a data-shaped
--- change (a meter reset, a roster change reaching the manager rather than the
--- windows) costs: one flag each, and the throttle decides the rest.
--- TEST-ONLY TODAY: no in-addon caller; published for the headless suite
--- (tests/test_windowmanager.lua, tests/test_diagnostics_runtime.lua).
function M:MarkAllDirty()
    for _, inst in ipairs(M.All()) do inst:MarkDirty() end
end

--- Put every window back in the middle of the screen.
---
--- Reached from `/mm reset-positions` and from nothing else. Window POSITIONS
--- are not schema rows (they are per-window instance state this file owns), so
--- NS.ApplyDefault never reaches them, and no restore-defaults hook calls this
--- either.
---
--- Put ONE window back in the middle of the screen — the Frame page's "Reset
--- position" button, which acts on the window the picker is pointed at rather
--- than on all of them.
---
--- @param key number|string|nil  defaults to the active window
--- @return boolean
function M:ResetPosition(key)
    if key == nil and NS.State then key = NS.State.activeWindowId end
    local cfg = M.Resolve(key)
    if not (cfg and cfg.frame) then return false end
    cfg.frame.position = { point = "CENTER", relativePoint = "CENTER", x = 0, y = 0 }
    local inst = instances[cfg.id]
    if inst then inst:ApplyPosition() end
    return true
end

--- @return number  how many windows moved
function M:ResetPositions()
    local moved = 0
    for _, cfg in ipairs(windows()) do
        if cfg.frame then
            cfg.frame.position = { point = "CENTER", relativePoint = "CENTER", x = 0, y = 0 }
            moved = moved + 1
            local inst = instances[cfg.id]
            if inst then inst:ApplyPosition() end
        end
    end
    announce(nil, "reset")
    return moved
end

-- ---------------------------------------------------------------------------
-- Lock and preview
-- ---------------------------------------------------------------------------

--- Lock or unlock every window.
---
--- LOCKING IS ABOUT MOVEMENT AND NOTHING ELSE — dragging and resizing, on or off.
---
--- It used to also switch test mode on, on the theory that somebody positioning a
--- window wants a full grid to aim at. That coupling made three controls each do
--- two things: `/mm lock off` silently turned placeholder data on, and unchecking
--- Test mode did nothing while any window was unlocked. A player who wants a grid
--- to position against asks for one with `/mm test`.
---
--- `window.frame.locked` is a row, so each window's lock goes through the seam
--- addressed by that window's id (architecture-§5): one write, one log line and
--- one CONFIG_CHANGED per window, each re-applying only itself.
function M:SetLocked(locked)
    locked = locked and true or false
    for _, cfg in ipairs(windows()) do
        if cfg.frame then NS.SetByPath("window.frame.locked", locked, cfg.id) end
    end
    for _, inst in ipairs(M.All()) do
        inst:RefreshUpvalues()
        inst:ApplyLock()
        inst:RefreshVisibility()
        inst:MarkDirty()
    end
end

--- Whether every window is locked. Reported as a single answer because the
--- lock is presented to the player as a single switch; a per-window lock is a
--- setting the panel can still reach.
function M:IsLocked()
    for _, cfg in ipairs(windows()) do
        if cfg.frame and not cfg.frame.locked then return false end
    end
    return true
end

--- Is the player fighting? UnitAffectingCombat and never InCombatLockdown -- the
--- show ladder's own reading (core/MultiMeters.lua's `fighting`), so "in combat"
--- means the same thing to the refusal below as to the window it would show.
local function fighting()
    return NS.Compat.UnitAffectingCombat("player")
end

--- What every start and stop does: the flag, through core/State.lua for the same
--- one-sender reason as above; every window re-checked and marked dirty, so the
--- change is visible on the next throttle tick rather than at the next meter
--- event — which, out of combat, may never come; and the panel repainted last,
--- so the Test mode box follows every switch and not only its own click
--- (options-ui-§15).
---
--- `keepShown` is the manual turn-off's extra, and ONLY the manual one's. See
--- SetTestMode for why it exists and EndTestModeForCombat for why the pull does
--- not get it.
local function applyTestMode(enabled, keepShown)
    if NS.State and NS.State.SetTestMode then NS.State.SetTestMode(enabled) end
    for _, inst in ipairs(M.All()) do
        inst:RefreshVisibility()
        inst:MarkDirty()
        if keepShown then inst:Show() end
    end
    if NS.RefreshOptionsPanel then NS.RefreshOptionsPanel() end
end

--- Print a refused test-mode start and repaint the panel's checkbox. The refusal names its guard in
--- the log too (debug-logging-§8, Diagnosis), since the [Test] line a start writes never comes.
--- @param msg string    the sentence the player is shown
--- @param guard string  what refused it, in the log's plain English
--- @return boolean false
local function refuseTestStart(msg, guard)
    if NS.Print then NS.Print(msg) end
    if NS.State and NS.State.debug and NS.Debug then NS.Debug("Test", "start refused: %s", guard) end
    if NS.RefreshOptionsPanel then NS.RefreshOptionsPanel() end
    return false
end

--- Placeholder data on or off, BY HAND -- the one switch `/mm test` and the
--- General page's Test mode box both go through.
---
--- A START DURING COMBAT IS REFUSED (preview-mode, standard v2.48.0): one line
--- says why and the panel is repainted, so a box the player just ticked redraws
--- unticked. Turning it off in combat stays allowed, and so does asking for "on"
--- when it already is.
---
--- LEAVING TEST MODE BY HAND IS NOT CLOSING THE WINDOW. Test mode forces a window
--- visible; without the Show, turning it off just stopped forcing and the
--- ordinary visibility rules hid a window the player was looking at — so
--- `/mm test` read as a close button with a confusing name. Whatever was on
--- screen for test stays on screen for real data, and `/mm toggle` is how you
--- close it. NOT while stood down, disabled or perf-suspended: Show skips the
--- ladder, and a stood-down addon must be inert (slash-commands-§7,
--- performance-§6). WindowProto:Show refuses on its own too; this keeps the
--- intent visible at the call site.
---
--- THE SKIN PICKER'S PREVIEW IS THE ONE CALLER THAT PASSES `opts.keepShown = false`
--- (core/SkinSetup.lua, R6-PV). Its turn-off is a put-back, not the player
--- leaving test mode: the windows the picker or its eye showed for the preview go
--- back where the visibility rules put them, as on the pull's turn-off, and the
--- refusals, the State write and the panel repaint stay this switch's own.
---
--- @param enabled boolean
--- @param opts table|nil  `keepShown = false`: a turn-off without the manual Show
--- @return boolean applied  false when the start was refused
function M:SetTestMode(enabled, opts)
    -- Test mode and a simulation are exclusive (MultiMeters#60): each refuses
    -- while the other runs, and the simulation's start refuses test mode.
    if enabled and NS.Sim and NS.Sim:IsActive() then
        return refuseTestStart(L["Test mode is not available while a simulation runs."],
            "a simulation is running")
    end
    if enabled and not M:IsTest() and fighting() then
        return refuseTestStart(L["Cannot start test mode during combat"], "in combat")
    end
    local keepShown = not enabled and not (NS.IsStoodDown and NS.IsStoodDown())
    if type(opts) == "table" and opts.keepShown == false then keepShown = false end
    applyTestMode(enabled, keepShown)
    return true
end

--- Combat started: end test mode, if it is on, and say so in one line
--- (preview-mode). Called by core/MultiMeters.lua at PLAYER_REGEN_DISABLED, ahead
--- of that edge's COMBAT_CHANGED fan-out.
---
--- WITHOUT the manual turn-off's Show. That Show marks a window `forcedShow`, and
--- a forced window overrules the context rules -- so a window set to hide in
--- combat would have stayed up for the whole pull. The pull asked for nothing;
--- each window goes where its own rules put it.
function M:EndTestModeForCombat()
    if not M:IsTest() then return end
    applyTestMode(false, false)
    if NS.Print then NS.Print(L["Test mode off \226\128\148 combat started"]) end
end

--- The addon is standing up (core/LifecycleSetup.lua): end test mode when a fight is under way.
--- A stood-down addon does not hear PLAYER_REGEN_DISABLED, so a pull that began meanwhile ended
--- nothing (preview-mode). `fighting` is the check that refuses a start, so the two cannot disagree.
function M:EndTestModeIfFighting()
    if fighting() then M:EndTestModeForCombat() end
end

function M:IsTest()
    return (NS.State and NS.State.testMode) and true or false
end

--- Whether any window is on screen: the question a bare `/mm toggle` asks before it
--- decides to hide them all or show them all, published so the launcher menu's
--- *Show window* box reads the same answer the click it drives acts on
--- (core/LauncherSetup.lua, launcher-§2).
--- @return boolean
function M:AnyShown()
    for _, inst in ipairs(M.All()) do
        if inst:IsShown() then return true end
    end
    return false
end

--- `/mm toggle` with no name flips every window; with a name, one.
---
--- "Toggle" here means SHOWN, not enabled: it hides a window that is on screen
--- and shows one that is not, without touching the visibility rules that would
--- put it back at the next zone change. That is what a player who typed
--- `/mm toggle` in the middle of a pull wants.
---
--- NOTHING SHOWS WHILE STOOD DOWN. The slash gate, the launcher menu and the key all
--- refuse first; this is the backstop for any other caller, with the same one line for
--- the hold that is taken (NS.StandDownRefusal, slash-commands-§7).
---
--- @param name string|nil
--- @return boolean ok, string|nil err
function M:Toggle(name)
    if NS.IsStoodDown and NS.IsStoodDown() then
        return false, NS.StandDownRefusal()
    end
    if name == nil then
        local anyShown = M:AnyShown()
        for _, inst in ipairs(M.All()) do
            if anyShown then inst:Hide("toggled") else inst:Show("toggled") end
        end
        return true
    end

    local inst = M.Get(name)
    if not inst then
        return false, unknownWindow(name)
    end
    if inst:IsShown() then inst:Hide("toggled") else inst:Show("toggled") end
    return true
end

-- ---------------------------------------------------------------------------
-- Reporting
-- ---------------------------------------------------------------------------

--- The lines `/mm window list` prints: one per window, with the facts a player
--- needs to tell two windows apart — its name, whether it is on screen, and how
--- many columns it carries.
--- @return table  array of strings
function M:BuildListLines()
    local lines = {}
    for _, cfg in ipairs(windows()) do
        local inst = ensure(cfg)
        local shown = inst and inst:IsShown()
        lines[#lines + 1] = ("|cFFFFFF00%s|r  %s  %s%d %s|r"):format(
            tostring(cfg.name or "?"),
            shown and L["Enabled"] or (NS.GRAY .. L["Disabled"] .. "|r"),
            NS.GRAY,
            #(cfg.columns or {}),
            L["Columns"])
    end
    if #lines == 0 then lines[1] = NS.GRAY .. L["No window is selected."] .. "|r" end
    return lines
end

-- ---------------------------------------------------------------------------
-- Perf suspend / resume (performance-§6)
-- ---------------------------------------------------------------------------

--- Stop the coalescing timers. NOT a hide: hiding from here would fight
--- modules/Visibility.lua, whose own ladder reads NS.Perf.suspended as step 0
--- and is therefore already refusing every window at the source. What this takes
--- away is the WORK — a pass already queued would otherwise fire once more,
--- inside the measurement window, and be attributed to an addon that is supposed
--- to be doing nothing.
function M:Suspend()
    -- A window still waiting for its login step stays waiting: the stand-up's Init builds it.
    if loginStepper then loginStepper:Cancel() end
    for _, inst in pairs(instances) do inst:Suspend() end

    -- AND ACT ON THE LADDER NOW. The hiding itself is still enforced at the source
    -- -- NS.ShouldShow reads the latch as step 0, so nothing can re-show a window
    -- behind the switch's back -- but a window already on screen has no reason to
    -- re-ask on its own. This is the pass that makes it ask.
    --
    -- IT CANNOT BE LEFT TO CONFIG_CHANGED any more, and that is the stand-down
    -- (slash-commands-§7). The write seam publishes that message AFTER the row's
    -- onChange has run, and by then the whole bus is unregistered -- so the
    -- message the old draw gate relied on to hide the windows now reaches nobody,
    -- correctly, because the addon is off.
    for _, inst in pairs(instances) do inst:RefreshVisibility() end
end

--- Restore from CURRENT state rather than from a snapshot: Init first, so a
--- window created while suspended comes back too.
function M:Resume()
    self:Init()
    for _, inst in ipairs(M.All()) do inst:Resume() end
end
