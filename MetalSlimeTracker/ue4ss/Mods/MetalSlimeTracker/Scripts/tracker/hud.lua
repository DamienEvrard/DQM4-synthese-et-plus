-- MetalSlimeTracker: lightweight independent target indicator attached to the field minimap.
-- The minimap class and layout measurements are based on technical details supplied by the user.
-- This module creates its own UMG widget; it does not include Metal Detector source or assets.
local M = {}

local MINIMAP_CLASS = "W_FieldMiniMap_01_C"
local MAP_SIZE = 884
local RING_BOTTOM = 779
local FONT_SIZE = 38
local ICON_SIZE = 64
local COLLAPSED, HIT_TEST_INVISIBLE = 1, 3

local ICONS = {
    slime = "/Game/2D/Texture/Icon/IconMonster/IconMons_M000_02_MetalSlime.IconMons_M000_02_MetalSlime",
    liquid = "/Game/2D/Texture/Icon/IconMonster/IconMons_M084_01_HagureMetal.IconMons_M084_01_HagureMetal",
    king = "/Game/2D/Texture/Icon/IconMonster/IconMons_M011_01_MetalKing.IconMons_M011_01_MetalKing",
}
local icon_cache = {}

local state = { host = nil, root = nil, widget = nil, slot = nil, text = nil, icon = nil, icon_box = nil, last = nil, last_error = nil }

local function valid(o)
    if o == nil then return false end
    local ok, result = pcall(function() return o:IsValid() end)
    return ok and result == true
end

local function safe_name(o)
    local ok, value = pcall(function() return o:GetFName():ToString() end)
    return ok and type(value) == "string" and value or "?"
end

local function class_name(o)
    local ok, value = pcall(function() return o:GetClass():GetFName():ToString() end)
    return ok and type(value) == "string" and value or "?"
end

local function same_object(a, b)
    if not valid(a) or not valid(b) then return false end
    local okA, aa = pcall(function() return a:GetAddress() end)
    local okB, bb = pcall(function() return b:GetAddress() end)
    return okA and okB and aa ~= nil and aa == bb
end

local function minimap_root(widget)
    if not valid(widget) then return nil end
    local okTree, tree = pcall(function() return widget.WidgetTree end)
    if not okTree or not valid(tree) then return nil end
    local okRoot, root = pcall(function() return tree.RootWidget end)
    if not okRoot or not valid(root) or class_name(root) ~= "CanvasPanel" then return nil end
    return root, tree
end

local function find_minimap()
    local ok, widgets = pcall(FindAllOf, MINIMAP_CLASS)
    if not ok or type(widgets) ~= "table" then return nil end
    local fallback
    for _, widget in ipairs(widgets) do
        if valid(widget) and not safe_name(widget):find("^Default__") then
            if minimap_root(widget) then
                local visibleOk, visible = pcall(function() return widget:IsVisible() end)
                if visibleOk and visible == true then return widget end
                fallback = fallback or widget
            end
        end
    end
    return fallback
end

local function construct(className, tree)
    local path = "/Script/UMG." .. className
    local okClass, class = pcall(StaticFindObject, path)
    if not okClass or not valid(class) then error("UMG class unavailable: " .. className) end
    local widget = StaticConstructObject(class, tree)
    if not valid(widget) then error("UMG widget construction failed: " .. className) end
    return widget
end

local function clear_refs()
    state.host, state.root, state.widget, state.slot, state.text, state.icon, state.icon_box, state.last = nil, nil, nil, nil, nil, nil, nil, nil
end

local function game_icon(species_id)
    local path = ICONS[species_id]
    if not path then return nil end
    local cached = icon_cache[species_id]
    if valid(cached) then return cached end
    local ok, texture = pcall(StaticFindObject, path)
    if not ok or not valid(texture) then
        ok, texture = pcall(LoadAsset, path)
    end
    if ok and valid(texture) then
        icon_cache[species_id] = texture
        return texture
    end
    return nil
end

local function is_attached()
    if not (valid(state.host) and valid(state.widget)) then return false end
    local root = minimap_root(state.host)
    if not root then return false end
    local okCount, count = pcall(function() return root:GetChildrenCount() end)
    if not okCount or type(count) ~= "number" then return false end
    local okAddr, address = pcall(function() return state.widget:GetAddress() end)
    if not okAddr then return false end
    for i = 0, count - 1 do
        local okChild, child = pcall(function() return root:GetChildAt(i) end)
        if okChild and valid(child) then
            local childOk, childAddress = pcall(function() return child:GetAddress() end)
            if childOk and childAddress == address then return true end
        end
    end
    return false
end

