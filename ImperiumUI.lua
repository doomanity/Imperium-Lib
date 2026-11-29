--!nocheck
-- Imperium UI Library v2.0
-- UI only: window, tabs, sections and controls. No networking, no logging.
--
-- local UI  = loadstring(game:HttpGet("<raw url of this file>"))()
-- local win = UI.newWindow({ Title = "Imperium" })
-- local tab = win:AddTab({ Name = "Main" })
-- local sec = tab:AddSection({ Name = "General", Side = "Left" })
-- sec:AddToggle({ Name = "Thing", Default = true, Callback = function(v) end })

local UIS = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local FONT = Enum.Font.RobotoMono
local U2 = UDim2.new
local V2 = Vector2.new

----------------------------------------------------------------------
-- theme
----------------------------------------------------------------------
local THEME = {
    accent       = Color3.fromRGB(240, 192, 80),
    bg           = Color3.fromRGB(20, 20, 20),
    panel        = Color3.fromRGB(12, 12, 12),
    box          = Color3.fromRGB(26, 26, 26),
    stroke       = Color3.fromRGB(72, 72, 72),
    text         = Color3.fromRGB(232, 232, 232),
    subtext      = Color3.fromRGB(150, 150, 150),
    transparency = 0.04,
}

local function lineColor()
    return THEME.accent:Lerp(Color3.new(0, 0, 0), 0.25)
end

