--[[
    Silencio UI Library
    Created by Hush
    Rewritten for Roblox (LocalScript / ModuleScript)
]]

-- Services
local uis = game:GetService("UserInputService")
local players = game:GetService("Players")
local ws = game:GetService("Workspace")
local http_service = game:GetService("HttpService")
local gui_service = game:GetService("GuiService")
local tween_service = game:GetService("TweenService")
local coregui = game:GetService("CoreGui")

-- Aliases
local vec2 = Vector2.new
local vec3 = Vector3.new
local dim2 = UDim2.new
local dim = UDim.new
local rect = Rect.new
local cfr = CFrame.new
local color = Color3.new
local rgb = Color3.fromRGB
local hex = Color3.fromHex
local hsv = Color3.fromHSV
local rgbseq = ColorSequence.new
local rgbkey = ColorSequenceKeypoint.new
local numseq = NumberSequence.new
local numkey = NumberSequenceKeypoint.new
local dim_offset = UDim2.fromOffset

local camera = ws.CurrentCamera
local lp = players.LocalPlayer
local mouse = lp:GetMouse()
local gui_offset = gui_service:GetGuiInset().Y

local floor = math.floor
local clamp = math.clamp
local insert = table.insert
local find = table.find
local remove = table.remove
local concat = table.concat

-- Library
local library = {
    flags = {},
    config_flags = {},
    connections = {},
    notifications = { notifs = {} },
    configs = {},
    current_open = nil,
    cache = nil,
}

library.__index = library

local themes = {
    preset = {
        accent = rgb(120, 190, 255), -- light blue
    },
    utility = {
        accent = {
            BackgroundColor3 = {},
            TextColor3 = {},
            ImageColor3 = {},
            ScrollBarImageColor3 = {},
        },
    },
}

local keys = {
    [Enum.KeyCode.LeftShift] = "LS",
    [Enum.KeyCode.RightShift] = "RS",
    [Enum.KeyCode.LeftControl] = "LC",
    [Enum.KeyCode.RightControl] = "RC",
    [Enum.KeyCode.Insert] = "INS",
    [Enum.KeyCode.Backspace] = "BS",
    [Enum.KeyCode.Return] = "Ent",
    [Enum.KeyCode.LeftAlt] = "LA",
    [Enum.KeyCode.RightAlt] = "RA",
    [Enum.KeyCode.CapsLock] = "CAPS",
    [Enum.KeyCode.One] = "1",
    [Enum.KeyCode.Two] = "2",
    [Enum.KeyCode.Three] = "3",
    [Enum.KeyCode.Four] = "4",
    [Enum.KeyCode.Five] = "5",
    [Enum.KeyCode.Six] = "6",
    [Enum.KeyCode.Seven] = "7",
    [Enum.KeyCode.Eight] = "8",
    [Enum.KeyCode.Nine] = "9",
    [Enum.KeyCode.Zero] = "0",
    [Enum.KeyCode.KeypadOne] = "Num1",
    [Enum.KeyCode.KeypadTwo] = "Num2",
    [Enum.KeyCode.KeypadThree] = "Num3",
    [Enum.KeyCode.KeypadFour] = "Num4",
    [Enum.KeyCode.KeypadFive] = "Num5",
    [Enum.KeyCode.KeypadSix] = "Num6",
    [Enum.KeyCode.KeypadSeven] = "Num7",
    [Enum.KeyCode.KeypadEight] = "Num8",
    [Enum.KeyCode.KeypadNine] = "Num9",
    [Enum.KeyCode.KeypadZero] = "Num0",
    [Enum.KeyCode.Minus] = "-",
    [Enum.KeyCode.Equals] = "=",
    [Enum.KeyCode.Tilde] = "~",
    [Enum.KeyCode.LeftBracket] = "[",
    [Enum.KeyCode.RightBracket] = "]",
    [Enum.KeyCode.RightParenthesis] = ")",
    [Enum.KeyCode.LeftParenthesis] = "(",
    [Enum.KeyCode.Semicolon] = ";",
    [Enum.KeyCode.Quote] = "'",
    [Enum.KeyCode.BackSlash] = "\\",
    [Enum.KeyCode.Comma] = ",",
    [Enum.KeyCode.Period] = ".",
    [Enum.KeyCode.Slash] = "/",
    [Enum.KeyCode.Asterisk] = "*",
    [Enum.KeyCode.Plus] = "+",
    [Enum.KeyCode.Backquote] = "`",
    [Enum.UserInputType.MouseButton1] = "MB1",
    [Enum.UserInputType.MouseButton2] = "MB2",
    [Enum.UserInputType.MouseButton3] = "MB3",
    [Enum.KeyCode.Escape] = "ESC",
    [Enum.KeyCode.Space] = "SPC",
}

local flags = library.flags
local config_flags = library.config_flags
local notifications = library.notifications

local fonts = {
    small = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
    font = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
}

-- Utility
function library:tween(obj, properties, easing_style, time)
    local tween = tween_service:Create(
        obj,
        TweenInfo.new(time or 0.25, easing_style or Enum.EasingStyle.Quint, Enum.EasingDirection.InOut),
        properties
    )
    tween:Play()
    return tween
end

function library:resizify(frame)
    local Frame = Instance.new("TextButton")
    Frame.Position = dim2(1, -10, 1, -10)
    Frame.BorderColor3 = rgb(0, 0, 0)
    Frame.Size = dim2(0, 10, 0, 10)
    Frame.BorderSizePixel = 0
    Frame.BackgroundColor3 = rgb(255, 255, 255)
    Frame.Parent = frame
    Frame.BackgroundTransparency = 1
    Frame.Text = ""

    local resizing = false
    local start_size
    local start
    local og_size = frame.Size

    Frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            resizing = true
            start = input.Position
            start_size = frame.Size
        end
    end)

    Frame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            resizing = false
        end
    end)

    library:connection(uis.InputChanged, function(input)
        if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
            local viewport_x = camera.ViewportSize.X
            local viewport_y = camera.ViewportSize.Y
            local current_size = dim2(
                start_size.X.Scale,
                clamp(start_size.X.Offset + (input.Position.X - start.X), og_size.X.Offset, viewport_x),
                start_size.Y.Scale,
                clamp(start_size.Y.Offset + (input.Position.Y - start.Y), og_size.Y.Offset, viewport_y)
            )
            library:tween(frame, { Size = current_size }, Enum.EasingStyle.Linear, 0.05)
        end
    end)
end

local function table_size(tbl)
    local size = 0
    for _ in pairs(tbl) do
        size += 1
    end
    return size
end

function library:next_flag()
    local index = table_size(library.flags) + 1
    return string.format("flagnumber%s", index)
end

function library:mouse_in_frame(uiobject)
    local y_cond = uiobject.AbsolutePosition.Y <= mouse.Y and mouse.Y <= uiobject.AbsolutePosition.Y + uiobject.AbsoluteSize.Y
    local x_cond = uiobject.AbsolutePosition.X <= mouse.X and mouse.X <= uiobject.AbsolutePosition.X + uiobject.AbsoluteSize.X
    return y_cond and x_cond
end

function library:draggify(frame)
    local dragging = false
    local start_size = frame.Position
    local start

    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            start = input.Position
            start_size = frame.Position
        end
    end)

    frame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    library:connection(uis.InputChanged, function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local viewport_x = camera.ViewportSize.X
            local viewport_y = camera.ViewportSize.Y
            local current_position = dim2(
                0,
                clamp(start_size.X.Offset + (input.Position.X - start.X), 0, viewport_x - frame.Size.X.Offset),
                0,
                clamp(start_size.Y.Offset + (input.Position.Y - start.Y), 0, viewport_y - frame.Size.Y.Offset)
            )
            library:tween(frame, { Position = current_position }, Enum.EasingStyle.Linear, 0.05)
            library:close_element()
        end
    end)
end

function library:convert(str)
    local values = {}
    for value in string.gmatch(str, "[^,]+") do
        insert(values, tonumber(value))
    end
    if #values == 4 then
        return unpack(values)
    end
end

function library:convert_enum(enum)
    local enum_parts = {}
    for part in string.gmatch(enum, "[%w_]+") do
        insert(enum_parts, part)
    end
    local enum_table = Enum
    for i = 2, #enum_parts do
        enum_table = enum_table[enum_parts[i]]
    end
    return enum_table
end

local config_holder
function library:update_config_list()
    if not config_holder then
        return
    end
    local list = {}
    for name in pairs(library.configs) do
        insert(list, name)
    end
    table.sort(list)
    config_holder.refresh_options(list)
end

function library:get_config()
    local Config = {}
    for k, v in pairs(flags) do
        if type(v) == "table" and v.key then
            Config[k] = { active = v.active, mode = v.mode, key = tostring(v.key) }
        elseif type(v) == "table" and v["Transparency"] and v["Color"] then
            Config[k] = { Transparency = v["Transparency"], Color = v["Color"]:ToHex() }
        else
            Config[k] = v
        end
    end
    return http_service:JSONEncode(Config)
end

function library:load_config(config_json)
    local ok, config = pcall(function()
        return http_service:JSONDecode(config_json)
    end)
    if not ok or type(config) ~= "table" then
        return
    end

    for k, v in pairs(config) do
        local function_set = library.config_flags[k]
        if k == "config_name_list" then
            continue
        end
        if function_set then
            if type(v) == "table" and v["Transparency"] and v["Color"] then
                function_set(hex(v["Color"]), v["Transparency"])
            elseif type(v) == "table" and v["active"] ~= nil then
                function_set(v)
            else
                function_set(v)
            end
        end
    end
end

function library:round(number, float)
    local multiplier = 1 / (float or 1)
    return floor(number * multiplier + 0.5) / multiplier
end

function library:apply_theme(instance, theme, property)
    insert(themes.utility[theme][property], instance)
end

function library:update_theme(theme, col)
    for propName, objects in pairs(themes.utility[theme]) do
        for _, obj in ipairs(objects) do
            if obj and obj[propName] ~= nil then
                obj[propName] = col
            end
        end
    end
    themes.preset[theme] = col
end

function library:connection(signal, callback)
    local connection = signal:Connect(callback)
    insert(library.connections, connection)
    return connection
end

function library:close_element(new_path)
    local open_element = library.current_open
    if open_element and new_path ~= open_element then
        open_element.set_visible(false)
        open_element.open = false
    end
    if new_path ~= open_element then
        library.current_open = new_path or nil
    end
end

function library:create(instance, options)
    local ins = Instance.new(instance)
    for prop, value in pairs(options) do
        ins[prop] = value
    end
    return ins
end

