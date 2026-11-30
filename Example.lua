--[[
    Silencio UI Library - Example
    Small demo of the available functions.
]]

-- Close an older Silencio instance before loading a fresh one.
local function cleanup_old_ui()
	local genv = type(getgenv) == "function" and getgenv() or nil
	local old = (genv and genv.SilencioLibrary) or _G.SilencioLibrary or (shared and shared.SilencioLibrary)
	if type(old) == "table" then
		if old.items then
			pcall(function() old:unload_menu() end)
		end
	end
	if genv then genv.SilencioLibrary = nil end
	_G.SilencioLibrary = nil
	if shared then shared.SilencioLibrary = nil end
	if genv then genv.SilencioExampleWindow = nil end
	_G.SilencioExampleWindow = nil
	if shared then shared.SilencioExampleWindow = nil end

	local function purge(parent)
		if not parent then return end
		for _, child in ipairs(parent:GetChildren()) do
			if child:IsA("ScreenGui") and (child.Name == "Silencio" or child.Name == "SilencioOther") then
				pcall(function() child:Destroy() end)
			end
		end
	end

	if gethui then
		pcall(function() purge(gethui()) end)
	end
	pcall(function() purge(game:GetService("CoreGui")) end)
end

pcall(cleanup_old_ui)

loadstring(game:HttpGet("https://raw.githubusercontent.com/DasTwixx/Silencio-GUI/refs/heads/main/Silencio.lua"))()

local library = (type(getgenv) == "function" and getgenv().SilencioLibrary) or _G.SilencioLibrary or (shared and shared.SilencioLibrary) or nil
if type(library) ~= "table" or type(library.window) ~= "function" then
	warn("Silencio Example: library could not be loaded. Re-upload the updated Silencio.lua to GitHub.")
	return
end

if not library.items or not library.items:IsA("ScreenGui") then
	warn("Silencio Example: library loaded but no ScreenGui was created.")
	return
end

local window = library:window({
	name = "Silencio",
	suffix = "Demo",
	game_name = "Example Script",
	size = UDim2.fromOffset(570, 430),
})

if getgenv then getgenv().SilencioExampleWindow = window end

local overview, extras = window:tab({
	name = "Main",
	icon = "rbxassetid://6034767608",
	tabs = { "Overview", "Extras" },
})

local left = overview:column({ size = 0.54 })
local right = overview:column({ size = 0.46 })

local info = left:section({ name = "Information", size = 0.34 })
info:label({
	name = "Welcome",
	info = "A compact example of the Silencio UI controls.",
})
info:toggle({
	name = "Demo Toggle",
	info = "Prints its state when changed.",
	default = true,
	callback = function(state)
		print("Demo Toggle:", state)
	end,
})
info:slider({
	name = "Walk Speed",
	suffix = " studs/s",
	min = 16,
	max = 100,
	default = 16,
	callback = function(value)
		local character = game.Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = value
		end
	end,
})

local actions = left:section({ name = "Actions", size = 0.66 })
actions:button({
	name = "Send Notification",
	callback = function()
		library.notifications:create_notification({
			name = "Example",
			info = "The button was clicked.",
			lifetime = 3,
		})
	end,
})
actions:dropdown({
	name = "Mode",
	info = "Pick a mode.",
	options = { "Casual", "Ranked", "Testing" },
	callback = function(option)
		print("Mode selected:", option)
	end,
})

local inputs = right:section({ name = "Inputs", size = 0.58 })
inputs:textbox({
	name = "Message",
	placeholder = "Type something...",
	callback = function(text)
		print("Message:", text)
	end,
})
inputs:keybind({
	name = "Demo Keybind",
	key = Enum.KeyCode.P,
	mode = "Toggle",
	callback = function(active)
		library.notifications:create_notification({
			name = "Keybind",
			info = "Demo keybind active: " .. tostring(active),
			lifetime = 2,
		})
	end,
})
inputs:colorpicker({
	name = "Accent Color",
	color = Color3.fromRGB(120, 190, 255),
	callback = function(col)
		library:update_theme("accent", col)
	end,
})

local misc = extras:section({ name = "Misc", size = 1 })
misc:button({
	name = "Unload UI",
	callback = function()
		library:unload_menu()
		if getgenv then getgenv().SilencioExampleWindow = nil end
	end,
})

library:init_config(window)

library.notifications:create_notification({
	name = "Silencio",
	info = "Example loaded.",
	lifetime = 3,
})
