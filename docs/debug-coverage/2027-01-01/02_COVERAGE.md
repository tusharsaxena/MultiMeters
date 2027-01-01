# Debug coverage 2027-01-01: coverage

## Coverage

| Flow | Lines and sections | Result |
|---|---|---|
| Login, version, profile, window count | `[Init]` on enable | Covered |
| Stored data migrated, first window seeded | `[Migrate] v27 -> v30 (3 steps)`, `[Init] seeded`, held until logging is on | Covered |
| Profile switched, copied, reset | `[Profile]`, `[Set]` | Covered |
| Enable, disable, performance capture hold | `[Lifecycle]` (library), `[Provider]`, report `state` | Covered |
| Events the client refuses | `[Init] rejected events`, `[Bus]`, report `events` | Covered |
| World, zone, group, combat, restriction edges | `[Event]` | Covered |
| Mount, vehicle, form, gliding, pet battle, death | `[Visibility]` shows the effect | Untraced on purpose, `docs/debug.md` |
| Busy meter updates, casts, system messages | the pass lines show the effect | Untraced on purpose, `docs/debug.md` |
| Meter reset by the game | `[Event] DAMAGE_METER_RESET`, `[Roster] forgot`, `[DrillDown] exit all` | Covered |
| Meter reset by the player | `[Provider] reset` | Covered |
| Meter available or not | `[Provider] meter`, `[Render] … drew nothing: meter unavailable (<reason>)`, report `state` | Covered |
| A pass: sources read, dropped, sorted | `[Aggregator]` summary with its segment and the column behind its reason, first drop, identity; report `aggregator` | Covered |
| Group cached, partial, retried, pruned | `[Roster]`, report `roster and caches` | Covered |
| Feign Death noted, a death left out | `[Feign] noted`, `feigned=N` on the summary, `/mm probe feign` | Covered |
| A window draws | `[Render]`, `[TIMING] Window build` | Covered |
| A window opens or hides, and the rule behind it | `[Window] shown` and `hidden` with the reason, `[Visibility]`, report `windows` | Covered |
| Window moved, resized, locked, folded | `[Window] moved`, `[Set]` | Covered |
| Window created, deleted, renamed, copied | `[Windows]`, `[Set] copy`; a refused command, `[Cmd] refused` | Covered |
| Segment picked, stale segment dropped | `[Set]`, `[Window] dropped stale segment`, `segment=` on the summary, report `sessions` | Covered |
| Header sort, refused sort | `[Set]`, `[Window] sort refused` | Covered |
| Breakdown opened, drawn, closed | `[DrillDown]` with its segment, and why it is empty | Covered |
| Insights opened, redrawn, refused | `[Insights]` with its segment, players and deaths or its notice, `[TIMING]` | Covered |
| Export opened, refused, sent, canceled | `[Export]`, `[Cmd] refused export` | Covered |
| Row tooltips | `[Tooltip]` behind its own switch | Covered |
| Settings written, refused, reset | `[Set]`, single and batch refusals, report `settings` and `window settings` | Covered |
| Settings panel opened, combat lock | `[Cfg]`, `[Columns]`, `[Blocks]` | Covered |
| Slash commands refused | `[Cmd]`, the library's and this addon's own | Covered |
| Menu entry, key or Insights refused while stood down | `[Launcher] refused`, `[Insights] refused`; report `state` shows the holds | Covered |
| Windows or Columns page action refused | `[Cfg] refused`, or `[Set] … refused` when the settings writer said no | Covered, Copy with no source window included |
| Test mode | `[Test]`, and `start refused` for combat and for a simulation | Covered, except that an end at a stand-up in a fight does not name the fight: DC-1 |
| Simulator | `[Sim]`, report `sim` | Covered |
| Skin refused, first-run picker | `[Skin]`, with the picker held by combat and released | Covered |
| Number format degrades | `[Format]`; usually built before logging is on, but report `number formatting` shows the result | Covered by the report |
| Minimap and compartment button | `[Launcher]` (library) | Covered |
| Performance capture | `[Perf]` | Covered |

## Bug reports tried

The same reports as on 2026-12-30: the addon's 20 bug issues, all closed, and its CurseForge comments, which hold no bug
report. The last row is new, from this run's changed flow.

