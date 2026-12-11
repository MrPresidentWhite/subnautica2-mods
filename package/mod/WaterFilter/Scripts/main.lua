-- WaterFilter: a Metal Farm without a metal seed works as a water filter.
-- While powered it puts water into the nearest locker whose label contains
-- one of LABELS (e.g. "Wasser" or "Water"), up to LOCKER_RANGE away.
-- The status is shown as the farm's storage title and announced on changes.
-- Host only: items are created on the server and replicated by the game.

-------------------------------------------------------------------------------
-- Settings
-------------------------------------------------------------------------------
local INTERVAL       = 60    -- seconds per water
local MAX_WATER      = 10    -- stop when the locker holds this much water
local LABELS         = { "wasser", "water" } -- locker label must contain one of these (case ignored)
local LOCKER_RANGE   = 5000  -- cm (50 m), keeps a farm from filling another base's locker
local CHECK_INTERVAL = 5     -- seconds between checks
local ANNOUNCE       = true  -- message to all players on status changes
local LANGUAGE       = "auto" -- "auto" = game language, or "de" / "en"
local PLAYER_RANGE   = 20000 -- cm (200 m): "no power" with no player this close = base not fully
                             -- loaded, so the filter pauses quietly instead of announcing it
-------------------------------------------------------------------------------

local WATER_PATH  = "/Game/Data/ItemType/DA_Water_ItemType.DA_Water_ItemType"
local RECIPE_PATH = "/Game/Data/CraftingRecipes/Builder/DA_MetalFarm_Recipe.DA_MetalFarm_Recipe"

local state = {}      -- per farm: { elapsed, status, originalName }
local water = nil
local renamed = false

local function log(msg) print("[WaterFilter] " .. msg .. "\n") end
local function valid(o) return o ~= nil and o:IsValid() end

-- In-game texts. Add a language by copying a block; missing keys fall back to English.
local TEXTS = {
    en = {
        recipe_name = "Water Filter / Metal Farm",
        recipe_desc = "Without a seed: filters water into a locker labelled 'Water' while powered. " ..
                      "With a metal seed: normal Metal Farm. Very high power use.",
        nopower     = "Water filter: no power",
        paused      = "Water filter: paused (nobody nearby)",
        full        = "Water filter: locker full (%d water)",
        running     = "Water filter: %d/%d water, next in %d:%02d",
    },
    de = {
        recipe_name = "Wasserfilter / Metallfarm",
        recipe_desc = "Ohne Samen: filtert mit Strom Wasser in einen Schrank, der mit 'Wasser' beschriftet ist. " ..
                      "Mit Metall-Samen: normale Metallfarm. Sehr hoher Energieverbrauch.",
        nopower     = "Wasserfilter: kein Strom",
        paused      = "Wasserfilter: pausiert (niemand in der Naehe)",
        full        = "Wasserfilter: Schrank voll (%d Wasser)",
        running     = "Wasserfilter: %d/%d Wasser, naechstes in %d:%02d",
    },
}
local lang = nil

local function gameLanguage()
    if LANGUAGE ~= "auto" then return LANGUAGE end
    local ok, code = pcall(function()
        local lib = StaticFindObject("/Script/Engine.Default__KismetInternationalizationLibrary")
        return lib:GetCurrentLanguage():ToString()
    end)
    return ok and code and code:sub(1, 2):lower() or "en"
end

local function T(key)
    if not lang then
        lang = gameLanguage()
        log("language: " .. lang .. (TEXTS[lang] and "" or " (no texts, using en)"))
    end
    return (TEXTS[lang] or TEXTS.en)[key] or TEXTS.en[key]
end

local function load(path)
    local o = StaticFindObject(path)
    if valid(o) then return o end
    o = LoadAsset(path)
    if valid(o) then return o end
end

local function renameRecipe()
    local r = load(RECIPE_PATH)
    if not r then return end
    r.Name = FText(T("recipe_name"))
    r.Description = FText(T("recipe_desc"))
    renamed = true
    log("build menu entry renamed")
end

local function dist2(a, b)
    local dx, dy, dz = a.X - b.X, a.Y - b.Y, a.Z - b.Z
    return dx * dx + dy * dy + dz * dz
end

-- Text fields of the label struct, read by reflection (field names are not public).
local labelFields = nil

