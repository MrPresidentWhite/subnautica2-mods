-- WaterDebug: test helper, not shipped.
-- Ctrl+F5 writes a dump of the game's inventory / power / item classes, the
-- inventories that exist in the loaded world and the water item type to
-- ue4ss/Mods/WaterDebug/dump.txt, so the water filter mod can be written
-- against real function names.

local PATTERN = "Inventor|Storage|Power|Item|Locker|Container|Processor|MetalFarm|Craft|Recipe|Unlock|StoryGoal|Cheat"
local WATER = "/Game/Data/ItemType/DA_Water_ItemType.DA_Water_ItemType"
local DIR = debug.getinfo(1, "S").source:match("^@(.*[\\/])Scripts[\\/]") or ""

local function name(o) return o:GetFName():ToString() end

local function dumpStruct(out, s)
    s:ForEachProperty(function(p)
        out[#out + 1] = string.format("    prop %s : %s", name(p), name(p:GetClass()))
    end)
end

local function matches(s)
    for word in PATTERN:gmatch("[^|]+") do
        if s:find(word) then return true end
    end
end

local function dump()
    local out = {}
    local classes = {}
    ForEachUObject(function(obj)
        local full = obj:GetFullName()
        local sn2 = full:sub(1, 26) == "Class /Script/Subnautica2."
        local uwe = full:sub(1, 17) == "Class /Script/UWE" and
            (full:find("Inventor") or full:find("Power") or full:find("Appliance") or full:find("Item"))
        if (sn2 and matches(full)) or uwe then
            classes[#classes + 1] = obj
        end
    end)
    out[#out + 1] = "#### CLASSES (" .. #classes .. ")"
    for _, cls in ipairs(classes) do
        local super = cls:GetSuperStruct()
        out[#out + 1] = string.format("== %s : %s", name(cls), super and super:IsValid() and name(super) or "?")
        dumpStruct(out, cls)
        cls:ForEachFunction(function(f)
            local params = {}
            f:ForEachProperty(function(p) params[#params + 1] = name(p) .. ":" .. name(p:GetClass()) end)
            out[#out + 1] = string.format("    func %s(%s)", name(f), table.concat(params, ", "))
        end)
    end

    out[#out + 1] = "#### INSTANCES (inventory-like components and their owners)"
    for _, cls in ipairs(classes) do
        local cname = name(cls)
        if (cname:find("Inventor") or cname:find("Storage") or cname:find("Power") or cname:find("Appliance"))
            and not cname:find("ViewModel") then
            local all = FindAllOf(cname)
            if all then
                out[#out + 1] = string.format("== %s x%d", cname, #all)
                for i = 1, math.min(#all, 40) do
                    local o = all[i]
                    local ok, owner = pcall(function() return o:GetOwner() end)
                    out[#out + 1] = "    " .. o:GetFullName() ..
                        ((ok and owner and owner:IsValid()) and ("  owner=" .. name(owner:GetClass())) or "")
                end
            end
        end
    end

    out[#out + 1] = "#### WATER ITEM TYPE"
    local water = StaticFindObject(WATER)
    if not (water and water:IsValid()) then water = LoadAsset(WATER) end
    if water and water:IsValid() then
        out[#out + 1] = water:GetFullName()
        dumpStruct(out, water:GetClass())
    else
        out[#out + 1] = "could not load " .. WATER
    end

    local f = io.open(DIR .. "dump.txt", "w")
    f:write(table.concat(out, "\n"))
    f:close()
    print("[WaterDebug] dump written: " .. #out .. " lines to " .. DIR .. "dump.txt\n")
end

RegisterKeyBind(Key.F5, { ModifierKey.CONTROL }, function()
    ExecuteInGameThread(function()
        local ok, err = pcall(dump)
        if not ok then print("[WaterDebug] Error: " .. tostring(err) .. "\n") end
    end)
end)

-- Ctrl+F4: unlock the MetalFarm for testing (cheat console is disabled in shipping).
local METALFARM_RECIPE = "/Game/Data/CraftingRecipes/Builder/DA_MetalFarm_Recipe.DA_MetalFarm_Recipe"
local METALFARM_GOALS = {
    "/Game/Data/StoryGoal/Ruins/Databanks/DA_Ruins_MetalFarming_DB_StoryGoal.DA_Ruins_MetalFarming_DB_StoryGoal",
    "/Game/Data/StoryGoal/Investigation/DA_StoryGoal_POI_MetalFarms.DA_StoryGoal_POI_MetalFarms",
}

local function log(msg) print("[WaterDebug] " .. msg .. "\n") end

local function load(path)
    local o = StaticFindObject(path)
    if o and o:IsValid() then return o end
    o = LoadAsset(path)
    if o and o:IsValid() then return o end
end

local function describe(v)
    if type(v) ~= "userdata" then return tostring(v) end
    local ok, s = pcall(function() return v:GetFullName() end)
    if ok then return s end
    ok, s = pcall(function()
        local parts = {}
        v:ForEach(function(_, e)
            local val = e:get()
            local okN, n = pcall(function() return val:GetFullName() end)
            parts[#parts + 1] = okN and n or tostring(val)
        end)
        return "[" .. table.concat(parts, ", ") .. "]"
    end)
    return ok and s or tostring(v)
end

local function unlock()
    local recipe = load(METALFARM_RECIPE)
    if recipe then
        log("recipe " .. recipe:GetFullName())
        recipe:GetClass():ForEachProperty(function(p)
            local pn = name(p)
            local ok, v = pcall(function() return recipe[pn] end)
            log(string.format("  %s : %s = %s", pn, name(p:GetClass()), ok and describe(v) or "?"))
        end)
    else
        log("recipe not found")
    end

    local n = 0
    ForEachUObject(function(obj)
        if name(obj:GetClass()) == "UWECraftingSettings" then
            obj.bUnlockAllRecipes = true
            n = n + 1
            log("bUnlockAllRecipes = true on " .. obj:GetFullName())
        end
    end)
    if n == 0 then log("UWECraftingSettings not found") end

    local pc = FindFirstOf("PlayerController")
    local pawn = pc and pc:IsValid() and pc.Pawn
    if pawn and pawn:IsValid() then
        for _, path in ipairs(METALFARM_GOALS) do
            local goal = load(path)
            if goal then
                local ok, err = pcall(function() pawn:UnlockStoryGoalOnServer(goal) end)
                log((ok and "unlocked " or "unlock failed: " .. tostring(err) .. " ") .. path)
            else
                log("story goal not found " .. path)
            end
        end
    else
        log("no player pawn")
    end
end

RegisterKeyBind(Key.F4, { ModifierKey.CONTROL }, function()
    ExecuteInGameThread(function()
        local ok, err = pcall(unlock)
        if not ok then log("Error: " .. tostring(err)) end
    end)
end)

-- Ctrl+F3: try to put 1 water into the MetalFarm and into the floor locker.
local function tryAdd(label, inv)
    if not (inv and inv:IsValid()) then return log(label .. ": no inventory") end
    local water = load(WATER)
    local before = inv:GetItemCountByType(water)
    local filtered = inv:ItemIsFiltered(water)
    local ok, added = pcall(function() return inv:AddItemTypeToInventory(water, 1) end)
    log(string.format("%s: filtered=%s full=%s added=%s count %d -> %d", label, tostring(filtered),
        tostring(inv:IsFull()), ok and tostring(added) or ("error " .. tostring(added)),
        before, inv:GetItemCountByType(water)))
end

local function addTest()
    local farm = FindFirstOf("SN2MetalFarm")
    if farm and farm:IsValid() then
        log(string.format("MetalFarm powered=%s seed=%s grown=%s", tostring(farm:IsPowered()),
            tostring(farm:HasMetalSeedLoaded()), tostring(farm:IsFullyGrown())))
        tryAdd("MetalFarm", farm.InventoryComponent)
    else
        log("no MetalFarm loaded")
    end
    local locker = FindFirstOf("BP_Locker_Floor_C")
    tryAdd("FloorLocker", locker and locker:IsValid() and locker.Inventory)
end

RegisterKeyBind(Key.F3, { ModifierKey.CONTROL }, function()
    ExecuteInGameThread(function()
        local ok, err = pcall(addTest)
        if not ok then log("Error: " .. tostring(err)) end
    end)
end)

-- Ctrl+F2: find message functions and the MetalFarm's text sources.
local MSG_FUNCS = {
    DisplayUserHelpMessage = 1, DisplayUserWarningMessage = 1, ShowNotification = 1,
    ShowNewNotification = 1, SendNotificationToPlayers = 1, BroadcastStringMessageToAllPlayers = 1,
    DisplayAcquiredNotification = 1, ShowPrompt = 1, ShowTutorialPrompt = 1, AddRadioMessage = 1,
}

local function textValue(obj, pn)
    local ok, v = pcall(function() return obj[pn]:ToString() end)
    return ok and v or "?"
end

local function textProps(label, obj)
    obj:GetClass():ForEachProperty(function(p)
        local t = name(p:GetClass())
        if t == "TextProperty" or t == "StrProperty" or t == "NameProperty" then
            log(string.format("  %s.%s (%s) = %s", label, name(p), t, textValue(obj, name(p))))
        end
    end)
end

local RENAME_ASSETS = {
    "/Game/Data/CraftingRecipes/Builder/DA_MetalFarm_Recipe.DA_MetalFarm_Recipe",
    "/Game/Data/BaseBuilding/BuilderActions/WorldObjects/DA_MetalFarm_ConstructData.DA_MetalFarm_ConstructData",
}

local function renameTest()
    for _, path in ipairs(RENAME_ASSETS) do
        local a = load(path)
        if a then
            a:GetClass():ForEachProperty(function(p)
                if name(p:GetClass()) == "TextProperty" then
                    local pn = name(p)
                    local v = textValue(a, pn)
                    log(string.format("  %s.%s = %s", name(a), pn, v))
                    if v:lower():find("metal") then
                        a[pn] = FText("Wasserfilter / " .. v)
                        log("    renamed -> " .. textValue(a, pn))
                    end
                end
            end)
        else
            log("not found " .. path)
        end
    end
end

local function findTexts()
    local okR, errR = pcall(renameTest)
    if not okR then log("rename error: " .. tostring(errR)) end
    ForEachUObject(function(obj)
        if name(obj:GetClass()) == "Function" and MSG_FUNCS[name(obj)] then
            local params = {}
            obj:ForEachProperty(function(p) params[#params + 1] = name(p) .. ":" .. name(p:GetClass()) end)
            log("func " .. obj:GetFullName() .. "(" .. table.concat(params, ", ") .. ")")
        end
    end)
    local farm = FindFirstOf("SN2MetalFarm")
    if not (farm and farm:IsValid()) then return log("no MetalFarm loaded") end
    log("MetalFarm actor " .. farm:GetFullName())
    textProps("actor", farm)
    ForEachUObject(function(obj)
        local ok, outer = pcall(function() return obj:GetOuter() end)
        if ok and outer and outer:IsValid() and outer:GetAddress() == farm:GetAddress() then
            log(" component " .. name(obj) .. " : " .. name(obj:GetClass()))
            textProps(name(obj), obj)
        end
    end)
end

-- Logs every text of player lockers (actor, UGCComponent, sub-objects) to find the label.
local function lockerLabels()
    for _, l in ipairs(FindAllOf("SN2Locker") or {}) do
        if l:IsValid() and not l:GetFullName():find("WorldSupply") then
            log("locker " .. name(l) .. " : " .. name(l:GetClass()))
            textProps("actor", l)
            ForEachUObject(function(obj)
                local ok, outer = pcall(function() return obj:GetOuter() end)
                if ok and outer and outer:IsValid() and outer:GetAddress() == l:GetAddress() then
                    textProps(name(obj), obj)
                end
            end)
            local ugc = l.UGCComponent
            if ugc and ugc:IsValid() then
                log("  UGCComponent " .. name(ugc:GetClass()))
                ugc:GetClass():ForEachProperty(function(p)
                    local pn = name(p)
                    local ok, v = pcall(function() return ugc[pn] end)
                    log(string.format("    ugc.%s : %s = %s", pn, name(p:GetClass()), ok and describe(v) or "?"))
                end)
                ugc:GetClass():ForEachFunction(function(f)
                    local params = {}
                    f:ForEachProperty(function(p) params[#params + 1] = name(p) .. ":" .. name(p:GetClass()) end)
                    log("    ugc func " .. name(f) .. "(" .. table.concat(params, ", ") .. ")")
                end)
            end
            local okW, w = pcall(function() return l.LabelWidget:GetUserWidgetObject() end)
            if okW and w and w:IsValid() then
                log("  label widget " .. name(w:GetClass()))
                ForEachUObject(function(obj)
                    if name(obj:GetClass()) == "TextBlock" then
                        local okO, o = pcall(function() return obj:GetOuter():GetOuter() end)
                        if okO and o and o:IsValid() and o:GetAddress() == w:GetAddress() then
                            log("    TextBlock " .. name(obj) .. " = " .. textValue(obj, "Text"))
                        end
                    end
                end)
            else
                log("  no label widget object")
            end
        end
    end
end

RegisterKeyBind(Key.F2, { ModifierKey.CONTROL }, function()
    ExecuteInGameThread(function()
        local ok, err = pcall(lockerLabels)
        if not ok then log("Error: " .. tostring(err)) end
    end)
end)

print("[WaterDebug] loaded (Ctrl+F5 dump, Ctrl+F4 unlock MetalFarm, Ctrl+F3 add water, Ctrl+F2 texts)\n")