| Report | What the log and the report say today |
|---|---|
| "My window is gone" | `[Window] 1 hidden (<reason>)`, and `shown (<reason>)` when it came back. |
| "The window is empty" or "rows are blank in combat" (issue #22) | The summary names the segment and the column with no data; `drew nothing: meter unavailable (<reason>)` says that the game's meter is off. |
| "The numbers do not match another meter" | `segment=Overall` or `segment=Current` on every summary, and in words in the report. |
| "Sorting does nothing" (issue #14) | `sort=value/provider` and the refusal line. |
| "The death count is wrong" (issue #25) | `feigned=1` says that a death was left out. |
| "Insights or a breakdown is empty" | `[Insights] … players=0 deaths=0` or its notice; `[DrillDown] rows … n=0 (no source)`, `(no spells)` or `(sealed)`. |
| "I pressed the key and nothing opened" | `[Launcher] refused: <the sentence chat shows>`. |
| "Copy settings does nothing" | `[Cfg] refused: Pick a source window first.`, the sentence chat shows, when no source window was picked. |
| "Test mode turned itself off when I turned the addon back on" | `[Lifecycle] stood up`, then `[Test] off`. The fight is not named: DC-1. Chat does name it. |

## Counts, Retail

From fakes, headless, by the script below, the same one as in the four earlier bundles. They are counts of lines, not of
time. *Before* is the figure of the third run of 2026-12-31, *After* was measured at cdc2dca. Every step reads as it did.
The changed stand-up was played apart, in the last script.

| | Before | After |
|---|---|---|
| Lines in a normal session, all steps before the steady state | 143 | 143 |
| Lines in a steady state of 100 passes | 0 | 0 |
| Lines in the diagnostics report, enabled | 144 | 144 |
| Lines in the diagnostics report, stood down | 134 | 134 |
| The library's limit for a report | 1200 | 1200 |
| Lines written with logging off | 0 | 0 |
| Strings prepared for a debug call with logging off | 0 | 0 |

The last count covers this addon's own files only. The library hands over some lines already formatted, as the standard
describes, and those are not counted.

| Step | Before | After |
|---|---|---|
| login, zone in | 0 | 0 |
| debug on | 5 | 5 |
| first draw, no data | 4 | 4 |
| fight recorded: meter update and draw | 4 | 4 |
| combat in | 4 | 4 |
| combat: 10 updates, same data | 0 | 0 |
| insights opened in combat (notice) | 2 | 2 |
| insights closed | 0 | 0 |
| sort by name refused in combat | 1 | 1 |
| /mm export refused in combat | 1 | 1 |
| title-bar export refused in combat | 1 | 1 |
| combat out | 4 | 4 |
| insights opened with data | 4 | 4 |
| insights: 5 session updates, same data | 0 | 0 |
| insights closed | 0 | 0 |
| drill in, drawn | 4 | 4 |
| drill out, drawn | 2 | 2 |
| segment pinned | 4 | 4 |
| segment back to Overall | 4 | 4 |
| sort by healing | 3 | 3 |
| export opened | 2 | 2 |
| feign cast by C, death dropped | 3 | 3 |
| toggle: hide | 1 | 1 |
| toggle: show, drawn | 1 | 1 |
| toggle: 5 more hide and show | 10 | 10 |
| close mark | 1 | 1 |
| shown again | 1 | 1 |
| visibility rule hides | 3 | 3 |
| visibility rule shows | 2 | 2 |
| test mode on and off | 8 | 8 |
| window new, copy, delete | 6 | 6 |
| refused: last window deleted | 1 | 1 |
| refused: toggle an unknown window | 1 | 1 |
| refused: bad batch write | 1 | 1 |
| settings: one write | 2 | 2 |
| settings panel opened | 1 | 1 |
| skin picker held by combat | 1 | 1 |
| meter reset by the client | 4 | 4 |
| meter reset by the player | 5 | 5 |
| disable | 5 | 5 |
| enable, drawn | 5 | 5 |
| insights on Current, 5 session updates, same data | 13 | 13 |
| sim start, one step, stop | 19 | 19 |
| STEADY: 100 passes, nothing changed | 0 | 0 |

| Report section | Before | After |
|---|---|---|
| head | 18 | 18 |
| state | 10 | 10 |
| settings | 4 | 4 |
| window settings | 4 | 4 |
| windows | 5 | 5 |
| sessions | 4 | 4 |
| aggregator | 3 | 3 |
| roster and caches | 4 | 4 |
| sim | 5 | 5 |
| atlases | 13 | 13 |
| number formatting | 10 | 10 |
| visibility | 8 | 8 |
| header | 11 | 11 |
| name column | 3 | 3 |
| first row's cells | 8 | 8 |
| tooltip font | 3 | 3 |
| tooltip width | 4 | 4 |
| targets cross-reference | 8 | 8 |
| provider order | 12 | 12 |
| events | 7 | 7 |

The one line naming `/mm probe recap` is counted under `provider order`, and the `events` row also holds the timing lines
and the end marker.

**Not measured:** chat sent to a real channel, a meter window build spread over frames at login, a real loading screen, and
secret values as the client makes them. Test mode and the simulator were played as steps of their own. A store function
writes no line for a sample action.

**The gate** before this bundle: 2952 passed, 0 failed, 1 skipped, serial and in 4 shards; luacheck clean; 56 performance
checks, 0 over; no function above CCN 15.

## The measuring script

Run it from the addon's root: `~/.claude/dev-copilot/bin/ka0s-bounded lua <scratch>/measure.lua on v`, and once with `off`.

```lua
-- Debug coverage measurement for Ka0s Multi Meters. Run from the addon's root. Counts come from fakes.
local LOG = arg[1] ~= "off"
local VERBOSE = arg[2] == "v"
arg = { [0] = "./tests/run.lua" }
local fh = assert(io.open("tests/run.lua")); local src = fh:read("*a"); fh:close()
src = src:gsub("Kit%.run(%b{})%s*$", "")
assert(loadstring(src, "@tests/run.lua"))()
local T = _G.MULTIMETERS_TEST

local CURRENT, OVERALL = 1, 0
local DMG, HEAL, INT, DISP, AVD, DEATHS = 0, 2, 5, 6, 8, 9
local A, B, C = "Player-1-0000000A", "Player-1-0000000B", "Player-1-0000000C"
local CLASS = { [A] = "PALADIN", [B] = "PRIEST", [C] = "HUNTER" }
local function s(guid, total, extra)
    local x = { sourceGUID = guid, name = guid, classFilename = CLASS[guid], isLocalPlayer = guid == A,
        totalAmount = total, amountPerSecond = total / 100, sourceDisplayType = 1 }
    for k, v in pairs(extra or {}) do x[k] = v end
    return x
end
local function session(list)
    local total, max = 0, 0
    for _, x in ipairs(list) do total = total + x.totalAmount; max = math.max(max, x.totalAmount) end
    return { combatSources = list, maxAmount = max, totalAmount = total }
end

local inst = T.load{ enable = true }
local NS, m = inst.NS, inst.mocks
local buf = NS.DebugLog.buffer
local rows, mark, total = {}, 0, 0

-- What is built on the way to a debug call: the arguments of NS.Debug and NS.DebugSteady that are not
-- plain fields are already strings by then, so the calls are counted around each step instead.
-- Logging off: every string.format, table.concat and tostring made from a source line that is part of a
-- debug call (the call's own line or one of the three after it), by file:line.
local built = {}
local function watch()
    local cache = {}
    local function isDebugLine(file, line)
        if not cache[file] then
            local t = {}
            local f = io.open(file)
            if f then for l in f:lines() do t[#t + 1] = l end f:close() end
            cache[file] = t
        end
        for i = line, math.max(1, line - 3), -1 do
            local l = cache[file][i] or ""
            if not l:match("^%s*%-%-") and (l:find("Debug%w*%(") or l:find("traceExport%(") or l:find("traceRefused%(")
                or l:find("traceEvent%(") or l:find("[^%w]debug%(")) then return true end
        end
    end
    local function note(what)
        local i = debug.getinfo(3, "Sl")
        local file = i and i.source:match("^@(.*)")
        if file and not file:find("tests/") and not file:find("libs/") and isDebugLine(file, i.currentline) then
            local k = file:gsub("^%./", "") .. ":" .. i.currentline .. " " .. what
            built[k] = (built[k] or 0) + 1
        end
    end
    local f, c, t = string.format, table.concat, tostring
    string.format = function(...) note("format"); return f(...) end
    table.concat = function(...) note("concat"); return c(...) end
    _G.tostring = function(...) note("tostring"); return t(...) end
end

local function step(name, fn)
    local before = #buf
    local ok, err = pcall(fn)
    if m.__flushTimers then m.__flushTimers() end
    local n = #buf - before
    rows[#rows + 1] = { name, n, ok and "" or tostring(err) }
    if VERBOSE then
        print(("== %s: %d%s"):format(name, n, ok and "" or "  RAISED " .. tostring(err)))
        for i = before + 1, #buf do print("     " .. tostring(buf[i])) end
    end
    return n
end
local function tick(n)
    for _ = 1, n or 1 do
        for _, w in ipairs(NS.WindowManager.All()) do
            w:MarkDirty()
            local f = w.frame:GetScript("OnUpdate")
            if f then f(w.frame, 1) end
        end
    end
end
local function event(...) NS:OnGameEvent(...) end
local function slash(t) return function() NS.Slash:OnSlash(t) end end
local function win() return NS.WindowManager.All()[1] end
local function fill()
    for _, st in ipairs{ CURRENT, OVERALL } do
        m.setSession(st, DMG, session(st == CURRENT and { s(A, 60), s(C, 30) } or { s(A, 600), s(C, 300), s(B, 100) }))
        m.setSession(st, HEAL, session{ st == CURRENT and s(A, 50) or s(B, 500) })
        m.setSession(st, INT, session{ s(C, 3) })
        m.setSession(st, DISP, session{ s(A, 2) })
        m.setSession(st, AVD, session{ s(C, 150) })
        m.setSession(st, DEATHS, session{ s(C, 0, { deathRecapID = 12, deathTimeSeconds = 80 }) })
        m.setSessionDuration(st, 100)
    end
    m.setAvailableSessions{ { sessionID = 7, name = "Boss", durationSeconds = 100 } }
end

m.setGroup{ { guid = A, name = "Alpha", class = "PALADIN", role = "TANK" },
    { guid = B, name = "Beta", class = "PRIEST", role = "HEALER" },
    { guid = C, name = "Gamma", class = "HUNTER", role = "DAMAGER" } }

step("login, zone in", function() event("PLAYER_ENTERING_WORLD", true, false); tick() end)
if not LOG then watch() end
if LOG then step("debug on", slash("debug on")) else NS.State.debug = false end
step("first draw, no data", function() event("GROUP_ROSTER_UPDATE"); tick() end)
step("fight recorded: meter update and draw", function() fill()
    event("DAMAGE_METER_COMBAT_SESSION_UPDATED", 0, 7); event("DAMAGE_METER_CURRENT_SESSION_UPDATED"); tick() end)
step("combat in", function() m.setRestricted(true); m.setInCombat(true)
    event("PLAYER_REGEN_DISABLED"); event("ADDON_RESTRICTION_STATE_CHANGED", 0, 2); tick() end)
step("combat: 10 updates, same data", function() for _ = 1, 10 do event("DAMAGE_METER_CURRENT_SESSION_UPDATED"); tick() end end)
step("insights opened in combat (notice)", slash("insights"))
step("insights closed", function() NS.InsightsView.Hide() end)
step("sort by name refused in combat", function() win():SortByColumn("name") end)
step("/mm export refused in combat", slash("export"))
step("title-bar export refused in combat", function() NS.Export.Open(win()) end)
step("combat out", function() m.setRestricted(false); m.setInCombat(false)
    event("PLAYER_REGEN_ENABLED"); event("ADDON_RESTRICTION_STATE_CHANGED", 0, 0); tick() end)
step("insights opened with data", slash("insights"))
step("insights: 5 session updates, same data", function() for _ = 1, 5 do
    event("DAMAGE_METER_COMBAT_SESSION_UPDATED", 0, 7); if m.__flushTimers then m.__flushTimers() end end end)
step("insights closed", function() NS.InsightsView.Hide() end)
step("drill in, drawn", function() local w = win()
    NS.DrillDown:OnCellClick(w.config, w.aggregate[1], "DamageDone"); tick() end)
step("drill out, drawn", function() NS.DrillDown:OnRowClick(win().config, nil, "RightButton"); tick() end)
step("segment pinned", function() win():SetSegment(7); tick() end)
step("segment back to Overall", function() win():SetSessionType(OVERALL); tick() end)
step("sort by healing", function() win():SortByColumn("HealingDone"); tick() end)
step("export opened", slash("export"))
step("feign cast by C, death dropped", function() event("UNIT_SPELLCAST_SUCCEEDED", "party2", "x", 5384); tick() end)
step("toggle: hide", slash("toggle"))
step("toggle: show, drawn", function() NS.Slash:OnSlash("toggle"); tick() end)
step("toggle: 5 more hide and show", function() for _ = 1, 5 do NS.Slash:OnSlash("toggle"); NS.Slash:OnSlash("toggle"); tick() end end)
step("close mark", function() win():Hide("closed") end)
step("shown again", function() win():Show(); tick() end)
step("visibility rule hides", function() NS.SetByPath("window.visibility.hideOutOfCombat", true, win().id); tick() end)
step("visibility rule shows", function() win():ClearForcedShow(); NS.SetByPath("window.visibility.hideOutOfCombat", false, win().id); tick() end)
step("test mode on and off", function() NS.Slash:OnSlash("test"); tick(); NS.Slash:OnSlash("test"); tick() end)
step("window new, copy, delete", function() NS.Slash:OnSlash("window new Two"); tick()
    NS.Slash:OnSlash("window delete Two") end)
step("refused: last window deleted", slash("window delete 1"))
step("refused: toggle an unknown window", slash("toggle nope"))
step("refused: bad batch write", function() NS.SetByPaths({ { "window.data.nope", 1 } }, win().id) end)
step("settings: one write", slash("set master.locked true"))
step("settings panel opened", function() m.Settings.OpenToCategory = function() end; NS.OpenOptionsPanel() end)
step("skin picker held by combat", function() m.setRestricted(true); m.setInCombat(true)
    NS.db.profile.skin.pickerSeen = false; NS.MaybeShowSkinPicker()
    m.setRestricted(false); m.setInCombat(false) end)
step("meter reset by the client", function() event("DAMAGE_METER_RESET"); tick() end)
step("meter reset by the player", function() NS.Provider.Reset(); tick() end)
fill(); event("DAMAGE_METER_COMBAT_SESSION_UPDATED", 0, 7); tick()
step("disable", slash("disable"))
step("enable, drawn", function() NS.Slash:OnSlash("enable"); tick() end)
step("insights on Current, 5 session updates, same data", function()
    win():SetSessionType(CURRENT); tick(); NS.InsightsView.Open(win())
    for _ = 1, 5 do event("DAMAGE_METER_COMBAT_SESSION_UPDATED", 0, 7); if m.__flushTimers then m.__flushTimers() end end
    NS.InsightsView.Hide(); win():SetSessionType(OVERALL); tick() end)
step("sim start, one step, stop", function() m.setSolo(A, "Alpha", "PALADIN"); NS.Sim:RunVerb("start contexts"); tick()
    NS.Sim:RunVerb("step"); tick(); NS.Sim:RunVerb("stop"); tick() end)
local sum = 0
for _, r in ipairs(rows) do sum = sum + r[2] end

tick(2)
local steady = step("STEADY: 100 passes, nothing changed", function() for _ = 1, 100 do
    event("DAMAGE_METER_CURRENT_SESSION_UPDATED"); tick() end end)
local reports
if LOG then
    local before = #buf
    NS.DebugLog:RunDiagnostics(); if m.__flushTimers then for _ = 1, 40 do m.__flushTimers() end end
    reports = { #buf - before }
    local sec, per, order = "head", {}, {}
    for i = before + 1, #buf do
        local h = tostring(buf[i]):match("%-%- (.-) %-%-") or tostring(buf[i]):match("%-%-%- (.-) %-%-%-")
        if h then sec = h end
        if not per[sec] then per[sec] = 0; order[#order + 1] = sec end
        per[sec] = per[sec] + 1
        if VERBOSE then print("R    " .. tostring(buf[i])) end
    end
    for _, k in ipairs(order) do reports[k] = per[k]; print(("report section %-28s %d"):format(k, per[k])) end
    NS.SetByPath("enabled", false); before = #buf
    NS.DebugLog:RunDiagnostics(); if m.__flushTimers then for _ = 1, 40 do m.__flushTimers() end end
    print("report lines: " .. reports[1] .. ", stood down: " .. (#buf - before) .. ", cap: "
        .. tostring(m.LibStub("LibKa0s-DebugLog-1.0").DIAG_MAX_LINES))
end
for _, r in ipairs(rows) do print(("%4d  %s %s"):format(r[2], r[1], r[3])) end
print("normal session (all steps before STEADY): " .. sum .. "; steady: " .. steady .. "; buffer: " .. #buf)

for k, n in pairs(built) do print("built with logging off: " .. k .. " x" .. n) end
-- Apart: the two orders in which logging is off when the line is written.
if LOG then
    local x = T.load{ enable = true, mutate = function(mk) mk.setMeterAvailable(false, "DISABLED_BY_CVAR") end }
    for _, w in ipairs(x.NS.WindowManager.All()) do w:MarkDirty(); w.frame:GetScript("OnUpdate")(w.frame, 1) end
    x.NS.Slash:OnSlash("debug on")
    for _ = 1, 3 do x.NS.Slash:OnSlash("toggle"); x.NS.Slash:OnSlash("toggle")
        for _, w in ipairs(x.NS.WindowManager.All()) do w:MarkDirty(); w.frame:GetScript("OnUpdate")(w.frame, 1) end end
    print("-- meter off at login, then debug on, then three hide-and-show: notice shown="
        .. tostring(x.NS.WindowManager.All()[1].notice:IsShown()))
    for _, l in ipairs(x.NS.DebugLog.buffer) do print("     " .. l) end
    local y = T.load{ enable = false, initDB = false, options = false }
    y.NS.defaults.global.schemaVersion = nil
    y.NS:InitDB(); y.NS.db.global.schemaVersion = 27; y.NS:RunMigrations()
    y.NS.Slash:OnSlash("debug on")
    print("-- a store migrated at login from v27, then debug on: stored=" .. tostring(y.NS.db.global.schemaVersion))
    for _, l in ipairs(y.NS.DebugLog.buffer) do print("     " .. l) end
end
```

Six acts were played apart, with the second script:

| Act | Chat lines | What the log holds |
|---|---|---|
| Insights opened during a performance capture | 1 | `[Insights] refused: Not available during a performance capture.` |
| Window key pressed while disabled | 1 | `[Launcher] refused: Ka0s Multi Meters is disabled — enable it with /mm enable` |
| *Delete window…* on the only window | 1 | `[Cfg] refused: The last window cannot be deleted.` |
| *Copy* with no source window picked | 1 | `[Cfg] refused: Pick a source window first.` |
| Disabled with the export and simulator windows open | 1 | `[Lifecycle] stood down: added disabled (holds: disabled)`, and what it hid |
| Capture started with both open, then `/mm export`, `/mm sim` and the Sim mode entry | 3 | the `[Lifecycle]` line, two `[Cmd] refused` and one `[Launcher] refused` |

```lua
arg = { [0] = "./tests/run.lua" }
local fh = assert(io.open("tests/run.lua")); local src = fh:read("*a"); fh:close()
src = src:gsub("Kit%.run(%b{})%s*$", ""); assert(loadstring(src, "@tests/run.lua"))()
local T = _G.MULTIMETERS_TEST
local function play(name, fn)
  local inst = T.load{ enable = true }; local NS = inst.NS
  NS.DebugLog:SetEnabled(true); local said = 0
  local p = NS.Print; NS.Print = function(l) said = said + 1; print("  chat: " .. tostring(l)); return p and p(l) end
  print(name)
  local ok, err = pcall(fn, NS, inst, function() NS.DebugLog:Clear(); said = 0 end)
  print("  chat lines " .. said .. (ok and "" or " RAISED " .. tostring(err)))
  for _, l in ipairs(NS.DebugLog.buffer) do print("  log: " .. l) end
end
local function page(NS) local p = NS.Helpers.__panelFor("windows").panel; p:Hide(); p:Show() end
local function button(inst, label)
  for _, x in ipairs(inst.mocks.LibStub("AceGUI-3.0", true).__created) do
    if x.type == "Button" and not x.__released and x.text == label then return x end end
end
play("insights while a capture holds the addon", function(NS, _, clear)
  NS.lifecycle:Hold("perf"); clear(); NS.InsightsView.Open(NS.WindowManager.All()[1]) end)
play("window key while disabled", function(NS, inst, clear)
  NS.SetByPath("enabled", false); clear()
  inst.mocks._G.MultiMetersToggleWindows:GetScript("OnClick")() end)
play("Windows page: delete the last window", function(NS, inst, clear)
  page(NS); clear(); button(inst, NS.L["Delete window\226\128\166"]):__fire("OnClick") end)
play("Windows page: Copy with no source window picked", function(NS, inst, clear)
  NS.WindowManager:Create("Two"); page(NS); clear(); button(inst, NS.L["Copy"]):__fire("OnClick") end)
play("export and simulator windows open, then disabled", function(NS, _, clear)
  NS.Slash:OnSlash("export"); NS.Slash:OnSlash("sim"); clear(); NS.Slash:OnSlash("disable") end)
play("the same during a performance capture", function(NS, _, clear)
  NS.Slash:OnSlash("export"); NS.Slash:OnSlash("sim"); clear(); NS.lifecycle:Hold("perf")
  NS.Slash:OnSlash("export"); NS.Slash:OnSlash("sim"); NS.ToggleSim() end)
```

The changed stand-up was played with a third script: test mode on, the addon put down, a fight begun or not, the addon
back up. The result was the same after `/mm disable` and after a performance capture.

| Act | Chat lines | What the log holds |
|---|---|---|
| Back up during a fight | 1, *Test mode off*, with its reason | `[Lifecycle] stood up`, `[Window] 1 shown (test)`, `[Provider] resumed`, `[Test] off`, then the usual first pass |
| Back up with no fight | 0 | The same without `[Test] off`; the pass draws the sample rows, marked `(preview)` |
| Either one with logging off | as above | Nothing |

```lua
arg = { [0] = "./tests/run.lua" }
local fh = assert(io.open("tests/run.lua")); local src = fh:read("*a"); fh:close()
src = src:gsub("Kit%.run(%b{})%s*$", ""); assert(loadstring(src, "@tests/run.lua"))()
local T = _G.MULTIMETERS_TEST
for _, fight in ipairs{ true, false } do for _, hold in ipairs{ "disabled", "perf" } do for _, log in ipairs{ true, false } do
  local inst = T.load{ enable = true }; local NS, m = inst.NS, inst.mocks
  NS.State.debug = false
  if log then NS.DebugLog:SetEnabled(true) end
  NS.WindowManager:SetTestMode(true)
  if hold == "perf" then NS.lifecycle:Hold("perf") else NS.SetByPath("enabled", false) end
  if fight then m.setInCombat(true); m.setRestricted(true); m.__fire("PLAYER_REGEN_DISABLED") end
  NS.DebugLog:Clear(); local c = #m.__chat
  if hold == "perf" then NS.lifecycle:Release("perf") else NS.SetByPath("enabled", true) end
  for _, w in ipairs(NS.WindowManager.All()) do w:MarkDirty(); local f = w.frame:GetScript("OnUpdate"); if f then f(w.frame, 1) end end
  print(("== fight=%s hold=%s log=%s test=%s"):format(tostring(fight), hold, tostring(log), tostring(NS.WindowManager:IsTest())))
  for i = c + 1, #m.__chat do local l = m.__chat[i]; print("  chat: " .. tostring(type(l) == "table" and (l.text or l[1]) or l)) end
  for _, l in ipairs(NS.DebugLog.buffer) do print("  log: " .. l) end
end end end
```
