--!nocheck
-- Imperium UI Library v1.0
-- Standalone, no external dependencies. Designed for seamless integration.

local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LP = game:GetService("Players").LocalPlayer
local V2 = Vector2.new

local THEME = {
    mode       = "glass",
    accent     = Color3.fromRGB(119,120,255),
    bg         = Color3.fromRGB(20,20,26),
    panel      = Color3.fromRGB(28,28,36),
    panelAlt   = Color3.fromRGB(36,36,46),
    stroke     = Color3.fromRGB(50,50,65),
    text       = Color3.fromRGB(255,255,255),
    subtext    = Color3.fromRGB(140,140,160),
    glassAlpha = 0.05,
    solidAlpha = 0.0,
    radius     = 12,
}

local _uiRegistry = {}
local function reg(obj, apply)
    _uiRegistry[#_uiRegistry+1] = {obj=obj, apply=apply}
    pcall(apply, obj)
end
local function ApplyTheme()
    for _, e in ipairs(_uiRegistry) do pcall(e.apply, e.obj) end
end

-- Standard Lucide icons mapped to Roblox asset IDs
local ICONS = {
    Home = "rbxassetid://7734031692",
    Eye = "rbxassetid://7734015853",
    Box = "rbxassetid://7733977554",
    Settings = "rbxassetid://7734068321",
    Monitor = "rbxassetid://7734020940",
    Play = "rbxassetid://7734041724",
    Zap = "rbxassetid://7734084232",
    Layers = "rbxassetid://7734018672",
    X = "rbxassetid://7734099316",
    Minus = "rbxassetid://7734051301",
    Sparkle = "rbxassetid://7734074835",
    ChevronDown = "rbxassetid://7733941566",
}

local function CreateIcon(name, size, color, parent)
    local frame = Instance.new("Frame")
    frame.BackgroundTransparency = 1
    frame.Size = UDim2.fromOffset(size, size)
    frame.Parent = parent
    local img = Instance.new("ImageLabel")
    img.BackgroundTransparency = 1
    img.Size = UDim2.new(1,0,1,0)
    img.Image = ICONS[name] or ICONS.Sparkle
    img.ImageColor3 = color
    img.Parent = frame
    return frame
end

local function mk(class, props)
    local i = Instance.new(class)
    for k, v in pairs(props) do i[k] = v end
    return i
end

local UI = {}
UI.__index = UI

function UI.newWindow(opts)
    opts = opts or {}
    local self = setmetatable({}, UI)
    local w = opts.Size or UDim2.new(0, 900, 0, 600)
    local gui = mk("ScreenGui", { Name="ImperiumUI", ResetOnSpawn=false, IgnoreGuiInset=true, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, DisplayOrder=100 })
    pcall(function() gui.Parent = gethui() end)
    if not gui.Parent then pcall(function() gui.Parent = game:GetService("CoreGui") end) end
    if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

    local root = mk("Frame", { Name="Root", BackgroundColor3=THEME.bg, BorderSizePixel=0, Size=w, Position=UDim2.new(0.5,0,0.5,0), AnchorPoint=Vector2.new(0.5,0.5), ClipsDescendants=true, Visible=true })
    root.Parent = gui
    local rc = mk("UICorner", {CornerRadius=UDim.new(0, THEME.radius)}); rc.Parent = root
    local rs = mk("UIStroke", {Color=THEME.stroke, Thickness=1, Transparency=0.0}); rs.Parent = root

    -- Glass layer
    local glass = mk("Frame", { Name="Glass", BackgroundColor3=THEME.bg, BackgroundTransparency=0.05, Size=UDim2.new(1,0,1,0), ZIndex=0 })
    glass.Parent = root
    local gc = mk("UICorner", {CornerRadius=UDim.new(0,THEME.radius)}); gc.Parent = glass
    local bgGrad = mk("UIGradient", {Rotation=90, Color=ColorSequence.new(Color3.fromRGB(20,20,26), Color3.fromRGB(10,10,15))})
    bgGrad.Parent = glass

    -- Top Header
    local header = mk("Frame", { Name="Header", BackgroundTransparency=1, Size=UDim2.new(1,0,0,64), ZIndex=3 })
    header.Parent = root
    
    local logoFrame = mk("Frame", { BackgroundTransparency=1, Size=UDim2.new(0,32,0,32), Position=UDim2.new(0,24,0.5,0), AnchorPoint=Vector2.new(0,0.5), ZIndex=3 })
    logoFrame.Parent = header
    CreateIcon("Sparkle", 32, THEME.text, logoFrame)

    local title = mk("TextLabel", { BackgroundTransparency=1, Position=UDim2.new(0,68,0,10), Size=UDim2.new(0,400,0,24), Font=Enum.Font.GothamBold, TextSize=18, TextXAlignment=Enum.TextXAlignment.Left, TextColor3=THEME.text, Text="Panel", ZIndex=3 })
    title.Parent = header
    
    local subtitle = mk("TextLabel", { BackgroundTransparency=1, Position=UDim2.new(0,68,0,32), Size=UDim2.new(0,400,0,16), Font=Enum.Font.Gotham, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left, TextColor3=THEME.subtext, Text="Third Party Tool", ZIndex=3 })
    subtitle.Parent = header

    -- Window Controls
    local close = mk("TextButton", { BackgroundTransparency=1, Size=UDim2.new(0,32,0,32), Position=UDim2.new(1,-44,0.5,0), AnchorPoint=Vector2.new(0,0.5), Text="", ZIndex=3, AutoButtonColor=false })
    close.Parent = header
    CreateIcon("X", 16, THEME.subtext, close)

    local min = mk("TextButton", { BackgroundTransparency=1, Size=UDim2.new(0,32,0,32), Position=UDim2.new(1,-84,0.5,0), AnchorPoint=Vector2.new(0,0.5), Text="", ZIndex=3, AutoButtonColor=false })
    min.Parent = header
    CreateIcon("Minus", 16, THEME.subtext, min)

    -- Header Separator
    local headerLine = mk("Frame", {BackgroundColor3=THEME.stroke, BackgroundTransparency=0.5, Size=UDim2.new(1,0,0,1), Position=UDim2.new(0,0,1,0), BorderSizePixel=0, ZIndex=3})
    headerLine.Parent = header

    -- Left Rail (Sidebar)
    local rail = mk("Frame", { Name="Rail", BackgroundTransparency=1, Size=UDim2.new(0, 200, 1, -64), Position=UDim2.new(0, 0, 0, 64), ZIndex=2 })
    rail.Parent = root
    local railList = mk("UIListLayout", {Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder}); railList.Parent = rail
    local railPad = mk("UIPadding", {PaddingLeft=UDim.new(0,16), PaddingRight=UDim.new(0,16), PaddingTop=UDim.new(0,16)}); railPad.Parent = rail

    -- Vertical Separator
    local railLine = mk("Frame", {BackgroundColor3=THEME.stroke, BackgroundTransparency=0.5, Size=UDim2.new(0,1,1,0), Position=UDim2.new(0,200,0,0), BorderSizePixel=0, ZIndex=3})
    railLine.Parent = root

    -- Content Area
    local content = mk("Frame", { Name="Content", BackgroundTransparency=1, Size=UDim2.new(1,-200,1,-64), Position=UDim2.new(0,200,0,64), ZIndex=2 })
    content.Parent = root
    local contentPad = mk("UIPadding", {PaddingLeft=UDim.new(0,32), PaddingRight=UDim.new(0,32), PaddingTop=UDim.new(0,32), PaddingBottom=UDim.new(0,32)}); contentPad.Parent = content

    -- Drag
    local dragging, dragStart, startPos = false, nil, nil
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; startPos = root.Position
        end
    end)
    header.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    close.MouseButton1Click:Connect(function() root.Visible = false end)
    min.MouseButton1Click:Connect(function() root.Visible = false end)

    self.gui = gui
    self.root = root
    self.title = title
    self.tabs = {}
    self.current = nil

    reg(root, function(o) o.BackgroundColor3 = THEME.bg; rs.Color = THEME.stroke end)
    reg(glass, function(o) o.BackgroundColor3 = THEME.bg; o.BackgroundTransparency = THEME.mode == "glass" and 0.05 or 1 end)
    reg(title, function(o) o.TextColor3 = THEME.text end)
    reg(subtitle, function(o) o.TextColor3 = THEME.subtext end)
    reg(close, function(o) o.TextColor3 = THEME.subtext end)
    reg(min, function(o) o.TextColor3 = THEME.subtext end)
    reg(headerLine, function(o) o.BackgroundColor3 = THEME.stroke end)
    reg(railLine, function(o) o.BackgroundColor3 = THEME.stroke end)

    function self:Toggle() root.Visible = not root.Visible end
    function self:IsOpen() return root.Visible end

    function self:AddTab(o)
        o = o or {}
        local name = o.Name or "Tab"
        local iconName = o.Icon or "Home"
        
        local btn = mk("TextButton", {
            BackgroundColor3 = THEME.bg, BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 44),
            Font = Enum.Font.Gotham, TextSize = 14, Text = "     " .. name,
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = THEME.subtext,
            AutoButtonColor = false, LayoutOrder = #self.tabs + 1,
        })
        btn.Parent = rail
        local bc = mk("UICorner", {CornerRadius=UDim.new(0, 8)}); bc.Parent = btn
        
        local iconFrame = mk("Frame", { BackgroundTransparency=1, Size=UDim2.new(0,20,0,20), Position=UDim2.new(0,12,0.5,0), AnchorPoint=Vector2.new(0,0.5) })
        iconFrame.Parent = btn
        CreateIcon(iconName, 20, THEME.subtext, iconFrame)
        
        local page = mk("ScrollingFrame", {
            Name="Page_"..name, BackgroundTransparency=1,
            Size=UDim2.new(1,0,1,0), Visible=false,
            ScrollBarThickness=0, CanvasSize=UDim2.new(0,0,0,0),
            AutomaticCanvasSize=Enum.AutomaticSize.Y, BorderSizePixel=0,
        })
        page.Parent = content
        local pageList = mk("UIListLayout", {Padding=UDim.new(0,24), SortOrder=Enum.SortOrder.LayoutOrder}); pageList.Parent = page

        local tab = { name=name, button=btn, page=page, columns={}, sections={} }

        -- Page Header
        local headerFrame = mk("Frame", { BackgroundTransparency=1, Size=UDim2.new(1,0,0,48), LayoutOrder=0 })
        headerFrame.Parent = page
        
        local pageTitle = mk("TextLabel", { BackgroundTransparency=1, Size=UDim2.new(1,0,0,28), Font=Enum.Font.GothamBold, TextSize=24, TextXAlignment=Enum.TextXAlignment.Left, TextColor3=THEME.text, Text=name })
        pageTitle.Parent = headerFrame
        
        local pageSub = mk("TextLabel", { BackgroundTransparency=1, Position=UDim2.new(0,0,0,28), Size=UDim2.new(1,0,0,20), Font=Enum.Font.Gotham, TextSize=14, TextXAlignment=Enum.TextXAlignment.Left, TextColor3=THEME.subtext, Text="General features and core functions." })
        pageSub.Parent = headerFrame

        function tab:AddSection(so)
            so = so or {}
            local side = so.Side or "Left"
            local key = side
            local col = self.columns[key]
            if not col then
                local colFrame = mk("Frame", {
                    BackgroundTransparency=1, Size=UDim2.new(0.5,-8,0,0),
                    Position = side == "Left" and UDim2.new(0,0,0,0) or UDim2.new(0.5,8,0,0),
                    AutomaticSize=Enum.AutomaticSize.Y,
                    LayoutOrder = side == "Left" and 1 or 2,
                })
                colFrame.Parent = self.page
                local ll = mk("UIListLayout", {Padding=UDim.new(0,12), SortOrder=Enum.SortOrder.LayoutOrder}); ll.Parent = colFrame
                col = { frame=colFrame, list=ll }
                self.columns[key] = col
            end

            -- Card
            local secFrame = mk("Frame", {
                BackgroundColor3=THEME.panel,
                BackgroundTransparency=0,
                BorderSizePixel=0, Size=UDim2.new(1,0,0,0),
                AutomaticSize=Enum.AutomaticSize.Y,
                LayoutOrder=#self.sections+1,
            })
            secFrame.Parent = col.frame
            local sc = mk("UICorner", {CornerRadius=UDim.new(0, THEME.radius)}); sc.Parent = secFrame
            local ss = mk("UIStroke", {Color=THEME.stroke, Thickness=1, Transparency=0.0}); ss.Parent = secFrame
            
            local spad = mk("UIPadding", {PaddingLeft=UDim.new(0,16), PaddingRight=UDim.new(0,16), PaddingTop=UDim.new(0,16), PaddingBottom=UDim.new(0,16)}); spad.Parent = secFrame
            
            local body = mk("Frame", {BackgroundTransparency=1, Size=UDim2.new(1,0,0,0), AutomaticSize=Enum.AutomaticSize.Y})
            body.Parent = secFrame
            local bodyList = mk("UIListLayout", {Padding=UDim.new(0,12), SortOrder=Enum.SortOrder.LayoutOrder}); bodyList.Parent = body

            self.sections[#self.sections+1] = secFrame
            reg(secFrame, function(o)
                o.BackgroundColor3 = THEME.panel
                ss.Color = THEME.stroke
            end)

            local section = {}

            local function row(h)
                local r = mk("Frame", {BackgroundTransparency=1, Size=UDim2.new(1,0,0,h or 32), LayoutOrder=#body:GetChildren()})
                r.Parent = body
                return r
            end

            function section:AddToggle(to)
                to = to or {}
                local r = row(32)
                
                local tIconFrame = mk("Frame", { BackgroundTransparency=1, Size=UDim2.new(0,20,0,20), Position=UDim2.new(0,0,0.5,0), AnchorPoint=Vector2.new(0,0.5) })
                tIconFrame.Parent = r
                CreateIcon(to.Icon or "Play", 20, THEME.text, tIconFrame)

                local lbl = mk("TextLabel", {BackgroundTransparency=1, Position=UDim2.new(0,32,0,0), Size=UDim2.new(1,-80,1,0), Font=Enum.Font.Gotham, TextSize=14, TextXAlignment=Enum.TextXAlignment.Left, TextColor3=THEME.text, Text=to.Name or "Toggle"})
                lbl.Parent = r
                
                local sw = mk("Frame", {BackgroundColor3=THEME.stroke, BorderSizePixel=0, Size=UDim2.new(0,42,0,24), Position=UDim2.new(1,-42,0.5,0), AnchorPoint=Vector2.new(0,0.5)})
                sw.Parent = r
                local sc2 = mk("UICorner", {CornerRadius=UDim.new(1,0)}); sc2.Parent = sw
                local knob = mk("Frame", {BackgroundColor3=THEME.text, BorderSizePixel=0, Size=UDim2.new(0,18,0,18), Position=UDim2.new(0,3,0.5,0), AnchorPoint=Vector2.new(0,0.5)})
                knob.Parent = sw
                local kc = mk("UICorner", {CornerRadius=UDim.new(1,0)}); kc.Parent = knob
                
                local state = to.Default and true or false
                local function paint()
                    sw.BackgroundColor3 = state and THEME.accent or THEME.stroke
                    knob.Position = state and UDim2.new(1,-21,0.5,0) or UDim2.new(0,3,0.5,0)
                end
                paint()
                reg(sw, function(o) o.BackgroundColor3 = state and THEME.accent or THEME.stroke end)
                reg(lbl, function(o) o.TextColor3 = THEME.text end)
                reg(knob, function(o) o.BackgroundColor3 = Color3.fromRGB(255,255,255) end)
                
                local click = mk("TextButton", {BackgroundTransparency=1, Size=UDim2.new(1,0,1,0), Text=""})
                click.Parent = r
                local api = {}
                function api:Get() return state end
                function api:Set(v)
                    state = v and true or false
                    paint()
                    if to.Callback then pcall(to.Callback, state) end
                end
                click.MouseButton1Click:Connect(function() api:Set(not state) end)
                if to.Callback then pcall(to.Callback, state) end
                return api
            end

            function section:AddDropdown(do_)
                do_ = do_ or {}
                local r = row(32)
                
                local tIconFrame = mk("Frame", { BackgroundTransparency=1, Size=UDim2.new(0,20,0,20), Position=UDim2.new(0,0,0.5,0), AnchorPoint=Vector2.new(0,0.5) })
                tIconFrame.Parent = r
                CreateIcon(do_.Icon or "Layers", 20, THEME.text, tIconFrame)

                local lbl = mk("TextLabel", {BackgroundTransparency=1, Position=UDim2.new(0,32,0,0), Size=UDim2.new(0.5,0,1,0), Font=Enum.Font.Gotham, TextSize=14, TextXAlignment=Enum.TextXAlignment.Left, TextColor3=THEME.text, Text=do_.Name or "Dropdown"})
                lbl.Parent = r
                
                local btn = mk("TextButton", {BackgroundColor3=THEME.bg, BorderSizePixel=0, Size=UDim2.new(0,120,0,32), Position=UDim2.new(1,-120,0,0), Font=Enum.Font.Gotham, TextSize=12, TextColor3=THEME.text, Text=tostring(do_.Default or (do_.Values and do_.Values[1]) or "")})
                btn.Parent = r
                local bc = mk("UICorner", {CornerRadius=UDim.new(0,6)}); bc.Parent = btn
                local bs = mk("UIStroke", {Color=THEME.stroke, Thickness=1, Transparency=0.0}); bs.Parent = btn
                
                local chevronFrame = mk("Frame", { BackgroundTransparency=1, Size=UDim2.new(0,14,0,14), Position=UDim2.new(1,-24,0.5,0), AnchorPoint=Vector2.new(0,0.5) })
                chevronFrame.Parent = btn
                CreateIcon("ChevronDown", 14, THEME.subtext, chevronFrame)

                local menu = mk("Frame", {BackgroundColor3=THEME.panel, BorderSizePixel=0, Size=UDim2.new(0,120,0,0), Position=UDim2.new(0,0,1,4), Visible=false, AutomaticSize=Enum.AutomaticSize.Y, ZIndex=50})
                menu.Parent = btn
                local mc = mk("UICorner", {CornerRadius=UDim.new(0,6)}); mc.Parent = menu
                local ms = mk("UIStroke", {Color=THEME.stroke, Thickness=1, Transparency=0.0}); ms.Parent = menu
                local mll = mk("UIListLayout", {Padding=UDim.new(0,1), SortOrder=Enum.SortOrder.LayoutOrder}); mll.Parent = menu
                local mp = mk("UIPadding", {PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,4)}); mp.Parent = menu
                
                local cur = tostring(do_.Default or (do_.Values and do_.Values[1]) or "")
                for i, v in ipairs(do_.Values or {}) do
                    local it = mk("TextButton", {BackgroundTransparency=1, Size=UDim2.new(1,0,0,24), Font=Enum.Font.Gotham, TextSize=12, TextColor3=THEME.text, Text=tostring(v), TextXAlignment=Enum.TextXAlignment.Center, LayoutOrder=i})
                    it.Parent = menu
                    it.MouseButton1Click:Connect(function()
                        cur = tostring(v); btn.Text = cur; menu.Visible = false
                        if do_.Callback then pcall(do_.Callback, v) end
                    end)
                    reg(it, function(o) o.TextColor3 = THEME.text end)
                end
                
                btn.MouseButton1Click:Connect(function() menu.Visible = not menu.Visible end)
                reg(btn, function(o) o.BackgroundColor3 = THEME.bg; o.TextColor3 = THEME.text end)
                reg(menu, function(o) o.BackgroundColor3 = THEME.panel end)
                reg(lbl, function(o) o.TextColor3 = THEME.text end)
                local api = {}
                function api:Get() return cur end
                function api:Set(v) cur = tostring(v); btn.Text = cur; if do_.Callback then pcall(do_.Callback, v) end end
                if do_.Callback then pcall(do_.Callback, do_.Default or (do_.Values and do_.Values[1])) end
                return api
            end

            function section:AddSlider(so)
                so = so or {}
                local min, max = so.Min or 0, so.Max or 100
                local r = row(44)
                
                local tIconFrame = mk("Frame", { BackgroundTransparency=1, Size=UDim2.new(0,20,0,20), Position=UDim2.new(0,0,0,2) })
                tIconFrame.Parent = r
                CreateIcon(so.Icon or "Zap", 20, THEME.text, tIconFrame)

                local lbl = mk("TextLabel", {BackgroundTransparency=1, Position=UDim2.new(0,32,0,0), Size=UDim2.new(1,-60,0,20), Font=Enum.Font.Gotham, TextSize=14, TextXAlignment=Enum.TextXAlignment.Left, TextColor3=THEME.text, Text=so.Name or "Slider"})
                lbl.Parent = r
                local val = mk("TextLabel", {BackgroundTransparency=1, Size=UDim2.new(0,60,0,20), Position=UDim2.new(1,-60,0,0), Font=Enum.Font.Gotham, TextSize=12, TextXAlignment=Enum.TextXAlignment.Right, TextColor3=THEME.subtext, Text=""})
                val.Parent = r
                local track = mk("Frame", {BackgroundColor3=THEME.stroke, BorderSizePixel=0, Size=UDim2.new(1,0,0,4), Position=UDim2.new(0,0,0,32)})
                track.Parent = r
                local tc = mk("UICorner", {CornerRadius=UDim.new(1,0)}); tc.Parent = track
                local fill = mk("Frame", {BackgroundColor3=THEME.text, BorderSizePixel=0, Size=UDim2.new(0,0,1,0)})
                fill.Parent = track
                local fc = mk("UICorner", {CornerRadius=UDim.new(1,0)}); fc.Parent = fill
                local knob = mk("Frame", {BackgroundColor3=THEME.text, BorderSizePixel=0, Size=UDim2.new(0,10,0,10), AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new(0,0,0.5,0)})
                knob.Parent = track
                local kc = mk("UICorner", {CornerRadius=UDim.new(1,0)}); kc.Parent = knob
                local raw = so.Default or min
                local function clampn(v) return math.clamp(v, min, max) end
                local function paint()
                    local t = (raw - min) / math.max(max - min, 1e-6)
                    fill.Size = UDim2.new(t,0,1,0)
                    knob.Position = UDim2.new(t,0,0.5,0)
                    val.Text = string.format("%d%s", math.floor(raw+0.5), so.Suffix or "")
                end
                paint()
                reg(fill, function(o) o.BackgroundColor3 = THEME.text end)
                reg(knob, function(o) o.BackgroundColor3 = THEME.text end)
                reg(val, function(o) o.TextColor3 = THEME.subtext end)
                reg(lbl, function(o) o.TextColor3 = THEME.text end)
                local dragging = false
                local function setFromX(x)
                    local absX = track.AbsolutePosition.X
                    local w = track.AbsoluteSize.X
                    local t = math.clamp((x - absX) / math.max(w,1), 0, 1)
                    raw = clampn(min + t*(max-min))
                    paint()
                    if so.Callback then pcall(so.Callback, raw) end
                end
                track.InputBegan:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                        dragging = true; setFromX(i.Position.X)
                    end
                end)
                UIS.InputChanged:Connect(function(i)
                    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                        setFromX(i.Position.X)
                    end
                end)
                UIS.InputEnded:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
                end)
                local api = {}
                function api:Get() return raw end
                function api:Set(v) raw = clampn(v); paint(); if so.Callback then pcall(so.Callback, raw) end end
                if so.Callback then pcall(so.Callback, raw) end
                return api
            end

            function section:AddColorPicker(cp)
                cp = cp or {}
                local r = row(32)
                
                local tIconFrame = mk("Frame", { BackgroundTransparency=1, Size=UDim2.new(0,20,0,20), Position=UDim2.new(0,0,0.5,0), AnchorPoint=Vector2.new(0,0.5) })
                tIconFrame.Parent = r
                CreateIcon(cp.Icon or "Eye", 20, THEME.text, tIconFrame)

                local lbl = mk("TextLabel", {BackgroundTransparency=1, Position=UDim2.new(0,32,0,0), Size=UDim2.new(1,-64,1,0), Font=Enum.Font.Gotham, TextSize=14, TextXAlignment=Enum.TextXAlignment.Left, TextColor3=THEME.text, Text=cp.Name or "Color"})
                lbl.Parent = r
                local cur = cp.Default or Color3.fromRGB(255,255,255)
                local sw = mk("TextButton", {BackgroundColor3=cur, BorderSizePixel=0, Size=UDim2.new(0,24,0,18), Position=UDim2.new(1,-24,0.5,0), AnchorPoint=Vector2.new(0,0.5), Text=""})
                sw.Parent = r
                local sc = mk("UICorner", {CornerRadius=UDim.new(0,3)}); sc.Parent = sw
                local ss = mk("UIStroke", {Color=THEME.stroke, Thickness=1, Transparency=0.2}); ss.Parent = sw
                reg(lbl, function(o) o.TextColor3 = THEME.text end)
                
                local pickerGui = mk("ScreenGui", {Name="IMP_ColorPicker", ResetOnSpawn=false, DisplayOrder=200})
                pcall(function() pickerGui.Parent = gethui() end)
                if not pickerGui.Parent then pickerGui.Parent = LP:WaitForChild("PlayerGui") end
                local pf = mk("Frame", {BackgroundColor3=THEME.panel, BorderSizePixel=0, Size=UDim2.new(0,240,0,200), Visible=false})
                pf.Parent = pickerGui
                local pc = mk("UICorner", {CornerRadius=UDim.new(0,6)}); pc.Parent = pf
                local ps = mk("UIStroke", {Color=THEME.stroke, Thickness=1}); ps.Parent = pf
                local pr = mk("Frame", {BackgroundColor3=Color3.fromRGB(255,0,0), Size=UDim2.new(1,-20,0,120), Position=UDim2.new(0,10,0,10), BorderSizePixel=0, ClipsDescendants=true})
                pr.Parent = pf
                local prc = mk("UICorner", {CornerRadius=UDim.new(0,4)}); prc.Parent = pr
                local sv = mk("Frame", {BackgroundColor3=Color3.fromRGB(255,255,255), Size=UDim2.new(0,12,1,0), Position=UDim2.new(0,0,0,0), BorderSizePixel=0, ZIndex=2})
                sv.Parent = pr
                local sh = mk("Frame", {BackgroundColor3=Color3.fromRGB(0,0,0), Size=UDim2.new(1,0,0,0), Position=UDim2.new(0,0,1,0), BorderSizePixel=0, ZIndex=2, BackgroundTransparency=0})
                sh.Parent = pr
                local sr = mk("Frame", {BackgroundColor3=Color3.fromRGB(255,0,0), Size=UDim2.new(1,0,1,0), BorderSizePixel=0, ZIndex=1})
                sr.Parent = pr
                local rS = mk("UIGradient", {Rotation=0, Color=ColorSequence.new(Color3.fromRGB(255,255,255), Color3.fromRGB(255,0,0)), Transparency=NumberSequence.new{NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(1,0)}}); rS.Parent = sr
                local svG = mk("UIGradient", {Rotation=90, Color=ColorSequence.new(Color3.fromRGB(0,0,0), Color3.fromRGB(255,255,255)), Transparency=NumberSequence.new{NumberSequenceKeypoint.new(0,0), NumberSequenceKeypoint.new(1,1)}}); svG.Parent = sv
                local shG = mk("UIGradient", {Rotation=90, Color=ColorSequence.new(Color3.fromRGB(0,0,0), Color3.fromRGB(0,0,0)), Transparency=NumberSequence.new{NumberSequenceKeypoint.new(0,0), NumberSequenceKeypoint.new(1,1)}}); shG.Parent = sh
                local hsv = {h=0,s=1,v=1}
                local hsvToColor = function() return Color3.fromHSV(hsv.h,hsv.s,hsv.v) end
                local refresh = function()
                    local c = hsvToColor()
                    pr.BackgroundColor3 = Color3.fromHSV(hsv.h,1,1)
                    sv.Position = UDim2.new(math.clamp(hsv.s,0,1),0,0,0)
                    sh.Position = UDim2.new(0,0,math.clamp(1-hsv.v,0,1),0)
                    sw.BackgroundColor3 = c
                    if cp.Callback then pcall(cp.Callback, c) end
                end
                local dragging = false
                local function pick(x,y)
                    local abs = pr.AbsolutePosition
                    local sz = pr.AbsoluteSize
                    local sx = math.clamp((x-abs.X)/math.max(sz.X,1),0,1)
                    local sy = math.clamp((y-abs.Y)/math.max(sz.Y,1),0,1)
                    hsv.s = sx; hsv.v = 1 - sy
                    refresh()
                end
                pr.InputBegan:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                        dragging = true; pick(i.Position.X, i.Position.Y)
                    end
                end)
                UIS.InputChanged:Connect(function(i)
                    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                        pick(i.Position.X, i.Position.Y)
                    end
                end)
                UIS.InputEnded:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
                end)
                sw.MouseButton1Click:Connect(function()
                    local p = UIS:GetMouseLocation()
                    pf.Position = UDim2.new(0, p.X, 0, p.Y + 10)
                    pf.Visible = not pf.Visible
                end)
                reg(pf, function(o) o.BackgroundColor3 = THEME.panel end)
                local api = {}
                function api:Get() return hsvToColor() end
                function api:Set(c) local h,s,v = c:ToHSV(); hsv.h,hsv.s,hsv.v = h,s,v; refresh() end
                if cp.Callback then pcall(cp.Callback, cur) end
                return api
            end

            function section:AddButton(bo)
                bo = bo or {}
                local r = mk("TextButton", {BackgroundColor3=THEME.panel, BorderSizePixel=0, Size=UDim2.new(1,0,0,32), Font=Enum.Font.Gotham, TextSize=14, TextColor3=THEME.text, Text=bo.Name or "Button", LayoutOrder=#body:GetChildren()})
                r.Parent = body
                local c = mk("UICorner", {CornerRadius=UDim.new(0,6)}); c.Parent = r
                local s = mk("UIStroke", {Color=THEME.stroke, Thickness=1, Transparency=0.3}); s.Parent = r
                r.MouseButton1Click:Connect(function() if bo.Callback then pcall(bo.Callback) end end)
                reg(r, function(o) o.BackgroundColor3 = THEME.panel; o.TextColor3 = THEME.text end)
                return r
            end

            function section:AddLabel(lo)
                lo = lo or {}
                local r = mk("TextLabel", {BackgroundTransparency=1, Size=UDim2.new(1,0,0,20), Font=Enum.Font.Gotham, TextSize=12, TextColor3=THEME.subtext, Text=lo.Text or "", TextXAlignment=Enum.TextXAlignment.Left, LayoutOrder=#body:GetChildren()})
                r.Parent = body
                reg(r, function(o) o.TextColor3 = THEME.subtext end)
                return r
            end

            return section
        end

        local function activate(t)
            for _, o in ipairs(self.tabs) do
                o.page.Visible = false
                o.button.BackgroundTransparency = 1
                o.button.TextColor3 = THEME.subtext
                for _, child in ipairs(o.button:GetChildren()) do
                    if child:IsA("Frame") then
                        for _, c2 in ipairs(child:GetChildren()) do
                            if c2:IsA("ImageLabel") then c2.ImageColor3 = THEME.subtext end
                        end
                    end
                end
            end
            t.page.Visible = true
            t.button.BackgroundTransparency = 0
            t.button.BackgroundColor3 = THEME.panelAlt
            t.button.TextColor3 = THEME.text
            for _, child in ipairs(t.button:GetChildren()) do
                if child:IsA("Frame") then
                    for _, c2 in ipairs(child:GetChildren()) do
                        if c2:IsA("ImageLabel") then c2.ImageColor3 = THEME.text end
                    end
                end
            end
            self.current = t
        end
        btn.MouseButton1Click:Connect(function() activate(tab) end)
        reg(btn, function(o)
            if self.current == tab then o.BackgroundColor3 = THEME.panelAlt; o.TextColor3 = THEME.text else o.BackgroundColor3 = THEME.bg; o.TextColor3 = THEME.subtext end
        end)
        self.tabs[#self.tabs+1] = tab
        if #self.tabs == 1 then activate(tab) end
        return tab
    end

    return self
end

return UI