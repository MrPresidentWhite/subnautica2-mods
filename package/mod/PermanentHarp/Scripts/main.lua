-- PermanentHarp: keeps the Leviathan (Axum) Harp playing forever, so the
-- Collector Leviathan stays busy at the harp instead of hunting players.
-- Host only: the game requires server authority for harp controls.
-- No spoilers: it only starts on its own once the harp has been played in
-- this save (through the story). F7 starts or stops it at any time.

-------------------------------------------------------------------------------
-- Settings
-------------------------------------------------------------------------------
local PLAY_TIME      = 3600   -- seconds per activation; re-armed before it runs out
local REARM_BELOW    = 120    -- re-activate when less than this many seconds remain
local CHECK_INTERVAL = 5000   -- ms between checks
local TOGGLE_KEY     = Key.F7 -- starts/stops the permanent harp in game
local AUTO_START     = true   -- start on its own once the harp was played in this save; false = only F7
-- Optional: lure the Collector somewhere else. nil = use the real harp position.
-- Example: local OVERRIDE_LOCATION = { X = 0.0, Y = 0.0, Z = -50000.0 }
local OVERRIDE_LOCATION = nil
-------------------------------------------------------------------------------

local manual = nil       -- nil = automatic; true/false = set with F7 for the current world
local running = false    -- permanent harp currently kept alive by this mod
local lastWorld = nil
local lastStatus = nil

local function log(msg) print("[PermanentHarp] " .. msg .. "\n") end

-- Logs only when the reason changes, so the log is not flooded every tick.
local function status(msg)
    if msg ~= lastStatus then log(msg); lastStatus = msg end
end

local function valid(obj) return obj ~= nil and obj:IsValid() end

-- The harp position is fixed in the map, so remember it once seen.
local CACHE_FILE = (debug.getinfo(1, "S").source:match("^@(.*[\\/])") or "") .. "harp_location.txt"

local function loadCache()
    local f = io.open(CACHE_FILE, "r")
    if not f then return nil end
    local x, y, z = f:read("*a"):match("([-%d%.e]+)%s+([-%d%.e]+)%s+([-%d%.e]+)")
    f:close()
    if x then return { X = tonumber(x), Y = tonumber(y), Z = tonumber(z) } end
end

local function saveCache(loc)
    local f = io.open(CACHE_FILE, "w")
    if f then f:write(string.format("%f %f %f", loc.X, loc.Y, loc.Z)); f:close() end
    log(string.format("Harp position remembered: (%.0f, %.0f, %.0f)", loc.X, loc.Y, loc.Z))
end

-- Harp position measured in build 326 (2026-12-08). Used if nothing better is known.
local DEFAULT_LOCATION = { X = -236094.4, Y = 328524.1, Z = -58761.1 }

local cached = loadCache() or DEFAULT_LOCATION

local function harpLocation(comp)
    if OVERRIDE_LOCATION then return OVERRIDE_LOCATION end
    local ok, loc = pcall(function() return comp:GetHarpLocation() end)
    if ok and loc and (loc.X ~= 0 or loc.Y ~= 0 or loc.Z ~= 0) then
        loc = { X = loc.X, Y = loc.Y, Z = loc.Z }
        if cached == DEFAULT_LOCATION then cached = loc; saveCache(loc) end
        return loc
    end
    -- Harp never played in this save: use the harp actor, if it is streamed in.
    local harp = FindFirstOf("BP_AxumHarp_C")
    if valid(harp) then
        local l = harp:K2_GetActorLocation()
        loc = { X = l.X, Y = l.Y, Z = l.Z }
        if cached == DEFAULT_LOCATION then cached = loc; saveCache(loc) end
        return loc
    end
    return cached
end

local function isHost(comp)
    local ok, owner = pcall(function() return comp:GetOwner() end)
    if not ok or not valid(owner) then return false end
    local ok2, auth = pcall(function() return owner:HasAuthority() end)
    return ok2 and auth
end

-- The game only knows a harp location once the harp has been played in this save.
local function harpPlayed(comp)
    if comp:IsHarpActive() then return true end
    local ok, loc = pcall(function() return comp:GetHarpLocation() end)
    return ok and loc and (loc.X ~= 0 or loc.Y ~= 0 or loc.Z ~= 0)
end

local function tick()
    running = false
    local comp = FindFirstOf("SN2HarpGameStateComponent")
    if not valid(comp) then return status("waiting: harp component not found (menu / loading?)") end
    local ok, world = pcall(function() return comp:GetAddress() end) -- new world = new component
    if not ok then world = comp:GetFullName() end
    if world ~= lastWorld then lastWorld = world; manual = nil end -- F7 choice is per world
    if manual == false then return status("disabled (F7)") end
    if not isHost(comp) then return status("waiting: not the host, harp is controlled by the host") end
    if manual == nil then
        if not AUTO_START then return status("waiting: press F7 to start (AUTO_START = false)") end
        if not harpPlayed(comp) then
            return status("waiting: harp not played in this save yet (no spoilers), press F7 to start anyway")
        end
    end
    running = true

    local loc = harpLocation(comp) -- also remembers the position whenever it is visible
    local active = comp:IsHarpActive()
    local remaining = active and comp:GetHarpRemainingPlayTime() or 0
    if active and remaining >= REARM_BELOW then
        return status("harp active")
    end

    comp:ActivateHarp(loc, PLAY_TIME)
    lastStatus = nil
    log(string.format("Harp (re)activated at (%.0f, %.0f, %.0f) for %d s, active now: %s",
        loc.X, loc.Y, loc.Z, PLAY_TIME, tostring(comp:IsHarpActive())))
end

LoopAsync(CHECK_INTERVAL, function()
    ExecuteInGameThread(function()
        local ok, err = pcall(tick)
        if not ok then log("Error: " .. tostring(err)) end
    end)
    return false -- keep looping
end)

RegisterKeyBind(TOGGLE_KEY, function()
    local enabled = not running
    manual = enabled
    running = enabled
    lastStatus = nil
    log(enabled and "started (F7)" or "stopped (F7)")
    if not enabled then
        ExecuteInGameThread(function()
            local comp = FindFirstOf("SN2HarpGameStateComponent")
            if valid(comp) and isHost(comp) then pcall(function() comp:DeactivateHarp() end) end
        end)
    end
end)

log(string.format("loaded (F7 starts/stops), harp position (%.0f, %.0f, %.0f)", cached.X, cached.Y, cached.Z))
