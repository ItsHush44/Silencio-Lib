--[[
    Silencio UI - Example
    Created by Hush
    Executor example script
]]

-- Load the library
local library = loadstring(game:HttpGet("https://raw.githubusercontent.com/DasTwixx/Silencio-GUI/refs/heads/main/Silencio.lua"))()
-- local library = <returned library table>

-- Create window
local window = library:window({
    name = "Silencio",
    gameInfo = "Silencio for Roblox",
    logo = "rbxassetid://0", -- Replace with your SLO logo asset id
    size = UDim2.new(0, 720, 0, 560),
})

-- Main tab with two sub-pages
local player_page, visuals_page = window:tab({
    name = "Main",
    icon = "rbxassetid://6034767608",
    tabs = { "Player", "Visuals" },
})

-- Player page
local player_left = player_page:column({})
local player_section = player_left:section({
    name = "Player",
    size = 1,
    default = true,
    icon = "rbxassetid://6022668898",
})

player_section:label({
    name = "Welcome to Silencio",
    info = "This is a small example demonstrating the UI functions.",
})

player_section:toggle({
    name = "Enable Feature",
    type = "toggle",
    default = false,
    flag = "enable_feature",
    callback = function(enabled)
        print("[Silencio] Enable Feature:", enabled)
    end,
})

player_section:toggle({
    name = "Show Checkbox",
    type = "checkbox",
    default = true,
    flag = "show_checkbox",
    callback = function(enabled)
        print("[Silencio] Show Checkbox:", enabled)
    end,
})

player_section:slider({
    name = "Walk Speed",
    min = 16,
    max = 200,
    default = 16,
    interval = 1,
    suffix = " studs",
    flag = "walk_speed",
    callback = function(value)
        print("[Silencio] Walk Speed:", value)
    end,
})

player_section:dropdown({
    name = "Mode",
    items = { "Safe", "Balanced", "Aggressive" },
    default = "Balanced",
    flag = "mode",
    callback = function(value)
        print("[Silencio] Mode:", value)
    end,
})

player_section:button({
    name = "Run Action",
    callback = function()
        print("[Silencio] Button clicked!")
        library.notifications:create_notification({
            name = "Action",
            info = "Button action executed successfully.",
            lifetime = 3,
        })
    end,
})

local player_right = player_page:column({})
local input_section = player_right:section({
    name = "Inputs",
    size = 1,
    default = true,
    icon = "rbxassetid://6022668898",
})

input_section:textbox({
    name = "Username",
    placeholder = "Enter text...",
    default = "",
    flag = "username",
    callback = function(text)
        print("[Silencio] Username:", text)
    end,
})

input_section:keybind({
    name = "Feature Key",
    key = Enum.KeyCode.F,
    mode = "Toggle",
    default = false,
    flag = "feature_key",
    callback = function(active)
        print("[Silencio] Feature Key active:", active)
    end,
})

input_section:colorpicker({
    name = "Highlight Color",
    color = Color3.fromRGB(120, 190, 255),
    alpha = 0,
    flag = "highlight_color",
    callback = function(col, alpha)
        print("[Silencio] Color:", col, "Alpha:", alpha)
    end,
})

-- Visuals page
local visuals_left = visuals_page:column({})
local visuals_section = visuals_left:section({
    name = "Visuals",
    size = 1,
    default = true,
    icon = "rbxassetid://6031075938",
})

visuals_section:toggle({
    name = "Enable ESP",
    type = "toggle",
    default = false,
    flag = "enable_esp",
    callback = function(enabled)
        print("[Silencio] ESP:", enabled)
    end,
})

visuals_section:slider({
    name = "ESP Distance",
    min = 50,
    max = 1000,
    default = 250,
    interval = 10,
    suffix = "m",
    flag = "esp_distance",
    callback = function(value)
        print("[Silencio] ESP Distance:", value)
    end,
})

visuals_section:dropdown({
    name = "ESP Targets",
    items = { "Players", "NPCs", "Items" },
    default = { "Players" },
    multi = true,
    flag = "esp_targets",
    callback = function(values)
        print("[Silencio] ESP Targets:", table.concat(values, ", "))
    end,
})

visuals_section:colorpicker({
    name = "ESP Color",
    color = Color3.fromRGB(120, 190, 255),
    flag = "esp_color",
    callback = function(col)
        print("[Silencio] ESP Color:", col)
    end,
})

local visuals_right = visuals_page:column({})
local misc_section = visuals_right:section({
    name = "Misc",
    size = 1,
    default = true,
    icon = "rbxassetid://6031075938",
})

misc_section:label({
    name = "Info",
    info = "Use the Settings tab to change the menu accent and window toggle key.",
})

misc_section:button({
    name = "Test Notification",
    callback = function()
        library.notifications:create_notification({
            name = "Silencio",
            info = "This is a test notification.",
            lifetime = 4,
        })
    end,
})

-- Configs / Settings tab (includes Window Toggle keybind, default: Delete)
library:init_config(window)

-- Optional: startup notification
library.notifications:create_notification({
    name = "Silencio",
    info = "UI loaded successfully. Press Delete to toggle the window.",
    lifetime = 5,
})