local function lockerLabel(l)
    local ugc = l.UGCComponent
    if not valid(ugc) then return "" end
    if not labelFields then
        labelFields = {}
        local st = StaticFindObject("/Script/UWEUserGeneratedContent.UWEPlayerText")
        st:ForEachProperty(function(p)
            local t = p:GetClass():GetFName():ToString()
            if t == "StrProperty" or t == "TextProperty" then
                labelFields[#labelFields + 1] = p:GetFName():ToString()
            end
        end)
    end
    local parts = {}
    ugc.PlayerTexts:ForEach(function(_, e)
        local entry = e:get()
        for _, f in ipairs(labelFields) do
            local ok, v = pcall(function() return entry[f]:ToString() end)
            if ok then parts[#parts + 1] = v end
        end
    end)
    return table.concat(parts, " ")
end

local function nearestLocker(farm)
    local lockers = FindAllOf("SN2Locker")
    if not lockers then return nil end
    local here = farm:K2_GetActorLocation()
    local best, bestD = nil, LOCKER_RANGE * LOCKER_RANGE
    for _, l in ipairs(lockers) do
        if valid(l) and valid(l.Inventory) then
            local d = dist2(here, l:K2_GetActorLocation())
            if d < bestD then
                local ok, label = pcall(lockerLabel, l)
                if ok then
                    label = label:lower()
                    for _, word in ipairs(LABELS) do
                        if label:find(word, 1, true) then best, bestD = l, d; break end
                    end
                end
            end
        end
    end
    return best
end

local function playerNear(farm)
    local here = farm:K2_GetActorLocation()
    for _, pc in ipairs(FindAllOf("PlayerController") or {}) do
        if valid(pc) then
            local pawn = pc.Pawn
            if valid(pawn) and dist2(here, pawn:K2_GetActorLocation()) < PLAYER_RANGE * PLAYER_RANGE then
                return true
            end
        end
    end
    return false
end

local function setTitle(farm, s, text)
    local inv = farm.InventoryComponent
    if not valid(inv) then return end
    if s.originalName == nil then s.originalName = inv.InventoryName:ToString() end
    inv.InventoryName = FText(text)
end

local function setStatus(farm, s, status, title, quiet)
    setTitle(farm, s, title)
    if s.status ~= status then
        s.status = status
        log(farm:GetFName():ToString() .. ": " .. title)
        if ANNOUNCE and not quiet then
            pcall(function()
                local lib = StaticFindObject("/Script/UWEGameplayMessageRuntime.Default__UWEGameplayMessageBPLibrary")
                lib:BroadcastStringMessageToAllPlayers(farm, title)
            end)
        end
    end
end

local function tickFarm(farm)
    if not farm:HasAuthority() then return end
    local key = farm:GetFullName()
    local s = state[key]
    if not s then s = { elapsed = 0 }; state[key] = s end

    -- Only an empty farm with a labelled locker nearby becomes a filter.
    -- Everything else stays a normal Metal Farm and is left untouched.
    local seed = farm:HasMetalSeedLoaded()
    local locker = not seed and nearestLocker(farm)
    if not s.reported then -- one line per farm and session, for troubleshooting
        s.reported = true
        log(string.format("%s: seed=%s, labelled locker in range=%s", farm:GetFName():ToString(),
            tostring(seed), tostring(locker and true or (not seed and false) or "not checked")))
    end
    if not locker then
        s.elapsed = 0
        if s.status then
            setTitle(farm, s, s.originalName)
            log(farm:GetFName():ToString() .. ": back to normal Metal Farm")
            s.status = nil
        end
        return
    end
    if not farm:IsPowered() then
        -- Far from every player the base is only partly loaded and the farm
        -- can look unpowered. Pause quietly then; elapsed time is kept.
        if not playerNear(farm) then return setStatus(farm, s, "paused", T("paused"), true) end
        return setStatus(farm, s, "nopower", T("nopower"))
    end

    local inv = locker.Inventory
    local count = inv:GetItemCountByType(water)
    if count >= MAX_WATER or inv:IsFull() then
        return setStatus(farm, s, "full", string.format(T("full"), count))
    end

    s.elapsed = s.elapsed + CHECK_INTERVAL
    if s.elapsed >= INTERVAL then
        s.elapsed = 0
        if inv:AddItemTypeToInventory(water, 1) then count = count + 1 end
    end
    local left = math.max(0, INTERVAL - s.elapsed)
    setStatus(farm, s, "running", string.format(T("running"),
        count, MAX_WATER, math.floor(left / 60), math.floor(left % 60)))
end

local function tick()
    if not valid(water) then water = load(WATER_PATH); if not water then return end end
    if not renamed then renameRecipe() end
    local farms = FindAllOf("SN2MetalFarm")
    if not farms then return end
    for _, farm in ipairs(farms) do
        if valid(farm) then
            local ok, err = pcall(tickFarm, farm)
            if not ok then log("Error: " .. tostring(err)) end
        end
    end
end

LoopAsync(CHECK_INTERVAL * 1000, function()
    ExecuteInGameThread(function()
        local ok, err = pcall(tick)
        if not ok then log("Error: " .. tostring(err)) end
    end)
    return false
end)

log("loaded")
