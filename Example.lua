-- Example: the Imperium mockup layout, plus the built-in Config and Appearance pages.
local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/doomanity/Imperium-Lib/refs/heads/main/ImperiumUI.lua"))()

local win = UI.newWindow({
    Title = "Imperium",
    Folder = "Imperium",               -- where configs and appearance are saved
    Mode = "glass",                    -- "glass" or "solid"
    -- BorderEffect = "Runner",        -- Runner, Twin, Pulse, Static, Off
    -- Effect = "Net",                 -- None, Net, Grid, Embers, Stars, Shine, Rain, Snow, Aurora, Matrix
    -- Opacity = 1,                    -- 0.2 .. 1
    -- Watermark = true, KeybindList = true,
    -- Logo = "rbxassetid://0",        -- optional, replaces the drawn emblem
    -- ToggleKey = Enum.KeyCode.Insert, -- default RightShift, false disables it
})

local main = win:AddTab({ Name = "Main", Width = 69 })
win:AddTab({ Name = "Visual", Width = 77 })
win:AddTab({ Name = "Helper", Width = 77 })
win:AddTab({ Name = "Misc", Width = 77 })
local appearance = win:AddTab({ Name = "Appearance", Width = 133 })

-- Main > left column. Every control here is saved in configs automatically.
local general = main:AddSection({ Name = "General", Side = "Left" })
general:AddToggle({ Name = "Placeholder", Tooltip = "Hover any control with a Tooltip to see this", Callback = function(on) print("toggle 1", on) end })
general:AddToggle({ Name = "Placeholder", Default = true })
general:AddToggle({ Name = "Placeholder" })
-- Mode: "Press" (default), "Toggle" (flips on/off) or "Hold". Bound keys show in the keybind list.
general:AddKeybind({ Name = "Keybind", Mode = "Toggle", Pressed = function(key, on) print("pressed", key, on) end })
general:AddSlider({ Name = "Value", Min = 0, Max = 100, Default = 50 })
general:AddDropdown({ Name = "Mode", Values = { "Default", "Option 2", "Option 3" }, Default = "Default" })

-- Main > right column: working config manager (name box, list, Load/Save/Create/Delete)
win:AddConfigSection(main, "Right")

-- Appearance tab: presets, colours, glass/solid, border animation, background effects
win:AddAppearanceSection(appearance)

-- load the config marked as autoload, after everything above exists
win:LoadAutoloadConfig()

win:Notify({ Title = "Imperium", Text = "Loaded. RightShift hides the menu." })
