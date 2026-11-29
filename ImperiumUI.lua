--!nocheck
-- Imperium UI Library v2.1
-- UI only: window, tabs, sections and controls. No networking, no logging.
--
-- local UI  = loadstring(game:HttpGet("<raw url of this file>"))()
-- local win = UI.newWindow({ Title = "Imperium", Mode = "glass" })
-- local tab = win:AddTab({ Name = "Main" })
-- local sec = tab:AddSection({ Name = "General", Side = "Left" })
-- sec:AddToggle({ Name = "Thing", Default = true, Callback = function(v) end })

local UIS = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local FONT = Enum.Font.RobotoMono
local FONT_FAMILY = "rbxasset://fonts/families/RobotoMono.json"
local TS = 13 -- body text size

-- locked window size (proportions taken from the design mockup)
local WIN_W, WIN_H = 520, 550

local U2 = UDim2.new
local V2 = Vector2.new
local OFF = UDim2.fromOffset

----------------------------------------------------------------------
-- theme
----------------------------------------------------------------------
local THEME = {
    mode    = "glass", -- "glass" or "solid"
    accent  = Color3.fromRGB(240, 192, 80),
    bg      = Color3.fromRGB(18, 18, 18),
    panel   = Color3.fromRGB(13, 13, 13),
    box     = Color3.fromRGB(24, 24, 24),
    popup   = Color3.fromRGB(22, 22, 22),
    stroke  = Color3.fromRGB(80, 80, 80),
    text    = Color3.fromRGB(235, 235, 235),
    subtext = Color3.fromRGB(150, 150, 150),
}

-- background transparency per surface, per mode
local MODES = {
    glass = { bg = 0.22, panel = 0.45, box = 0.35, popup = 0.04 },
    solid = { bg = 0,    panel = 0,    box = 0,    popup = 0 },
}

local function alpha(key)
    local m = MODES[THEME.mode] or MODES.glass
    return m[key] or 0
end

local function gold()
    return THEME.accent:Lerp(Color3.new(0, 0, 0), 0.22)
end

