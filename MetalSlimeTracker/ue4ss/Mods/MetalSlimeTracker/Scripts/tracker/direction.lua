local M = {}

local function safe_call(obj, method)
    if not obj then return nil end
    local ok, value = pcall(function() return obj[method](obj) end)
    if ok then return value end
    return nil
end

local function number(v)
    local ok, n = pcall(function() return tonumber(v) end)
    return ok and n or nil
end

function M.position(actor)
    -- K2_GetActorLocation is the Blueprint-callable API documented for UE4SS;
    -- retain GetActorLocation as a compatibility fallback.
    local v = safe_call(actor, "K2_GetActorLocation") or safe_call(actor, "GetActorLocation")
    if not v then return nil end
    local ok, x, y, z = pcall(function()
        return number(v.X), number(v.Y), number(v.Z)
    end)
    if not ok or not x or not y then return nil end
    return { x = x, y = y, z = z or 0 }
end

function M.yaw(actor)
    local r = safe_call(actor, "K2_GetActorRotation") or safe_call(actor, "GetActorRotation")
    if not r then return 0 end
    local ok, yaw = pcall(function() return number(r.Yaw) end)
    return ok and yaw or 0
end

function M.distance(a, b)
    local dx, dy, dz = b.x - a.x, b.y - a.y, (b.z or 0) - (a.z or 0)
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function atan2(y, x)
    if math.atan2 then return math.atan2(y, x) end
    if x > 0 then return math.atan(y / x) end
    if x < 0 and y >= 0 then return math.atan(y / x) + math.pi end
    if x < 0 and y < 0 then return math.atan(y / x) - math.pi end
    if x == 0 and y > 0 then return math.pi / 2 end
    if x == 0 and y < 0 then return -math.pi / 2 end
    return 0
end

function M.relative_bearing(player, target)
    local dx, dy = target.position.x - player.position.x, target.position.y - player.position.y
    -- Unreal coordinates: X/Y plane; subtract player yaw so 0° means straight ahead.
    local world = math.deg(atan2(dy, dx))
    local rel = (world - (player.yaw or 0) + 360) % 360
    local labels = { "DEVANT", "AVANT-DROITE", "DROITE", "ARRIERE-DROITE", "DERRIERE", "ARRIERE-GAUCHE", "GAUCHE", "AVANT-GAUCHE" }
    local arrows = { "↑", "↗", "→", "↘", "↓", "↙", "←", "↖" }
    local index = (math.floor((rel + 22.5) / 45) % 8) + 1
    return { degrees = rel, label = labels[index], arrow = arrows[index] }
end

-- Select the nearest target among every currently instantiated wild monster.
-- There is deliberately no distance cutoff: a target can be tracked from
-- anywhere in the currently loaded world/streaming cells.
function M.closest(player, targets)
    local best
    for _, target in ipairs(targets or {}) do
        local d = M.distance(player.position, target.position)
        if not best or d < best.distance then
            best = target
            best.distance = d
        end
    end
    return best
end

return M
