-- Example: the layout from the Imperium mockup, built with ImperiumUI.
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/doomanity/Imperium-Lib/refs/heads/main/ImperiumUI.lua"))()

local win = UI.newWindow({
    Title = "Imperium",
    Mode = "glass",                    -- "glass" or "solid"
    Neon = true,                       -- glow + light running around the border
    NeonSpeed = 4,                     -- seconds per lap
    -- Logo = "rbxassetid://0",        -- optional, replaces the drawn emblem
    -- ToggleKey = Enum.KeyCode.Insert, -- default RightShift, false disables it
})

-- widths match the mockup tab sizes
local main = win:AddTab({ Name = "Main", Width = 69 })
win:AddTab({ Name = "Visual", Width = 77 })
win:AddTab({ Name = "Helper", Width = 77 })
win:AddTab({ Name = "Misc", Width = 77 })
local appearance = win:AddTab({ Name = "Appearance", Width = 133 })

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

-- Appearance: glass / solid switch and an RGB colour picker for the accent
local theme = appearance:AddSection({ Name = "Theme", Side = "Left" })
theme:AddDropdown({
    Name = "Style", Values = { "glass", "solid" }, Default = win:GetMode(),
    Callback = function(m) win:SetMode(m) end,
})
theme:AddToggle({ Name = "Neon border", Default = true, Callback = function(on) win:SetNeon(on) end })
theme:AddSlider({ Name = "Neon speed", Min = 1, Max = 10, Default = 4, Suffix = "s", Callback = function(v) win:SetNeonSpeed(v) end })
theme:AddColorPicker({
    Name = "Accent",
    Default = UI.Theme.accent,
    Callback = function(color) win:SetAccent(color) end,
})
