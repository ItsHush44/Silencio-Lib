--[[
    Silencio UI Library - Example
    Small demo of the available functions.
]]

local ok, library = pcall(function()
	if readfile and isfile and isfile("Silencio.lua") then
		local chunk = loadstring(GameGet("https://raw.githubusercontent.com/DasTwixx/Silencio-GUI/refs/heads/main/Silencio.lua"))
		if chunk then
			return chunk()
		end
	end

	if script and script.Parent then
		local module = script.Parent:FindFirstChild("Silencio-LIB")
		if module then
			return require(module)
		end
	end

	error("Silencio-LIB.lua was not found.")
end)

if not ok then
	warn("Silencio example could not load the library:", library)
	return
end

local window = library:window({
	name = "Silencio",
	suffix = "Demo",
	game_name = "Example Script",
	size = UDim2.fromOffset(570, 430),
})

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
	end,
})

library:init_config(window)

library.notifications:create_notification({
	name = "Silencio",
	info = "Example loaded.",
	lifetime = 3,
})