local registry = {}
local function reg(obj, fn)
    registry[#registry + 1] = { obj = obj, fn = fn }
    pcall(fn, obj)
end

local function ApplyTheme()
    local keep = {}
    for _, e in ipairs(registry) do
        local ok, alive = pcall(function() return e.obj:IsDescendantOf(game) end)
        if (not ok) or alive then
            keep[#keep + 1] = e
            pcall(e.fn, e.obj)
        end
    end
    registry = keep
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

local function bg(obj, key)
    reg(obj, function(o) o.BackgroundColor3 = THEME[key] end)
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
        elseif kind == "gold" then o.Color = lineColor()
        else o.Color = THEME.stroke end
    end)
    return s
end

local function text(parent, str, size, kind)
    local t = mk("TextLabel", {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Font = FONT, TextSize = size or 14, Text = str,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
    reg(t, function(o)
        o.TextColor3 = (kind == "sub" and THEME.subtext) or (kind == "accent" and THEME.accent) or THEME.text
    end)
    return t
end

-- a small rectangle rotated around its own centre (used to draw checkmarks, chevrons, logo)
local function bar(parent, w, h, cx, cy, rot, kind)
    local f = mk("Frame", {
        Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(cx, cy),
        AnchorPoint = V2(0.5, 0.5), Rotation = rot or 0, BorderSizePixel = 0,
    }, parent)
    reg(f, function(o)
        o.BackgroundColor3 = (kind == "text" and THEME.text) or (kind == "sub" and THEME.subtext) or THEME.accent
    end)
    return f
end

local function chevron(parent)
    local c = mk("Frame", {
        Size = UDim2.fromOffset(14, 14), Position = U2(1, -10, 0.5, 0),
        AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 1,
    }, parent)
    bar(c, 8, 2, 4, 7, 45, "text")
    bar(c, 8, 2, 10, 7, -45, "text")
    return c
end

local function buildEmblem(parent)
    local e = mk("Frame", {
        Size = UDim2.fromOffset(44, 30), Position = UDim2.fromOffset(8, 5), BackgroundTransparency = 1,
    }, parent)
    bar(e, 2, 26, 22, 15, 0)
    bar(e, 12, 2, 22, 9, 0)
    local feathers = { { 18, 32 }, { 15, 18 }, { 11, 5 } }
    for _, s in ipairs({ -1, 1 }) do
        for k, f in ipairs(feathers) do
            local len, a = f[1], math.rad(f[2])
            local px, py = 22 + s * 2, 11 + (k - 1) * 3
            bar(e, len, 2, px + s * (len / 2) * math.cos(a), py - (len / 2) * math.sin(a), -s * f[2])
        end
    end
    return e
end

local function inside(obj, p)
    local a, s = obj.AbsolutePosition, obj.AbsoluteSize
    return p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
end

local function isPress(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

local function isMove(i)
    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

local function makeButton(parent, o)
    local b = mk("TextButton", {
        BorderSizePixel = 0, AutoButtonColor = false, Font = FONT, TextSize = 14,
        Text = o.Name or "Button",
    }, parent)
    bg(b, "box")
    reg(b, function(x) x.TextColor3 = THEME.text end)
    local st = stroke(b, "stroke", 1)
    b.MouseEnter:Connect(function() st.Color = lineColor() end)
    b.MouseLeave:Connect(function() st.Color = THEME.stroke end)
    b.MouseButton1Click:Connect(function() fire(o.Callback) end)
    return b
end

----------------------------------------------------------------------
-- library
----------------------------------------------------------------------
local UI = { Theme = THEME }

function UI.SetTheme(t)
    for k, v in pairs(t or {}) do THEME[k] = v end
    ApplyTheme()
end

function UI.SetAccent(c)
    THEME.accent = c
    ApplyTheme()
end

function UI.newWindow(opts)
    opts = opts or {}
    local self = { tabs = {}, current = nil, conns = {} }
    local function connect(sig, fn)
        local c = sig:Connect(fn)
        self.conns[#self.conns + 1] = c
        return c
    end

    local gui = mk("ScreenGui", {
        Name = "ImperiumUI", ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100,
    })
    pcall(function() gui.Parent = gethui() end)
    if not gui.Parent then pcall(function() gui.Parent = game:GetService("CoreGui") end) end
    if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

    ------------------------------------------------------------------
    -- frame: outer gold border, inner thin gold border
    ------------------------------------------------------------------
    local root = mk("Frame", {
        Name = "Root", Size = opts.Size or UDim2.fromOffset(600, 640),
        Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = V2(0.5, 0.5), BorderSizePixel = 0,
    }, gui)
    reg(root, function(o) o.BackgroundColor3 = THEME.bg; o.BackgroundTransparency = THEME.transparency end)
    stroke(root, "gold", 1)

    local inner = mk("Frame", {
        Position = UDim2.fromOffset(6, 6), Size = U2(1, -12, 1, -12), BackgroundTransparency = 1,
    }, root)
    stroke(inner, "gold", 1, 0.45)

    -- popups (dropdown menus, colour picker) live above everything
    local overlay = mk("Frame", { Name = "Overlay", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 10 }, gui)

    ------------------------------------------------------------------
    -- header
    ------------------------------------------------------------------
    local header = mk("Frame", { Size = U2(1, 0, 0, 40), BackgroundTransparency = 1, Active = true }, inner)
    if opts.Logo then
        local img = mk("ImageLabel", {
            BackgroundTransparency = 1, Image = opts.Logo, Size = UDim2.fromOffset(44, 30),
            Position = UDim2.fromOffset(8, 5), ScaleType = Enum.ScaleType.Fit,
        }, header)
        reg(img, function(o) o.ImageColor3 = THEME.accent end)
    else
        buildEmblem(header)
    end
    local title = text(header, opts.Title or "Imperium", 22)
    title.Position = UDim2.fromOffset(60, 0)
    title.Size = U2(1, -70, 1, -2)
    local headLine = mk("Frame", { Position = UDim2.fromOffset(8, 40), Size = U2(1, -16, 0, 1), BorderSizePixel = 0 }, inner)
    reg(headLine, function(o) o.BackgroundColor3 = lineColor() end)

    local tabBar = mk("Frame", { Position = UDim2.fromOffset(8, 50), Size = U2(1, -16, 0, 26), BackgroundTransparency = 1 }, inner)
    mk("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabBar)

    local pages = mk("Frame", { Position = UDim2.fromOffset(8, 86), Size = U2(1, -16, 1, -94), BackgroundTransparency = 1 }, inner)

    ------------------------------------------------------------------
    -- popup handling
    ------------------------------------------------------------------
    local popup = nil
    function self:ClosePopup()
        if popup then
            local p = popup
            popup = nil
            p.frame.Visible = false
            if p.onClose then p.onClose() end
        end
    end
    local function openPopup(frame, anchor, w, h, alignRight, onClose)
        self:ClosePopup()
        local vp = gui.AbsoluteSize
        local a, s = anchor.AbsolutePosition, anchor.AbsoluteSize
        local x = alignRight and (a.X + s.X - w) or a.X
        local y = a.Y + s.Y + 4
        if y + h > vp.Y then y = a.Y - h - 4 end
        x = math.clamp(x, 4, math.max(4, vp.X - w - 4))
        local o = overlay.AbsolutePosition
        frame.Size = UDim2.fromOffset(w, h)
        frame.Position = UDim2.fromOffset(x - o.X, y - o.Y)
        frame.Visible = true
        popup = { frame = frame, anchor = anchor, onClose = onClose }
    end
    connect(UIS.InputBegan, function(i)
        if popup and isPress(i) then
            local m = UIS:GetMouseLocation()
            if not inside(popup.frame, m) and not inside(popup.anchor, m) then self:ClosePopup() end
        end
    end)

    ------------------------------------------------------------------
    -- dragging + toggle key
    ------------------------------------------------------------------
    local dragging, dragStart, startPos = false, nil, nil
    connect(header.InputBegan, function(i)
        if isPress(i) then
            self:ClosePopup()
            dragging = true
            dragStart = UIS:GetMouseLocation()
            startPos = root.Position
        end
    end)
    connect(UIS.InputChanged, function(i)
        if dragging and isMove(i) then
            local d = UIS:GetMouseLocation() - dragStart
            root.Position = U2(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    connect(UIS.InputEnded, function(i)
        if isPress(i) then dragging = false end
    end)

    local toggleKey = opts.ToggleKey
    if toggleKey == nil then toggleKey = Enum.KeyCode.RightShift end
    if toggleKey then
        connect(UIS.InputBegan, function(i, gp)
            if not gp and i.KeyCode == toggleKey then self:Toggle() end
        end)
    end

    ------------------------------------------------------------------
    -- window api
    ------------------------------------------------------------------
    self.Gui = gui
    self.Root = root

    function self:Toggle()
        root.Visible = not root.Visible
        overlay.Visible = root.Visible
        if not root.Visible then self:ClosePopup() end
    end
    function self:IsOpen() return root.Visible end
    function self:SetTitle(t) title.Text = t end
    function self:SetAccent(c) UI.SetAccent(c) end
    function self:SetTransparency(t) THEME.transparency = t; ApplyTheme() end
    function self:Destroy()
        for _, c in ipairs(self.conns) do pcall(function() c:Disconnect() end) end
        gui:Destroy()
    end

    ------------------------------------------------------------------
    -- tabs
    ------------------------------------------------------------------
    function self:AddTab(to)
        to = to or {}
        local name = to.Name or "Tab"

        local btn = mk("TextButton", {
            Size = U2(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, AutoButtonColor = false,
            BorderSizePixel = 0, Font = FONT, TextSize = 14, Text = name, LayoutOrder = #self.tabs + 1,
        }, tabBar)
        mk("UIPadding", { PaddingLeft = UDim.new(0, 22), PaddingRight = UDim.new(0, 22) }, btn)
        local st = mk("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter,
        }, btn)

        local page = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pages)
        local tab = { Name = name, Button = btn, Page = page }

        local function paint()
            local active = self.current == tab
            btn.TextColor3 = THEME.text
            btn.BackgroundColor3 = active and THEME.accent:Lerp(Color3.new(0, 0, 0), 0.75) or THEME.box
            st.Color = active and THEME.accent or THEME.stroke
            st.Thickness = active and 2 or 1
        end
        tab.Paint = paint
        reg(btn, function() paint() end)

        local function activate()
            self:ClosePopup()
            local prev = self.current
            self.current = tab
            if prev then prev.Page.Visible = false; prev.Paint() end
            page.Visible = true
            paint()
        end
        tab.Select = activate
        btn.MouseButton1Click:Connect(activate)

        -- columns
        local function makeColumn(side)
            local holder = mk("Frame", {
                Size = U2(0.5, -3, 1, 0), BorderSizePixel = 0,
                Position = side == "Left" and U2(0, 0, 0, 0) or U2(0.5, 3, 0, 0),
            }, page)
            reg(holder, function(o) o.BackgroundColor3 = THEME.panel; o.BackgroundTransparency = 0.35 end)
            stroke(holder, "stroke", 1)
            local scroll = mk("ScrollingFrame", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
                ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollingDirection = Enum.ScrollingDirection.Y,
            }, holder)
            reg(scroll, function(o) o.ScrollBarImageColor3 = THEME.accent end)
            mk("UIPadding", {
                PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
                PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
            }, scroll)
            mk("UIListLayout", { Padding = UDim.new(0, 16), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
            connect(scroll:GetPropertyChangedSignal("CanvasPosition"), function() self:ClosePopup() end)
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

            local sec = mk("Frame", {
                Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1, LayoutOrder = col.n,
            }, col.scroll)
            mk("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, sec)

            -- header: "— Title ————"
            local sname = so.Name or "Section"
            local head = mk("Frame", { Size = U2(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 0 }, sec)
            local dash = mk("Frame", { Size = U2(0, 12, 0, 1), Position = U2(0, 0, 0.5, 0), BorderSizePixel = 0 }, head)
            reg(dash, function(o) o.BackgroundColor3 = lineColor() end)
            local tw = TextService:GetTextSize(sname, 15, FONT, V2(1000, 100)).X
            local hl = text(head, sname, 15)
            hl.Position = UDim2.fromOffset(18, 0)
            hl.Size = UDim2.fromOffset(tw + 2, 20)
            local x0 = 18 + tw + 10
            local hline = mk("Frame", { Position = U2(0, x0, 0.5, 0), Size = U2(1, -x0, 0, 1), BorderSizePixel = 0 }, head)
            reg(hline, function(o) o.BackgroundColor3 = lineColor() end)

            local section = { Frame = sec }
            local n = 0
            local lastDivider = true -- nothing above the first control

            local function nextOrder() n = n + 1; return n end
            local function row(h)
                lastDivider = false
                return mk("Frame", { Size = U2(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = nextOrder() }, sec)
            end
            local function addDivider()
                if lastDivider then return end
                local d = mk("Frame", { Size = U2(1, 0, 0, 1), BorderSizePixel = 0, LayoutOrder = nextOrder() }, sec)
                bg(d, "stroke")
                lastDivider = true
            end
            local function maybeDivider(o)
                if o.Divider ~= false then addDivider() end
            end

            function section:AddDivider() addDivider() end

            ------------------------------------------------------------
            -- toggle (checkbox)
            ------------------------------------------------------------
            function section:AddToggle(o)
                o = o or {}
                local r = row(22)
                local box = mk("Frame", {
                    Size = UDim2.fromOffset(18, 18), Position = U2(0, 0, 0.5, 0),
                    AnchorPoint = V2(0, 0.5), BorderSizePixel = 0,
                }, r)
                bg(box, "box")
                stroke(box, "stroke", 1)
                local check = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, box)
                bar(check, 6, 2, 5.75, 11, 49)
                bar(check, 11, 2, 10.75, 9, -51)
                local lbl = text(r, o.Name or "Toggle", 14)
                lbl.Position = UDim2.fromOffset(34, 0)
                lbl.Size = U2(1, -34, 1, 0)
                local click = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }, r)

                local state = o.Default and true or false
                check.Visible = state
                local api = {}
                function api:Get() return state end
                function api:Set(v, silent)
                    state = v and true or false
                    check.Visible = state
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
                local r = row(46)
                local lbl = text(r, o.Name or "Keybind", 14)
                lbl.Size = U2(1, 0, 0, 16)
                local box = mk("TextButton", {
                    Position = U2(0, 0, 0, 20), Size = U2(1, 0, 0, 26), AutoButtonColor = false, BorderSizePixel = 0,
                    Font = FONT, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Text = "None",
                }, r)
                mk("UIPadding", { PaddingLeft = UDim.new(0, 10) }, box)
                bg(box, "box")
                reg(box, function(x) x.TextColor3 = THEME.text end)
                stroke(box, "stroke", 1)

                local key = o.Default
                local listening = false
                local function paint() box.Text = listening and "..." or (key and key.Name or "None") end
                paint()
                box.MouseButton1Click:Connect(function() listening = true; paint() end)
                connect(UIS.InputBegan, function(i, gp)
                    if listening then
                        if i.UserInputType == Enum.UserInputType.Keyboard then
                            listening = false
                            if i.KeyCode == Enum.KeyCode.Escape or i.KeyCode == Enum.KeyCode.Backspace then
                                key = nil
                            else
                                key = i.KeyCode
                            end
                            paint()
                            fire(o.Callback, key)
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

                local r = row(42)
                local lbl = text(r, o.Name or "Slider", 14)
                lbl.Size = U2(1, 0, 0, 16)
                local track = mk("Frame", { Position = U2(0, 0, 0, 22), Size = U2(1, -52, 0, 18), BorderSizePixel = 0 }, r)
                bg(track, "box")
                stroke(track, "stroke", 1)
                local holder = mk("Frame", { Position = UDim2.fromOffset(2, 2), Size = U2(1, -4, 1, -4), BackgroundTransparency = 1 }, track)
                local fill = mk("Frame", { Size = U2(0, 0, 1, 0), BorderSizePixel = 0 }, holder)
                bg(fill, "accent")
                local valLbl = text(r, "", 14)
                valLbl.Position = U2(1, -44, 0, 22)
                valLbl.Size = UDim2.fromOffset(44, 18)
                valLbl.TextXAlignment = Enum.TextXAlignment.Right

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

                local down = false
                local function fromMouse()
                    local m = UIS:GetMouseLocation()
                    local t = math.clamp((m.X - holder.AbsolutePosition.X) / math.max(holder.AbsoluteSize.X, 1), 0, 1)
                    local nv = snap(min + t * (max - min))
                    if nv ~= value then
                        value = nv
                        paint()
                        fire(o.Callback, value)
                    end
                end
                track.InputBegan:Connect(function(i)
                    if isPress(i) then down = true; fromMouse() end
                end)
                connect(UIS.InputChanged, function(i)
                    if down and isMove(i) then fromMouse() end
                end)
                connect(UIS.InputEnded, function(i)
                    if isPress(i) then down = false end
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
                local r = row(hasLabel and 46 or 26)
                if hasLabel then
                    local lbl = text(r, o.Name, 14)
                    lbl.Size = U2(1, 0, 0, 16)
                end
                local box = mk("TextButton", {
                    Position = U2(0, 0, 0, hasLabel and 20 or 0), Size = U2(1, 0, 0, 26),
                    AutoButtonColor = false, BorderSizePixel = 0, Font = FONT, TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "",
                }, r)
                mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 26) }, box)
                bg(box, "box")
                reg(box, function(x) x.TextColor3 = THEME.text end)
                stroke(box, "stroke", 1)
                chevron(box)

                local values = o.Values or {}
                local current = o.Default
                if current == nil then current = values[1] end

                local menu = mk("Frame", { Visible = false, BorderSizePixel = 0, ZIndex = 20 }, overlay)
                bg(menu, "box")
                stroke(menu, "gold", 1)
                local list = mk("ScrollingFrame", {
                    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
                    ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
                }, menu)
                reg(list, function(x) x.ScrollBarImageColor3 = THEME.accent end)
                mk("UIPadding", {
                    PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2),
                    PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2),
                }, list)
                mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)

                local api = {}
                local items = {}
                local function paintItems()
                    for _, it in ipairs(items) do
                        it.btn.TextColor3 = (it.value == current) and THEME.accent or THEME.text
                        it.btn.BackgroundColor3 = THEME.stroke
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
                            Size = U2(1, 0, 0, 24), BackgroundTransparency = 1, BorderSizePixel = 0,
                            AutoButtonColor = false, Font = FONT, TextSize = 14, Text = tostring(v),
                            TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i,
                        }, list)
                        mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, b)
                        b.MouseEnter:Connect(function() b.BackgroundTransparency = 0.6 end)
                        b.MouseLeave:Connect(function() b.BackgroundTransparency = 1 end)
                        b.MouseButton1Click:Connect(function()
                            setCurrent(v)
                            self:ClosePopup()
                        end)
                        items[#items + 1] = { btn = b, value = v }
                    end
                    paintItems()
                end
                rebuild()
                setCurrent(current, true)

                box.MouseButton1Click:Connect(function()
                    if popup and popup.frame == menu then
                        self:ClosePopup()
                    else
                        local w = box.AbsoluteSize.X
                        local h = math.max(1, math.min(#values, 6)) * 24 + 4
                        openPopup(menu, box, w, h, false)
                    end
                end)

                function api:Get() return current end
                function api:Set(v, silent) setCurrent(v, silent) end
                function api:SetValues(list2, keep)
                    values = list2 or {}
                    rebuild()
                    local found = false
                    for _, v in ipairs(values) do if v == current then found = true end end
                    if not (keep and found) then setCurrent(values[1], true) else paintItems() end
                end
                return api
            end

            ------------------------------------------------------------
            -- textbox
            ------------------------------------------------------------
            function section:AddTextbox(o)
                o = o or {}
                local r = row(26)
                local box = mk("TextBox", {
                    Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, Font = FONT, TextSize = 14,
                    Text = o.Default or "", PlaceholderText = o.Placeholder or o.Name or "",
                    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
                }, r)
                mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, box)
                bg(box, "box")
                reg(box, function(x) x.TextColor3 = THEME.text; x.PlaceholderColor3 = THEME.subtext end)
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
                local r = row(26)
                local b = makeButton(r, o)
                b.Size = UDim2.fromScale(1, 1)
                return b
            end

            -- AddButtonRow({ {Name="Load", Callback=f}, {Name="Save", Callback=f} })
            function section:AddButtonRow(list)
                local r = row(26)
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
                local l = text(sec, o.Text or "", 13, "sub")
                l.Size = U2(1, 0, 0, 0)
                l.AutomaticSize = Enum.AutomaticSize.Y
                l.TextWrapped = true
                l.LayoutOrder = nextOrder()
                local api = {}
                function api:Set(t) l.Text = t end
                return api
            end

            ------------------------------------------------------------
            -- colour picker (hue bar + saturation/value square + RGB inputs)
            ------------------------------------------------------------
            function section:AddColorPicker(o)
                o = o or {}
                local r = row(24)
                local lbl = text(r, o.Name or "Color", 14)
                lbl.Size = U2(1, -50, 1, 0)
                local sw = mk("TextButton", {
                    Size = UDim2.fromOffset(36, 18), Position = U2(1, 0, 0.5, 0), AnchorPoint = V2(1, 0.5),
                    Text = "", AutoButtonColor = false, BorderSizePixel = 0,
                }, r)
                stroke(sw, "stroke", 1)

                local color = o.Default or Color3.new(1, 1, 1)
                local h, s, v = color:ToHSV()

                local W, H = 220, 190
                local pop = mk("Frame", { Visible = false, Size = UDim2.fromOffset(W, H), BorderSizePixel = 0, ZIndex = 20 }, overlay)
                bg(pop, "box")
                stroke(pop, "gold", 1)

                -- saturation / value square
                local sv = mk("Frame", {
                    Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(W - 16, 120),
                    BorderSizePixel = 0, ClipsDescendants = true,
                }, pop)
                stroke(sv, "stroke", 1)
                local white = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2 }, sv)
                mk("UIGradient", { Transparency = NumberSequence.new(0, 1) }, white)
                local black = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 3 }, sv)
                mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, black)
                local svMark = mk("Frame", {
                    Size = UDim2.fromOffset(10, 10), AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 4,
                }, sv)
                mk("UICorner", { CornerRadius = UDim.new(1, 0) }, svMark)
                mk("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, svMark)

                -- hue bar
                local hue = mk("Frame", {
                    Position = UDim2.fromOffset(8, 136), Size = UDim2.fromOffset(W - 16, 12),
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
                    Size = U2(0, 4, 1, 4), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
                }, hue)
                mk("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, hueMark)

                -- RGB inputs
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
                        local n = tonumber(fields[i].Text)
                        rgb[i] = n and math.clamp(math.floor(n + 0.5), 0, 255) or math.floor(ch[i] * 255 + 0.5)
                    end
                    local c = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
                    local nh, ns, nv = c:ToHSV()
                    if ns > 0 and nv > 0 then h = nh end -- keep the hue for greys and black
                    s, v = ns, nv
                    refresh(c)
                    fire(o.Callback, color)
                end

                local letters = { "R", "G", "B" }
                for i = 1, 3 do
                    local f = mk("Frame", {
                        Position = UDim2.fromOffset(8 + (i - 1) * 70, 156), Size = UDim2.fromOffset(64, 24), BorderSizePixel = 0,
                    }, pop)
                    bg(f, "panel")
                    stroke(f, "stroke", 1)
                    local l = text(f, letters[i], 13, "sub")
                    l.Position = UDim2.fromOffset(7, 0)
                    l.Size = UDim2.fromOffset(12, 24)
                    local tb = mk("TextBox", {
                        Position = UDim2.fromOffset(20, 0), Size = U2(1, -26, 1, 0), BackgroundTransparency = 1,
                        BorderSizePixel = 0, Font = FONT, TextSize = 13, Text = "0", ClearTextOnFocus = false,
                        TextXAlignment = Enum.TextXAlignment.Right,
                    }, f)
                    reg(tb, function(x) x.TextColor3 = THEME.text end)
                    tb.FocusLost:Connect(readFields)
                    fields[i] = tb
                end
                refresh(color)

                -- dragging
                local svDown, hueDown = false, false
                local function svFromMouse()
                    local m = UIS:GetMouseLocation()
                    s = math.clamp((m.X - sv.AbsolutePosition.X) / math.max(sv.AbsoluteSize.X, 1), 0, 1)
                    v = 1 - math.clamp((m.Y - sv.AbsolutePosition.Y) / math.max(sv.AbsoluteSize.Y, 1), 0, 1)
                    refresh()
                    fire(o.Callback, color)
                end
                local function hueFromMouse()
                    local m = UIS:GetMouseLocation()
                    h = math.clamp((m.X - hue.AbsolutePosition.X) / math.max(hue.AbsoluteSize.X, 1), 0, 1)
                    refresh()
                    fire(o.Callback, color)
                end
                sv.InputBegan:Connect(function(i) if isPress(i) then svDown = true; svFromMouse() end end)
                hue.InputBegan:Connect(function(i) if isPress(i) then hueDown = true; hueFromMouse() end end)
                connect(UIS.InputChanged, function(i)
                    if not isMove(i) then return end
                    if svDown then svFromMouse() elseif hueDown then hueFromMouse() end
                end)
                connect(UIS.InputEnded, function(i)
                    if isPress(i) then svDown = false; hueDown = false end
                end)

                sw.MouseButton1Click:Connect(function()
                    if popup and popup.frame == pop then
                        self:ClosePopup()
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

        self.tabs[#self.tabs + 1] = tab
        if #self.tabs == 1 then activate() end
        return tab
    end

    return self
end

UI.new = UI.newWindow
return UI
UI.Theme = THEME
UI.Registry = _uiRegistry
UI.ApplyTheme = ApplyTheme