local function attach(host)
    local root, tree = minimap_root(host)
    if not root then return false, "minimap widget tree/root canvas unavailable" end
    local row = construct("HorizontalBox", tree)
    local icon = construct("Image", tree)
    local icon_box = construct("SizeBox", tree)
    icon_box:SetWidthOverride(ICON_SIZE)
    icon_box:SetHeightOverride(ICON_SIZE)
    icon_box:SetContent(icon)
    pcall(function() row:AddChildToHorizontalBox(icon_box):SetVerticalAlignment(2) end)

    local label = construct("TextBlock", tree)
    pcall(function()
        local font = label.Font
        font.Size = FONT_SIZE
        pcall(function()
            font.OutlineSettings.OutlineSize = 3
            font.OutlineSettings.OutlineColor = { R = 0.0, G = 0.0, B = 0.0, A = 0.95 }
        end)
        label:SetFont(font)
    end)
    pcall(function()
        label:SetColorAndOpacity({ SpecifiedColor = { R = 1.0, G = 1.0, B = 1.0, A = 1.0 }, ColorUseRule = 0 })
        label:SetShadowOffset({ X = 2.0, Y = 2.0 })
        label:SetShadowColorAndOpacity({ R = 0.0, G = 0.0, B = 0.0, A = 0.8 })
        label:SetJustification(1)
    end)
    pcall(function() row:AddChildToHorizontalBox(label):SetVerticalAlignment(2) end)
    local slot = root:AddChildToCanvas(row)
    if not valid(slot) then return false, "could not add target label to minimap canvas" end
    -- Place the label in the unused strip immediately below the minimap ring.
    local y = (RING_BOTTOM + MAP_SIZE) / 2 - MAP_SIZE / 2
    pcall(function()
        slot:SetAnchors({ Minimum = { X = 0.5, Y = 0.5 }, Maximum = { X = 0.5, Y = 0.5 } })
        slot:SetAlignment({ X = 0.5, Y = 0.5 })
        slot:SetAutoSize(true)
        slot:SetPosition({ X = 0.0, Y = y })
        slot:SetZOrder(100)
        label:SetVisibility(COLLAPSED)
    end)
    state.host, state.root, state.widget, state.slot, state.text, state.icon, state.icon_box = host, root, row, slot, label, icon, icon_box
    print("[MetalSlimeTracker] Target indicator attached to minimap " .. safe_name(host) .. "\n")
    return true
end

local function ensure()
    if state.widget and not is_attached() then clear_refs() end
    local host = find_minimap()
    if state.widget and (not host or same_object(host, state.host)) then return true end
    if not host then return false end
    clear_refs()
    local ok, attached, reason = pcall(attach, host)
    if not ok or not attached then
        local message = tostring(ok and reason or attached)
        if message ~= state.last_error then
            print("[MetalSlimeTracker] HUD attach unavailable: " .. message .. "\n")
            state.last_error = message
        end
        clear_refs()
        return false
    end
    state.last_error = nil
    return true
end

function M.update(target, bearing, options)
    options = options or {}
    if options.enabled == false then
        if state.widget and valid(state.widget) then
            pcall(function() state.widget:SetVisibility(COLLAPSED) end)
        end
        state.last = ""
        return
    end
    if not ensure() or not is_attached() then return end

    -- No target means no HUD element at all (including the icon's default brush).
    if not target or not bearing then
        if state.last ~= "" then
            state.last = ""
            pcall(function() state.widget:SetVisibility(COLLAPSED) end)
        end
        return
    end

    local parts = {}
    if options.show_direction ~= false then parts[#parts + 1] = bearing.arrow or "?" end
    if options.show_distance ~= false then
        local distance = math.floor((target.distance or 0) / 100 + 0.5)
        parts[#parts + 1] = tostring(distance) .. "m"
    end
    local line = table.concat(parts, "  ")
    local species_icon = options.show_species ~= false and game_icon(target.species_id) or nil

    -- If every display option is disabled (or the requested icon cannot be loaded),
    -- keep the HUD completely hidden instead of leaving an empty/white UMG brush.
    if line == "" and not species_icon then
        if state.last ~= "" then state.last = "" end
        pcall(function() state.widget:SetVisibility(COLLAPSED) end)
        return
    end

    local icon_key = species_icon and target.species_id or "none"
    local cache_key = line .. "|" .. icon_key
    if cache_key ~= state.last then
        state.last = cache_key
        pcall(function()
            state.text:SetText(FText(line))
            state.text:SetVisibility(line ~= "" and HIT_TEST_INVISIBLE or COLLAPSED)
            if species_icon then
                state.icon:SetBrushResourceObject(species_icon)
                state.icon:SetVisibility(HIT_TEST_INVISIBLE)
                state.icon_box:SetVisibility(HIT_TEST_INVISIBLE)
            else
                state.icon:SetVisibility(COLLAPSED)
                state.icon_box:SetVisibility(COLLAPSED)
            end
            state.widget:SetVisibility(HIT_TEST_INVISIBLE)
        end)
    else
        -- Reassert visibility every update: game UI transitions can hide child widgets
        -- without changing the displayed text or target species.
        pcall(function()
            state.text:SetVisibility(line ~= "" and HIT_TEST_INVISIBLE or COLLAPSED)
            state.icon:SetVisibility(species_icon and HIT_TEST_INVISIBLE or COLLAPSED)
            state.icon_box:SetVisibility(species_icon and HIT_TEST_INVISIBLE or COLLAPSED)
            state.widget:SetVisibility(HIT_TEST_INVISIBLE)
        end)
    end
end

function M.reset()
    -- Do not dereference old widgets here: a map transition may already have freed them.
    clear_refs()
end

return M
