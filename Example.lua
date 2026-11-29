-- Example: the Imperium mockup layout.
-- All UI settings (theme, effects, watermark, keybind list, menu key, configs)
-- are built in: click the emblem in the top left to open them.
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/doomanity/Imperium-Lib/refs/heads/main/ImperiumUI.lua"))()

local win = UI.newWindow({
    Title = "Imperium",
    Folder = "Imperium",               -- where configs, appearance and the logo are saved
    -- Mode = "glass",                 -- "glass" or "solid"
    -- Logo = "rbxassetid://0",        -- your own uploaded logo instead of the built-in one
    -- ToggleKey = Enum.KeyCode.Insert, -- default RightShift (can also be changed in settings)
})

local main = win:AddTab({ Name = "Main", Width = 69 })
win:AddTab({ Name = "Visual", Width = 77 })
win:AddTab({ Name = "Helper", Width = 77 })
win:AddTab({ Name = "Misc", Width = 77 })

-- Main > left column. Every control is saved in configs automatically.
local general = main:AddSection({ Name = "General", Side = "Left" })
general:AddToggle({ Name = "Placeholder", Tooltip = "Hover any control with a Tooltip to see this", Callback = function(on) print("toggle 1", on) end })
general:AddToggle({ Name = "Placeholder", Default = true })
general:AddToggle({ Name = "Placeholder" })
-- Mode: "Press" (default), "Toggle" (flips on/off) or "Hold". Bound keys show in the keybind list.
general:AddKeybind({ Name = "Keybind", Mode = "Toggle", Pressed = function(key, on) print("pressed", key, on) end })
general:AddSlider({ Name = "Value", Min = 0, Max = 100, Default = 50 })
general:AddDropdown({ Name = "Mode", Values = { "Default", "Option 2", "Option 3" }, Default = "Default" })

-- Main > right column: your own controls
local extra = main:AddSection({ Name = "Extra", Side = "Right" })
extra:AddTextbox({ Placeholder = "Type something", Callback = function(t) print("text", t) end })
extra:AddColorPicker({ Name = "Color", Default = Color3.fromRGB(240, 192, 80) })
extra:AddButtonRow({ { Name = "Hello", Callback = function() win:Notify({ Text = "Hello!" }) end }, { Name = "Settings", Callback = function() win:OpenSettings() end } })

-- load the config marked as autoload, after everything above exists
win:LoadAutoloadConfig()

win:Notify({ Title = "Imperium", Text = "Loaded. Click the emblem for settings." })