local registry = {}
local function reg(obj, fn)
    registry[#registry + 1] = { obj = obj, fn = fn }
    pcall(fn, obj)
end

local function ApplyTheme()
    for _, e in ipairs(registry) do pcall(e.fn, e.obj) end
end

----------------------------------------------------------------------
-- helpers
----------------------------------------------------------------------
local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function fire(cb, ...)
    if not cb then return end
    local ok, err = pcall(cb, ...)
    if not ok then warn("[ImperiumUI] callback error: " .. tostring(err)) end
end

local function surface(obj, key)
    reg(obj, function(o)
        o.BackgroundColor3 = THEME[key]
        o.BackgroundTransparency = alpha(key)
    end)
end

local function stroke(parent, kind, thickness, transparency)
    local s = mk("UIStroke", {
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        LineJoinMode = Enum.LineJoinMode.Miter,
    }, parent)
    reg(s, function(o)
        if kind == "accent" then o.Color = THEME.accent
        elseif kind == "gold" then o.Color = gold()
        else o.Color = THEME.stroke end
    end)
    return s
end

local function weight(lbl, w)
    pcall(function() lbl.FontFace = Font.new(FONT_FAMILY, w) end)
end

local function text(parent, str, size, kind)
    local t = mk("TextLabel", {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Font = FONT, TextSize = size or TS, Text = str,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
    reg(t, function(o)
        o.TextColor3 = (kind == "sub" and THEME.subtext) or (kind == "accent" and THEME.accent) or THEME.text
    end)
    return t
end

local function textWidth(str, size)
    return TextService:GetTextSize(str, size or TS, FONT, V2(2000, 100)).X
end

-- small rectangle rotated around its centre, used to draw checkmark, chevron and emblem
local function bar(parent, w, h, cx, cy, rot, kind)
    local f = mk("Frame", {
        Size = OFF(w, h), Position = OFF(cx, cy),
        AnchorPoint = V2(0.5, 0.5), Rotation = rot or 0, BorderSizePixel = 0,
    }, parent)
    reg(f, function(o)
        o.BackgroundColor3 = (kind == "text" and THEME.text) or THEME.accent
    end)
    return f
end

local function chevron(parent)
    local c = mk("Frame", {
        Size = OFF(12, 12), Position = U2(1, 14, 0.5, 0),
        AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 1,
    }, parent)
    bar(c, 7, 2, 3.6, 6, 45, "text")
    bar(c, 7, 2, 8.4, 6, -45, "text")
    return c
end

local function buildEmblem(parent)
    local e = mk("Frame", { Size = OFF(36, 26), Position = OFF(11, 6), BackgroundTransparency = 1 }, parent)
    bar(e, 2, 24, 18, 13, 0)        -- blade
    bar(e, 10, 2, 18, 8, 0)         -- guard
    local feathers = { { 14, 28 }, { 12, 15 }, { 9, 3 } }
    for _, s in ipairs({ -1, 1 }) do
        for k, f in ipairs(feathers) do
            local len, a = f[1], math.rad(f[2])
            local px, py = 18 + s * 2, 9 + (k - 1) * 3
            bar(e, len, 2, px + s * (len / 2) * math.cos(a), py - (len / 2) * math.sin(a), -s * f[2])
        end
    end
    return e
end

local function inside(obj, p)
    if not obj.Visible then return false end
    local a, s = obj.AbsolutePosition, obj.AbsoluteSize
    return p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
end

local function isPress(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

local function isMove(i)
    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

-- InputObject.Position is in the same space as AbsolutePosition (topbar inset removed).
-- UIS:GetMouseLocation() is not, so everything here uses InputObject.Position.
local function pos(i)
    return V2(i.Position.X, i.Position.Y)
end

local function makeButton(parent, o)
    local b = mk("TextButton", {
        BorderSizePixel = 0, AutoButtonColor = false, Font = FONT, TextSize = TS,
        Text = o.Name or "Button",
    }, parent)
    surface(b, "box")
    reg(b, function(x) x.TextColor3 = THEME.text end)
    local st = stroke(b, "stroke", 1)
    b.MouseEnter:Connect(function() st.Color = gold() end)
    b.MouseLeave:Connect(function() st.Color = THEME.stroke end)
    b.MouseButton1Down:Connect(function() b.BackgroundColor3 = THEME.accent:Lerp(THEME.box, 0.8) end)
    b.MouseButton1Up:Connect(function() b.BackgroundColor3 = THEME.box end)
    b.MouseButton1Click:Connect(function() fire(o.Callback) end)
    return b
end

----------------------------------------------------------------------
-- library
----------------------------------------------------------------------
local UI = { Theme = THEME, Registry = registry, ApplyTheme = ApplyTheme }

function UI.SetTheme(t)
    for k, v in pairs(t or {}) do THEME[k] = v end
    ApplyTheme()
end

function UI.SetAccent(c)
    THEME.accent = c
    ApplyTheme()
end

function UI.SetMode(m)
    if MODES[m] then THEME.mode = m; ApplyTheme() end
end

function UI.newWindow(opts)
    opts = opts or {}
    if opts.Mode and MODES[opts.Mode] then THEME.mode = opts.Mode end
    local window = { tabs = {}, current = nil, conns = {}, _listening = 0 }

    local function connect(sig, fn)
        local c = sig:Connect(fn)
        window.conns[#window.conns + 1] = c
        return c
    end

    -- press-and-drag helper (mouse and touch)
    local function dragger(hit, onMove, onStart, onEnd)
        local active = false
        hit.InputBegan:Connect(function(i)
            if isPress(i) then
                active = true
                if onStart then onStart(pos(i)) end
                onMove(pos(i))
            end
        end)
        connect(UIS.InputChanged, function(i)
            if active and isMove(i) then onMove(pos(i)) end
        end)
        connect(UIS.InputEnded, function(i)
            if active and isPress(i) then
                active = false
                if onEnd then onEnd() end
            end
        end)
    end

    local gui = mk("ScreenGui", {
        Name = "ImperiumUI", ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100,
    })
    pcall(function() gui.Parent = gethui() end)
    if not gui.Parent then pcall(function() gui.Parent = game:GetService("CoreGui") end) end
    if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

    ------------------------------------------------------------------
    -- frame: outer gold border + thin inner gold border, fixed size
    ------------------------------------------------------------------
    local root = mk("Frame", {
        Name = "Root", Size = OFF(WIN_W, WIN_H), Visible = true,
        Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = V2(0.5, 0.5), BorderSizePixel = 0,
    }, gui)
    surface(root, "bg")
    stroke(root, "gold", 1)
    local rootScale = mk("UIScale", {}, root)

    local innerBorder = mk("Frame", { Position = OFF(4, 4), Size = U2(1, -8, 1, -8), BackgroundTransparency = 1 }, root)
    stroke(innerBorder, "gold", 1, 0.55)

    -- neon: soft glow layers outside the border + a light that runs around it
    local neonOn = opts.Neon ~= false
    local neonSpeed = opts.NeonSpeed or 4 -- seconds per lap
    local glow = {}
    for i = 1, 4 do
        local g = mk("Frame", {
            Position = OFF(-i, -i), Size = U2(1, i * 2, 1, i * 2), BackgroundTransparency = 1, Visible = neonOn,
        }, root)
        local gs = mk("UIStroke", {
            Thickness = 1, Transparency = 0.45 + i * 0.12,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter,
        }, g)
        reg(gs, function(o) o.Color = THEME.accent end)
        glow[i] = g
    end
    local runner = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = neonOn }, root)
    local runStroke = mk("UIStroke", {
        Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter,
    }, runner)
    reg(runStroke, function(o) o.Color = THEME.accent:Lerp(Color3.new(1, 1, 1), 0.35) end)
    local runGrad = mk("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.72, 1),
            NumberSequenceKeypoint.new(0.93, 0.15),
            NumberSequenceKeypoint.new(1, 0),
        }),
    }, runStroke)
    local angle = 0
    connect(RunService.RenderStepped, function(dt)
        if neonOn and root.Visible then
            angle = (angle + dt * 360 / math.max(neonSpeed, 0.1)) % 360
            runGrad.Rotation = angle
        end
    end)

    -- popups (dropdown lists, colour picker) sit above the window
    local overlay = mk("Frame", { Name = "Overlay", Visible = true, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 10 }, gui)

    -- shrink (never grow) to fit small screens, keeping the locked proportions
    local scale = 1
    local popupScales = {}
    local function fit()
        local vp = gui.AbsoluteSize
        if vp.X <= 0 or vp.Y <= 0 then return end
        scale = math.min(1, (vp.X - 16) / WIN_W, (vp.Y - 16) / WIN_H)
        rootScale.Scale = scale
        for _, s in ipairs(popupScales) do s.Scale = scale end
    end
    connect(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
    fit()

    ------------------------------------------------------------------
    -- header
    ------------------------------------------------------------------
    local header = mk("Frame", { Size = U2(1, 0, 0, 38), BackgroundTransparency = 1, Active = true }, root)
    if opts.Logo then
        local img = mk("ImageLabel", {
            BackgroundTransparency = 1, Image = opts.Logo, Size = OFF(36, 26),
            Position = OFF(11, 6), ScaleType = Enum.ScaleType.Fit,
        }, header)
        reg(img, function(o) o.ImageColor3 = THEME.accent end)
    else
        buildEmblem(header)
    end
    local title = text(header, opts.Title or "Imperium", 19)
    title.Position = OFF(56, 6)
    title.Size = U2(1, -66, 0, 26)
    weight(title, Enum.FontWeight.Medium)

    local headLine = mk("Frame", { Position = OFF(11, 37), Size = U2(1, -22, 0, 1), BorderSizePixel = 0 }, root)
    reg(headLine, function(o) o.BackgroundColor3 = gold() end)

    -- tab bar scrolls sideways when the tabs don't fit
    local tabBar = mk("ScrollingFrame", {
        Position = OFF(13, 46), Size = U2(1, -26, 0, 33), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 3,
        HorizontalScrollBarInset = Enum.ScrollBarInset.None, ScrollBarImageTransparency = 0.2,
        ElasticBehavior = Enum.ElasticBehavior.Never,
    }, root)
    reg(tabBar, function(o) o.ScrollBarImageColor3 = THEME.accent end)
    mk("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingTop = UDim.new(0, 2) }, tabBar)
    -- mouse wheel over the tab bar scrolls it sideways
    local overTabs = false
    tabBar.MouseEnter:Connect(function() overTabs = true end)
    tabBar.MouseLeave:Connect(function() overTabs = false end)
    connect(UIS.InputChanged, function(i)
        if overTabs and i.UserInputType == Enum.UserInputType.MouseWheel then
            local maxX = math.max(0, tabBar.AbsoluteCanvasSize.X - tabBar.AbsoluteWindowSize.X)
            tabBar.CanvasPosition = V2(math.clamp(tabBar.CanvasPosition.X - i.Position.Z * 40, 0, maxX), 0)
        end
    end)
    mk("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabBar)

    local pages = mk("Frame", { Position = OFF(10, 82), Size = U2(1, -20, 1, -95), BackgroundTransparency = 1 }, root)

    ------------------------------------------------------------------
    -- popups
    ------------------------------------------------------------------
    local popup = nil
    function window:ClosePopup()
        if popup then
            local p = popup
            popup = nil
            p.frame.Visible = false
            if p.onClose then p.onClose() end
        end
    end
    local function isOpen(frame) return popup ~= nil and popup.frame == frame end
    local function newPopup()
        local f = mk("Frame", { Visible = false, BorderSizePixel = 0, ZIndex = 20 }, overlay)
        local s = mk("UIScale", { Scale = scale }, f)
        popupScales[#popupScales + 1] = s
        surface(f, "popup")
        stroke(f, "gold", 1)
        return f
    end
    -- w, h are design pixels (before scaling)
    local function openPopup(frame, anchor, w, h, alignRight, onClose)
        window:ClosePopup()
        local vp = overlay.AbsoluteSize
        local ov = overlay.AbsolutePosition
        local a, s = anchor.AbsolutePosition - ov, anchor.AbsoluteSize
        local pw, ph = w * scale, h * scale
        local x = alignRight and (a.X + s.X - pw) or a.X
        local y = a.Y + s.Y + 3
        if y + ph > vp.Y - 4 then y = a.Y - ph - 3 end
        x = math.clamp(x, 4, math.max(4, vp.X - pw - 4))
        frame.Size = OFF(w, h)
        frame.Position = OFF(x, y)
        frame.Visible = true
        popup = { frame = frame, anchor = anchor, onClose = onClose }
    end
    connect(UIS.InputBegan, function(i)
        if popup and isPress(i) then
            local p = pos(i)
            if not inside(popup.frame, p) and not inside(popup.anchor, p) then window:ClosePopup() end
        end
    end)

    ------------------------------------------------------------------
    -- dragging + toggle key
    ------------------------------------------------------------------
    local dragFrom, dragPos
    dragger(header, function(p)
        if not dragFrom then return end
        local d = p - dragFrom
        root.Position = U2(dragPos.X.Scale, dragPos.X.Offset + d.X, dragPos.Y.Scale, dragPos.Y.Offset + d.Y)
    end, function(p)
        window:ClosePopup()
        dragFrom, dragPos = p, root.Position
    end, function()
        dragFrom = nil
    end)

    local toggleKey = opts.ToggleKey
    if toggleKey == nil then toggleKey = Enum.KeyCode.RightShift end
    if toggleKey then
        connect(UIS.InputBegan, function(i, gp)
            if not gp and window._listening == 0 and i.KeyCode == toggleKey then window:Toggle() end
        end)
    end

    ------------------------------------------------------------------
    -- window api
    ------------------------------------------------------------------
    window.Gui = gui
    window.Root = root

    function window:Toggle()
        root.Visible = not root.Visible
        overlay.Visible = root.Visible
        if not root.Visible then window:ClosePopup() end
    end
    function window:IsOpen() return root.Visible end
    function window:SetTitle(t) title.Text = t end
    function window:SetAccent(c) UI.SetAccent(c) end
    function window:SetMode(m) UI.SetMode(m) end
    function window:GetMode() return THEME.mode end
    function window:SetNeon(on)
        neonOn = on and true or false
        runner.Visible = neonOn
        for _, g in ipairs(glow) do g.Visible = neonOn end
    end
    function window:SetNeonSpeed(seconds) neonSpeed = seconds end
    function window:Destroy()
        for _, c in ipairs(window.conns) do pcall(function() c:Disconnect() end) end
        gui:Destroy()
    end

    ------------------------------------------------------------------
    -- tabs
    ------------------------------------------------------------------
    function window:AddTab(to)
        to = to or {}
        local name = to.Name or "Tab"
        local width = to.Width or math.max(70, textWidth(name) + 30)

        local btn = mk("TextButton", {
            Size = OFF(width, 23), AutoButtonColor = false, BorderSizePixel = 0,
            Font = FONT, TextSize = TS, Text = name, LayoutOrder = #window.tabs + 1,
        }, tabBar)
        local st = mk("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter,
        }, btn)

        local page = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pages)
        local tab = { Name = name, Button = btn, Page = page }

        local hover = false
        local function paint()
            local active = window.current == tab
            btn.TextColor3 = THEME.text
            btn.BackgroundColor3 = active and THEME.accent:Lerp(Color3.new(0, 0, 0), 0.78) or THEME.box
            btn.BackgroundTransparency = active and 0.05 or alpha("box")
            st.Color = active and THEME.accent or (hover and gold() or THEME.stroke)
            st.Thickness = active and 2 or 1
        end
        tab.Paint = paint
        reg(btn, function() paint() end)
        btn.MouseEnter:Connect(function() hover = true; paint() end)
        btn.MouseLeave:Connect(function() hover = false; paint() end)

        local function activate()
            window:ClosePopup()
            local prev = window.current
            window.current = tab
            if prev and prev ~= tab then prev.Page.Visible = false; prev.Paint() end
            page.Visible = true
            -- keep the selected tab fully visible in the tab bar
            local bx = btn.AbsolutePosition.X - tabBar.AbsolutePosition.X + tabBar.CanvasPosition.X
            local viewW = tabBar.AbsoluteWindowSize.X
            local cx = tabBar.CanvasPosition.X
            if bx < cx then
                tabBar.CanvasPosition = V2(math.max(0, bx - 4), 0)
            elseif bx + btn.AbsoluteSize.X > cx + viewW then
                tabBar.CanvasPosition = V2(bx + btn.AbsoluteSize.X - viewW + 4, 0)
            end
            paint()
        end
        tab.Select = activate
        btn.MouseButton1Click:Connect(activate)

        local function makeColumn(side)
            local holder = mk("Frame", {
                Size = U2(0.5, -2.5, 1, 0), BorderSizePixel = 0,
                Position = side == "Left" and U2(0, 0, 0, 0) or U2(0.5, 2.5, 0, 0),
            }, page)
            surface(holder, "panel")
            stroke(holder, "stroke", 1)
            local scroll = mk("ScrollingFrame", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
                ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarImageTransparency = 0.3,
            }, holder)
            reg(scroll, function(o) o.ScrollBarImageColor3 = THEME.accent end)
            mk("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 10) }, scroll)
            mk("UIListLayout", { Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
            connect(scroll:GetPropertyChangedSignal("CanvasPosition"), function() window:ClosePopup() end)
            return { scroll = scroll, n = 0 }
        end
        local columns = { Left = makeColumn("Left"), Right = makeColumn("Right") }

        ----------------------------------------------------------------
        -- sections
        ----------------------------------------------------------------
        function tab:AddSection(so)
            so = so or {}
            local col = columns[so.Side == "Right" and "Right" or "Left"]
            col.n = col.n + 1
            local scroll = col.scroll

            local sec = mk("Frame", {
                Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1, LayoutOrder = col.n,
            }, scroll)
            mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sec)

            -- header: "— Title ——————"
            local sname = so.Name or "Section"
            local head = mk("Frame", { Size = U2(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 0 }, sec)
            local dash = mk("Frame", { Size = OFF(11, 1), Position = U2(0, 6, 0.5, 0), BorderSizePixel = 0 }, head)
            reg(dash, function(o) o.BackgroundColor3 = gold() end)
            local tw = textWidth(sname, 14)
            local hl = text(head, sname, 14)
            hl.Position = OFF(23, 0)
            hl.Size = OFF(tw + 4, 20)
            weight(hl, Enum.FontWeight.Medium)
            local x0 = 23 + tw + 10
            local hline = mk("Frame", { Position = U2(0, x0, 0.5, 0), Size = U2(1, -x0 - 11, 0, 1), BorderSizePixel = 0 }, head)
            reg(hline, function(o) o.BackgroundColor3 = gold() end)

            -- body holds the controls, indented like the mockup
            local body = mk("Frame", {
                Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1, LayoutOrder = 1,
            }, sec)
            mk("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 11) }, body)
            mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, body)

            local section = { Frame = sec }
            local n = 0
            local lastDivider = true -- no divider above the first control

            local function nextOrder() n = n + 1; return n end
            local function row(h)
                lastDivider = false
                return mk("Frame", { Size = U2(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = nextOrder() }, body)
            end
            local function addDivider()
                if lastDivider then return end
                local d = mk("Frame", { Size = U2(1, 0, 0, 9), BackgroundTransparency = 1, LayoutOrder = nextOrder() }, body)
                local line = mk("Frame", { Size = U2(1, 0, 0, 1), Position = OFF(0, 4), BorderSizePixel = 0 }, d)
                reg(line, function(o) o.BackgroundColor3 = THEME.stroke end)
                lastDivider = true
            end
            local function maybeDivider(o)
                if o.Divider ~= false then addDivider() end
            end
            local function label(r, str)
                local l = text(r, str, TS)
                l.Size = U2(1, 0, 0, 14)
                return l
            end

            function section:AddDivider() addDivider() end

            ------------------------------------------------------------
            -- toggle (checkbox)
            ------------------------------------------------------------
            function section:AddToggle(o)
                o = o or {}
                local r = row(16)
                local box = mk("Frame", { Size = OFF(16, 16), BorderSizePixel = 0 }, r)
                local bst = stroke(box, "stroke", 1)
                local check = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, box)
                bar(check, 6, 2, 5, 9, 45)
                bar(check, 10, 2, 9.6, 7.6, -50)
                local lbl = text(r, o.Name or "Toggle", TS)
                lbl.Position = OFF(28, 0)
                lbl.Size = U2(1, -28, 1, 0)
                local click = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }, r)

                local state = o.Default and true or false
                local function paint()
                    check.Visible = state
                    box.BackgroundColor3 = state and THEME.accent:Lerp(Color3.new(0, 0, 0), 0.7) or THEME.box
                    box.BackgroundTransparency = state and 0 or alpha("box")
                end
                reg(box, function() paint() end)
                click.MouseEnter:Connect(function() bst.Color = gold() end)
                click.MouseLeave:Connect(function() bst.Color = THEME.stroke end)

                local api = {}
                function api:Get() return state end
                function api:Set(v, silent)
                    state = v and true or false
                    paint()
                    if not silent then fire(o.Callback, state) end
                end
                click.MouseButton1Click:Connect(function() api:Set(not state) end)
                return api
            end

            ------------------------------------------------------------
            -- keybind
            ------------------------------------------------------------
            function section:AddKeybind(o)
                o = o or {}
                maybeDivider(o)
                local r = row(38)
                label(r, o.Name or "Keybind")
                local box = mk("TextButton", {
                    Position = OFF(0, 18), Size = U2(1, 0, 0, 20), AutoButtonColor = false, BorderSizePixel = 0,
                    Font = FONT, TextSize = TS, TextXAlignment = Enum.TextXAlignment.Left, Text = "None",
                }, r)
                mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, box)
                surface(box, "box")
                reg(box, function(x) x.TextColor3 = THEME.text end)
                local st = stroke(box, "stroke", 1)

                local key = o.Default
                local listening = false
                local function setListening(on)
                    if on == listening then return end
                    listening = on
                    window._listening = window._listening + (on and 1 or -1)
                end
                local function paint()
                    box.Text = listening and "Press a key..." or (key and key.Name or "None")
                    st.Color = listening and THEME.accent or THEME.stroke
                end
                paint()
                box.MouseButton1Click:Connect(function()
                    setListening(true)
                    paint()
                end)
                connect(UIS.InputBegan, function(i, gp)
                    if listening then
                        if i.UserInputType == Enum.UserInputType.Keyboard then
                            if i.KeyCode == Enum.KeyCode.Escape or i.KeyCode == Enum.KeyCode.Backspace then
                                key = nil
                            else
                                key = i.KeyCode
                            end
                            setListening(false)
                            paint()
                            fire(o.Callback, key)
                        elseif isPress(i) and not inside(box, pos(i)) then
                            setListening(false)
                            paint()
                        end
                        return
                    end
                    if not gp and key and i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode == key then
                        fire(o.Pressed, key)
                    end
                end)
                local api = {}
                function api:Get() return key end
                function api:Set(k, silent)
                    key = k
                    paint()
                    if not silent then fire(o.Callback, key) end
                end
                return api
            end

            ------------------------------------------------------------
            -- slider
            ------------------------------------------------------------
            function section:AddSlider(o)
                o = o or {}
                maybeDivider(o)
                local min, max = o.Min or 0, o.Max or 100
                local step = o.Increment or 1
                local decimals = o.Decimals or ((step % 1 ~= 0) and 2 or 0)
                local value = math.clamp(o.Default or min, min, max)

                local r = row(32)
                label(r, o.Name or "Slider")
                local track = mk("Frame", { Position = OFF(0, 20), Size = U2(1, -32, 0, 12), BorderSizePixel = 0 }, r)
                surface(track, "box")
                local tst = stroke(track, "stroke", 1)
                local holder = mk("Frame", { Position = OFF(2, 2), Size = U2(1, -4, 1, -4), BackgroundTransparency = 1 }, track)
                local fill = mk("Frame", { Size = U2(0, 0, 1, 0), BorderSizePixel = 0 }, holder)
                reg(fill, function(x) x.BackgroundColor3 = THEME.accent end)
                local valLbl = text(r, "", TS)
                valLbl.Position = U2(1, -30, 0, 18)
                valLbl.Size = OFF(24, 16)
                valLbl.TextXAlignment = Enum.TextXAlignment.Right

                -- invisible hit area, taller than the track so it is easy to grab
                local hit = mk("TextButton", {
                    Position = OFF(0, 14), Size = U2(1, -32, 0, 24),
                    BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
                }, r)
                hit.MouseEnter:Connect(function() tst.Color = gold() end)
                hit.MouseLeave:Connect(function() tst.Color = THEME.stroke end)

                local function snap(x)
                    x = min + math.floor((x - min) / step + 0.5) * step
                    return math.clamp(x, min, max)
                end
                local function paint()
                    local t = (value - min) / math.max(max - min, 1e-9)
                    fill.Size = U2(t, 0, 1, 0)
                    valLbl.Text = string.format("%." .. decimals .. "f", value) .. (o.Suffix or "")
                end
                paint()

                dragger(hit, function(p)
                    local t = math.clamp((p.X - holder.AbsolutePosition.X) / math.max(holder.AbsoluteSize.X, 1), 0, 1)
                    local nv = snap(min + t * (max - min))
                    if nv ~= value then
                        value = nv
                        paint()
                        fire(o.Callback, value)
                    end
                end, function()
                    scroll.ScrollingEnabled = false
                end, function()
                    scroll.ScrollingEnabled = true
                end)

                local api = {}
                function api:Get() return value end
                function api:Set(v, silent)
                    value = snap(v)
                    paint()
                    if not silent then fire(o.Callback, value) end
                end
                return api
            end

            ------------------------------------------------------------
            -- dropdown
            ------------------------------------------------------------
            function section:AddDropdown(o)
                o = o or {}
                maybeDivider(o)
                local hasLabel = o.Name ~= nil
                local r = row(hasLabel and 38 or 20)
                if hasLabel then label(r, o.Name) end
                local box = mk("TextButton", {
                    Position = OFF(0, hasLabel and 18 or 0), Size = U2(1, 0, 0, 20),
                    AutoButtonColor = false, BorderSizePixel = 0, Font = FONT, TextSize = TS,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "",
                }, r)
                mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 24) }, box)
                surface(box, "box")
                reg(box, function(x) x.TextColor3 = THEME.text end)
                local bst = stroke(box, "stroke", 1)
                local chev = chevron(box)

                local values = o.Values or {}
                local current = o.Default
                if current == nil then current = values[1] end

                local ITEM = 20
                local menu = newPopup()
                local list = mk("ScrollingFrame", {
                    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
                    ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollingDirection = Enum.ScrollingDirection.Y,
                }, menu)
                reg(list, function(x) x.ScrollBarImageColor3 = THEME.accent end)
                mk("UIPadding", {
                    PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2),
                    PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2),
                }, list)
                mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)

                local items = {}
                local function paintItems()
                    for _, it in ipairs(items) do
                        local sel = it.value == current
                        it.btn.TextColor3 = sel and THEME.accent or THEME.text
                        it.btn.BackgroundColor3 = THEME.accent
                        it.btn.BackgroundTransparency = it.hover and 0.82 or (sel and 0.92 or 1)
                        it.mark.Visible = sel
                    end
                end
                reg(menu, function() paintItems() end)

                local function setCurrent(v, silent)
                    current = v
                    box.Text = current ~= nil and tostring(current) or ""
                    paintItems()
                    if not silent then fire(o.Callback, current) end
                end

                local function rebuild()
                    for _, it in ipairs(items) do it.btn:Destroy() end
                    items = {}
                    for i, v in ipairs(values) do
                        local b = mk("TextButton", {
                            Size = U2(1, 0, 0, ITEM), BackgroundTransparency = 1, BorderSizePixel = 0,
                            AutoButtonColor = false, Font = FONT, TextSize = TS, Text = tostring(v),
                            TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i,
                            TextTruncate = Enum.TextTruncate.AtEnd,
                        }, list)
                        mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, b)
                        local mark = mk("Frame", { Size = U2(0, 2, 1, -6), Position = U2(0, -8, 0, 3), BorderSizePixel = 0 }, b)
                        reg(mark, function(x) x.BackgroundColor3 = THEME.accent end)
                        local it = { btn = b, value = v, mark = mark, hover = false }
                        b.MouseEnter:Connect(function() it.hover = true; paintItems() end)
                        b.MouseLeave:Connect(function() it.hover = false; paintItems() end)
                        b.MouseButton1Click:Connect(function()
                            window:ClosePopup()
                            setCurrent(v)
                        end)
                        items[#items + 1] = it
                    end
                    paintItems()
                end
                rebuild()
                setCurrent(current, true)

                local function onClose()
                    chev.Rotation = 0
                    bst.Color = THEME.stroke
                end
                box.MouseButton1Click:Connect(function()
                    if isOpen(menu) then
                        window:ClosePopup()
                    else
                        local w = box.AbsoluteSize.X / scale
                        local h = math.max(1, math.min(#values, 6)) * ITEM + 4
                        openPopup(menu, box, w, h, false, onClose)
                        chev.Rotation = 180
                        bst.Color = THEME.accent
                    end
                end)

                local api = {}
                function api:Get() return current end
                function api:Set(v, silent) setCurrent(v, silent) end
                function api:SetValues(newValues, keep)
                    values = newValues or {}
                    if isOpen(menu) then window:ClosePopup() end
                    rebuild()
                    local found = false
                    for _, v in ipairs(values) do if v == current then found = true end end
                    if keep and found then paintItems() else setCurrent(values[1], true) end
                end
                return api
            end

            ------------------------------------------------------------
            -- textbox
            ------------------------------------------------------------
            function section:AddTextbox(o)
                o = o or {}
                local hasLabel = o.Name ~= nil and o.Placeholder ~= nil
                local r = row(hasLabel and 38 or 20)
                if hasLabel then label(r, o.Name) end
                local box = mk("TextBox", {
                    Position = OFF(0, hasLabel and 18 or 0), Size = U2(1, 0, 0, 20), BorderSizePixel = 0,
                    Font = FONT, TextSize = TS, Text = o.Default or "",
                    PlaceholderText = o.Placeholder or o.Name or "",
                    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
                }, r)
                mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
                surface(box, "box")
                reg(box, function(x) x.TextColor3 = THEME.text; x.PlaceholderColor3 = THEME.text end)
                local st = stroke(box, "stroke", 1)
                box.Focused:Connect(function() st.Color = THEME.accent end)
                box.FocusLost:Connect(function(enter)
                    st.Color = THEME.stroke
                    fire(o.Callback, box.Text, enter)
                end)
                local api = {}
                function api:Get() return box.Text end
                function api:Set(t) box.Text = t end
                return api
            end

            ------------------------------------------------------------
            -- buttons
            ------------------------------------------------------------
            function section:AddButton(o)
                o = o or {}
                local r = row(21)
                local b = makeButton(r, o)
                b.Size = UDim2.fromScale(1, 1)
                return b
            end

            -- AddButtonRow({ {Name="Load", Callback=f}, {Name="Save", Callback=f} })
            function section:AddButtonRow(list)
                local r = row(21)
                mk("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, r)
                local count = #list
                local out = {}
                for i, o in ipairs(list) do
                    local b = makeButton(r, o)
                    b.LayoutOrder = i
                    b.Size = U2(1 / count, -(6 * (count - 1)) / count, 1, 0)
                    out[i] = b
                end
                return out
            end

            ------------------------------------------------------------
            -- label
            ------------------------------------------------------------
            function section:AddLabel(o)
                o = o or {}
                lastDivider = false
                local l = text(body, o.Text or "", 12, "sub")
                l.Size = U2(1, 0, 0, 0)
                l.AutomaticSize = Enum.AutomaticSize.Y
                l.TextWrapped = true
                l.LayoutOrder = nextOrder()
                local api = {}
                function api:Set(t) l.Text = t end
                return api
            end

            ------------------------------------------------------------
            -- colour picker: saturation/value square, hue bar, R G B inputs
            ------------------------------------------------------------
            function section:AddColorPicker(o)
                o = o or {}
                local r = row(18)
                local lbl = text(r, o.Name or "Color", TS)
                lbl.Size = U2(1, -40, 1, 0)
                local sw = mk("TextButton", {
                    Size = OFF(30, 14), Position = U2(1, 0, 0.5, 0), AnchorPoint = V2(1, 0.5),
                    Text = "", AutoButtonColor = false, BorderSizePixel = 0,
                }, r)
                local swst = stroke(sw, "stroke", 1)

                local color = o.Default or Color3.new(1, 1, 1)
                local h, s, v = color:ToHSV()

                local W, H = 200, 172
                local pop = newPopup()

                local sv = mk("Frame", { Position = OFF(8, 8), Size = OFF(W - 16, 108), BorderSizePixel = 0 }, pop)
                stroke(sv, "stroke", 1)
                local white = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, sv)
                mk("UIGradient", { Transparency = NumberSequence.new(0, 1) }, white)
                local black = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, sv)
                mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, black)
                local svMark = mk("Frame", { Size = OFF(8, 8), AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 1 }, sv)
                mk("UICorner", { CornerRadius = UDim.new(1, 0) }, svMark)
                mk("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, svMark)
                local svHit = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, sv)

                local hue = mk("Frame", {
                    Position = OFF(8, 124), Size = OFF(W - 16, 10),
                    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
                }, pop)
                stroke(hue, "stroke", 1)
                mk("UIGradient", {
                    Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                        ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
                        ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
                        ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
                        ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
                        ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
                    }),
                }, hue)
                local hueMark = mk("Frame", {
                    Size = U2(0, 3, 1, 4), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
                }, hue)
                mk("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, hueMark)
                local hueHit = mk("TextButton", {
                    Position = OFF(0, -4), Size = U2(1, 0, 1, 8), BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
                }, hue)

                local fields = {}
                local function refresh(exact)
                    color = exact or Color3.fromHSV(h, s, v)
                    sw.BackgroundColor3 = color
                    sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                    svMark.Position = UDim2.fromScale(s, 1 - v)
                    hueMark.Position = U2(h, 0, 0.5, 0)
                    local ch = { color.R, color.G, color.B }
                    for i = 1, 3 do fields[i].Text = tostring(math.floor(ch[i] * 255 + 0.5)) end
                end

                local function readFields()
                    local ch = { color.R, color.G, color.B }
                    local rgb = {}
                    for i = 1, 3 do
                        local num = tonumber(fields[i].Text)
                        rgb[i] = num and math.clamp(math.floor(num + 0.5), 0, 255) or math.floor(ch[i] * 255 + 0.5)
                    end
                    local c = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
                    local nh, ns, nv = c:ToHSV()
                    if ns > 0 and nv > 0 then h = nh end -- keep hue for greys and black
                    s, v = ns, nv
                    refresh(c)
                    fire(o.Callback, color)
                end

                local letters = { "R", "G", "B" }
                local fw = math.floor((W - 16 - 10) / 3)
                for i = 1, 3 do
                    local f = mk("Frame", {
                        Position = OFF(8 + (i - 1) * (fw + 5), 142), Size = OFF(fw, 22), BorderSizePixel = 0,
                    }, pop)
                    surface(f, "box")
                    local fst = stroke(f, "stroke", 1)
                    local l = text(f, letters[i], 12, "accent")
                    l.Position = OFF(6, 0)
                    l.Size = OFF(10, 22)
                    local tb = mk("TextBox", {
                        Position = OFF(18, 0), Size = U2(1, -24, 1, 0), BackgroundTransparency = 1,
                        BorderSizePixel = 0, Font = FONT, TextSize = 12, Text = "0", ClearTextOnFocus = false,
                        TextXAlignment = Enum.TextXAlignment.Right,
                    }, f)
                    reg(tb, function(x) x.TextColor3 = THEME.text end)
                    tb.Focused:Connect(function() fst.Color = THEME.accent end)
                    tb.FocusLost:Connect(function() fst.Color = THEME.stroke; readFields() end)
                    fields[i] = tb
                end
                refresh(color)

                dragger(svHit, function(p)
                    s = math.clamp((p.X - sv.AbsolutePosition.X) / math.max(sv.AbsoluteSize.X, 1), 0, 1)
                    v = 1 - math.clamp((p.Y - sv.AbsolutePosition.Y) / math.max(sv.AbsoluteSize.Y, 1), 0, 1)
                    refresh()
                    fire(o.Callback, color)
                end)
                dragger(hueHit, function(p)
                    h = math.clamp((p.X - hue.AbsolutePosition.X) / math.max(hue.AbsoluteSize.X, 1), 0, 1)
                    refresh()
                    fire(o.Callback, color)
                end)

                sw.MouseEnter:Connect(function() swst.Color = gold() end)
                sw.MouseLeave:Connect(function() swst.Color = THEME.stroke end)
                sw.MouseButton1Click:Connect(function()
                    if isOpen(pop) then
                        window:ClosePopup()
                    else
                        openPopup(pop, sw, W, H, true)
                    end
                end)

                local api = {}
                function api:Get() return color end
                function api:Set(c, silent)
                    h, s, v = c:ToHSV()
                    refresh(c)
                    if not silent then fire(o.Callback, color) end
                end
                return api
            end

            return section
        end

        window.tabs[#window.tabs + 1] = tab
        if #window.tabs == 1 then activate() end
        return tab
    end

    return window
end

UI.new = UI.newWindow
return UI
