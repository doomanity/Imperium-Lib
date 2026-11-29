-- Example: the layout from the Imperium screenshot, built with ImperiumUI.
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/doomanity/Imperium-Lib/refs/heads/main/ImperiumUI.lua"))()

local win = UI.newWindow({
    Title = "Imperium",
    -- Logo = "rbxassetid://0",       -- optional, replaces the drawn emblem
    -- ToggleKey = Enum.KeyCode.Insert, -- default is RightShift, false disables it
})

local main = win:AddTab({ Name = "Main" })
win:AddTab({ Name = "Visual" })
win:AddTab({ Name = "Helper" })
win:AddTab({ Name = "Misc" })
local appearance = win:AddTab({ Name = "Appearance" })

-- Main > left column
local general = main:AddSection({ Name = "General", Side = "Left" })
general:AddToggle({ Name = "Placeholder" })
general:AddToggle({ Name = "Placeholder", Default = true })
general:AddToggle({ Name = "Placeholder" })
general:AddKeybind({ Name = "Keybind", Pressed = function(key) print("pressed", key) end })
general:AddSlider({ Name = "Value", Min = 0, Max = 100, Default = 50, Callback = function(v) print("value", v) end })
general:AddDropdown({ Name = "Mode", Values = { "Default", "Option 2", "Option 3" }, Default = "Default" })

-- Main > right column
local config = main:AddSection({ Name = "Config", Side = "Right" })
config:AddTextbox({ Placeholder = "Config Name" })
config:AddDropdown({ Values = { "Default" }, Default = "Default", Divider = false })
config:AddButtonRow({ { Name = "Load" }, { Name = "Save" } })
config:AddButtonRow({ { Name = "Create" }, { Name = "Delete" } })
config:AddDivider()

-- Appearance: RGB colour picker that recolours the whole UI
local theme = appearance:AddSection({ Name = "Theme", Side = "Left" })
theme:AddColorPicker({
    Name = "Accent",
    Default = UI.Theme.accent,
    Callback = function(color) win:SetAccent(color) end,
})
