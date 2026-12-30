local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/doomanity/Imperium-Lib/refs/heads/main/ImperiumUI.lua"))()

local win
local loader = UI.Loader({ Title = "Imperium", Text = "Waiting for the game" })

loader:Run(function()
    loader:Await(function() return game:IsLoaded() end, 20)
    loader:Set("Building menu", 0.6)

    win = UI.newWindow({
        Title = "Imperium",
        Folder = "Imperium",
        Intro = false,
        Layout = "Top", -- "Top", "Split" or "Character" (every section floats around your body in 3D)
        ThreeD = false,
    })

    local main = win:AddTab({ Name = "Main", Width = 69 })
    local character = win:AddTab({ Name = "Character" })
    local helper = win:AddTab({ Name = "Helper", Width = 77 })
    win:AddTab({ Name = "Misc", Width = 77 })

    local general = main:AddSection({ Name = "General", Side = "Left" })
    general:AddToggle({ Name = "Placeholder", Tooltip = "Tooltips show up when you hover", Callback = function(on) win:Log("toggle is " .. tostring(on)) end })
    general:AddToggle({ Name = "Placeholder", Default = true })
    general:AddToggle({ Name = "Placeholder" })
    general:AddKeybind({ Name = "Keybind", Mode = "Toggle", Pressed = function(key, on) win:Log(key.Name .. " pressed, now " .. tostring(on)) end })
    general:AddSlider({ Name = "Value", Min = 0, Max = 100, Default = 50 })
    general:AddDropdown({ Name = "Mode", Values = { "Default", "Option 2", "Option 3" }, Default = "Default" })
    general:AddDropdown({ Name = "Pick many", Multi = true, Values = { "Red", "Green", "Blue", "Gold" }, Default = { "Gold" } })

    local extra = main:AddSection({ Name = "Extra", Side = "Right" })
    extra:AddTextbox({ Placeholder = "Type something", Callback = function(t) win:Log("typed: " .. t) end })
    extra:AddColorPicker({ Name = "Color", Default = Color3.fromRGB(240, 192, 80) })
    extra:AddButtonRow({
        { Name = "Notify", Callback = function() win:Notify({ Text = "Hello!" }) end },
        { Name = "Ask", Callback = function()
            win:Confirm({ Title = "Question", Text = "Do you like the menu?", ConfirmText = "Yes", CancelText = "No", Callback = function(yes)
                win:Log(yes and "they said yes" or "they said no", yes and "success" or "warn")
            end })
        end },
    })
    extra:AddButton({ Name = "Open output", Callback = function() win:SetConsole(true) end })

    local avatar = character:AddSection({ Name = "Avatar", Side = "Left" })
    local view = avatar:AddCharacterView({ Height = 260, Spin = true })
    avatar:AddButton({ Name = "Refresh", Callback = function() view:Refresh() end })

    local info = character:AddSection({ Name = "Info", Side = "Right" })
    info:AddParagraph({ Title = "Character view", Text = "Shows your own avatar. Drag to rotate, scroll to zoom." })

    local debug = helper:AddSection({ Name = "Hitbox debug", Side = "Left", Part = "Torso" }) -- Part: which body part its window hangs on

    local server = debug:AddToggle({ Name = "Show server hitbox" })
    local serverSettings = server:AddSettings()
    serverSettings:AddColorPicker({ Name = "Server color", Default = Color3.fromRGB(255, 90, 90) })
    serverSettings:AddSlider({ Name = "Server thickness", Min = 1, Max = 5, Default = 2 })

    local client = debug:AddToggle({ Name = "Show client hitbox" })
    local clientSettings = client:AddSettings()
    clientSettings:AddColorPicker({ Name = "Client color", Default = Color3.fromRGB(90, 160, 255) })
    local offset = clientSettings:AddToggle({ Name = "Ping offset" })
    clientSettings:AddSlider({ Name = "Offset ms", Min = 0, Max = 300, Default = 80, DependsOn = offset })

    local feats = helper:AddSection({ Name = "Features", Side = "Right" })
    local trail = feats:AddToggle({ Name = "Trail" })
    local trailSettings = helper:AddSection({ Name = "Trail settings", Side = "Right", DependsOn = trail })
    trailSettings:AddSlider({ Name = "Length", Min = 1, Max = 20, Default = 8 })
    trailSettings:AddColorPicker({ Name = "Trail color" })

    win:LoadAutoloadConfig()
end)

if win then
    win:Notify({ Title = "Imperium", Text = "Click the emblem for settings." })
end
