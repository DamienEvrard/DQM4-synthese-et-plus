-- MetalSlimeTracker: locate wild metal monsters through FieldEnemyComponent.
-- The component/owner relationship and species prefixes are based on the
-- scan.lua information supplied by the user; this implementation is standalone.
local direction = require("tracker.direction")
local M = {}

M.SPECIES = {
    { id = "slime", name = "Gluant de métal", prefix = "BP_M000_02_MetalSlime" },
    { id = "liquid", name = "Gluant de mercure", prefix = "BP_M084_01_HagureMetal" },
    { id = "king", name = "Roi gluant de métal", prefix = "BP_M011_01_MetalKing" },
}

local function valid(obj)
    if obj == nil then return false end
    local ok, result = pcall(function() return obj:IsValid() end)
    return ok and result == true
end

local function actor_name(obj)
    local ok, name = pcall(function() return obj:GetFName():ToString() end)
    if ok and type(name) == "string" then return name end
    local ok2, full = pcall(function() return obj:GetFullName() end)
    if ok2 and type(full) == "string" then return full end
    return nil
end

local function species_for(name)
    if type(name) ~= "string" or name:find("^Default__") then return nil end
    for _, species in ipairs(M.SPECIES) do
        if name:sub(1, #species.prefix) == species.prefix then return species end
    end
    return nil
end

local function safe_class_name(obj)
    local ok, name = pcall(function() return obj:GetClass():GetFName():ToString() end)
    return ok and type(name) == "string" and name or "?"
end

local function player_record(pawn, controller, source)
    if not valid(pawn) then return nil end
    local pos = direction.position(pawn)
    if not pos then return nil end
    local yaw = direction.yaw(pawn)
    local class_name = safe_class_name(pawn)
    local controller_name = controller and safe_class_name(controller) or "?"
    return {
        object = pawn,
        controller = controller,
        position = pos,
        yaw = yaw,
        class_name = class_name,
        controller_class = controller_name,
        source = source,
    }
end

-- The controlled Pawn is the authoritative player actor. Do not guess its
-- Blueprint class: UEHelpers resolves the local PlayerController and its Pawn.
local function find_player()
    local okHelpers, helpers = pcall(require, "UEHelpers")
    if okHelpers and type(helpers) == "table" then
        local okController, controller = pcall(function()
            if type(helpers.GetPlayerController) == "function" then
                return helpers:GetPlayerController()
            end
            return nil
        end)
        if okController and valid(controller) then
            local okPawn, pawn = pcall(function() return controller.Pawn end)
            if okPawn and valid(pawn) then
                local record = player_record(pawn, controller, "UEHelpers.PlayerController.Pawn")
                if record then return record end
            end
            -- Some UE builds expose Pawn through GetPawn rather than a readable property.
            local okGetPawn, pawn2 = pcall(function() return controller:GetPawn() end)
            if okGetPawn and valid(pawn2) then
                local record = player_record(pawn2, controller, "UEHelpers.PlayerController:GetPawn")
                if record then return record end
            end
        end
    end

    -- Fallback for games where UEHelpers cannot resolve the local controller.
    for _, controller_class in ipairs({ "PlayerController", "Controller" }) do
        local ok, controllers = pcall(FindAllOf, controller_class)
        if ok and type(controllers) == "table" then
            for _, controller in ipairs(controllers) do
                if valid(controller) then
                    local okPawn, pawn = pcall(function() return controller.Pawn end)
                    if okPawn and valid(pawn) then
                        local record = player_record(pawn, controller, "FindAllOf(" .. controller_class .. ").Pawn")
                        if record then return record end
                    end
                end
            end
        end
    end
    return nil
end

function M.find_targets(settings)
    local player = find_player()
    local targets, counts, seen = {}, { slime = 0, liquid = 0, king = 0 }, {}
    local ok, components = pcall(FindAllOf, "FieldEnemyComponent")
    local inspected = 0

    if ok and type(components) == "table" then
        for _, component in ipairs(components) do
            if valid(component) then
                local owner_ok, owner = pcall(function() return component:GetOwner() end)
                if owner_ok and valid(owner) then
                    local name = actor_name(owner)
                    if name and not seen[name] then
                        seen[name] = true
                        inspected = inspected + 1
                        local species = species_for(name)
                        if species then
                            counts[species.id] = counts[species.id] + 1
                            local pos = direction.position(owner)
                            if pos then
                                targets[#targets + 1] = {
                                    object = owner,
                                    position = pos,
                                    species = species.name,
                                    species_id = species.id,
                                    class_name = name,
                                }
                            end
                        end
                    end
                end
            end
        end
    end

    return { player = player, targets = targets, inspected = inspected, counts = counts,
             component_scan_ok = ok and type(components) == "table" }
end

return M