function library:unload_menu()
    for _, connection in ipairs(library.connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(library.connections)

    if library["items"] then
        pcall(function() library["items"]:Destroy() end)
        library["items"] = nil
    end
    if library["other"] then
        pcall(function() library["other"]:Destroy() end)
        library["other"] = nil
    end

    library.cache = nil
    library.current_open = nil
    if getgenv and getgenv().SilencioLibrary == library then
        getgenv().SilencioLibrary = nil
    end
end
-- Window
function library:window(properties)
    local cfg = {
        suffix = properties.suffix or properties.Suffix or "",
        name = properties.name or properties.Name or "Silencio",
        game_name = properties.gameInfo or properties.game_info or properties.GameInfo or "Silencio for Roblox",
        logo = properties.logo or properties.Logo or "rbxassetid://0", -- Replace with your SLO logo asset id
        size = properties.size or properties.Size or dim2(0, 700, 0, 565),
        selected_tab = nil,
        items = {},
        tween = nil,
    }

    local function get_ui_parent()
        local ok, parent = pcall(function()
            if gethui then return gethui() end
        end)
        if ok and parent then return parent end
        if syn and syn.protect_gui then
            local gui = Instance.new("ScreenGui")
            pcall(function() syn.protect_gui(gui) end)
            gui.Parent = coregui
            return coregui, gui
        end
        if protect_gui then
            local gui = Instance.new("ScreenGui")
            pcall(function() protect_gui(gui) end)
            gui.Parent = coregui
            return coregui, gui
        end
        local ok2, cg = pcall(function() return coregui end)
        if ok2 and cg then return cg end
        return lp:WaitForChild("PlayerGui")
    end

    local ui_parent, precreated = get_ui_parent()

    -- Re-execution safety: kill old Silencio UI if present
    for _, child in ipairs(ui_parent:GetChildren()) do
        if child:IsA("ScreenGui") and (child.Name == "Silencio" or child.Name == "SilencioOther") then
            pcall(function() child:Destroy() end)
        end
    end
    local genv = type(getgenv) == "function" and getgenv() or nil
    local function set_library_global(value)
        if genv then genv.SilencioLibrary = value end
        if _G then _G.SilencioLibrary = value end
        if shared then shared.SilencioLibrary = value end
    end
    local old_library = (genv and genv.SilencioLibrary) or (_G and _G.SilencioLibrary) or (shared and shared.SilencioLibrary)
    if old_library and type(old_library) == "table" and old_library.unload_menu then
        pcall(function() old_library:unload_menu() end)
    end
    set_library_global(nil)

    library["items"] = library:create("ScreenGui", {
        Parent = ui_parent,
        Name = "Silencio",
        Enabled = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
    })

if precreated then
    library["items"].Name = "Silencio"
    library["items"].Enabled = true
    library["items"].ZIndexBehavior = Enum.ZIndexBehavior.Global
    library["items"].IgnoreGuiInset = true
    library["items"].ResetOnSpawn = false
end

    library["other"] = library:create("ScreenGui", {
        Parent = ui_parent,
        Name = "SilencioOther",
        Enabled = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
    })

    set_library_global(library)

    library.cache = library:create("Frame", {
        Parent = library["other"],
        Name = "Cache",
        Visible = false,
        BackgroundTransparency = 1,
        Size = dim2(0, 0, 0, 0),
    })

    local items = cfg.items
    items["main"] = library:create("Frame", {
        Parent = library["items"],
        Size = cfg.size,
        Name = "Main",
        Position = dim2(0.5, -cfg.size.X.Offset / 2, 0.5, -cfg.size.Y.Offset / 2),
        BorderColor3 = rgb(0, 0, 0),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(14, 14, 16),
    })
    items["main"].Position = dim2(0, items["main"].AbsolutePosition.X, 0, items["main"].AbsolutePosition.Y)

    library:create("UICorner", { Parent = items["main"], CornerRadius = dim(0, 10) })
    library:create("UIStroke", { Color = rgb(23, 23, 29), Parent = items["main"], ApplyStrokeMode = Enum.ApplyStrokeMode.Border })

    items["side_frame"] = library:create("Frame", {
        Parent = items["main"],
        BackgroundTransparency = 1,
        Name = "Side",
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(0, 196, 1, -25),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(14, 14, 16),
    })

    library:create("Frame", {
        AnchorPoint = vec2(1, 0),
        Parent = items["side_frame"],
        Position = dim2(1, 0, 0, 0),
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(0, 1, 1, 0),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(21, 21, 23),
    })

    items["button_holder"] = library:create("Frame", {
        Parent = items["side_frame"],
        Name = "Buttons",
        BackgroundTransparency = 1,
        Position = dim2(0, 0, 0, 60),
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(1, 0, 1, -60),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    cfg.button_holder = items["button_holder"]

    library:create("UIListLayout", { Parent = items["button_holder"], Padding = dim(0, 5), SortOrder = Enum.SortOrder.LayoutOrder })
    library:create("UIPadding", { PaddingTop = dim(0, 16), PaddingBottom = dim(0, 36), Parent = items["button_holder"], PaddingRight = dim(0, 11), PaddingLeft = dim(0, 10) })

    items["title"] = library:create("Frame", {
        Parent = items["side_frame"],
        Name = "Title",
        BackgroundTransparency = 1,
        Size = dim2(1, 0, 0, 70),
        BorderSizePixel = 0,
    })

    items["logo"] = library:create("ImageLabel", {
        Parent = items["title"],
        Name = "Logo",
        BackgroundTransparency = 1,
        AnchorPoint = vec2(0.5, 0.5),
        Position = dim2(0.5, 0, 0.5, 0),
        Size = dim2(0, 110, 0, 34),
        Image = cfg.logo,
        ImageColor3 = rgb(255, 255, 255),
        ScaleType = Enum.ScaleType.Fit,
        BorderSizePixel = 0,
    })

    items["multi_holder"] = library:create("Frame", {
        Parent = items["main"],
        Name = "MultiHolder",
        BackgroundTransparency = 1,
        Position = dim2(0, 196, 0, 0),
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(1, -196, 0, 56),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    cfg.multi_holder = items["multi_holder"]

    library:create("Frame", {
        AnchorPoint = vec2(0, 1),
        Parent = items["multi_holder"],
        Position = dim2(0, 0, 1, 0),
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(1, 0, 0, 1),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(21, 21, 23),
    })

    items["controls"] = library:create("Frame", {
        Parent = items["main"],
        Name = "Controls",
        AnchorPoint = vec2(1, 0),
        Position = dim2(1, -12, 0, 10),
        Size = dim2(0, 56, 0, 24),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 20,
    })
    library:create("UIListLayout", {
        Parent = items["controls"],
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = dim(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })

    items["minimize"] = library:create("TextButton", {
        Parent = items["controls"],
        Name = "Minimize",
        Text = "-",
        FontFace = fonts.font,
        TextSize = 20,
        TextColor3 = rgb(190, 190, 190),
        BackgroundTransparency = 1,
        Size = dim2(0, 24, 0, 24),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        LayoutOrder = 1,
        ZIndex = 21,
    })

    items["close"] = library:create("TextButton", {
        Parent = items["controls"],
        Name = "Close",
        Text = "x",
        FontFace = fonts.font,
        TextSize = 16,
        TextColor3 = rgb(190, 190, 190),
        BackgroundTransparency = 1,
        Size = dim2(0, 24, 0, 24),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        LayoutOrder = 2,
        ZIndex = 21,
    })

    items["shadow"] = library:create("ImageLabel", {
        ImageColor3 = rgb(0, 0, 0),
        ScaleType = Enum.ScaleType.Slice,
        Parent = items["main"],
        BorderColor3 = rgb(0, 0, 0),
        Name = "Shadow",
        BackgroundColor3 = rgb(255, 255, 255),
        Size = dim2(1, 75, 1, 75),
        AnchorPoint = vec2(0.5, 0.5),
        Image = "rbxassetid://112971167999062",
        BackgroundTransparency = 1,
        Position = dim2(0.5, 0, 0.5, 0),
        SliceScale = 0.75,
        ZIndex = -100,
        BorderSizePixel = 0,
        SliceCenter = rect(vec2(112, 112), vec2(147, 147)),
    })

    items["global_fade"] = library:create("Frame", {
        Parent = items["main"],
        Name = "GlobalFade",
        BackgroundTransparency = 1,
        Position = dim2(0, 196, 0, 56),
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(1, -196, 1, -81),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(14, 14, 16),
        ZIndex = 2,
    })

    items["info"] = library:create("Frame", {
        AnchorPoint = vec2(0, 1),
        Parent = items["main"],
        Name = "Info",
        Position = dim2(0, 0, 1, 0),
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(1, 0, 0, 25),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(23, 23, 25),
    })
    library:create("UICorner", { Parent = items["info"], CornerRadius = dim(0, 10) })
    library:create("Frame", {
        Name = "Fill",
        Parent = items["info"],
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(1, 0, 0, 6),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(23, 23, 25),
    })

    items["game"] = library:create("TextLabel", {
        FontFace = fonts.small,
        Parent = items["info"],
        TextColor3 = rgb(120, 120, 120),
        BorderColor3 = rgb(0, 0, 0),
        Text = cfg.game_name,
        Name = "Game",
        Size = dim2(1, 0, 0, 0),
        AnchorPoint = vec2(0, 0.5),
        Position = dim2(0, 10, 0.5, -1),
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.XY,
        TextSize = 13,
        BackgroundColor3 = rgb(255, 255, 255),
    })

    items["other_info"] = library:create("TextLabel", {
        Parent = items["info"],
        RichText = true,
        Name = "OtherInfo",
        TextColor3 = themes.preset.accent,
        BorderColor3 = rgb(0, 0, 0),
        Text = 'Created by <font color="rgb(120,190,255)">Hush</font>',
        Size = dim2(1, 0, 0, 0),
        Position = dim2(0, -10, 0.5, -1),
        AnchorPoint = vec2(0, 0.5),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Right,
        AutomaticSize = Enum.AutomaticSize.XY,
        FontFace = fonts.small,
        TextSize = 13,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    library:apply_theme(items["other_info"], "accent", "TextColor3")

    library:draggify(items["main"])
    library:resizify(items["main"])

    local minimized = false
    local saved_size = items["main"].Size

    local function set_minimized(state)
        minimized = state
        if minimized then
            saved_size = items["main"].Size
            items["side_frame"].Visible = false
            items["multi_holder"].Visible = false
            items["global_fade"].Visible = false
            items["info"].Visible = false
            items["shadow"].Visible = false
            for _, child in ipairs(items["main"]:GetChildren()) do
                if child.Name == "TabHolder" then
                    child.Visible = false
                end
            end
            items["main"].Size = dim2(0, saved_size.X.Offset, 0, 46)
        else
            items["side_frame"].Visible = true
            items["multi_holder"].Visible = true
            items["global_fade"].Visible = true
            items["info"].Visible = true
            items["shadow"].Visible = true
            items["main"].Size = saved_size
            if cfg.selected_tab and cfg.selected_tab[4] then
                cfg.selected_tab[4].Visible = true
            end
        end
    end

    items["minimize"].MouseButton1Click:Connect(function()
        set_minimized(not minimized)
    end)

    function cfg.set_visible(bool)
        if library["items"] then
            library["items"].Enabled = bool
        end
    end

    function cfg.toggle_menu(bool)
        if bool == nil then
            bool = not (library["items"] and library["items"].Enabled)
        end
        cfg.set_visible(bool)
    end

    items["close"].MouseButton1Click:Connect(function()
        library:unload_menu()
    end)

    items["minimize"].MouseEnter:Connect(function() library:tween(items["minimize"], {TextColor3 = rgb(255,255,255)}, Enum.EasingStyle.Quad, 0.15) end)
    items["minimize"].MouseLeave:Connect(function() library:tween(items["minimize"], {TextColor3 = rgb(190,190,190)}, Enum.EasingStyle.Quad, 0.15) end)
    items["close"].MouseEnter:Connect(function() library:tween(items["close"], {TextColor3 = rgb(255,120,120)}, Enum.EasingStyle.Quad, 0.15) end)
    items["close"].MouseLeave:Connect(function() library:tween(items["close"], {TextColor3 = rgb(190,190,190)}, Enum.EasingStyle.Quad, 0.15) end)

    return setmetatable(cfg, library)
end

-- Tabs / layout
function library:tab(properties)
    local cfg = {
        name = properties.name or properties.Name or "Tab",
        icon = properties.icon or properties.Icon or "rbxassetid://6034767608",
        tabs = properties.tabs or properties.Tabs or { "Main" },
        pages = {},
        current_multi = nil,
        items = {},
    }

    local items = cfg.items
    items["tab_holder"] = library:create("Frame", {
        Parent = library.cache,
        Name = "TabHolder",
        Visible = false,
        BackgroundTransparency = 1,
        Position = dim2(0, 196, 0, 56),
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(1, -216, 1, -101),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(255, 255, 255),
    })

    items["button"] = library:create("TextButton", {
        FontFace = fonts.small,
        TextColor3 = rgb(255, 255, 255),
        BorderColor3 = rgb(0, 0, 0),
        Text = "",
        Parent = self.items["button_holder"],
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Name = "TabButton",
        Size = dim2(1, 0, 0, 35),
        BorderSizePixel = 0,
        TextSize = 16,
        BackgroundColor3 = rgb(29, 29, 29),
    })

    items["icon"] = library:create("ImageLabel", {
        ImageColor3 = rgb(120, 120, 120),
        BorderColor3 = rgb(0, 0, 0),
        Parent = items["button"],
        AnchorPoint = vec2(0, 0.5),
        Image = cfg.icon,
        BackgroundTransparency = 1,
        Position = dim2(0, 10, 0.5, 0),
        Name = "Icon",
        Size = dim2(0, 22, 0, 22),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    library:apply_theme(items["icon"], "accent", "ImageColor3")

    items["name"] = library:create("TextLabel", {
        FontFace = fonts.small,
        TextColor3 = rgb(120, 120, 120),
        BorderColor3 = rgb(0, 0, 0),
        Text = cfg.name,
        Parent = items["button"],
        Name = "Name",
        Size = dim2(0, 0, 1, 0),
        Position = dim2(0, 40, 0, 0),
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.X,
        TextSize = 16,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    library:create("UIPadding", { Parent = items["name"], PaddingRight = dim(0, 5), PaddingLeft = dim(0, 5) })
    library:create("UICorner", { Parent = items["button"], CornerRadius = dim(0, 7) })
    library:create("UIStroke", { Color = rgb(23, 23, 29), Parent = items["button"], Enabled = false, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })

    items["multi_section_button_holder"] = library:create("Frame", {
        Parent = library.cache,
        BackgroundTransparency = 1,
        Name = "MultiButtons",
        Visible = false,
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(1, 0, 1, 0),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    library:create("UIListLayout", { Parent = items["multi_section_button_holder"], Padding = dim(0, 7), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal })
    library:create("UIPadding", { PaddingTop = dim(0, 8), PaddingBottom = dim(0, 7), Parent = items["multi_section_button_holder"], PaddingRight = dim(0, 7), PaddingLeft = dim(0, 7) })

    for _, section_name in ipairs(cfg.tabs) do
        local data = { items = {} }
        local mi = data.items

        mi["button"] = library:create("TextButton", {
            FontFace = fonts.small,
            TextColor3 = rgb(255, 255, 255),
            BorderColor3 = rgb(0, 0, 0),
            AutoButtonColor = false,
            Text = "",
            Parent = items["multi_section_button_holder"],
            Name = "SectionButton",
            Size = dim2(0, 0, 0, 39),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            BorderSizePixel = 0,
            AutomaticSize = Enum.AutomaticSize.X,
            TextSize = 16,
            BackgroundColor3 = rgb(25, 25, 29),
        })
        mi["name"] = library:create("TextLabel", {
            FontFace = fonts.small,
            TextColor3 = rgb(120, 120, 120),
            BorderColor3 = rgb(0, 0, 0),
            Text = section_name,
            Parent = mi["button"],
            Name = "Name",
            Size = dim2(0, 0, 1, 0),
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0,
            AutomaticSize = Enum.AutomaticSize.XY,
            TextSize = 16,
            BackgroundColor3 = rgb(255, 255, 255),
        })
        library:create("UIPadding", { Parent = mi["name"], PaddingRight = dim(0, 5), PaddingLeft = dim(0, 5) })
        mi["accent"] = library:create("Frame", {
            BorderColor3 = rgb(0, 0, 0),
            AnchorPoint = vec2(0, 1),
            Parent = mi["button"],
            BackgroundTransparency = 1,
            Position = dim2(0, 10, 1, 4),
            Name = "Accent",
            Size = dim2(1, -20, 0, 6),
            BorderSizePixel = 0,
            BackgroundColor3 = themes.preset.accent,
        })
        library:apply_theme(mi["accent"], "accent", "BackgroundColor3")
        library:create("UICorner", { Parent = mi["accent"], CornerRadius = dim(0, 999) })
        library:create("UIPadding", { Parent = mi["button"], PaddingRight = dim(0, 10), PaddingLeft = dim(0, 10) })
        library:create("UICorner", { Parent = mi["button"], CornerRadius = dim(0, 7) })

        mi["tab"] = library:create("Frame", {
            Parent = library.cache,
            BackgroundTransparency = 1,
            Name = "Page",
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, -20, 1, -20),
            BorderSizePixel = 0,
            Visible = false,
            BackgroundColor3 = rgb(255, 255, 255),
        })
        library:create("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Parent = mi["tab"],
            Padding = dim(0, 7),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalFlex = Enum.UIFlexAlignment.Fill,
        })
        library:create("UIPadding", { PaddingTop = dim(0, 7), PaddingBottom = dim(0, 7), Parent = mi["tab"], PaddingRight = dim(0, 7), PaddingLeft = dim(0, 7) })

        data.text = mi["name"]
        data.accent = mi["accent"]
        data.button = mi["button"]
        data.page = mi["tab"]
        data.items = mi

        -- sub_tab container
        mi["tab_parent"] = library:create("Frame", {
            Parent = mi["tab"],
            BackgroundTransparency = 1,
            Name = "TabParent",
            Size = dim2(1, 0, 1, 0),
            BorderColor3 = rgb(0, 0, 0),
            BorderSizePixel = 0,
            Visible = true,
            BackgroundColor3 = rgb(255, 255, 255),
        })
        library:create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            VerticalFlex = Enum.UIFlexAlignment.Fill,
            Parent = mi["tab_parent"],
            Padding = dim(0, 7),
            SortOrder = Enum.SortOrder.LayoutOrder,
        })
        data.parent = mi["tab_parent"]

        function data.open_page()
            local page = cfg.current_multi
            if page and page ~= data then
                self.items["global_fade"].BackgroundTransparency = 0
                library:tween(self.items["global_fade"], { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, 0.4)
            end
            if page then
                library:tween(page.text, { TextColor3 = rgb(120, 120, 120) })
                library:tween(page.accent, { BackgroundTransparency = 1 })
                library:tween(page.button, { BackgroundTransparency = 1 })
                page.page.Visible = false
                page.page.Parent = library.cache
            end
            library:tween(data.text, { TextColor3 = rgb(255, 255, 255) })
            library:tween(data.accent, { BackgroundTransparency = 0 })
            library:tween(data.button, { BackgroundTransparency = 0 })
            library:tween(data.page, { Size = dim2(1, 0, 1, 0) }, Enum.EasingStyle.Quad, 0.4)
            data.page.Visible = true
            data.page.Parent = items["tab_holder"]
            cfg.current_multi = data
            library:close_element()
        end

        mi["button"].MouseButton1Down:Connect(function()
            data.open_page()
        end)

        cfg.pages[#cfg.pages + 1] = setmetatable(data, library)
    end

    if cfg.pages[1] then
        cfg.pages[1].open_page()
    end

    function cfg.open_tab()
        local selected_tab = self.selected_tab
        if selected_tab then
            if selected_tab[4] ~= items["tab_holder"] then
                self.items["global_fade"].BackgroundTransparency = 0
                library:tween(self.items["global_fade"], { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, 0.4)
            end
            library:tween(selected_tab[1], { BackgroundTransparency = 1 })
            library:tween(selected_tab[2], { ImageColor3 = rgb(120, 120, 120) })
            library:tween(selected_tab[3], { TextColor3 = rgb(120, 120, 120) })
            selected_tab[4].Visible = false
            selected_tab[4].Parent = library.cache
            selected_tab[5].Visible = false
            selected_tab[5].Parent = library.cache
        end

        library:tween(items["button"], { BackgroundTransparency = 0 })
        library:tween(items["icon"], { ImageColor3 = themes.preset.accent })
        library:tween(items["name"], { TextColor3 = rgb(255, 255, 255) })
        library:tween(items["tab_holder"], { Size = dim2(1, -196, 1, -81) }, Enum.EasingStyle.Quad, 0.4)

        items["tab_holder"].Visible = true
        items["tab_holder"].Parent = self.items["main"]
        items["multi_section_button_holder"].Visible = true
        items["multi_section_button_holder"].Parent = self.items["multi_holder"]

        self.selected_tab = {
            items["button"],
            items["icon"],
            items["name"],
            items["tab_holder"],
            items["multi_section_button_holder"],
        }
        library:close_element()
    end

    items["button"].MouseButton1Down:Connect(function()
        cfg.open_tab()
    end)

    if not self.selected_tab then
        cfg.open_tab()
    end

    return unpack(cfg.pages)
end

function library:seperator(properties)
    local cfg = { items = {}, name = properties.Name or properties.name or "Section" }
    local items = cfg.items
    items["name"] = library:create("TextLabel", {
        FontFace = fonts.small,
        TextColor3 = rgb(120, 120, 120),
        BorderColor3 = rgb(0, 0, 0),
        Text = cfg.name,
        Parent = self.items["button_holder"],
        Name = "Seperator",
        Size = dim2(1, 0, 0, 0),
        Position = dim2(0, 40, 0, 0),
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.XY,
        TextSize = 15,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    library:create("UIPadding", { Parent = items["name"], PaddingRight = dim(0, 5), PaddingLeft = dim(0, 5) })
    return setmetatable(cfg, library)
end

function library:column(properties)
    local cfg = { items = {}, size = properties.size or 1 }
    local items = cfg.items
    items["column"] = library:create("Frame", {
        Parent = self["parent"] or self.items["tab_parent"],
        BackgroundTransparency = 1,
        Name = "Column",
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(0, 0, cfg.size, 0),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    library:create("UIPadding", { PaddingBottom = dim(0, 10), Parent = items["column"] })
    library:create("UIListLayout", {
        Parent = items["column"],
        HorizontalFlex = Enum.UIFlexAlignment.Fill,
        Padding = dim(0, 10),
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    return setmetatable(cfg, library)
end

function library:sub_tab(properties)
    local cfg = { items = {}, order = properties.order or 0, size = properties.size or 1 }
    local items = cfg.items
    items["tab_parent"] = library:create("Frame", {
        Parent = self.items["tab"],
        BackgroundTransparency = 1,
        Name = "TabParent",
        Size = dim2(0, 0, cfg.size, 0),
        BorderColor3 = rgb(0, 0, 0),
        BorderSizePixel = 0,
        Visible = true,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    library:create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalFlex = Enum.UIFlexAlignment.Fill,
        VerticalFlex = Enum.UIFlexAlignment.Fill,
        Parent = items["tab_parent"],
        Padding = dim(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    return setmetatable(cfg, library)
end

-- Section
function library:section(properties)
    local cfg = {
        name = properties.name or properties.Name or "Section",
        size = properties.size or properties.Size or self.size or 0.5,
        icon = properties.icon or properties.Icon or "rbxassetid://6022668898",
        fading_toggle = properties.fading or properties.Fading or false,
        default = properties.default or properties.Default or false,
        items = {},
    }

    local items = cfg.items
    items["outline"] = library:create("Frame", {
        Name = "SectionOutline",
        Parent = self.items["column"],
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(1, 0, cfg.size, -3),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(25, 25, 29),
    })
    library:create("UICorner", { Parent = items["outline"], CornerRadius = dim(0, 7) })

    items["inline"] = library:create("Frame", {
        Parent = items["outline"],
        Name = "Inline",
        Position = dim2(0, 1, 0, 1),
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(1, -2, 1, -2),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(22, 22, 24),
    })
    library:create("UICorner", { Parent = items["inline"], CornerRadius = dim(0, 7) })

    items["scrolling"] = library:create("ScrollingFrame", {
        ScrollBarImageColor3 = rgb(80, 130, 170),
        Active = true,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        Parent = items["inline"],
        Name = "Scrolling",
        Size = dim2(1, 0, 1, -40),
        BackgroundTransparency = 1,
        Position = dim2(0, 0, 0, 35),
        BackgroundColor3 = rgb(255, 255, 255),
        BorderColor3 = rgb(0, 0, 0),
        BorderSizePixel = 0,
        CanvasSize = dim2(0, 0, 0, 0),
    })
    library:apply_theme(items["scrolling"], "accent", "ScrollBarImageColor3")

    items["elements"] = library:create("Frame", {
        BorderColor3 = rgb(0, 0, 0),
        Parent = items["scrolling"],
        Name = "Elements",
        BackgroundTransparency = 1,
        Position = dim2(0, 10, 0, 10),
        Size = dim2(1, -20, 0, 0),
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    library:create("UIListLayout", { Parent = items["elements"], Padding = dim(0, 10), SortOrder = Enum.SortOrder.LayoutOrder })
    library:create("UIPadding", { PaddingBottom = dim(0, 15), Parent = items["elements"] })

    items["button"] = library:create("TextButton", {
        FontFace = fonts.small,
        TextColor3 = rgb(255, 255, 255),
        BorderColor3 = rgb(0, 0, 0),
        Text = "",
        AutoButtonColor = false,
        Parent = items["outline"],
        Name = "Header",
        Position = dim2(0, 1, 0, 1),
        Size = dim2(1, -2, 0, 35),
        BorderSizePixel = 0,
        TextSize = 16,
        BackgroundColor3 = rgb(19, 19, 21),
    })
    library:create("UICorner", { Parent = items["button"], CornerRadius = dim(0, 7) })

    items["Icon"] = library:create("ImageLabel", {
        ImageColor3 = themes.preset.accent,
        BorderColor3 = rgb(0, 0, 0),
        Parent = items["button"],
        AnchorPoint = vec2(0, 0.5),
        Image = cfg.icon,
        BackgroundTransparency = 1,
        Position = dim2(0, 10, 0.5, 0),
        Name = "Icon",
        Size = dim2(0, 22, 0, 22),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    library:apply_theme(items["Icon"], "accent", "ImageColor3")

    items["section_title"] = library:create("TextLabel", {
        FontFace = fonts.small,
        TextColor3 = rgb(255, 255, 255),
        BorderColor3 = rgb(0, 0, 0),
        Text = cfg.name,
        Parent = items["button"],
        Name = "Title",
        Size = dim2(0, 0, 1, 0),
        Position = dim2(0, 40, 0, -1),
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.X,
        TextSize = 16,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    library:create("Frame", {
        AnchorPoint = vec2(0, 1),
        Parent = items["button"],
        Position = dim2(0, 0, 1, 0),
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(1, 0, 0, 1),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(36, 36, 37),
    })

    if cfg.fading_toggle then
        items["toggle"] = library:create("TextButton", {
            FontFace = fonts.small,
            TextColor3 = rgb(0, 0, 0),
            BorderColor3 = rgb(0, 0, 0),
            AutoButtonColor = false,
            Text = "",
            AnchorPoint = vec2(1, 0.5),
            Parent = items["button"],
            Name = "Toggle",
            Position = dim2(1, -9, 0.5, 0),
            Size = dim2(0, 36, 0, 18),
            BorderSizePixel = 0,
            TextSize = 14,
            BackgroundColor3 = rgb(58, 58, 62),
        })
        library:apply_theme(items["toggle"], "accent", "BackgroundColor3")
        library:create("UICorner", { Parent = items["toggle"], CornerRadius = dim(0, 999) })

        items["toggle_outline"] = library:create("Frame", {
            Parent = items["toggle"],
            Size = dim2(1, -2, 1, -2),
            Name = "Inline",
            BorderColor3 = rgb(0, 0, 0),
            Position = dim2(0, 1, 0, 1),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(50, 50, 50),
        })
        library:apply_theme(items["toggle_outline"], "accent", "BackgroundColor3")
        library:create("UICorner", { Parent = items["toggle_outline"], CornerRadius = dim(0, 999) })
        library:create("UIGradient", { Color = rgbseq({ rgbkey(0, rgb(211, 211, 211)), rgbkey(1, rgb(211, 211, 211)) }), Parent = items["toggle_outline"] })

        items["toggle_circle"] = library:create("Frame", {
            Parent = items["toggle_outline"],
            Name = "Circle",
            Position = dim2(0, 2, 0, 2),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(0, 12, 0, 12),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(86, 86, 88),
        })
        library:create("UICorner", { Parent = items["toggle_circle"], CornerRadius = dim(0, 999) })

        items["fade"] = library:create("Frame", {
            Parent = items["outline"],
            BackgroundTransparency = 0.8,
            Name = "Fade",
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, 0, 1, 0),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(0, 0, 0),
        })
        library:create("UICorner", { Parent = items["fade"], CornerRadius = dim(0, 7) })

        items["button"].MouseButton1Click:Connect(function()
            cfg.default = not cfg.default
            cfg.toggle_section(cfg.default)
        end)

        function cfg.toggle_section(bool)
            library:tween(items["toggle"], { BackgroundColor3 = bool and themes.preset.accent or rgb(58, 58, 62) }, Enum.EasingStyle.Quad)
            library:tween(items["toggle_outline"], { BackgroundColor3 = bool and themes.preset.accent or rgb(50, 50, 50) }, Enum.EasingStyle.Quad)
            library:tween(items["toggle_circle"], { BackgroundColor3 = bool and rgb(255, 255, 255) or rgb(86, 86, 88), Position = bool and dim2(1, -14, 0, 2) or dim2(0, 2, 0, 2) }, Enum.EasingStyle.Quad)
            library:tween(items["fade"], { BackgroundTransparency = bool and 1 or 0.8 }, Enum.EasingStyle.Quad)
        end
        cfg.toggle_section(cfg.default)
    end

    return setmetatable(cfg, library)
end

-- Controls
function library:toggle(options)
    local rand = math.random(1, 2)
    local cfg = {
        enabled = options.enabled or nil,
        name = options.name or "Toggle",
        info = options.info or nil,
        flag = options.flag or library:next_flag(),
        type = options.type and string.lower(options.type) or (rand == 1 and "toggle" or "checkbox"),
        default = options.default or false,
        folding = options.folding or false,
        callback = options.callback or function() end,
        items = {},
        seperator = options.seperator or options.Seperator or false,
    }

    flags[cfg.flag] = cfg.default
    local items = cfg.items

    items["toggle"] = library:create("TextButton", {
        FontFace = fonts.small,
        TextColor3 = rgb(0, 0, 0),
        BorderColor3 = rgb(0, 0, 0),
        Text = "",
        Parent = self.items["elements"],
        Name = "Toggle",
        BackgroundTransparency = 1,
        Size = dim2(1, 0, 0, 0),
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.Y,
        TextSize = 14,
        BackgroundColor3 = rgb(255, 255, 255),
    })

    items["name"] = library:create("TextLabel", {
        FontFace = fonts.small,
        TextColor3 = rgb(245, 245, 245),
        BorderColor3 = rgb(0, 0, 0),
        Text = cfg.name,
        Parent = items["toggle"],
        Name = "Name",
        Size = dim2(1, 0, 0, 0),
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.XY,
        TextSize = 16,
        BackgroundColor3 = rgb(255, 255, 255),
    })
    library:create("UIPadding", { Parent = items["name"], PaddingRight = dim(0, 5), PaddingLeft = dim(0, 5) })

    if cfg.info then
        items["info"] = library:create("TextLabel", {
            FontFace = fonts.small,
            TextColor3 = rgb(130, 130, 130),
            BorderColor3 = rgb(0, 0, 0),
            TextWrapped = true,
            Text = cfg.info,
            Parent = items["toggle"],
            Name = "Info",
            Position = dim2(0, 5, 0, 17),
            Size = dim2(1, -10, 0, 0),
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0,
            AutomaticSize = Enum.AutomaticSize.XY,
            TextSize = 14,
            BackgroundColor3 = rgb(255, 255, 255),
        })
    end

    items["right_components"] = library:create("Frame", {
        Parent = items["toggle"],
        Name = "Right",
        Position = dim2(1, 0, 0, 0),
        BorderColor3 = rgb(0, 0, 0),
        Size = dim2(0, 0, 1, 0),
        BorderSizePixel = 0,
        BackgroundColor3 = rgb(255, 255, 255),
        BackgroundTransparency = 1,
    })
    library:create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Parent = items["right_components"], Padding = dim(0, 9), SortOrder = Enum.SortOrder.LayoutOrder })

    if cfg.type == "checkbox" then
        items["toggle_button"] = library:create("TextButton", {
            FontFace = fonts.small,
            TextColor3 = rgb(0, 0, 0),
            BorderColor3 = rgb(0, 0, 0),
            Text = "",
            LayoutOrder = 2,
            AutoButtonColor = false,
            AnchorPoint = vec2(1, 0),
            Parent = items["right_components"],
            Name = "Box",
            Position = dim2(1, 0, 0, 0),
            Size = dim2(0, 16, 0, 16),
            BorderSizePixel = 0,
            TextSize = 14,
            BackgroundColor3 = rgb(67, 67, 68),
        })
        library:apply_theme(items["toggle_button"], "accent", "BackgroundColor3")
        library:create("UICorner", { Parent = items["toggle_button"], CornerRadius = dim(0, 4) })
        items["outline"] = library:create("Frame", {
            Parent = items["toggle_button"],
            Size = dim2(1, -2, 1, -2),
            Name = "Inline",
            BorderColor3 = rgb(0, 0, 0),
            Position = dim2(0, 1, 0, 1),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(22, 22, 24),
        })
        library:apply_theme(items["outline"], "accent", "BackgroundColor3")
        library:create("UICorner", { Parent = items["outline"], CornerRadius = dim(0, 4) })
        items["tick"] = library:create("ImageLabel", {
            ImageTransparency = 1,
            BorderColor3 = rgb(0, 0, 0),
            Image = "rbxassetid://111862698467575",
            BackgroundTransparency = 1,
            Position = dim2(0, -1, 0, 0),
            Parent = items["outline"],
            Size = dim2(1, 2, 1, 2),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(255, 255, 255),
            ZIndex = 1,
        })
    else
        items["toggle_button"] = library:create("TextButton", {
            FontFace = fonts.small,
            TextColor3 = rgb(0, 0, 0),
            BorderColor3 = rgb(0, 0, 0),
            Text = "",
            LayoutOrder = 2,
            AutoButtonColor = false,
            AnchorPoint = vec2(1, 0.5),
            Parent = items["right_components"],
            Name = "Switch",
            Position = dim2(1, -9, 0.5, 0),
            Size = dim2(0, 36, 0, 18),
            BorderSizePixel = 0,
            TextSize = 14,
            BackgroundColor3 = themes.preset.accent,
        })
        library:apply_theme(items["toggle_button"], "accent", "BackgroundColor3")
        library:create("UICorner", { Parent = items["toggle_button"], CornerRadius = dim(0, 999) })
        items["inline"] = library:create("Frame", {
            Parent = items["toggle_button"],
            Size = dim2(1, -2, 1, -2),
            Name = "Inline",
            BorderColor3 = rgb(0, 0, 0),
            Position = dim2(0, 1, 0, 1),
            BorderSizePixel = 0,
            BackgroundColor3 = themes.preset.accent,
        })
        library:apply_theme(items["inline"], "accent", "BackgroundColor3")
        library:create("UICorner", { Parent = items["inline"], CornerRadius = dim(0, 999) })
        library:create("UIGradient", { Color = rgbseq({ rgbkey(0, rgb(211, 211, 211)), rgbkey(1, rgb(211, 211, 211)) }), Parent = items["inline"] })
        items["circle"] = library:create("Frame", {
            Parent = items["inline"],
            Name = "Circle",
            Position = dim2(1, -14, 0, 2),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(0, 12, 0, 12),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(255, 255, 255),
        })
        library:create("UICorner", { Parent = items["circle"], CornerRadius = dim(0, 999) })
    end

    function cfg.set(bool)
        cfg.enabled = bool
        if cfg.type == "checkbox" then
            library:tween(items["tick"], { Rotation = bool and 0 or 45, ImageTransparency = bool and 0 or 1 })
            library:tween(items["toggle_button"], { BackgroundColor3 = bool and themes.preset.accent or rgb(67, 67, 68) })
            library:tween(items["outline"], { BackgroundColor3 = bool and themes.preset.accent or rgb(22, 22, 24) })
        else
            library:tween(items["toggle_button"], { BackgroundColor3 = bool and themes.preset.accent or rgb(58, 58, 62) }, Enum.EasingStyle.Quad)
            library:tween(items["inline"], { BackgroundColor3 = bool and themes.preset.accent or rgb(50, 50, 50) }, Enum.EasingStyle.Quad)
            library:tween(items["circle"], { BackgroundColor3 = bool and rgb(255, 255, 255) or rgb(86, 86, 88), Position = bool and dim2(1, -14, 0, 2) or dim2(0, 2, 0, 2) }, Enum.EasingStyle.Quad)
        end
        flags[cfg.flag] = bool
        cfg.callback(bool)
    end

    local function toggle()
        cfg.set(not cfg.enabled)
    end

    items["toggle"].MouseButton1Click:Connect(toggle)
    items["toggle_button"].MouseButton1Click:Connect(toggle)

    if cfg.seperator then
        library:create("Frame", {
            AnchorPoint = vec2(0, 1),
            Parent = self.items["elements"],
            Position = dim2(0, 0, 1, 0),
            BorderColor3 = rgb(0, 0, 0),
            Size = dim2(1, 1, 0, 1),
            BorderSizePixel = 0,
            BackgroundColor3 = rgb(36, 36, 37),
        })
    end

    cfg.set(cfg.default)
    config_flags[cfg.flag] = cfg.set
    return setmetatable(cfg, library)
end

function library:slider(options)
    local cfg = {
        name = options.name or nil,
        suffix = options.suffix or "",
        flag = options.flag or library:next_flag(),
        callback = options.callback or function() end,
        info = options.info or nil,
        min = options.min or options.minimum or 0,
        max = options.max or options.maximum or 100,
        intervals = options.interval or options.decimal or 1,
        default = options.default or 10,
        value = options.default or 10,
        seperator = options.seperator or options.Seperator or true,
        dragging = false,
        items = {},
    }

    flags[cfg.flag] = cfg.default
    local items = cfg.items

    items["slider_object"] = library:create("TextButton", {
        FontFace = fonts.small, TextColor3 = rgb(0,0,0), BorderColor3 = rgb(0,0,0), Text = "",
        Parent = self.items["elements"], Name = "Slider", BackgroundTransparency = 1, Size = dim2(1,0,0,0),
        BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.Y, TextSize = 14, BackgroundColor3 = rgb(255,255,255),
    })
    items["name"] = library:create("TextLabel", {
        FontFace = fonts.small, TextColor3 = rgb(245,245,245), BorderColor3 = rgb(0,0,0), Text = cfg.name,
        Parent = items["slider_object"], Name = "Name", Size = dim2(1,0,0,0), BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.XY,
        TextSize = 16, BackgroundColor3 = rgb(255,255,255),
    })
    library:create("UIPadding", { Parent = items["name"], PaddingRight = dim(0,5), PaddingLeft = dim(0,5) })

    if cfg.info then
        items["info"] = library:create("TextLabel", {
            FontFace = fonts.small, TextColor3 = rgb(130,130,130), BorderColor3 = rgb(0,0,0), TextWrapped = true,
            Text = cfg.info, Parent = items["slider_object"], Name = "Info", Position = dim2(0,5,0,37),
            Size = dim2(1,-10,0,0), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.XY, TextSize = 14, BackgroundColor3 = rgb(255,255,255),
        })
    end

    items["right_components"] = library:create("Frame", {
        Parent = items["slider_object"], Name = "Right", BackgroundTransparency = 1, Position = dim2(0,4,0,23),
        BorderColor3 = rgb(0,0,0), Size = dim2(1,0,0,12), BorderSizePixel = 0, BackgroundColor3 = rgb(255,255,255),
    })
    library:create("UIListLayout", { Parent = items["right_components"], Padding = dim(0,7), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal })
    library:create("UIPadding", { Parent = items["right_components"], PaddingTop = dim(0,4) })

    items["slider"] = library:create("TextButton", {
        FontFace = fonts.small, TextColor3 = rgb(0,0,0), BorderColor3 = rgb(0,0,0), Text = "", AutoButtonColor = false,
        AnchorPoint = vec2(1,0), Parent = items["right_components"], Name = "Bar", Position = dim2(1,0,0,0),
        Size = dim2(1,-4,0,4), BorderSizePixel = 0, TextSize = 14, BackgroundColor3 = rgb(33,33,35),
    })
    library:create("UICorner", { Parent = items["slider"], CornerRadius = dim(0,999) })
    items["fill"] = library:create("Frame", {
        Name = "Fill", Parent = items["slider"], BorderColor3 = rgb(0,0,0), Size = dim2(0.5,0,0,4),
        BorderSizePixel = 0, BackgroundColor3 = themes.preset.accent,
    })
    library:apply_theme(items["fill"], "accent", "BackgroundColor3")
    library:create("UICorner", { Parent = items["fill"], CornerRadius = dim(0,999) })
    items["circle"] = library:create("Frame", {
        AnchorPoint = vec2(0.5,0.5), Parent = items["fill"], Name = "Circle", Position = dim2(1,0,0.5,0),
        BorderColor3 = rgb(0,0,0), Size = dim2(0,12,0,12), BorderSizePixel = 0, BackgroundColor3 = rgb(244,244,244),
    })
    library:create("UICorner", { Parent = items["circle"], CornerRadius = dim(0,999) })

    items["value"] = library:create("TextLabel", {
        FontFace = fonts.small, TextColor3 = rgb(120,120,120), BorderColor3 = rgb(0,0,0), Text = "0",
        Parent = items["slider_object"], Name = "Value", Size = dim2(1,0,0,0), Position = dim2(0,6,0,0),
        BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right, BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.XY, TextSize = 14, BackgroundColor3 = rgb(255,255,255),
    })
    library:create("UIPadding", { Parent = items["value"], PaddingRight = dim(0,5), PaddingLeft = dim(0,5) })

    function cfg.set(value)
        cfg.value = clamp(library:round(value, cfg.intervals), cfg.min, cfg.max)
        local pct = (cfg.value - cfg.min) / math.max(cfg.max - cfg.min, 1)
        library:tween(items["fill"], { Size = dim2(pct, cfg.value == cfg.min and 0 or -4, 0, 4) }, Enum.EasingStyle.Linear, 0.05)
        items["value"].Text = tostring(cfg.value) .. cfg.suffix
        flags[cfg.flag] = cfg.value
        cfg.callback(flags[cfg.flag])
    end

    items["slider"].MouseButton1Down:Connect(function()
        cfg.dragging = true
        library:tween(items["value"], { TextColor3 = rgb(255,255,255) }, Enum.EasingStyle.Quad, 0.2)
    end)

    library:connection(uis.InputChanged, function(input)
        if cfg.dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local size_x = (input.Position.X - items["slider"].AbsolutePosition.X) / math.max(items["slider"].AbsoluteSize.X, 1)
            local value = ((cfg.max - cfg.min) * clamp(size_x, 0, 1)) + cfg.min
            cfg.set(value)
        end
    end)

    library:connection(uis.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            cfg.dragging = false
            library:tween(items["value"], { TextColor3 = rgb(120,120,120) }, Enum.EasingStyle.Quad, 0.2)
        end
    end)

    if cfg.seperator then
        library:create("Frame", { AnchorPoint = vec2(0,1), Parent = self.items["elements"], Position = dim2(0,0,1,0), BorderColor3 = rgb(0,0,0), Size = dim2(1,1,0,1), BorderSizePixel = 0, BackgroundColor3 = rgb(36,36,37) })
    end

    cfg.set(cfg.default)
    config_flags[cfg.flag] = cfg.set
    return setmetatable(cfg, library)
end

function library:label(options)
    local cfg = { name = options.name or "Label", info = options.info or nil, seperator = options.seperator or options.Seperator or false, items = {} }
    local items = cfg.items
    items["label"] = library:create("TextButton", {
        FontFace = fonts.small, TextColor3 = rgb(0,0,0), BorderColor3 = rgb(0,0,0), Text = "", Parent = self.items["elements"],
        Name = "Label", BackgroundTransparency = 1, Size = dim2(1,0,0,0), BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.Y,
        TextSize = 14, BackgroundColor3 = rgb(255,255,255),
    })
    items["name"] = library:create("TextLabel", {
        FontFace = fonts.small, TextColor3 = rgb(245,245,245), BorderColor3 = rgb(0,0,0), Text = cfg.name, Parent = items["label"],
        Name = "Name", Size = dim2(1,0,0,0), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.XY, TextSize = 16, BackgroundColor3 = rgb(255,255,255),
    })
    library:create("UIPadding", { Parent = items["name"], PaddingRight = dim(0,5), PaddingLeft = dim(0,5) })
    if cfg.info then
        items["info"] = library:create("TextLabel", {
            FontFace = fonts.small, TextColor3 = rgb(130,130,130), BorderColor3 = rgb(0,0,0), TextWrapped = true, Text = cfg.info,
            Parent = items["label"], Name = "Info", Position = dim2(0,5,0,17), Size = dim2(1,-10,0,0), BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.XY, TextSize = 14, BackgroundColor3 = rgb(255,255,255),
        })
    end
    items["right_components"] = library:create("Frame", { Parent = items["label"], Name = "Right", Position = dim2(1,0,0,0), BorderColor3 = rgb(0,0,0), Size = dim2(0,0,1,0), BorderSizePixel = 0, BackgroundTransparency = 1, BackgroundColor3 = rgb(255,255,255) })
    library:create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Parent = items["right_components"], Padding = dim(0,9), SortOrder = Enum.SortOrder.LayoutOrder })
    if cfg.seperator then
        library:create("Frame", { AnchorPoint = vec2(0,1), Parent = self.items["elements"], Position = dim2(0,0,1,0), BorderColor3 = rgb(0,0,0), Size = dim2(1,1,0,1), BorderSizePixel = 0, BackgroundColor3 = rgb(36,36,37) })
    end
    return setmetatable(cfg, library)
end

function library:dropdown(options)
    local cfg = {
        name = options.name or "Dropdown",
        info = options.info or nil,
        flag = options.flag or library:next_flag(),
        options = options.items or options.options or {"Option"},
        callback = options.callback or function() end,
        multi = options.multi or false,
        width = options.width or 130,
        open = false,
        option_instances = {},
        multi_items = {},
        items = {},
        y_size = 0,
        seperator = options.seperator or options.Seperator or true,
    }
    cfg.default = options.default or (cfg.multi and {cfg.options[1]}) or cfg.options[1]
    flags[cfg.flag] = cfg.default
    local items = cfg.items

    items["dropdown_object"] = library:create("TextButton", { FontFace=fonts.small, TextColor3=rgb(0,0,0), BorderColor3=rgb(0,0,0), Text="", Parent=self.items["elements"], Name="Dropdown", BackgroundTransparency=1, Size=dim2(1,0,0,0), BorderSizePixel=0, AutomaticSize=Enum.AutomaticSize.Y, TextSize=14, BackgroundColor3=rgb(255,255,255) })
    items["name"] = library:create("TextLabel", { FontFace=fonts.small, TextColor3=rgb(245,245,245), BorderColor3=rgb(0,0,0), Text=cfg.name, Parent=items["dropdown_object"], Name="Name", Size=dim2(1,0,0,0), BackgroundTransparency=1, TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutomaticSize=Enum.AutomaticSize.XY, TextSize=16, BackgroundColor3=rgb(255,255,255) })
    library:create("UIPadding", { Parent=items["name"], PaddingRight=dim(0,5), PaddingLeft=dim(0,5) })
    if cfg.info then
        items["info"] = library:create("TextLabel", { FontFace=fonts.small, TextColor3=rgb(130,130,130), BorderColor3=rgb(0,0,0), TextWrapped=true, Text=cfg.info, Parent=items["dropdown_object"], Name="Info", Position=dim2(0,5,0,17), Size=dim2(1,-10,0,0), BackgroundTransparency=1, TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutomaticSize=Enum.AutomaticSize.XY, TextSize=14, BackgroundColor3=rgb(255,255,255) })
    end
    items["right_components"] = library:create("Frame", { Parent=items["dropdown_object"], Name="Right", Position=dim2(1,0,0,0), BorderColor3=rgb(0,0,0), Size=dim2(0,0,1,0), BorderSizePixel=0, BackgroundTransparency=1, BackgroundColor3=rgb(255,255,255) })
    library:create("UIListLayout", { FillDirection=Enum.FillDirection.Horizontal, HorizontalAlignment=Enum.HorizontalAlignment.Right, Parent=items["right_components"], Padding=dim(0,7), SortOrder=Enum.SortOrder.LayoutOrder })

    items["dropdown"] = library:create("TextButton", { FontFace=fonts.small, TextColor3=rgb(0,0,0), BorderColor3=rgb(0,0,0), Text="", AutoButtonColor=false, AnchorPoint=vec2(1,0), Parent=items["right_components"], Name="Button", Position=dim2(1,0,0,0), Size=dim2(0,cfg.width,0,18), BorderSizePixel=0, TextSize=14, BackgroundColor3=rgb(33,33,35) })
    library:create("UICorner", { Parent=items["dropdown"], CornerRadius=dim(0,4) })
    items["sub_text"] = library:create("TextLabel", { FontFace=fonts.small, TextColor3=rgb(180,180,180), BorderColor3=rgb(0,0,0), Text="", Parent=items["dropdown"], Name="Selected", Size=dim2(1,-12,1,0), BorderSizePixel=0, BackgroundTransparency=1, TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd, TextSize=13, BackgroundColor3=rgb(255,255,255) })
    library:create("UIPadding", { Parent=items["sub_text"], PaddingTop=dim(0,1), PaddingRight=dim(0,5), PaddingLeft=dim(0,5) })
    items["indicator"] = library:create("ImageLabel", { ImageColor3=rgb(180,180,180), BorderColor3=rgb(0,0,0), Parent=items["dropdown"], AnchorPoint=vec2(1,0.5), Image="rbxassetid://101025591575185", BackgroundTransparency=1, Position=dim2(1,-5,0.5,0), Name="Indicator", Size=dim2(0,12,0,12), BorderSizePixel=0, BackgroundColor3=rgb(255,255,255) })

    items["dropdown_holder"] = library:create("Frame", { BorderColor3=rgb(0,0,0), Parent=library["other"], Name="DropdownHolder", Visible=false, BackgroundTransparency=1, Size=dim2(0,0,0,0), BorderSizePixel=0, BackgroundColor3=rgb(0,0,0), ZIndex=50 })
    items["outline"] = library:create("Frame", { Parent=items["dropdown_holder"], Size=dim2(1,0,1,0), ClipsDescendants=true, BorderColor3=rgb(0,0,0), BorderSizePixel=0, BackgroundColor3=rgb(33,33,35), ZIndex=50 })
    library:create("UICorner", { Parent=items["outline"], CornerRadius=dim(0,4) })
    library:create("UIPadding", { PaddingBottom=dim(0,6), PaddingTop=dim(0,3), PaddingLeft=dim(0,3), PaddingRight=dim(0,3), Parent=items["outline"] })
    library:create("UIListLayout", { Parent=items["outline"], Padding=dim(0,5), SortOrder=Enum.SortOrder.LayoutOrder })

    function cfg.render_option(text)
        local button = library:create("TextButton", {
            FontFace=fonts.small, TextColor3=rgb(120,120,120), BorderColor3=rgb(0,0,0), Text=text, Parent=items["outline"],
            Name="Option", Size=dim2(1,0,0,20), BackgroundTransparency=1, TextXAlignment=Enum.TextXAlignment.Left,
            BorderSizePixel=0, AutoButtonColor=false, TextSize=14, BackgroundColor3=rgb(255,255,255), ZIndex=51,
        })
        library:apply_theme(button, "accent", "TextColor3")
        library:create("UIPadding", { Parent=button, PaddingTop=dim(0,1), PaddingRight=dim(0,5), PaddingLeft=dim(0,5) })
        return button
    end

    function cfg.set_visible(bool)
        cfg.open = bool
        items["dropdown_holder"].Visible = true
        local y = bool and cfg.y_size or 0
        items["dropdown_holder"].Position = dim2(0, items["dropdown"].AbsolutePosition.X, 0, items["dropdown"].AbsolutePosition.Y + items["dropdown"].AbsoluteSize.Y + 6)
        library:tween(items["dropdown_holder"], { Size = dim_offset(items["dropdown"].AbsoluteSize.X, y) }, Enum.EasingStyle.Quad, 0.2)
        if not bool then
            task.delay(0.2, function()
                if not cfg.open then items["dropdown_holder"].Visible = false end
            end)
        end
        if bool then library:close_element(cfg) end
    end

    function cfg.set(value)
        local selected = {}
        local isTable = type(value) == "table"
        for _, option in ipairs(cfg.option_instances) do
            local is_selected = option.Text == value or (isTable and find(value, option.Text))
            if is_selected then
                insert(selected, option.Text)
                option.TextColor3 = themes.preset.accent
            else
                option.TextColor3 = rgb(120,120,120)
            end
        end
        cfg.multi_items = selected
        items["sub_text"].Text = isTable and concat(selected, ", ") or (selected[1] or "")
        flags[cfg.flag] = isTable and selected or selected[1]
        cfg.callback(flags[cfg.flag])
    end

    function cfg.refresh_options(list)
        cfg.y_size = 6
        for _, option in ipairs(cfg.option_instances) do option:Destroy() end
        table.clear(cfg.option_instances)
        for _, option in ipairs(list) do
            local button = cfg.render_option(option)
            insert(cfg.option_instances, button)
            cfg.y_size += 25
            button.MouseButton1Down:Connect(function()
                if cfg.multi then
                    local idx = find(cfg.multi_items, button.Text)
                    if idx then remove(cfg.multi_items, idx) else insert(cfg.multi_items, button.Text) end
                    cfg.set(table.clone(cfg.multi_items))
                else
                    cfg.set(button.Text)
                    cfg.set_visible(false)
                end
            end)
        end
    end

    items["dropdown"].MouseButton1Click:Connect(function()
        cfg.set_visible(not cfg.open)
    end)

    if cfg.seperator then
        library:create("Frame", { AnchorPoint=vec2(0,1), Parent=self.items["elements"], Position=dim2(0,0,1,0), BorderColor3=rgb(0,0,0), Size=dim2(1,1,0,1), BorderSizePixel=0, BackgroundColor3=rgb(36,36,37) })
    end

    config_flags[cfg.flag] = cfg.set
    cfg.refresh_options(cfg.options)
    cfg.set(cfg.default)
    return setmetatable(cfg, library)
end

function library:button(options)
    local cfg = { name = options.name or "Button", callback = options.callback or function() end, items = {} }
    local items = cfg.items
    items["button_element"] = library:create("Frame", { Parent=self.items["elements"], Name="Button", BackgroundTransparency=1, Size=dim2(1,0,0,0), BorderColor3=rgb(0,0,0), BorderSizePixel=0, AutomaticSize=Enum.AutomaticSize.Y, BackgroundColor3=rgb(255,255,255) })
    items["button"] = library:create("TextButton", { FontFace=fonts.small, TextColor3=rgb(0,0,0), BorderColor3=rgb(0,0,0), Text="", AutoButtonColor=false, AnchorPoint=vec2(1,0), Parent=items["button_element"], Name="Btn", Position=dim2(1,-4,0,0), Size=dim2(1,-8,0,30), BorderSizePixel=0, TextSize=14, BackgroundColor3=rgb(33,33,35) })
    library:create("UICorner", { Parent=items["button"], CornerRadius=dim(0,3) })
    items["name"] = library:create("TextLabel", { FontFace=fonts.small, TextColor3=rgb(245,245,245), BorderColor3=rgb(0,0,0), Text=cfg.name, Parent=items["button"], Name="Name", BackgroundTransparency=1, Size=dim2(1,0,1,0), BorderSizePixel=0, TextSize=14, BackgroundColor3=rgb(255,255,255) })
    items["button"].MouseButton1Click:Connect(function()
        cfg.callback()
        items["name"].TextColor3 = themes.preset.accent
        library:tween(items["name"], { TextColor3 = rgb(245,245,245) })
    end)
    return setmetatable(cfg, library)
end

function library:textbox(options)
    local cfg = {
        name = options.name or "TextBox",
        placeholder = options.placeholder or options.placeholdertext or options.holder or "type here...",
        default = options.default or "",
        flag = options.flag or library:next_flag(),
        callback = options.callback or function() end,
        items = {},
    }
    flags[cfg.flag] = cfg.default
    local items = cfg.items
    items["textbox"] = library:create("TextButton", { FontFace=fonts.small, TextColor3=rgb(0,0,0), BorderColor3=rgb(0,0,0), Text="", Parent=self.items["elements"], Name="Textbox", BackgroundTransparency=1, Size=dim2(1,0,0,0), BorderSizePixel=0, AutomaticSize=Enum.AutomaticSize.Y, TextSize=14, BackgroundColor3=rgb(255,255,255) })
    items["name"] = library:create("TextLabel", { FontFace=fonts.small, TextColor3=rgb(245,245,245), BorderColor3=rgb(0,0,0), Text=cfg.name, Parent=items["textbox"], Name="Name", Size=dim2(1,0,0,0), BackgroundTransparency=1, TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutomaticSize=Enum.AutomaticSize.XY, TextSize=16, BackgroundColor3=rgb(255,255,255) })
    library:create("UIPadding", { Parent=items["name"], PaddingRight=dim(0,5), PaddingLeft=dim(0,5) })
    items["right_components"] = library:create("Frame", { Parent=items["textbox"], Name="Right", BackgroundTransparency=1, Position=dim2(0,4,0,19), BorderColor3=rgb(0,0,0), Size=dim2(1,0,0,34), BorderSizePixel=0, BackgroundColor3=rgb(255,255,255) })
    items["input"] = library:create("TextBox", { FontFace=fonts.small, Text=cfg.default, PlaceholderText=cfg.placeholder, Parent=items["right_components"], Name="Input", TextTruncate=Enum.TextTruncate.AtEnd, BorderSizePixel=0, PlaceholderColor3=rgb(120,120,120), ClearTextOnFocus=false, TextSize=14, TextColor3=rgb(245,245,245), BorderColor3=rgb(0,0,0), Position=dim2(0,0,0,4), Size=dim2(1,-8,0,30), BackgroundColor3=rgb(33,33,35) })
    library:create("UICorner", { Parent=items["input"], CornerRadius=dim(0,3) })
    library:create("UIPadding", { Parent=items["input"], PaddingLeft=dim(0,8), PaddingRight=dim(0,8) })

    function cfg.set(text)
        flags[cfg.flag] = text
        items["input"].Text = text
        cfg.callback(text)
    end
    items["input"].FocusLost:Connect(function()
        cfg.set(items["input"].Text)
    end)
    config_flags[cfg.flag] = cfg.set
    return setmetatable(cfg, library)
end

function library:keybind(options)
    local cfg = {
        flag = options.flag or library:next_flag(),
        callback = options.callback or function() end,
        name = options.name or "Keybind",
        key = options.key or nil,
        mode = options.mode or "Toggle",
        active = options.default or false,
        binding = nil,
        items = {},
    }
    flags[cfg.flag] = { mode = cfg.mode, key = cfg.key, active = cfg.active }
    local items = cfg.items

    items["keybind_element"] = library:create("TextButton", { FontFace=fonts.small, TextColor3=rgb(0,0,0), BorderColor3=rgb(0,0,0), Text="", Parent=self.items["elements"], Name="Keybind", BackgroundTransparency=1, Size=dim2(1,0,0,0), BorderSizePixel=0, AutomaticSize=Enum.AutomaticSize.Y, TextSize=14, BackgroundColor3=rgb(255,255,255) })
    items["name"] = library:create("TextLabel", { FontFace=fonts.small, TextColor3=rgb(245,245,245), BorderColor3=rgb(0,0,0), Text=cfg.name, Parent=items["keybind_element"], Name="Name", Size=dim2(1,0,0,0), BackgroundTransparency=1, TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutomaticSize=Enum.AutomaticSize.XY, TextSize=16, BackgroundColor3=rgb(255,255,255) })
    library:create("UIPadding", { Parent=items["name"], PaddingRight=dim(0,5), PaddingLeft=dim(0,5) })
    items["right_components"] = library:create("Frame", { Parent=items["keybind_element"], Name="Right", Position=dim2(1,0,0,0), BorderColor3=rgb(0,0,0), Size=dim2(0,0,1,0), BorderSizePixel=0, BackgroundTransparency=1, BackgroundColor3=rgb(255,255,255) })
    library:create("UIListLayout", { FillDirection=Enum.FillDirection.Horizontal, HorizontalAlignment=Enum.HorizontalAlignment.Right, Parent=items["right_components"], Padding=dim(0,7), SortOrder=Enum.SortOrder.LayoutOrder })
    items["keybind_holder"] = library:create("TextButton", { FontFace=fonts.small, TextColor3=rgb(0,0,0), BorderColor3=rgb(0,0,0), Text="", Parent=items["right_components"], AutoButtonColor=false, AnchorPoint=vec2(1,0), Size=dim2(0,0,0,18), Name="Holder", Position=dim2(1,0,0,0), BorderSizePixel=0, AutomaticSize=Enum.AutomaticSize.X, TextSize=14, BackgroundColor3=rgb(33,33,35) })
    library:create("UICorner", { Parent=items["keybind_holder"], CornerRadius=dim(0,4) })
    items["key"] = library:create("TextLabel", { FontFace=fonts.small, TextColor3=rgb(180,180,180), BorderColor3=rgb(0,0,0), Text="NONE", Parent=items["keybind_holder"], Name="Key", Size=dim2(1,-12,0,0), BackgroundTransparency=1, TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutomaticSize=Enum.AutomaticSize.XY, TextSize=14, BackgroundColor3=rgb(255,255,255) })
    library:create("UIPadding", { Parent=items["key"], PaddingTop=dim(0,1), PaddingRight=dim(0,5), PaddingLeft=dim(0,5) })

    function cfg.set(input)
        if type(input) == "boolean" then
            cfg.active = input
            if cfg.mode == "Always" then cfg.active = true end
        elseif typeof(input) == "EnumItem" or tostring(input):find("Enum") then
            input = input.Name == "Escape" and "NONE" or input
            cfg.key = input or "NONE"
        elseif type(input) == "table" then
            local k = input.key
            if type(k) == "string" and k ~= "NONE" then
                k = library:convert_enum(k)
            end
            if k == Enum.KeyCode.Escape then k = "NONE" end
            cfg.key = k or cfg.key or "NONE"
            cfg.mode = input.mode or cfg.mode
            if input.active ~= nil then cfg.active = input.active end
            if cfg.mode == "Always" then cfg.active = true end
        end
        local text = tostring(cfg.key) ~= "Enums" and (keys[cfg.key] or tostring(cfg.key):gsub("Enum.", "")) or "NONE"
        items["key"].Text = tostring(text):gsub("KeyCode.", ""):gsub("UserInputType.", "")
        flags[cfg.flag] = { mode = cfg.mode, key = cfg.key, active = cfg.active }
        cfg.callback(cfg.active)
    end

    items["keybind_holder"].MouseButton1Down:Connect(function()
        items["key"].Text = "..."
        if cfg.binding then cfg.binding:Disconnect() end
        cfg.binding = library:connection(uis.InputBegan, function(keycode)
            local selected = keycode.KeyCode ~= Enum.KeyCode.Unknown and keycode.KeyCode or keycode.UserInputType
            cfg.set(selected)
            if cfg.binding then cfg.binding:Disconnect(); cfg.binding = nil end
        end)
    end)

    library:connection(uis.InputBegan, function(input, game_event)
        if game_event then return end
        local selected_key = input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode or input.UserInputType
        if selected_key == cfg.key then
            if cfg.mode == "Toggle" then
                cfg.active = not cfg.active
                cfg.set(cfg.active)
            elseif cfg.mode == "Hold" then
                cfg.set(true)
            end
        end
    end)
    library:connection(uis.InputEnded, function(input, game_event)
        if game_event then return end
        local selected_key = input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode or input.UserInputType
        if selected_key == cfg.key and cfg.mode == "Hold" then
            cfg.set(false)
        end
    end)

    cfg.set({ mode = cfg.mode, active = cfg.active, key = cfg.key })
    config_flags[cfg.flag] = cfg.set
    return setmetatable(cfg, library)
end

function library:colorpicker(options)
    local cfg = {
        name = options.name or "Color",
        flag = options.flag or library:next_flag(),
        color = options.color or color(1,1,1),
        alpha = options.alpha and 1 - options.alpha or 0,
        callback = options.callback or function() end,
        open = false,
        items = {},
    }
    local h,s,v = cfg.color:ToHSV()
    local a = cfg.alpha
    flags[cfg.flag] = { Color = cfg.color, Transparency = a }

    local label = self:label({ name = cfg.name })
    local items = cfg.items
    items["colorpicker"] = library:create("TextButton", { FontFace=fonts.small, TextColor3=rgb(0,0,0), BorderColor3=rgb(0,0,0), Text="", AutoButtonColor=false, AnchorPoint=vec2(1,0), Parent=label.items["right_components"], Name="Color", Position=dim2(1,0,0,0), Size=dim2(0,16,0,16), BorderSizePixel=0, TextSize=14, BackgroundColor3=cfg.color })
    library:create("UICorner", { Parent=items["colorpicker"], CornerRadius=dim(0,4) })
    items["colorpicker_inline"] = library:create("Frame", { Parent=items["colorpicker"], Size=dim2(1,-2,1,-2), Name="Inline", BorderColor3=rgb(0,0,0), Position=dim2(0,1,0,1), BorderSizePixel=0, BackgroundColor3=cfg.color })
    library:create("UICorner", { Parent=items["colorpicker_inline"], CornerRadius=dim(0,4) })
    library:create("UIGradient", { Color=rgbseq{rgbkey(0,rgb(211,211,211)), rgbkey(1,rgb(211,211,211))}, Parent=items["colorpicker_inline"] })

    items["holder"] = library:create("Frame", { Parent=library["other"], Name="ColorHolder", Visible=false, Position=dim2(0,0,0,0), BorderColor3=rgb(0,0,0), Size=dim2(0,166,0,120), BorderSizePixel=0, BackgroundColor3=rgb(25,25,29), ZIndex=60 })
    library:create("UICorner", { Parent=items["holder"], CornerRadius=dim(0,6) })
    items["inner"] = library:create("Frame", { Parent=items["holder"], Name="Inner", Position=dim2(0,1,0,1), BorderColor3=rgb(0,0,0), Size=dim2(1,-2,1,-2), BorderSizePixel=0, BackgroundColor3=rgb(22,22,24), ZIndex=60 })
    library:create("UICorner", { Parent=items["inner"], CornerRadius=dim(0,6) })

    items["sat"] = library:create("TextButton", { Parent=items["inner"], Name="Sat", Position=dim2(0,8,0,8), Size=dim2(1,-16,1,-52), Text="", AutoButtonColor=false, BorderColor3=rgb(0,0,0), BorderSizePixel=0, BackgroundColor3=hsv(h,1,1), ZIndex=61 })
    library:create("UICorner", { Parent=items["sat"], CornerRadius=dim(0,4) })
    items["sat_overlay"] = library:create("Frame", { Parent=items["sat"], Size=dim2(1,0,1,0), BackgroundColor3=rgb(255,255,255), BorderSizePixel=0, ZIndex=62 })
    library:create("UICorner", { Parent=items["sat_overlay"], CornerRadius=dim(0,4) })
    library:create("UIGradient", { Parent=items["sat_overlay"], Transparency=numseq{numkey(0,0), numkey(1,1)} })
    items["val_overlay"] = library:create("Frame", { Parent=items["sat"], Size=dim2(1,0,1,0), BackgroundColor3=rgb(0,0,0), BorderSizePixel=0, ZIndex=63, BackgroundTransparency=0 })
    library:create("UICorner", { Parent=items["val_overlay"], CornerRadius=dim(0,4) })
    library:create("UIGradient", { Rotation=90, Parent=items["val_overlay"], Transparency=numseq{numkey(0,1), numkey(1,0)} })
    items["sat_picker"] = library:create("Frame", { Parent=items["sat"], Size=dim2(0,8,0,8), AnchorPoint=vec2(0.5,0.5), Position=dim2(s,0,1-v,0), BackgroundColor3=rgb(255,255,255), BorderSizePixel=0, ZIndex=64 })
    library:create("UICorner", { Parent=items["sat_picker"], CornerRadius=dim(0,99) })
    library:create("UIStroke", { Parent=items["sat_picker"], Color=rgb(0,0,0), Thickness=1 })

    items["hue"] = library:create("TextButton", { Parent=items["inner"], Name="Hue", Position=dim2(0,8,1,-34), Size=dim2(1,-16,0,8), Text="", AutoButtonColor=false, BorderSizePixel=0, BackgroundColor3=rgb(255,255,255), ZIndex=61 })
    library:create("UICorner", { Parent=items["hue"], CornerRadius=dim(0,4) })
    library:create("UIGradient", { Parent=items["hue"], Color=rgbseq{rgbkey(0,rgb(255,0,0)),rgbkey(0.17,rgb(255,255,0)),rgbkey(0.33,rgb(0,255,0)),rgbkey(0.5,rgb(0,255,255)),rgbkey(0.67,rgb(0,0,255)),rgbkey(0.83,rgb(255,0,255)),rgbkey(1,rgb(255,0,0))} })
    items["hue_picker"] = library:create("Frame", { Parent=items["hue"], Size=dim2(0,8,0,8), AnchorPoint=vec2(0.5,0.5), Position=dim2(h,0,0.5,0), BackgroundColor3=rgb(255,255,255), BorderSizePixel=0, ZIndex=64 })
    library:create("UICorner", { Parent=items["hue_picker"], CornerRadius=dim(0,99) })
    library:create("UIStroke", { Parent=items["hue_picker"], Color=rgb(0,0,0), Thickness=1 })

    items["alpha"] = library:create("TextButton", { Parent=items["inner"], Name="Alpha", Position=dim2(0,8,1,-20), Size=dim2(1,-16,0,8), Text="", AutoButtonColor=false, BorderSizePixel=0, BackgroundColor3=rgb(255,255,255), ZIndex=61 })
    library:create("UICorner", { Parent=items["alpha"], CornerRadius=dim(0,4) })
    library:create("UIGradient", { Parent=items["alpha"], Color=rgbseq{rgbkey(0,rgb(255,255,255)),rgbkey(1,rgb(0,0,0))} })
    items["alpha_picker"] = library:create("Frame", { Parent=items["alpha"], Size=dim2(0,8,0,8), AnchorPoint=vec2(0.5,0.5), Position=dim2(1-a,0,0.5,0), BackgroundColor3=rgb(255,255,255), BorderSizePixel=0, ZIndex=64 })
    library:create("UICorner", { Parent=items["alpha_picker"], CornerRadius=dim(0,99) })
    library:create("UIStroke", { Parent=items["alpha_picker"], Color=rgb(0,0,0), Thickness=1 })

    local dragging_sat, dragging_hue, dragging_alpha = false, false, false

    local function update_from_input()
        local m = uis:GetMouseLocation()
        local pos = vec2(m.X, m.Y - gui_offset)
        if dragging_sat then
            s = clamp((pos.X - items["sat"].AbsolutePosition.X) / math.max(items["sat"].AbsoluteSize.X,1), 0, 1)
            v = 1 - clamp((pos.Y - items["sat"].AbsolutePosition.Y) / math.max(items["sat"].AbsoluteSize.Y,1), 0, 1)
        elseif dragging_hue then
            h = clamp((pos.X - items["hue"].AbsolutePosition.X) / math.max(items["hue"].AbsoluteSize.X,1), 0, 1)
        elseif dragging_alpha then
            a = 1 - clamp((pos.X - items["alpha"].AbsolutePosition.X) / math.max(items["alpha"].AbsoluteSize.X,1), 0, 1)
        end
        cfg.set()
    end

    function cfg.set(color_val, alpha_val)
        if type(color_val) == "boolean" then return end
        if color_val then h,s,v = color_val:ToHSV() end
        if alpha_val ~= nil then a = alpha_val end
        local c = hsv(h,s,v)
        items["sat"].BackgroundColor3 = hsv(h,1,1)
        items["sat_picker"].Position = dim2(s,0,1-v,0)
        items["hue_picker"].Position = dim2(h,0,0.5,0)
        items["alpha_picker"].Position = dim2(1-a,0,0.5,0)
        items["colorpicker"].BackgroundColor3 = c
        items["colorpicker_inline"].BackgroundColor3 = c
        flags[cfg.flag] = { Color = c, Transparency = a }
        cfg.callback(c, a)
    end

    function cfg.set_visible(bool)
        cfg.open = bool
        items["holder"].Visible = bool
        if bool then
            items["holder"].Position = dim_offset(items["colorpicker"].AbsolutePosition.X, items["colorpicker"].AbsolutePosition.Y + items["colorpicker"].AbsoluteSize.Y + 8)
            library:close_element(cfg)
        end
    end

    items["colorpicker"].MouseButton1Click:Connect(function() cfg.set_visible(not cfg.open) end)
    items["sat"].MouseButton1Down:Connect(function() dragging_sat = true end)
    items["hue"].MouseButton1Down:Connect(function() dragging_hue = true end)
    items["alpha"].MouseButton1Down:Connect(function() dragging_alpha = true end)
    library:connection(uis.InputChanged, function(input) if (dragging_sat or dragging_hue or dragging_alpha) and input.UserInputType == Enum.UserInputType.MouseMovement then update_from_input() end end)
    library:connection(uis.InputEnded, function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging_sat, dragging_hue, dragging_alpha = false, false, false end end)

    cfg.set(cfg.color, a)
    config_flags[cfg.flag] = cfg.set
    return setmetatable(cfg, library)
end

function library:list(properties)
    local cfg = {
        items = {},
        options = properties.options or {"Option 1", "Option 2"},
        flag = properties.flag or library:next_flag(),
        callback = properties.callback or function() end,
        data_store = {},
        current_element = nil,
    }
    local items = cfg.items
    items["list"] = library:create("Frame", { Parent=self.items["elements"], BackgroundTransparency=1, Name="List", Size=dim2(1,0,0,0), BorderColor3=rgb(0,0,0), BorderSizePixel=0, AutomaticSize=Enum.AutomaticSize.Y, BackgroundColor3=rgb(255,255,255) })
    library:create("UIListLayout", { Parent=items["list"], Padding=dim(0,10), SortOrder=Enum.SortOrder.LayoutOrder })
    library:create("UIPadding", { Parent=items["list"], PaddingRight=dim(0,4), PaddingLeft=dim(0,4) })

    function cfg.refresh_options(options_to_refresh)
        for _, option in ipairs(cfg.data_store) do option:Destroy() end
        table.clear(cfg.data_store)
        cfg.current_element = nil
        for _, option_data in ipairs(options_to_refresh) do
            local button = library:create("TextButton", { FontFace=fonts.small, TextColor3=rgb(0,0,0), BorderColor3=rgb(0,0,0), Text="", AutoButtonColor=false, Parent=items["list"], Name="Option", Size=dim2(1,0,0,30), BorderSizePixel=0, TextSize=14, BackgroundColor3=rgb(33,33,35) })
            insert(cfg.data_store, button)
            local name = library:create("TextLabel", { FontFace=fonts.small, TextColor3=rgb(120,120,120), BorderColor3=rgb(0,0,0), Text=tostring(option_data), Parent=button, Name="Name", BackgroundTransparency=1, Size=dim2(1,0,1,0), BorderSizePixel=0, TextSize=14, BackgroundColor3=rgb(255,255,255) })
            library:create("UICorner", { Parent=button, CornerRadius=dim(0,3) })

            button.MouseButton1Click:Connect(function()
                if cfg.current_element and cfg.current_element ~= name then
                    library:tween(cfg.current_element, { TextColor3 = rgb(120,120,120) })
                end
                flags[cfg.flag] = option_data
                cfg.callback(option_data)
                library:tween(name, { TextColor3 = rgb(245,245,245) })
                cfg.current_element = name
            end)
            button.MouseEnter:Connect(function()
                if cfg.current_element ~= name then library:tween(name, { TextColor3 = rgb(180,180,180) }) end
            end)
            button.MouseLeave:Connect(function()
                if cfg.current_element ~= name then library:tween(name, { TextColor3 = rgb(120,120,120) }) end
            end)
        end
    end

    cfg.refresh_options(cfg.options)
    return setmetatable(cfg, library)
end

-- Notifications
function notifications:refresh_notifs()
    local offset = 50
    for _, v in ipairs(notifications.notifs) do
        local pos = vec2(20, offset)
        library:tween(v, { Position = dim_offset(pos.X, pos.Y) }, Enum.EasingStyle.Quad, 0.4)
        offset += (v.AbsoluteSize.Y + 10)
    end
    return offset
end

function notifications:fade(path, is_fading)
    local fading = is_fading and 1 or 0
    library:tween(path, { BackgroundTransparency = fading }, Enum.EasingStyle.Quad, 0.4)
    for _, instance in ipairs(path:GetDescendants()) do
        if instance:IsA("UIStroke") then
            library:tween(instance, { Transparency = fading }, Enum.EasingStyle.Quad, 0.4)
        elseif instance:IsA("TextLabel") then
            library:tween(instance, { TextTransparency = fading }, Enum.EasingStyle.Quad, 0.4)
        elseif instance:IsA("Frame") and instance.Name == "Bar" then
            library:tween(instance, { BackgroundTransparency = fading }, Enum.EasingStyle.Quad, 0.4)
        end
    end
end

function notifications:create_notification(options)
    local cfg = {
        name = options.name or "Notification",
        info = options.info or "",
        lifetime = options.lifetime or 3,
    }
    local n = library:create("Frame", { Parent=library["items"], Size=dim2(0,230,0,0), Name="Notification", BorderColor3=rgb(0,0,0), BorderSizePixel=0, BackgroundTransparency=1, AutomaticSize=Enum.AutomaticSize.Y, BackgroundColor3=rgb(14,14,16), Position=dim_offset(20,50) })
    library:create("UICorner", { Parent=n, CornerRadius=dim(0,6) })
    local stroke = library:create("UIStroke", { Color=rgb(40,40,45), Parent=n, Transparency=1, ApplyStrokeMode=Enum.ApplyStrokeMode.Border })
    local title = library:create("TextLabel", { FontFace=fonts.font, TextColor3=rgb(255,255,255), BorderColor3=rgb(0,0,0), Text=cfg.name, Parent=n, Name="Title", BackgroundTransparency=1, TextTransparency=1, Position=dim2(0,10,0,8), BorderSizePixel=0, AutomaticSize=Enum.AutomaticSize.XY, TextSize=14, BackgroundColor3=rgb(255,255,255) })
    local info = library:create("TextLabel", { FontFace=fonts.small, TextColor3=rgb(170,170,170), BorderColor3=rgb(0,0,0), Text=cfg.info, Parent=n, Name="Info", Position=dim2(0,10,0,28), BorderSizePixel=0, BackgroundTransparency=1, TextTransparency=1, TextXAlignment=Enum.TextXAlignment.Left, TextWrapped=true, AutomaticSize=Enum.AutomaticSize.Y, Size=dim2(1,-20,0,0), TextSize=13, BackgroundColor3=rgb(255,255,255) })
    library:create("UIPadding", { Parent=n, PaddingBottom=dim(0,14) })
    local bar = library:create("Frame", { AnchorPoint=vec2(0,1), Parent=n, Name="Bar", Position=dim2(0,8,1,-6), BorderColor3=rgb(0,0,0), Size=dim2(0,0,0,4), BackgroundTransparency=1, BorderSizePixel=0, BackgroundColor3=themes.preset.accent })
    library:create("UICorner", { Parent=bar, CornerRadius=dim(0,999) })
    library:apply_theme(bar, "accent", "BackgroundColor3")

    insert(notifications.notifs, n)
    notifications:refresh_notifs()
    -- fade in
    library:tween(n, { BackgroundTransparency = 0 }, Enum.EasingStyle.Quad, 0.3)
    library:tween(stroke, { Transparency = 0 }, Enum.EasingStyle.Quad, 0.3)
    library:tween(title, { TextTransparency = 0 }, Enum.EasingStyle.Quad, 0.3)
    library:tween(info, { TextTransparency = 0 }, Enum.EasingStyle.Quad, 0.3)
    library:tween(bar, { BackgroundTransparency = 0, Size = dim2(1,-16,0,4) }, Enum.EasingStyle.Linear, cfg.lifetime)

    task.spawn(function()
        task.wait(cfg.lifetime)
        local idx = find(notifications.notifs, n)
        if idx then remove(notifications.notifs, idx) end
        notifications:fade(n, true)
        notifications:refresh_notifs()
        task.wait(0.5)
        if n and n.Parent then n:Destroy() end
    end)
end

-- Configs / Settings
function library:get_settings_path()
    return "silencio_settings.json"
end

function library:save_settings()
    if not writefile then return end
    local data = {
        window_toggle = flags["window_toggle"],
        menu_visible = library["items"] and library["items"].Enabled or true,
        last_config = flags["config_name_list"] or flags["config_name_text"] or nil,
    }
    pcall(function()
        writefile(library:get_settings_path(), http_service:JSONEncode(data))
    end)
end

function library:load_settings()
    if not (isfile and readfile and isfile(library:get_settings_path())) then return nil end
    local ok, decoded = pcall(function()
        return http_service:JSONDecode(readfile(library:get_settings_path()))
    end)
    if ok and type(decoded) == "table" then
        return decoded
    end
    return nil
end

function library:init_config(window)
    window:seperator({ name = "Settings" })
    local main = window:tab({ name = "Configs", tabs = { "Main" } })

    local column = main:column({})
    local section = column:section({ name = "Configs", size = 1, default = true, icon = "rbxassetid://139628202576511" })
    config_holder = section:list({
        options = {},
        flag = "config_name_list",
        callback = function() end,
    })
    library:update_config_list()

    local column2 = main:column({})
    local section2 = column2:section({ name = "Settings", size = 1, default = true, icon = "rbxassetid://129380150574313" })
    section2:textbox({ name = "Config name", placeholder = "my_config", flag = "config_name_text" })
    section2:button({ name = "Create / Save", callback = function()
        local name = flags["config_name_text"]
        if not name or name == "" then name = flags["config_name_list"] end
        if not name or name == "" then return end
        library.configs[name] = library:get_config()
        library:update_config_list()
        flags["config_name_list"] = name
        if writefile then
            pcall(function() writefile("silencio_config_" .. name .. ".json", library.configs[name]) end)
        end
        library:save_settings()
        notifications:create_notification({ name = "Configs", info = "Saved config: " .. name })
    end })
    section2:button({ name = "Load", callback = function()
        local name = flags["config_name_list"]
        if not name or name == "" then return end
        if not library.configs[name] and isfile and readfile and isfile("silencio_config_" .. name .. ".json") then
            local ok, data = pcall(function() return readfile("silencio_config_" .. name .. ".json") end)
            if ok then library.configs[name] = data end
        end
        if name and library.configs[name] then
            library:load_config(library.configs[name])
            flags["config_name_list"] = name
            library:save_settings()
            notifications:create_notification({ name = "Configs", info = "Loaded config: " .. name })
        end
    end })
    section2:button({ name = "Delete", callback = function()
        local name = flags["config_name_list"]
        if name and library.configs[name] then
            library.configs[name] = nil
            if delfile and isfile and isfile("silencio_config_" .. name .. ".json") then
                pcall(function() delfile("silencio_config_" .. name .. ".json") end)
            end
            library:update_config_list()
            if flags["config_name_list"] == name then flags["config_name_list"] = nil end
            library:save_settings()
            notifications:create_notification({ name = "Configs", info = "Deleted config: " .. name })
        end
    end })
    local saved = library:load_settings() or {}

    local toggle = section2:keybind({
        name = "Window Toggle",
        flag = "window_toggle",
        callback = function(active)
            if library["items"] then
                library["items"].Enabled = active
            end
            library:save_settings()
        end,
        default = true,
        mode = "Toggle",
        key = Enum.KeyCode.Delete,
    })

    -- Apply saved settings (settings-wise state only)
    if type(saved.window_toggle) == "table" then
        toggle.set(saved.window_toggle)
    end
    if type(saved.menu_visible) == "boolean" and library["items"] then
        library["items"].Enabled = saved.menu_visible
        if toggle.mode == "Toggle" then
            toggle.set(saved.menu_visible)
        end
    end

    -- Auto-load last used config (settings-wise persistence)
    if type(saved.last_config) == "string" and saved.last_config ~= "" then
        local name = saved.last_config
        if not library.configs[name] and isfile and readfile and isfile("silencio_config_" .. name .. ".json") then
            local ok, data = pcall(function() return readfile("silencio_config_" .. name .. ".json") end)
            if ok then library.configs[name] = data end
        end
        if library.configs[name] then
            library:load_config(library.configs[name])
            flags["config_name_list"] = name
            if config_holder and config_holder.current_element then
                -- visual refresh handled by list interactions; state is enough
            end
        end
    end

    local old_set = toggle.set
    toggle.set = function(input)
        old_set(input)
        library:save_settings()
    end
end

return library
