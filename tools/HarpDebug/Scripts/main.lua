-- HarpDebug: test helper, NOT part of the PermanentHarp package.
-- Ctrl+F6: teleport the local player to the Goto location data asset below
--     (the game's own Goto cheat is disabled in shipping builds).
-- Logs what it finds so property names can be checked in UE4SS.log.

local TARGET = "DA_Location_Scorpius_TarLake_AxumPOI"
local PATH   = "/Game/Data/GotoLocations/" .. TARGET .. "." .. TARGET

local function log(msg) print("[HarpDebug] " .. msg .. "\n") end

local function loadTarget()
    local obj = StaticFindObject(PATH)
    if obj and obj:IsValid() then return obj end
    obj = LoadAsset(PATH)
    if obj and obj:IsValid() then return obj end
end

local function isVec(v)
    return type(v) == "userdata" and pcall(function() return v.X + v.Y + v.Z end)
end

-- Looks for an FVector or FTransform in the asset's properties (one level deep).
local function findLocation(obj)
    local found
    obj:GetClass():ForEachProperty(function(prop)
        local pname = prop:GetFName():ToString()
        local ptype = prop:GetClass():GetFName():ToString()
        local ok, val = pcall(function() return obj[pname] end)
        log(string.format("  prop %s : %s", pname, ptype))
        if not ok or found then return end
        if isVec(val) then found = val; log("    -> vector") return end
        local okT, t = pcall(function() return val.Translation end)
        if okT and isVec(t) then found = t; log("    -> transform") end
    end)
    return found
end

RegisterKeyBind(Key.F6, { ModifierKey.CONTROL }, function()
    ExecuteInGameThread(function()
        local ok, err = pcall(function()
            local asset = loadTarget()
            if not asset then return log("could not load " .. PATH) end
            log("found " .. asset:GetFullName())
            local loc = findLocation(asset)
            if not loc then return log("no location property found, see props above") end
            local pc = FindFirstOf("PlayerController")
            local pawn = pc and pc:IsValid() and pc.Pawn
            if not pawn or not pawn:IsValid() then return log("no player pawn") end
            local dest = { X = loc.X, Y = loc.Y, Z = loc.Z }
            local moved = pawn:K2_TeleportTo(dest, { Pitch = 0, Yaw = 0, Roll = 0 })
            log(string.format("teleport to (%.0f, %.0f, %.0f): %s", dest.X, dest.Y, dest.Z, tostring(moved)))
        end)
        if not ok then log("Error: " .. tostring(err)) end
    end)
end)

log("loaded (Ctrl+F6 = teleport to " .. TARGET .. ")")
