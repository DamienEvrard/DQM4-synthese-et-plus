local MOD = "MetalSlimeTracker"
local VERSION = "0.7.1-alpha"
local ROOT = "ue4ss/Mods/MetalSlimeTracker/Scripts/"
for _, dir in ipairs({ ROOT, "Mods/MetalSlimeTracker/Scripts/", "ue4ss/Mods/ModHub/Scripts/", "Mods/ModHub/Scripts/" }) do
    package.path = dir .. "?.lua;" .. dir .. "?/init.lua;" .. package.path
end

local function log(fmt, ...)
    local ok, msg = pcall(string.format, fmt, ...)
    print("[" .. MOD .. "] " .. (ok and msg or tostring(fmt)) .. "\n")
end

local okConfig, config = pcall(require, "tracker.config")
local okScan, scanner = pcall(require, "tracker.scanner")
local okDirection, direction = pcall(require, "tracker.direction")
local okHud, hud = pcall(require, "tracker.hud")
if not okConfig or not okScan or not okDirection or not okHud then
    log("Startup failed loading Lua modules: config=%s scanner=%s direction=%s hud=%s", tostring(okConfig), tostring(okScan), tostring(okDirection), tostring(okHud))
    return
end

local settings = config.load()
settings.scan_frames = settings.scan_frames or 30
settings.debug = settings.debug == true
settings.hud_enabled = true
settings.show_direction = true
settings.show_distance = true
settings.show_species = true

local okHub, hub = pcall(require, "modhub.client")
local hubReady, hubActive = false, true
if okHub and type(hub) == "table" and type(hub.register) == "function" then
    local okRegister, registerErr = pcall(function()
        hub.register{
            protocol = 1,
            id = "MetalSlimeTracker",
            name = "Metal Slime Tracker",
            version = VERSION,
            description = "Repère les monstres métalliques chargés et affiche leur icône, direction et distance.",
            onlineSafe = true,
            tabs = { "Détection", "HUD" },
            options = {
                { id = "scan_frames", tab = "Détection", label = "Fréquence du scan", kind = "range", min = 5, max = 120, step = 5, default = 30,
                  fmt = { "num" }, help = "Nombre de frames entre deux recherches. Plus bas = actualisation plus fréquente." },
                { id = "debug", tab = "Détection", label = "Journal détaillé", kind = "bool", default = false,
                  help = "Active les messages de diagnostic dans UE4SS.log." },
                { id = "hud_enabled", tab = "HUD", label = "Afficher l'indicateur", kind = "bool", default = true,
                  help = "Active ou masque l'indicateur sous la mini-carte." },
                { id = "show_direction", tab = "HUD", label = "Afficher la direction", kind = "bool", default = true,
                  help = "Affiche la flèche indiquant la direction du monstre." },
                { id = "show_distance", tab = "HUD", label = "Afficher la distance", kind = "bool", default = true,
                  help = "Affiche la distance en mètres jusqu'à la cible." },
                { id = "show_species", tab = "HUD", label = "Afficher l'espèce", kind = "bool", default = true,
                  help = "Affiche l’icône du monstre métallique ciblé." },
            },
            presets = {
                { name = "Par défaut", values = {} },
                { name = "Scan rapide", values = { scan_frames = 10 } },
                { name = "HUD minimal", values = { show_species = false } },
            },
        }
    end)
    if okRegister then
        hub.onApply(function(values, active, changed, first)
            values = values or {}
            settings.scan_frames = math.max(5, math.min(120, tonumber(values.scan_frames) or 30))
            settings.debug = values.debug == true
            settings.hud_enabled = values.hud_enabled ~= false
            settings.show_direction = values.show_direction ~= false
            settings.show_distance = values.show_distance ~= false
            settings.show_species = values.show_species ~= false
            hubReady, hubActive = true, active == true
            if not hubActive then pcall(hud.update, nil, nil, { enabled = false }) end
            if first then
                log("Mod Hub connected; active=%s; scan_frames=%d", tostring(hubActive), settings.scan_frames)
            elseif changed and settings.debug then
                log("Mod Hub settings updated; scan_frames=%d; HUD=%s", settings.scan_frames, tostring(settings.hud_enabled))
            end
        end)
        log("Mod Hub integration registered.")
    else
        log("Mod Hub registration failed: %s; using config.ini defaults.", tostring(registerErr))
        okHub = false
    end
else
    log("Mod Hub not found; running with config.ini defaults. Install/enable Mod Hub to edit settings in-game.")
    okHub = false
end

log("v%s loaded. Unlimited range: nearest currently loaded wild metal monster.", VERSION)
log("Use Mod Hub (F4) > Metal Slime Tracker to edit detection and HUD settings.")

local frame, lastLine, lastError, lastPlayerLine, wasActive = 0, nil, nil, nil, true
LoopInGameThreadAfterFrames(1, function()
    if okHub and type(hub.tick) == "function" then pcall(hub.tick) end
    frame = frame + 1

    if okHub and hubReady then
        local activeNow = hubActive
        if type(hub.isActive) == "function" then
            local okActive, value = pcall(hub.isActive)
            if okActive then activeNow = value == true end
        end
        if not activeNow then
            if wasActive then pcall(hud.update, nil, nil, { enabled = false }) end
            wasActive = false
            return false
        end
        if not wasActive then pcall(hud.reset); wasActive = true end
    end

    if frame % settings.scan_frames ~= 0 then return false end
    local ok, result = pcall(function() return scanner.find_targets(settings) end)
    if not ok then
        local err = tostring(result)
        if err ~= lastError then log("scan error: %s", err); lastError = err end
        return false
    end
    lastError = nil

    if not result.player then
        pcall(hud.update, nil, nil, { enabled = settings.hud_enabled })
        local line = "Player Pawn not available yet; waiting for field player."
        if line ~= lastLine then log(line); lastLine = line end
        return false
    end

    local playerLine = string.format("Player Pawn found: %s via %s | controller=%s | pos=(%.0f, %.0f, %.0f)",
        result.player.class_name or "?", result.player.source or "?", result.player.controller_class or "?",
        result.player.position.x, result.player.position.y, result.player.position.z or 0)
    if settings.debug and playerLine ~= lastPlayerLine then log("%s", playerLine); lastPlayerLine = playerLine end

    local target = direction.closest(result.player, result.targets)
    local bearing = target and direction.relative_bearing(result.player, target) or nil
    pcall(hud.update, target, bearing, {
        enabled = settings.hud_enabled,
        show_direction = settings.show_direction,
        show_distance = settings.show_distance,
        show_species = settings.show_species,
    })

    local line
    if not target then
        line = string.format("No metal target found in loaded world. FieldEnemyComponents owners=%d | Metal counts: slime=%d liquid=%d king=%d", result.inspected or 0, result.counts.slime or 0, result.counts.liquid or 0, result.counts.king or 0)
    else
        line = string.format("TARGET %s | %.0f cm | %s %s | class=%s", target.species, target.distance, bearing.label, bearing.arrow, target.class_name)
    end
    if settings.debug and line ~= lastLine then log("%s", line); lastLine = line end
    return false
end)
