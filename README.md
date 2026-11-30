<div align="center">

# 💙 Silencio UI Library

![Silencio UI Library](https://img.shields.io/badge/Silencio-UI%20Library-78BEFF?style=for-the-badge&logo=lua&logoColor=white)

![Luau](https://img.shields.io/badge/Language-Luau-00004F?style=flat-square&logo=lua&logoColor=white)
![Roblox](https://img.shields.io/badge/Platform-Roblox-78BEFF?style=flat-square)
![Executor](https://img.shields.io/badge/Executor-Madium-78BEFF?style=flat-square)
![Author](https://img.shields.io/badge/Created%20by-Hush-78BEFF?style=flat-square)
![Accent](https://img.shields.io/badge/Accent-rgb%28120%2C%20190%2C%20255%29-78BEFF?style=flat-square)

</div>

---

## 📑 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Quick Start](#quick-start)
- [UI Structure](#ui-structure)
- [API Reference](#api-reference)
  - [Window](#window)
  - [Tabs & Layout](#tabs--layout)
  - [Controls](#controls)
  - [Setters](#setters)
  - [Configs & Settings](#configs--settings)
  - [Notifications](#notifications)
  - [Theming](#theming)
  - [Utilities](#utilities)
- [Executor Compatibility](#executor-compatibility)
- [Credits](#credits)

---

## ✨ Overview

**Silencio** is a lightweight, executor-first Roblox UI library written in Luau. It is designed for scripts that need a clean, modern HUD without relying on Roblox Studio-only workflows.

> ℹ️ This README documents **the library itself**. It is not an example script.

The UI uses a soft light-blue accent:

```lua
Color3.fromRGB(120, 190, 255)
```

The footer shows:

> Created by **Hush**

---

## 🚀 Features

- 🪟 Clean window system with draggable/resizable main frame
- 🧩 Tabs, sub-pages, columns and sections
- 🔘 Toggles, sliders, dropdowns, buttons, textboxes, keybinds and colorpickers
- 🎨 Runtime theme updates, including accent color
- 🔔 Built-in notification system
- 💾 Config save/load/delete through executor file functions
- ⌨️ Window toggle keybind, default `Delete`, configurable in Settings
- 🖼️ Small SLO image logo in the title area
- 🛡️ Executor-first parent handling: `gethui()`, `syn.protect_gui`, `protect_gui`, `CoreGui`, `PlayerGui`
- 🧠 Tested for **Madium** executor

---

## ⚡ Quick Start

Load the library from GitHub and keep the returned table:

```luau
local library = loadstring(game:HttpGet("https://raw.githubusercontent.com/DasTwixx/Silencio-GUI/refs/heads/main/Silencio.lua"))()

local window = library:window({
    name = "Silencio",
    suffix = "Demo",
    game_name = "My Script",
    size = UDim2.fromOffset(570, 430),
})
```

> ⚠️ Always capture the `loadstring(...)()` return value. The chunk ends with `return library`; if you discard it, `library` will be `nil`.

---

## 🧱 UI Structure

Silencio uses a simple hierarchy:

```text
Window
└── Tab / Page
    └── Column
        └── Section
            └── Controls
```

Every returned object shares the library metatable, so you can call library methods directly on windows, pages, columns and sections:

```luau
local window = library:window({ name = "Silencio" })

local page1, page2 = window:tab({
    name = "Main",
    tabs = { "Overview", "Extra" },
})

local left = page1:column({ size = 0.5 })
local right = page1:column({ size = 0.5 })

local section = left:section({ name = "Controls", size = 1 })

section:button({
    name = "Click me",
    callback = function()
        print("Clicked")
    end,
})
```

---

# 📖 API Reference

## 🪟 Window

Creates the main ScreenGui and returns a window object.

```luau
local window = library:window({
    name = "Silencio",
    suffix = "Demo",
    game_name = "Example Script",
    logo = "rbxassetid://0",
    size = UDim2.fromOffset(570, 430),
})
```

| Property | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | `"Silencio"` | Main library name |
| `suffix` | `string` | `""` | Small suffix next to the title |
| `game_name` | `string` | `"Silencio for Roblox"` | Game/script info text |
| `logo` | `string` | `"rbxassetid://0"` | Small logo asset id |
| `size` | `UDim2` | internal default | Main frame size |
| `selected_tab` | `string?` | `nil` | Optional starting tab |
| `items` | `table` | `{}` | Internal item storage |
| `tween` | `any` | `nil` | Reserved/internal tween data |

The window also provides:

```luau
window.toggle_menu(true)  -- show
window.toggle_menu(false) -- hide
```

---

## 🧩 Tabs & Layout

### `library:tab(properties)`

Returns one page object for every name in `tabs`.

```luau
local overview, extras = window:tab({
    name = "Main",
    icon = "rbxassetid://6034767608",
    tabs = { "Overview", "Extras" },
})
```

| Property | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | `"Tab"` | Tab display name |
| `icon` | `string` | `rbxassetid://6034767608` | Tab icon asset |
| `tabs` | `table` | `{ "Main" }` | Sub-page names |
| `pages` | `table` | internal | Created page objects |

### `library:column(properties)`

Splits a page horizontally.

```luau
local left = overview:column({ size = 0.54 })
local right = overview:column({ size = 0.46 })
```

| Property | Type | Default | Description |
|---|---|---|---|
| `size` | `number` | `1` | Relative width |

### `library:section(properties)`

Creates a section inside a column.

```luau
local section = left:section({
    name = "Information",
    size = 0.4,
    icon = "rbxassetid://6022668898",
    default = true,
})
```

| Property | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | `"Section"` | Section title |
| `size` | `number` | `0.5` | Relative height |
| `icon` | `string` | `rbxassetid://6022668898` | Section icon |
| `fading` | `boolean` | `false` | Enable fade behavior |
| `default` | `boolean` | `false` | Start expanded when supported |

### `library:seperator(properties)`

Adds a visual separator.

```luau
section:seperator({ name = "More options" })
```

### `library:sub_tab(properties)`

Creates ordered sub-tab content.

```luau
page:sub_tab({ name = "Details", order = 1, size = 0.5 })
```

---

## 🎛️ Controls

### 🔘 Toggle

```luau
local toggle = section:toggle({
    name = "Demo Toggle",
    info = "Prints its state when changed.",
    default = true,
    type = "toggle", -- or "checkbox"
    flag = "DemoToggle",
    callback = function(state)
        print("Toggle:", state)
    end,
})
```

| Property | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | `"Toggle"` | Label |
| `info` | `string?` | `nil` | Tooltip/info text |
| `default` | `boolean` | `false` | Initial state |
| `type` | `string` | random | `"toggle"` or `"checkbox"` |
| `flag` | `string` | auto | Config flag name |
| `callback` | `function` | no-op | Called with `state` |

---

### 🎚️ Slider

```luau
section:slider({
    name = "Walk Speed",
    suffix = " studs/s",
    min = 16,
    max = 100,
    default = 16,
    interval = 1,
    callback = function(value)
        print("Value:", value)
    end,
})
```

| Property | Type | Default | Description |
|---|---|---|---|
| `name` | `string?` | `nil` | Label |
| `min` | `number` | `0` | Minimum |
| `max` | `number` | `100` | Maximum |
| `default` | `number` | `10` | Starting value |
| `suffix` | `string` | `""` | Text after value |
| `interval` / `decimal` | `number` | `1` | Step/precision |
| `callback` | `function` | no-op | Called with `value` |

---

### 📝 Label

```luau
section:label({
    name = "Welcome",
    info = "Some helper text.",
})
```

---

### 🔽 Dropdown

```luau
section:dropdown({
    name = "Mode",
    info = "Pick a mode.",
    options = { "Casual", "Ranked", "Testing" },
    multi = false,
    callback = function(option)
        print("Selected:", option)
    end,
})
```

| Property | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | `"Dropdown"` | Label |
| `options` / `items` | `table` | `{ "Option" }` | Choices |
| `multi` | `boolean` | `false` | Allow multiple selections |
| `width` | `number` | `130` | Dropdown width |
| `callback` | `function` | no-op | Called with selection |

---

### 🔘 Button

```luau
section:button({
    name = "Send Notification",
    callback = function()
        library.notifications:create_notification({
            name = "Example",
            info = "Button clicked.",
            lifetime = 3,
        })
    end,
})
```

---

### ✍️ TextBox

```luau
section:textbox({
    name = "Message",
    placeholder = "Type here...",
    default = "",
    flag = "MessageText",
    callback = function(text)
        print("Text:", text)
    end,
})
```

---

### ⌨️ Keybind

```luau
section:keybind({
    name = "Demo Keybind",
    key = Enum.KeyCode.P,
    mode = "Toggle", -- or "Hold"
    default = false,
    callback = function(active)
        print("Active:", active)
    end,
})
```

| Property | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | `"Keybind"` | Label |
| `key` | `EnumItem?` | `nil` | Starting key |
| `mode` | `string` | `"Toggle"` | `"Toggle"` or `"Hold"` |
| `default` | `boolean` | `false` | Initial active state |
| `flag` | `string` | auto | Config flag name |
| `callback` | `function` | no-op | Called with `active` |

---

### 🎨 Colorpicker

```luau
section:colorpicker({
    name = "Accent Color",
    color = Color3.fromRGB(120, 190, 255),
    callback = function(col, alpha)
        library:update_theme("accent", col)
    end,
})
```

---

### 📋 List

```luau
local list = section:list({
    options = { "One", "Two", "Three" },
    callback = function(option)
        print("List:", option)
    end,
})
```

---

## 🛠️ Setters

Most controls return their config table and support a `:set(...)` helper:

| Control | Setter |
|---|---|
| Toggle | `toggle:set(boolean)` |
| Slider | `slider:set(number)` |
| Dropdown | `dropdown:set(value)` |
| Dropdown | `dropdown:refresh_options(list)` |
| TextBox | `textbox:set(text)` |
| Keybind | `keybind:set(EnumItem / string / table)` |
| Colorpicker | `colorpicker:set(Color3, alpha)` |
| List | `list:refresh_options(list)` |

Example:

```luau
local toggle = section:toggle({ name = "Example", default = true })

toggle:set(false)
```

---

## 💾 Configs & Settings

Add the built-in Settings tab with:

```luau
library:init_config(window)
```

The Settings tab includes:

- 📝 **Config name**
- 💾 **Create / Save**
- 📂 **Load**
- 🗑️ **Delete**
- ⌨️ **Window Toggle** — default `Delete`

Internal flags:

| Flag | Purpose |
|---|---|
| `config_name_text` | Textbox value for new config name |
| `config_name_list` | Selected config name |
| `window_toggle` | Saved window toggle key |

Files used when executor file functions are available:

```text
silencio_config_<name>.json
silencio_settings.json
```

Manual helpers:

```luau
local json = library:get_config()
library:load_config(json)

library:save_settings()
library:load_settings()
```

---

## 🔔 Notifications

```luau
library.notifications:create_notification({
    name = "Silencio",
    info = "Loaded successfully.",
    lifetime = 3,
})
```

| Property | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | internal | Notification title |
| `info` | `string` | internal | Notification body |
| `lifetime` | `number` | internal | Seconds before fade |

---

## 🎨 Theming

Update the accent color at runtime:

```luau
library:update_theme("accent", Color3.fromRGB(120, 190, 255))
```

Default accent:

```lua
Color3.fromRGB(120, 190, 255)
```

Lower-level helper:

```luau
library:apply_theme(instance, "accent", "BackgroundColor3")
```

Theme groups include:

- `accent`
- `BackgroundColor3`
- `TextColor3`
- `ImageColor3`
- `ScrollBarImageColor3`

---

## 🧰 Utilities

```luau
library:next_flag()                    -- auto flag name
library:round(1.234, 2)                -- 1.23
library:convert("Delete")              -- string to EnumItem
library:convert_enum(Enum.KeyCode.Delete)

library:tween(instance, {
    Size = UDim2.fromOffset(100, 100),
}, Enum.EasingStyle.Quad, 0.25)

library:draggify(frame)
library:resizify(frame)

library:connection(signal, callback)
library:unload_menu()                  -- destroy UI and clear references
```

---

## 🛡️ Executor Compatibility

Silencio is built for executors, not Studio-only loading.

Parent resolution order:

1. `gethui()`
2. `syn.protect_gui`
3. `protect_gui`
4. `CoreGui`
5. `PlayerGui` fallback

Required executor features:

- `loadstring`
- `game:HttpGet`
- `getgenv` is supported but not required
- `readfile`, `writefile`, `isfile` are used for configs when available

Optimized and tested for **Madium** executor.

> ⚠️ Do not call the library as `loadstring(...)()` without storing the return. Use `local library = loadstring(...)()`.

---

## 💙 Credits

Created by **Hush**.

The UI footer permanently displays:

> Created by **Hush**

<small>Built with Luau for Roblox executors.</small>
