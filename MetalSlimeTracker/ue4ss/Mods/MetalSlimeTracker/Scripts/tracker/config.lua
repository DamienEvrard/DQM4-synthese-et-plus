local M = {}

local DEFAULTS = {
    scan_frames = 30,
    debug = true,
    -- Still to be confirmed in-game: player actor class names.
    player_classes = {
        "BP_PlayerCharacter_C", "BP_Player_C", "PlayerCharacter_C", "PlayerPawn_C", "BP_Hero_C"
    },
}

local function split_csv(s)
    local out = {}
    for item in string.gmatch(s or "", "[^,]+") do
        item = item:gsub("^%s+", ""):gsub("%s+$", "")
        if item ~= "" then out[#out + 1] = item end
    end
    return out
end

function M.load()
    local cfg = {}
    for k, v in pairs(DEFAULTS) do cfg[k] = v end
    local path = "ue4ss/Mods/MetalSlimeTracker/config.ini"
    local f = io.open(path, "r")
    if not f then return cfg end
    for line in f:lines() do
        local key, value = line:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        if key and value and value ~= "" then
            if key == "scan_frames" then cfg.scan_frames = math.max(5, tonumber(value) or cfg.scan_frames)
            elseif key == "debug" then cfg.debug = value:lower() == "true"
            elseif key == "player_classes" then cfg.player_classes = split_csv(value)
            end
        end
    end
    f:close()
    return cfg
end

return M
