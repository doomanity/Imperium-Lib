--!nocheck

local UIS = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local FONT = Enum.Font.RobotoMono
local TS = 13

local BASE_W, WIN_H = 520, 550
local SIDE_W = 126
local WIN_W = BASE_W

local U2 = UDim2.new
local V2 = Vector2.new
local OFF = UDim2.fromOffset

local THEME = {
    mode    = "glass",
    accent  = Color3.fromRGB(240, 192, 80),
    bg      = Color3.fromRGB(18, 18, 18),
    panel   = Color3.fromRGB(13, 13, 13),
    box     = Color3.fromRGB(24, 24, 24),
    popup   = Color3.fromRGB(22, 22, 22),
    stroke  = Color3.fromRGB(80, 80, 80),
    text    = Color3.fromRGB(235, 235, 235),
    subtext = Color3.fromRGB(150, 150, 150),

    neon        = false,
    border      = "Runner",
    speed       = 4,
    effect      = "Net",
    effectSpeed = 1,
    mouseGlow   = true,
    opacity     = 1,
    watermark   = true,
    keybindList = true,
    font        = "RobotoMono",
    gradient    = false,
    accent2     = Color3.fromRGB(255, 128, 64),
    sounds      = true,
    volume      = 0.5,
    ripple      = true,
    performance = false,
    console     = false,
    captureOutput = false,
    layout      = "Top",
    threeD      = false,
    dim         = 0.45,
    stage       = "Game camera",
    stageMax    = 1,
}

local FONT_NAMES = { "RobotoMono", "Code", "Gotham", "Ubuntu", "SourceSans", "Roboto", "Montserrat", "Nunito", "Michroma", "Arcade", "HigherJump" }
local SOUNDS = {
    Click = "rbxasset://sounds/clickfast.wav",
    Toggle = "rbxasset://sounds/clickfast.wav",
    Notify = "rbxasset://sounds/electronicpingshort.wav",
}

local function animate(obj, info, props)
    if THEME.performance then
        for k, v in pairs(props) do obj[k] = v end
        return { Play = function() end, Completed = { Connect = function(_, f) task.defer(f) end } }
    end
    return TweenService:Create(obj, info, props)
end

local THEME_COLORS = { "accent", "accent2", "bg", "panel", "box", "popup", "stroke", "text", "subtext" }
local BORDER_NAMES = { "Runner", "Twin", "Pulse", "Static", "Off" }
local EFFECT_NAMES = { "None", "Net", "Grid", "Embers", "Stars", "Shine", "Rain", "Snow", "Aurora", "Matrix" }

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local PRESET_ORDER = { "Imperium", "Crimson", "Emerald", "Royal", "Amethyst", "Frost", "Mono", "Hologram" }
local PRESETS = {
    Imperium = { accent = rgb(240, 192, 80),  bg = rgb(18, 18, 18), panel = rgb(13, 13, 13), box = rgb(24, 24, 24), popup = rgb(22, 22, 22), stroke = rgb(80, 80, 80), text = rgb(235, 235, 235), subtext = rgb(150, 150, 150) },
    Crimson  = { accent = rgb(232, 72, 85),   bg = rgb(20, 14, 15), panel = rgb(14, 10, 11), box = rgb(28, 19, 20), popup = rgb(26, 18, 19), stroke = rgb(92, 60, 63), text = rgb(240, 230, 230), subtext = rgb(160, 140, 142) },
    Emerald  = { accent = rgb(80, 220, 140),  bg = rgb(13, 19, 16), panel = rgb(9, 14, 11),  box = rgb(19, 27, 22), popup = rgb(17, 25, 20), stroke = rgb(58, 88, 70), text = rgb(228, 240, 232), subtext = rgb(140, 160, 148) },
    Royal    = { accent = rgb(100, 150, 255), bg = rgb(14, 16, 23), panel = rgb(10, 11, 17), box = rgb(21, 24, 33), popup = rgb(19, 22, 31), stroke = rgb(62, 70, 98), text = rgb(230, 234, 245), subtext = rgb(140, 146, 168) },
    Amethyst = { accent = rgb(180, 120, 255), bg = rgb(18, 14, 23), panel = rgb(12, 10, 17), box = rgb(27, 21, 34), popup = rgb(25, 19, 32), stroke = rgb(80, 64, 100), text = rgb(238, 232, 245), subtext = rgb(155, 145, 170) },
    Frost    = { accent = rgb(140, 220, 255), bg = rgb(15, 19, 23), panel = rgb(10, 13, 16), box = rgb(22, 28, 33), popup = rgb(20, 26, 31), stroke = rgb(66, 84, 98), text = rgb(232, 240, 246), subtext = rgb(142, 158, 170) },
    Hologram = { accent = rgb(92, 190, 255),  bg = rgb(30, 40, 56), panel = rgb(38, 54, 78), box = rgb(24, 36, 54), popup = rgb(22, 32, 48), stroke = rgb(78, 116, 156), text = rgb(236, 243, 250), subtext = rgb(190, 207, 226) },
    Mono     = { accent = rgb(225, 225, 225), bg = rgb(16, 16, 16), panel = rgb(11, 11, 11), box = rgb(23, 23, 23), popup = rgb(21, 21, 21), stroke = rgb(78, 78, 78), text = rgb(238, 238, 238), subtext = rgb(150, 150, 150) },
}

local function neonColor()
    return THEME.neon or THEME.accent
end

local function c2t(c)
    return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
end

local function t2c(t)
    if type(t) == "table" and tonumber(t[1]) and tonumber(t[2]) and tonumber(t[3]) then
        return Color3.fromRGB(math.clamp(t[1], 0, 255), math.clamp(t[2], 0, 255), math.clamp(t[3], 0, 255))
    end
end

local function snapshotAppearance()
    local t = { colors = {} }
    for _, k in ipairs(THEME_COLORS) do t.colors[k] = c2t(THEME[k]) end
    t.neon = THEME.neon and c2t(THEME.neon) or false
    t.mode, t.border, t.speed = THEME.mode, THEME.border, THEME.speed
    t.effect, t.effectSpeed, t.mouseGlow = THEME.effect, THEME.effectSpeed, THEME.mouseGlow
    t.opacity, t.watermark, t.keybindList = THEME.opacity, THEME.watermark, THEME.keybindList
    t.font, t.gradient, t.sounds, t.volume = THEME.font, THEME.gradient, THEME.sounds, THEME.volume
    t.ripple, t.performance, t.console, t.captureOutput = THEME.ripple, THEME.performance, THEME.console, THEME.captureOutput
    t.layout, t.threeD, t.dim, t.stage, t.stageMax = THEME.layout, THEME.threeD, THEME.dim, THEME.stage, THEME.stageMax
    return t
end

local MODES = {
    glass = { bg = 0.32, panel = 0.5, box = 0.4, popup = 0.04 },
    solid = { bg = 0,    panel = 0,    box = 0,    popup = 0 },
}

local function alpha(key)
    local m = MODES[THEME.mode] or MODES.glass
    local base = m[key] or 0
    if key == "popup" then return base end
    local op = math.clamp(tonumber(THEME.opacity) or 1, 0, 1)
    return 1 - (1 - base) * op
end

local function gold()
    return THEME.accent:Lerp(Color3.new(0, 0, 0), 0.22)
end

local registry = {}
local function reg(obj, fn)
    registry[#registry + 1] = { obj = obj, fn = fn }
    pcall(fn, obj)
end

local CUSTOM_FONTS = {}
local CUSTOM_FACE, CUSTOM_FAMILY = nil, nil
local fontFaces, fontLoading, fontFailSinks = {}, {}, {}
local fontFolder = "Imperium"
local loadFontFace = nil
local ApplyTheme

local function syncFont()
    local name = THEME.font
    if CUSTOM_FONTS[name] then
        FONT = Enum.Font.RobotoMono
        local have = fontFaces[name]
        if have then
            CUSTOM_FACE, CUSTOM_FAMILY = have.face, have.family
            return
        end
        CUSTOM_FACE, CUSTOM_FAMILY = nil, nil
        if loadFontFace and not fontLoading[name] then
            fontLoading[name] = true
            task.spawn(function()
                local ok = loadFontFace(name)
                fontLoading[name] = nil
                if not ok then
                    THEME.font = "RobotoMono"
                    for _, f in ipairs(fontFailSinks) do pcall(f, name) end
                end
                ApplyTheme()
            end)
        end
        return
    end
    CUSTOM_FACE, CUSTOM_FAMILY = nil, nil
    local ok, f = pcall(function() return Enum.Font[name] end)
    FONT = (ok and f) or Enum.Font.RobotoMono
end

function ApplyTheme()
    syncFont()
    for _, e in ipairs(registry) do pcall(e.fn, e.obj) end
end

local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if CUSTOM_FACE and (class == "TextLabel" or class == "TextButton" or class == "TextBox") then o.FontFace = CUSTOM_FACE end
    if parent then o.Parent = parent end
    return o
end

local errorSinks = {}
local function fire(cb, ...)
    if not cb then return end
    local ok, err = pcall(cb, ...)
    if not ok then
        warn("[ImperiumUI] callback error: " .. tostring(err))
        for _, f in ipairs(errorSinks) do pcall(f, tostring(err)) end
    end
end

local function surface(obj, key)
    reg(obj, function(o)
        o.BackgroundColor3 = THEME[key]
        o.BackgroundTransparency = alpha(key)
    end)
end

local BLACK = Color3.new(0, 0, 0)
local function paintAccent(o, prop, g, darken)
    local a, b = THEME.accent, THEME.accent2 or THEME.accent
    if darken and darken > 0 then a, b = a:Lerp(BLACK, darken), b:Lerp(BLACK, darken) end
    if THEME.gradient then
        o[prop] = Color3.new(1, 1, 1)
        g.Enabled = true
        g.Color = ColorSequence.new(a, b)
    else
        o[prop] = a
        g.Enabled = false
    end
end

local function accentFill(obj, darken)
    local g = mk("UIGradient", { Enabled = false }, obj)
    reg(obj, function(o) paintAccent(o, "BackgroundColor3", g, darken) end)
    return g
end

local function stroke(parent, kind, thickness, transparency)
    local st = mk("UIStroke", {
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        LineJoinMode = Enum.LineJoinMode.Miter,
    }, parent)
    if kind == "accent" or kind == "gold" then
        local g = mk("UIGradient", { Enabled = false }, st)
        reg(st, function(o) paintAccent(o, "Color", g, kind == "gold" and 0.22 or 0) end)
    else
        reg(st, function(o) o.Color = THEME.stroke end)
    end
    return st
end

local weighted = {}
local function weight(lbl, w)
    weighted[#weighted + 1] = { lbl = lbl, w = w }
    pcall(function()
        if CUSTOM_FACE then
            lbl.FontFace = Font.new(CUSTOM_FAMILY, w)
            return
        end
        local f = Font.fromEnum(FONT)
        f.Weight = w
        lbl.FontFace = f
    end)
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

local function hasFnEarly(f) return type(f) == "function" end
local EMBLEM_W, EMBLEM_H = 46, 35
local EMBLEM = {
    "......................5.......................",
    "......................32......................",
    ".....................5325.....................",
    ".....................2211.....................",
    "......................21......................",
    "2.....................31....................62",
    "23....................31...................632",
    "5336..................31..................6324",
    ".2333.................31................63332.",
    ".523333...............31..............6333324.",
    "..22333336............31............63333321..",
    "...22233333366...52..5315..25...66333333222...",
    "....22233333332..333333223323..33333332224....",
    "......5233333325.111412114111.5333333225......",
    "...225...5522222..4..6314..4..2232255...525...",
    "....2223366522225....6314.....222266633322....",
    "....4222333322222....6314....2222233332224....",
    ".....4122222111222...6314...222111222221......",
    ".......44144.5222224.6314.5122222.4414........",
    "...........522211211453144112112225...........",
    "........422222114111152114111111222224........",
    ".........41111..211145211411124.41114.........",
    "..............511111422114111125..............",
    "..............44441142211.114.44..............",
    ".....................2211.....................",
    ".....................2211.....................",
    ".....................2211.....................",
    ".....................2211.....................",
    ".....................2311.....................",
    ".....................2311.....................",
    ".....................5314.....................",
    "......................31......................",
    "......................21......................",
    "......................54......................",
    ".............................................."
}

local function buildEmblem(parent)
    local e = mk("Frame", { Size = OFF(EMBLEM_W, EMBLEM_H), BackgroundTransparency = 1 }, parent)
    local runs = {}
    for y, line in ipairs(EMBLEM) do
        local x = 1
        while x <= #line do
            local c = line:sub(x, x)
            if c ~= "." then
                local x2 = x
                while x2 < #line and line:sub(x2 + 1, x2 + 1) == c do x2 = x2 + 1 end
                local n = tonumber(c)
                local f = mk("Frame", {
                    Position = OFF(x - 1, y - 1), Size = OFF(x2 - x + 1, 1), BorderSizePixel = 0,
                    BackgroundTransparency = n > 3 and 0.5 or 0,
                }, e)
                runs[#runs + 1] = { f = f, shade = (n - 1) % 3 + 1 }
                x = x2
            end
            x = x + 1
        end
    end
    reg(e, function()
        local a = THEME.accent
        local shades = {
            a:Lerp(Color3.new(0, 0, 0), 0.42),
            a:Lerp(Color3.new(0, 0, 0), 0.15),
            a:Lerp(Color3.new(1, 1, 1), 0.18),
        }
        local b = THEME.gradient and (THEME.accent2 or a) or a
        for _, r in ipairs(runs) do
            local base = a:Lerp(b, (r.f.Position.X.Offset + r.f.Size.X.Offset / 2) / EMBLEM_W)
            local k = r.shade
            r.f.BackgroundColor3 = k == 1 and base:Lerp(BLACK, 0.42) or (k == 2 and base:Lerp(BLACK, 0.15) or base:Lerp(Color3.new(1, 1, 1), 0.18))
        end
    end)
    return e
end

local LOGO_URL = "https://raw.githubusercontent.com/doomanity/Imperium-Lib/main/assets/logo.png"
local function loadLogoAsset(folder, url)
    local custom = (hasFnEarly(getcustomasset) and getcustomasset) or (hasFnEarly(getsynasset) and getsynasset)
    if not (custom and hasFnEarly(writefile)) then return nil end
    local path = folder .. "/logo.png"
    local have = false
    if hasFnEarly(isfile) then
        local ok, r = pcall(isfile, path)
        have = ok and r == true
    end
    if not have then
        local ok, data = pcall(function() return game:HttpGet(url) end)
        if not ok or type(data) ~= "string" or data:sub(2, 4) ~= "PNG" then return nil end
        if not pcall(writefile, path, data) then return nil end
    end
    local ok, id = pcall(custom, path)
    return (ok and type(id) == "string") and id or nil
end

local function hasFn(f) return type(f) == "function" end

local function ensureFolder(path)
    if hasFnEarly(isfolder) and hasFnEarly(makefolder) then
        pcall(function() if not isfolder(path) then makefolder(path) end end)
    end
end

loadFontFace = function(name, folder)
    local url = CUSTOM_FONTS[name]
    if not url then return false end
    if fontFaces[name] then return true end
    local custom = (hasFnEarly(getcustomasset) and getcustomasset) or (hasFnEarly(getsynasset) and getsynasset)
    if not (custom and hasFnEarly(writefile)) then return false end
    folder = folder or fontFolder
    ensureFolder(folder)
    ensureFolder(folder .. "/fonts")
    local ttf = folder .. "/fonts/" .. name .. ".ttf"
    local fam = folder .. "/fonts/" .. name .. ".json"
    local have = false
    if hasFnEarly(isfile) then
        local ok, r = pcall(isfile, ttf)
        have = ok and r == true
    end
    if not have then
        local ok, data = pcall(function() return game:HttpGet(url) end)
        if not ok or type(data) ~= "string" or #data < 4096 then return false end
        local sig = data:sub(1, 4)
        if sig ~= "\0\1\0\0" and sig ~= "OTTO" and sig ~= "true" then return false end
        if not pcall(writefile, ttf, data) then return false end
    end
    local okTtf, ttfId = pcall(custom, ttf)
    if not okTtf or type(ttfId) ~= "string" then return false end
    local okJson, json = pcall(function()
        return HttpService:JSONEncode({ name = name, faces = { { name = "Regular", weight = 400, style = "normal", assetId = ttfId } } })
    end)
    if not okJson or not pcall(writefile, fam, json) then return false end
    local okFam, famId = pcall(custom, fam)
    if not okFam or type(famId) ~= "string" then return false end
    local okFace, face = pcall(function() return Font.new(famId) end)
    if not okFace or not face then return false end
    fontFaces[name] = { face = face, family = famId }
    return true
end

-- Windows of the 3D layout are SurfaceGuis: their children count pixels on the window, the mouse
-- counts pixels on the screen. These turn one into the other.
local surfacePanels = {}
local function panelOf(obj)
    local g = obj:FindFirstAncestorOfClass("SurfaceGui")
    return g and surfacePanels[g] or nil
end
local function mouseNow()
    return UIS:GetMouseLocation() - GuiService:GetGuiInset()
end
local function toPanel(panel, p)
    local cam = workspace.CurrentCamera
    local ray = cam:ScreenPointToRay(p.X, p.Y)
    local cf, size = panel.part.CFrame, panel.part.Size
    local o, d = cf:PointToObjectSpace(ray.Origin), cf:VectorToObjectSpace(ray.Direction)
    if math.abs(d.Z) > 1e-4 then
        local t = (-size.Z / 2 - o.Z) / d.Z
        if t > 0 then
            local hit = o + d * t
            panel.lastPoint = V2((0.5 - hit.X / size.X) * panel.canvas.X, (0.5 - hit.Y / size.Y) * panel.canvas.Y)
        end
    end
    return panel.lastPoint or V2(-1, -1)
end
local function fromPanel(panel, v)
    local size = panel.part.Size
    local at = workspace.CurrentCamera:WorldToScreenPoint(panel.part.CFrame * Vector3.new(
        (0.5 - v.X / panel.canvas.X) * size.X, (0.5 - v.Y / panel.canvas.Y) * size.Y, -size.Z / 2))
    return V2(at.X, at.Y)
end

local function inside(obj, p)
    if not obj.Visible then return false end
    local panel = panelOf(obj)
    if panel then p = toPanel(panel, p) end
    local a, s = obj.AbsolutePosition, obj.AbsoluteSize
    return p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
end

local function isPress(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

local function isMove(i)
    return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

local function pos(i)
    return V2(i.Position.X, i.Position.Y)
end

-- where a press or move is, in the pixels of the window that `obj` sits on
local function spotOn(obj, i, pressed)
    local panel = panelOf(obj)
    if panel then return toPanel(panel, pressed and mouseNow() or pos(i)) end
    return pos(i)
end

local function makeButton(parent, o, fx)
    local b = mk("TextButton", {
        BorderSizePixel = 0, AutoButtonColor = false, Font = FONT, TextSize = TS,
        Text = o.Name or "Button",
    }, parent)
    surface(b, "box")
    reg(b, function(x) x.TextColor3 = THEME.text end)
    local st = stroke(b, "stroke", 1)
    b.MouseEnter:Connect(function() st.Color = gold() end)
    b.MouseLeave:Connect(function() st.Color = THEME.stroke end)
    local function tweenBg(c, t)
        animate(b, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = c }):Play()
    end
    b.MouseButton1Down:Connect(function() tweenBg(THEME.accent:Lerp(THEME.box, 0.72), 0.08) end)
    b.MouseButton1Up:Connect(function() tweenBg(THEME.box, 0.3) end)
    b.MouseLeave:Connect(function() tweenBg(THEME.box, 0.3) end)
    b.MouseButton1Click:Connect(function() fire(o.Callback) end)
    if fx then fx(b) end
    return b
end

local function dot(parent, size, tr)
    local d = mk("Frame", {
        Size = OFF(size, size), AnchorPoint = V2(0.5, 0.5), BorderSizePixel = 0, BackgroundTransparency = tr or 0,
    }, parent)
    mk("UICorner", { CornerRadius = UDim.new(1, 0) }, d)
    return d
end

local EFFECTS = {}

EFFECTS.Net = function(layer, env)
    local N, R, MR = 26, 95, 130
    local nodes, lines = {}, {}
    local col = Color3.new(1, 1, 1)
    for i = 1, N do
        local a, sp = math.random() * math.pi * 2, 8 + math.random() * 14
        nodes[i] = {
            x = math.random() * WIN_W, y = math.random() * WIN_H,
            vx = math.cos(a) * sp, vy = math.sin(a) * sp, f = dot(layer, 3, 0.3),
        }
    end
    local function getLine(k)
        local l = lines[k]
        if not l then
            l = mk("Frame", { AnchorPoint = V2(0.5, 0.5), BorderSizePixel = 0, BackgroundColor3 = col }, layer)
            lines[k] = l
        end
        return l
    end
    return {
        tint = function(c)
            col = c
            for _, n in ipairs(nodes) do n.f.BackgroundColor3 = c end
            for _, l in ipairs(lines) do l.BackgroundColor3 = c end
        end,
        update = function(dt)
            local m = env.mouse()
            for _, n in ipairs(nodes) do
                n.x, n.y = n.x + n.vx * dt, n.y + n.vy * dt
                if n.x < 0 then n.x, n.vx = 0, math.abs(n.vx) elseif n.x > WIN_W then n.x, n.vx = WIN_W, -math.abs(n.vx) end
                if n.y < 0 then n.y, n.vy = 0, math.abs(n.vy) elseif n.y > WIN_H then n.y, n.vy = WIN_H, -math.abs(n.vy) end
                n.f.Position = OFF(n.x, n.y)
            end
            local k = 0
            local function link(x1, y1, x2, y2, d, maxd, strength)
                k = k + 1
                local l = getLine(k)
                l.Visible = true
                l.Position = OFF((x1 + x2) / 2, (y1 + y2) / 2)
                l.Size = OFF(d, 1)
                l.Rotation = math.deg(math.atan2(y2 - y1, x2 - x1))
                l.BackgroundTransparency = 1 - (1 - d / maxd) * strength
            end
            for i = 1, N do
                local a = nodes[i]
                for j = i + 1, N do
                    local b = nodes[j]
                    local dx, dy = b.x - a.x, b.y - a.y
                    if math.abs(dx) < R and math.abs(dy) < R then
                        local d = math.sqrt(dx * dx + dy * dy)
                        if d < R then link(a.x, a.y, b.x, b.y, d, R, 0.4) end
                    end
                end
                if m then
                    local dx, dy = m.X - a.x, m.Y - a.y
                    local d = math.sqrt(dx * dx + dy * dy)
                    if d < MR then link(a.x, a.y, m.X, m.Y, d, MR, 0.75) end
                end
            end
            for i = k + 1, #lines do lines[i].Visible = false end
        end,
    }
end

EFFECTS.Grid = function(layer, env)
    local G, lines = 26, {}
    for x = G, WIN_W - 1, G do
        lines[#lines + 1] = { f = mk("Frame", { Size = OFF(1, WIN_H), Position = OFF(x, 0), BorderSizePixel = 0 }, layer), v = true, c = x }
    end
    for y = G, WIN_H - 1, G do
        lines[#lines + 1] = { f = mk("Frame", { Size = OFF(WIN_W, 1), Position = OFF(0, y), BorderSizePixel = 0 }, layer), v = false, c = y }
    end
    local acc = 0
    return {
        tint = function(c) for _, l in ipairs(lines) do l.f.BackgroundColor3 = c end end,
        update = function(dt)
            acc = acc + dt
            local m = env.mouse()
            for _, l in ipairs(lines) do
                local tr = 0.93 - 0.025 * math.sin(acc * 1.5 + l.c * 0.05)
                if m then
                    local d = math.abs((l.v and m.X or m.Y) - l.c)
                    if d < 80 then tr = tr - 0.45 * (1 - d / 80) end
                end
                l.f.BackgroundTransparency = tr
            end
        end,
    }
end

EFFECTS.Embers = function(layer)
    local ps = {}
    local function reset(p, anywhere)
        p.x = math.random() * WIN_W
        p.y = anywhere and math.random() * WIN_H or WIN_H + 6
        p.vy, p.ph, p.sw = 14 + math.random() * 26, math.random() * 6.28, 6 + math.random() * 14
    end
    for i = 1, 26 do
        local p = { f = dot(layer, math.random(2, 3), 0.3) }
        reset(p, true)
        ps[i] = p
    end
    local acc = 0
    return {
        tint = function(c) for _, p in ipairs(ps) do p.f.BackgroundColor3 = c end end,
        update = function(dt)
            acc = acc + dt
            for _, p in ipairs(ps) do
                p.y = p.y - p.vy * dt
                if p.y < -6 then reset(p) end
                p.f.Position = OFF(p.x + math.sin(acc * 1.3 + p.ph) * p.sw, p.y)
                p.f.BackgroundTransparency = 0.15 + 0.85 * (1 - math.clamp(p.y / WIN_H, 0, 1))
            end
        end,
    }
end

EFFECTS.Stars = function(layer)
    local st = {}
    for i = 1, 50 do
        local f = dot(layer, math.random() < 0.2 and 3 or 2, 1)
        f.Position = OFF(math.random() * WIN_W, math.random() * WIN_H)
        st[i] = { f = f, ph = math.random() * 6.28, sp = 0.6 + math.random() * 1.6 }
    end
    local acc = 0
    return {
        tint = function(c) for _, x in ipairs(st) do x.f.BackgroundColor3 = c end end,
        update = function(dt)
            acc = acc + dt
            for _, x in ipairs(st) do
                x.f.BackgroundTransparency = 0.25 + 0.75 * (0.5 + 0.5 * math.sin(acc * x.sp * 2 + x.ph))
            end
        end,
    }
end

EFFECTS.Shine = function(layer)
    local band = mk("Frame", {
        Size = OFF(110, WIN_H * 2), AnchorPoint = V2(0.5, 0.5), Rotation = 20, BorderSizePixel = 0,
    }, layer)
    mk("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.86), NumberSequenceKeypoint.new(1, 1),
        }),
    }, band)
    local t0 = 0
    return {
        tint = function(c) band.BackgroundColor3 = c:Lerp(Color3.new(1, 1, 1), 0.5) end,
        update = function(dt)
            t0 = (t0 + dt) % 5
            local k = math.clamp(t0 / 1.8, 0, 1)
            band.Position = OFF(-160 + k * (WIN_W + 320), WIN_H / 2)
        end,
    }
end

EFFECTS.Rain = function(layer)
    local drops = {}
    local function reset(d, anywhere)
        d.x = math.random() * (WIN_W + 80)
        d.y = anywhere and math.random() * WIN_H or -20
        d.v = 300 + math.random() * 160
        d.f.Size = OFF(1, 10 + math.random(0, 8))
    end
    for i = 1, 40 do
        local d = { f = mk("Frame", { AnchorPoint = V2(0.5, 0.5), Rotation = 12, BorderSizePixel = 0, BackgroundTransparency = 0.55 }, layer) }
        reset(d, true)
        drops[i] = d
    end
    return {
        tint = function(c) for _, d in ipairs(drops) do d.f.BackgroundColor3 = c end end,
        update = function(dt)
            for _, d in ipairs(drops) do
                d.y = d.y + d.v * dt
                d.x = d.x - d.v * dt * 0.21
                if d.y > WIN_H + 20 then reset(d) end
                d.f.Position = OFF(d.x, d.y)
            end
        end,
    }
end

EFFECTS.Snow = function(layer)
    local fl = {}
    local function reset(p, anywhere)
        p.x = math.random() * WIN_W
        p.y = anywhere and math.random() * WIN_H or -6
        p.vy, p.ph, p.sw = 15 + math.random() * 25, math.random() * 6.28, 5 + math.random() * 12
    end
    for i = 1, 40 do
        local p = { f = dot(layer, math.random(2, 4), 0.2 + math.random() * 0.4) }
        reset(p, true)
        fl[i] = p
    end
    local acc = 0
    return {
        tint = function(c) for _, p in ipairs(fl) do p.f.BackgroundColor3 = c:Lerp(Color3.new(1, 1, 1), 0.6) end end,
        update = function(dt)
            acc = acc + dt
            for _, p in ipairs(fl) do
                p.y = p.y + p.vy * dt
                if p.y > WIN_H + 6 then reset(p) end
                p.f.Position = OFF(p.x + math.sin(acc + p.ph) * p.sw, p.y)
            end
        end,
    }
end

EFFECTS.Aurora = function(layer)
    local NK = NumberSequenceKeypoint.new
    local bands = {}
    for i = 1, 3 do
        local f = mk("Frame", {
            Size = OFF(WIN_W * 1.6, 110), AnchorPoint = V2(0.5, 0.5), BorderSizePixel = 0,
            Rotation = -8 + i * 5, BackgroundColor3 = Color3.new(1, 1, 1),
        }, layer)
        local g = mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NK(0, 1), NK(0.5, 0.8), NK(1, 1) }) }, f)
        bands[i] = { f = f, g = g, ph = i * 2.1, y = WIN_H * (0.2 + 0.25 * i), rot = -8 + i * 5 }
    end
    local acc = 0
    return {
        tint = function(c)
            local h, sat, val = c:ToHSV()
            sat, val = math.max(sat, 0.4), math.max(val, 0.7)
            for i, b in ipairs(bands) do
                local c1 = Color3.fromHSV((h + 0.06 * (i - 2)) % 1, sat, val)
                local c2 = Color3.fromHSV((h + 0.06 * (i - 2) + 0.1) % 1, sat, val)
                b.g.Color = ColorSequence.new(c1, c2)
            end
        end,
        update = function(dt)
            acc = acc + dt
            for _, b in ipairs(bands) do
                b.f.Position = OFF(WIN_W / 2 + math.sin(acc * 0.3 + b.ph) * 60, b.y + math.sin(acc * 0.5 + b.ph) * 18)
                b.f.Rotation = b.rot + math.sin(acc * 0.2 + b.ph) * 4
            end
        end,
    }
end

EFFECTS.Matrix = function(layer)
    local CH = "01ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local function rc() local i = math.random(1, #CH); return CH:sub(i, i) end
    local TRAIL, STEP = 8, 14
    local cols = {}
    for x = 8, WIN_W, 20 do
        local c = { x = x, y = math.random() * WIN_H, v = 40 + math.random() * 70, labels = {} }
        for k = 1, TRAIL do
            c.labels[k] = mk("TextLabel", {
                BackgroundTransparency = 1, Size = OFF(14, 14), AnchorPoint = V2(0.5, 0.5),
                Font = FONT, TextSize = 12, Text = rc(), TextTransparency = 1,
            }, layer)
        end
        cols[#cols + 1] = c
    end
    return {
        tint = function(col)
            for _, c in ipairs(cols) do
                for k, l in ipairs(c.labels) do l.TextColor3 = k == 1 and col:Lerp(Color3.new(1, 1, 1), 0.6) or col end
            end
        end,
        update = function(dt)
            for _, c in ipairs(cols) do
                c.y = c.y + c.v * dt
                if c.y - TRAIL * STEP > WIN_H then c.y, c.v = -10, 40 + math.random() * 70 end
                for k, l in ipairs(c.labels) do
                    l.Position = OFF(c.x, c.y - (k - 1) * STEP)
                    l.TextTransparency = 0.3 + 0.7 * ((k - 1) / TRAIL)
                    if math.random() < 0.02 then l.Text = rc() end
                end
            end
        end,
    }
end

local memFiles = {}

local Store = {}
Store.__index = Store

local function newStore(folder)
    local st = setmetatable({ root = folder }, Store)
    st.fs = hasFn(writefile) and hasFn(readfile)
    if st.fs and hasFn(isfolder) and hasFn(makefolder) then
        pcall(function()
            if not isfolder(folder) then makefolder(folder) end
            if not isfolder(folder .. "/configs") then makefolder(folder .. "/configs") end
        end)
    end
    return st
end

function Store:write(rel, data)
    local path = self.root .. "/" .. rel
    if self.fs and pcall(writefile, path, data) then return true end
    memFiles[path] = data
    return true
end

function Store:read(rel)
    local path = self.root .. "/" .. rel
    if self.fs then
        local exists = true
        if hasFn(isfile) then
            local ok, r = pcall(isfile, path)
            exists = ok and r
        end
        if exists then
            local ok, d = pcall(readfile, path)
            if ok and type(d) == "string" then return d end
        end
    end
    return memFiles[path]
end

function Store:delete(rel)
    local path = self.root .. "/" .. rel
    if self.fs and hasFn(delfile) then pcall(delfile, path) end
    memFiles[path] = nil
end

function Store:list(dir)
    local names, seen = {}, {}
    local prefix = self.root .. "/" .. dir .. "/"
    local function add(n)
        if n and n ~= "" and not seen[n] then seen[n] = true; names[#names + 1] = n end
    end
    if self.fs and hasFn(listfiles) then
        local ok, files = pcall(listfiles, self.root .. "/" .. dir)
        if ok and type(files) == "table" then
            for _, f in ipairs(files) do add(tostring(f):match("([^/\\]+)%.json$")) end
        end
    end
    for path in pairs(memFiles) do
        if path:sub(1, #prefix) == prefix then add(path:sub(#prefix + 1):match("^(.+)%.json$")) end
    end
    table.sort(names)
    return names
end

local function encode(t)
    local ok, r = pcall(function() return HttpService:JSONEncode(t) end)
    return ok and r or nil
end

local function decode(str)
    if type(str) ~= "string" then return nil end
    local ok, r = pcall(function() return HttpService:JSONDecode(str) end)
    return (ok and type(r) == "table") and r or nil
end

local function cleanName(n)
    n = (tostring(n or ""):gsub("[^%w%-_ ]", ""))
    return (n:match("^%s*(.-)%s*$"))
end

local function makeGui(name, order)
    local g = mk("ScreenGui", {
        Name = name, ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = order,
    })
    pcall(function() g.Parent = gethui() end)
    if not g.Parent then pcall(function() g.Parent = game:GetService("CoreGui") end) end
    if not g.Parent then g.Parent = LP:WaitForChild("PlayerGui") end
    return g
end

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64enc(data)
    return ((data:gsub(".", function(x)
        local r, byte = "", x:byte()
        for i = 8, 1, -1 do r = r .. (byte % 2 ^ i - byte % 2 ^ (i - 1) > 0 and "1" or "0") end
        return r
    end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(x)
        if #x < 6 then return "" end
        local c = 0
        for i = 1, 6 do c = c + (x:sub(i, i) == "1" and 2 ^ (6 - i) or 0) end
        return B64:sub(c + 1, c + 1)
    end) .. ({ "", "==", "=" })[#data % 3 + 1])
end
local function b64dec(data)
    data = data:gsub("[^" .. B64 .. "=]", "")
    return (data:gsub(".", function(x)
        if x == "=" then return "" end
        local r, f = "", (B64:find(x, 1, true) - 1)
        for i = 6, 1, -1 do r = r .. (f % 2 ^ i - f % 2 ^ (i - 1) > 0 and "1" or "0") end
        return r
    end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(x)
        if #x ~= 8 then return "" end
        local c = 0
        for i = 1, 8 do c = c + (x:sub(i, i) == "1" and 2 ^ (8 - i) or 0) end
        return string.char(c)
    end))
end

local UI = {
    Version = "2.19",
    FontNames = FONT_NAMES,
    Theme = THEME, Registry = registry, ApplyTheme = ApplyTheme,
    Presets = PRESETS, PresetOrder = PRESET_ORDER, Effects = EFFECTS,
    EffectNames = EFFECT_NAMES, BorderNames = BORDER_NAMES,
}

local ASSET_BASE = "https://raw.githubusercontent.com/doomanity/Imperium-Lib/main/assets/"
UI.Assets = {
    Logo = ASSET_BASE .. "logo.png",
    Brush = ASSET_BASE .. "brush.png",
    Skull = ASSET_BASE .. "skull.png",
    TimeskipSmear = ASSET_BASE .. "timeskip_smear.png",
}

CUSTOM_FONTS.HigherJump = ASSET_BASE .. "fonts/HigherJump.ttf"
UI.Fonts = CUSTOM_FONTS

function UI.GetFont(name, folder)
    if not fontFaces[name] and not loadFontFace(name, folder) then return nil end
    return fontFaces[name].face
end

local assetIds = {}
function UI.GetAsset(name, folder)
    name = tostring(name or "")
    if name:match("^rbxasset") then return name end
    local url, key = UI.Assets[name], name
    if not url and name:match("^https?://") then
        url = name
        key = (name:match("([^/\\]+)$") or "asset"):gsub("%.png$", ""):gsub("[^%w_%-]", "_")
    end
    if not url then return nil end
    folder = folder or "Imperium"
    local memo = folder .. "/" .. key
    if assetIds[memo] then return assetIds[memo] end
    local custom = (hasFnEarly(getcustomasset) and getcustomasset) or (hasFnEarly(getsynasset) and getsynasset)
    if not (custom and hasFnEarly(writefile)) then return nil end
    ensureFolder(folder)
    ensureFolder(folder .. "/assets")
    local path = folder .. "/assets/" .. key .. ".png"
    local have = false
    if hasFnEarly(isfile) then
        local ok, r = pcall(isfile, path)
        have = ok and r == true
    end
    if not have then
        local ok, data = pcall(function() return game:HttpGet(url) end)
        if not ok or type(data) ~= "string" or data:sub(2, 4) ~= "PNG" then return nil end
        if not pcall(writefile, path, data) then return nil end
    end
    local ok, id = pcall(custom, path)
    if ok and type(id) == "string" and id ~= "" then
        assetIds[memo] = id
        return id
    end
    return nil
end

-- Sounds: mp3 files under assets/sounds, downloaded once into <folder>/sounds and loaded with
-- getcustomasset. UI.GetSound(name) returns an asset id for Sound.SoundId, or nil when the
-- executor lacks HttpGet, writefile or getcustomasset. UI.PlaySound(name, parent, volume) plays one.
UI.Sounds = {
    Glassed = ASSET_BASE .. "sounds/glassed.mp3",
    GlassBreak = ASSET_BASE .. "sounds/glass_break.mp3",
    AmVoice = ASSET_BASE .. "sounds/am_voice.mp3",
    TimeskipErase = ASSET_BASE .. "sounds/timeskip_erase.mp3",
    TimeskipResume = ASSET_BASE .. "sounds/timeskip_resume.mp3",
    AmMusic = ASSET_BASE .. "sounds/am_music.mp3",
}

local soundIds = {}
function UI.GetSound(name, folder)
    name = tostring(name or "")
    if name:match("^rbxasset") then return name end
    local url, key = UI.Sounds[name], name
    if not url and name:match("^https?://") then
        url = name
        key = (name:match("([^/\\]+)$") or "sound"):gsub("%.mp3$", ""):gsub("%.ogg$", ""):gsub("[^%w_%-]", "_")
    end
    if not url then return nil end
    folder = folder or "Imperium"
    local memo = folder .. "/" .. key
    if soundIds[memo] then return soundIds[memo] end
    local custom = (hasFnEarly(getcustomasset) and getcustomasset) or (hasFnEarly(getsynasset) and getsynasset)
    if not (custom and hasFnEarly(writefile)) then return nil end
    ensureFolder(folder)
    ensureFolder(folder .. "/sounds")
    local ext = url:match("%.(%w+)$") or "mp3"
    local path = folder .. "/sounds/" .. key .. "." .. ext
    local have = false
    if hasFnEarly(isfile) then
        local ok, r = pcall(isfile, path)
        have = ok and r == true
    end
    if not have then
        local ok, data = pcall(function() return game:HttpGet(url) end)
        -- a missing file comes back as a short "404: Not Found" text, not audio
        if not ok or type(data) ~= "string" or #data < 512 or data:sub(1, 3) == "404" then return nil end
        if not pcall(writefile, path, data) then return nil end
    end
    local ok, id = pcall(custom, path)
    if ok and type(id) == "string" and id ~= "" then
        soundIds[memo] = id
        return id
    end
    return nil
end

-- Models: Lua mesh data files under assets/models (see assets/models/CREDITS.md). UI.LoadModelData(name)
-- downloads assets/models/<name>.lua and returns its table { verts, tris, colors, credit }, or nil.
local modelData = {}
function UI.LoadModelData(name)
    name = tostring(name or "")
    if modelData[name] then return modelData[name] end
    if not name:match("^[%w_%-]+$") or not hasFnEarly(loadstring) then return nil end
    local ok, source = pcall(function() return game:HttpGet(ASSET_BASE .. "models/" .. name .. ".lua") end)
    if not ok or type(source) ~= "string" or source:sub(1, 3) == "404" then return nil end
    local chunk = loadstring(source)
    if not chunk then return nil end
    local okRun, data = pcall(chunk)
    if okRun and type(data) == "table" and type(data.verts) == "table" and type(data.tris) == "table" then
        modelData[name] = data
        return data
    end
    return nil
end

function UI.PlaySound(name, parent, volume, folder)
    local id = UI.GetSound(name, folder)
    if not id then return nil end
    local sound = Instance.new("Sound")
    sound.SoundId = id
    sound.Volume = volume or 0.5
    sound.Parent = parent or workspace.CurrentCamera or workspace
    sound:Play()
    sound.Ended:Connect(function() sound:Destroy() end)
    task.delay(30, function() if sound.Parent then sound:Destroy() end end)
    return sound
end

function UI.Image(o)
    o = o or {}
    local img = mk("ImageLabel", {
        Name = tostring(o.Asset or "Image"), BackgroundTransparency = 1, BorderSizePixel = 0, Image = "",
        Size = o.Size or OFF(250, 83), Position = o.Position or UDim2.new(), AnchorPoint = o.AnchorPoint or V2(0, 0),
        ImageColor3 = o.Color or Color3.new(1, 1, 1), ImageTransparency = o.Transparency or 0,
        ScaleType = o.ScaleType or Enum.ScaleType.Fit, ZIndex = o.ZIndex or 1,
    })
    if o.Parent then img.Parent = o.Parent end
    task.spawn(function()
        local id = UI.GetAsset(o.Asset, o.Folder)
        if not id then
            warn("[ImperiumUI] could not load asset \"" .. tostring(o.Asset) .. "\" (needs HttpGet, writefile and getcustomasset)")
            return
        end
        img.Image = id
        if o.Loaded then fire(o.Loaded, img) end
    end)
    return img
end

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

local activeLoaders = 0
function UI.Loader(o)
    o = o or {}
    activeLoaders = activeLoaders + 1
    local g = makeGui("ImperiumLoader", 300)
    local dim = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1, BorderSizePixel = 0 }, g)
    local card = mk("Frame", {
        AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = OFF(300, 172),
        BorderSizePixel = 0, BackgroundColor3 = THEME.bg, BackgroundTransparency = 0.03,
    }, g)
    local cs = mk("UIScale", { Scale = 0.9 }, card)
    stroke(card, "gold", 1)
    local inner = mk("Frame", { Position = OFF(4, 4), Size = U2(1, -8, 1, -8), BackgroundTransparency = 1 }, card)
    stroke(inner, "gold", 1, 0.55)

    local holder = mk("Frame", {
        Size = OFF(EMBLEM_W, EMBLEM_H), Position = U2(0.5, 0, 0, 16), AnchorPoint = V2(0.5, 0), BackgroundTransparency = 1,
    }, card)
    mk("UIScale", { Scale = 1.3 }, holder)
    local px = buildEmblem(holder)
    local img = mk("ImageLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Fit,
        Image = o.Logo or "", Visible = o.Logo ~= nil, ImageColor3 = THEME.accent,
    }, holder)
    px.Visible = o.Logo == nil
    if not o.Logo then
        task.spawn(function()
            local id = loadLogoAsset(o.Folder or "Imperium", o.LogoUrl or LOGO_URL)
            if id and g.Parent then img.Image, img.Visible, px.Visible = id, true, false end
        end)
    end

    local t = text(card, o.Title or "Imperium", 17)
    t.Position, t.Size, t.TextXAlignment = OFF(0, 70), U2(1, 0, 0, 22), Enum.TextXAlignment.Center
    weight(t, Enum.FontWeight.Medium)
    local status = text(card, o.Text or "Loading", 12, "sub")
    status.Position, status.Size, status.TextXAlignment = OFF(0, 96), U2(1, 0, 0, 16), Enum.TextXAlignment.Center
    local track = mk("Frame", { Position = U2(0.5, 0, 0, 128), AnchorPoint = V2(0.5, 0), Size = OFF(240, 6), BorderSizePixel = 0 }, card)
    surface(track, "box")
    stroke(track, "stroke", 1)
    local fill = mk("Frame", { Size = U2(0, 0, 1, 0), BorderSizePixel = 0 }, track)
    accentFill(fill)
    local pct = text(card, "", 11, "sub")
    pct.Position, pct.Size, pct.TextXAlignment = OFF(0, 140), U2(1, 0, 0, 14), Enum.TextXAlignment.Center

    animate(dim, TweenInfo.new(0.25), { BackgroundTransparency = 0.45 }):Play()
    animate(cs, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()

    local progress, done, phase = nil, false, 0
    local spin = RunService.RenderStepped:Connect(function(dt)
        if progress ~= nil or done then return end
        phase = (phase + dt * 0.8) % 1.3
        local x = phase - 0.3
        fill.Position = U2(math.max(x, 0), 0, 0, 0)
        fill.Size = U2(math.clamp(math.min(x + 0.3, 1) - math.max(x, 0), 0, 1), 0, 1, 0)
    end)

    local loader = {}
    function loader:Set(textValue, p)
        if textValue then status.Text = textValue end
        if p then
            progress = math.clamp(p, 0, 1)
            fill.Position = U2(0, 0, 0, 0)
            animate(fill, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = U2(progress, 0, 1, 0) }):Play()
            pct.Text = math.floor(progress * 100 + 0.5) .. "%"
        end
    end
    function loader:Await(check, timeout, textValue)
        if textValue then status.Text = textValue end
        timeout = tonumber(timeout) or 30
        local start = os.clock()
        while not done do
            local ok, r = pcall(check)
            if ok and r then return true end
            if os.clock() - start > timeout then
                status.Text = "Timed out, continuing"
                return false
            end
            task.wait(0.1)
        end
        return false
    end
    function loader:Done(textValue)
        if done then return end
        done = true
        activeLoaders = math.max(0, activeLoaders - 1)
        pcall(function() spin:Disconnect() end)
        pcall(function()
            if textValue then status.Text = textValue end
            fill.Position, fill.Size = U2(0, 0, 0, 0), U2(1, 0, 1, 0)
            pct.Text = "100%"
        end)
        task.delay(0.25, function()
            pcall(function()
                animate(dim, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
                animate(cs, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.85 }):Play()
            end)
            task.delay(0.25, function() pcall(function() g:Destroy() end) end)
        end)
    end
    function loader:Fail(err)
        if done then return end
        local msg = tostring(err)
        warn("[ImperiumUI] loader: " .. msg)
        for _, f in ipairs(errorSinks) do pcall(f, msg) end
        pcall(function()
            status.TextColor3 = Color3.fromRGB(255, 95, 95)
            status.TextTruncate = Enum.TextTruncate.AtEnd
            status.Text = "Error: " .. msg
        end)
        task.delay(4, function() loader:Done() end)
    end
    function loader:Run(fn)
        local ok, err = pcall(fn, loader)
        if ok then loader:Done("Ready") else loader:Fail(err) end
        return ok, err
    end
    function loader:IsDone() return done end

    local skip = mk("TextButton", {
        AnchorPoint = V2(1, 1), Position = U2(1, -10, 1, -8), Size = OFF(40, 16), BackgroundTransparency = 1,
        Font = FONT, TextSize = 11, Text = "Skip", Visible = false, TextColor3 = THEME.subtext,
    }, card)
    skip.MouseButton1Click:Connect(function() loader:Done("Skipped") end)
    task.delay(tonumber(o.SkipAfter) or 6, function()
        if not done then skip.Visible = true end
    end)
    task.delay(tonumber(o.Timeout) or 60, function()
        if not done then loader:Done("Took too long, closing") end
    end)

    return loader
end

-- the 3D layout ("Character"): every section is its own small window floating around your character.
-- The windows are real SurfaceGuis in the world, placed in front of the camera each frame, and thin
-- lines tie each one to the body. ctx holds the few things it needs from newWindow.
local STAGE_WHO = { "Game camera", "Front view", "Hologram" }
local STAGE_PPU = 50      -- window pixels per stage unit
local STAGE_RES = 2       -- windows are drawn at 2x and shrunk, so text stays sharp
local STAGE_HALF = 5.5    -- stage units from the middle of the screen to its top
local STAGE_TITLE = 28

-- which body part a section hangs on when the script does not say (AddSection Part = "...")
local STAGE_PARTS = {
    { "Right Arm", { "melee", "parry", "backstab", "sword", "stab" } },
    { "Left Arm", { "weapon", "reload", "swap", "loadout", "gun", "ammo", "bullet", "supply" } },
    { "Right Leg", { "movement", "speed", "walk", "fly", "noclip", "fall" } },
    { "Left Leg", { "trap", "dynamite", "build", "repair", "rock" } },
    { "Head", { "aim", "trigger", "esp", "radar", "zoom", "scope", "camera", "crosshair", "emote" } },
}
-- the same parts as spots on a 5 unit tall body: x, y from its middle, and the R15 name
local STAGE_SPOTS = {
    Head = { 0, 1.5, "Head" },
    Torso = { 0, 0, "UpperTorso" },
    ["Right Arm"] = { 1.5, 0, "RightUpperArm" },
    ["Left Arm"] = { -1.5, 0, "LeftUpperArm" },
    ["Right Leg"] = { 0.5, -2, "RightUpperLeg" },
    ["Left Leg"] = { -0.5, -2, "LeftUpperLeg" },
}

local function stagePartFor(name)
    local low = string.lower(name)
    for _, e in ipairs(STAGE_PARTS) do
        for _, word in ipairs(e[2]) do
            if low:find(word, 1, true) then return e[1] end
        end
    end
    return "Torso"
end

local function makeStage(ctx)
    local window, gui, overlay, connect = ctx.window, ctx.gui, ctx.overlay, ctx.connect
    local Stage = { on = false, open = false, panels = {}, k = 0, query = "", vis = 0 }
    local host = gui.Parent
    if host and host:IsA("LayerCollector") then host = host.Parent end

    local cam, vw, vh, tanHalf, depth, fitK, px = nil, 1280, 720, 1, 7, 1, 60
    local layer, view, viewCam, model, pairsOf, dimFx, modal
    local softFx, lamp, lampPart, outline, grab

    -- Games may wipe everything inside the camera (respawn, cutscenes), and a destroyed object can never
    -- be put back. So whatever lives there is rebuilt when it is gone.
    local function mount(obj, build)
        if obj and obj.Parent == cam then return obj end
        if obj and pcall(function() obj.Parent = cam end) then return obj end
        obj = build()
        obj.Parent = cam
        return obj
    end
    local function unmount(obj)
        if obj then pcall(function() obj.Parent = nil end) end
    end
    local function buildPane()
        return mk("Part", {
            Name = "ImperiumPanel", Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false,
            Transparency = 1, Size = Vector3.new(1, 1, 0.05),
        })
    end
    local function buildDim() return mk("ColorCorrectionEffect", { Name = "ImperiumDim", Enabled = true }) end
    local function buildSoft()
        return mk("DepthOfFieldEffect", { Name = "ImperiumSoft", Enabled = false, InFocusRadius = 5, NearIntensity = 0, FarIntensity = 0 })
    end
    local function buildLamp()
        local part = buildPane()
        part.Name, part.Size = "ImperiumLamp", Vector3.new(0.2, 0.2, 0.2)
        lamp = mk("PointLight", { Range = 14, Brightness = 0, Shadows = false, Enabled = false }, part)
        return part
    end
    local function mountFx()
        dimFx, softFx, lampPart = mount(dimFx, buildDim), mount(softFx, buildSoft), mount(lampPart, buildLamp)
    end
    local function mountPane(p)
        local was = p.part
        p.part = mount(was, buildPane)
        if p.part ~= was and p.gui then p.gui.Adornee = p.part end
    end
    local clock, tick, seq, dirty, yaw = 0, 0, 0, true, 0
    local holoTan = math.tan(math.rad(15))
    local bodyAt, bodyUnit, realBody, bodySeen = V2(0, 0), 1, false, false
    local navScroll, navList, navPanel, navSearch
    local WHITE = Color3.new(1, 1, 1)

    -- screen pixels <-> stage units (0,0 = middle of the screen, y up)
    local function toUnits(p) return V2((p.X - vw / 2) / px, (vh / 2 - p.Y) / px) end
    local function toPixels(u) return V2(vw / 2 + u.X * px, vh / 2 - u.Y * px) end
    local function mouseUnits() return toUnits(UIS:GetMouseLocation()) end
    local function look(c, k) return THEME.accent:Lerp(c, k) end

    ------------------------------------------------------------------ your body
    local function dropModel()
        if model then model:Destroy() end
        model, pairsOf = nil, nil
    end
    local function loadModel()
        dropModel()
        local char = LP and LP.Character
        local rootPart = char and char:FindFirstChild("HumanoidRootPart")
        if not (view and rootPart) then return end
        local old = char.Archivable
        char.Archivable = true
        local ok, clone = pcall(function() return char:Clone() end)
        char.Archivable = old
        if not ok or not clone then return end
        -- both trees come out in the same order, so walking them side by side pairs each part with its copy
        local list = {}
        local function walk(a, b)
            local ka, kb = a:GetChildren(), b:GetChildren()
            local j = 1
            for _, x in ipairs(ka) do
                local y = kb[j]
                if y and y.Name == x.Name and y.ClassName == x.ClassName then
                    j = j + 1
                    if x:IsA("BasePart") then list[#list + 1] = { from = x, to = y } end
                    walk(x, y)
                end
            end
        end
        walk(char, clone)
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("ParticleEmitter") or d:IsA("LayerCollector")
                or d:IsA("JointInstance") or d:IsA("WeldConstraint") then
                d:Destroy()
            elseif d:IsA("BasePart") then
                d.Anchored, d.CanCollide = true, false
            end
        end
        local hum = clone:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                hum.PlatformStand = true
            end)
        end
        clone.Parent = view
        model, pairsOf = clone, list
    end

    ------------------------------------------------------------------ the view of your real body
    -- Only what you SEE moves. Before the game's own scripts run each frame the camera is put back
    -- where they left it, so walking, aiming and looking keep working from the real camera.
    local shot = { on = false, angle = 0, seen = {}, parts = {}, at = 0 }
    local BODY_SHARE = 0.44     -- how much of the screen height the body takes
    local BODY_FOV = 60

    local function bodyRoot()
        local char = LP and LP.Character
        local r = char and char:FindFirstChild("HumanoidRootPart")
        return r and r:IsA("BasePart") and r or nil, char
    end
    local function clearTo(from, dir, far, char)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { char, cam }
        local hit = workspace:Raycast(from, dir * (far + 0.6), params)
        return hit and math.max((hit.Position - from).Magnitude - 0.6, 0) or far
    end
    local function viewDir(a) return Vector3.new(math.sin(a), 0.1, math.cos(a)).Unit end
    local FULL = 5 / (BODY_SHARE * 2 * math.tan(math.rad(BODY_FOV / 2)))
    -- in front of you if there is room, otherwise the nearest side that has it
    local function pickAngle()
        local r, char = bodyRoot()
        if not r then return end
        local f = r.CFrame.LookVector
        local front, best, bestFar = math.atan2(f.X, f.Z), nil, -1
        for _, off in ipairs({ 0, 25, -25, 50, -50, 80, -80, 120, -120, 180 }) do
            local far = clearTo(r.Position, viewDir(front + math.rad(off)), FULL, char)
            if far > bestFar + 0.3 then best, bestFar = front + math.rad(off), far end
            if far >= FULL - 0.01 then break end
        end
        shot.angle, shot.far = best or front, math.max(bestFar, 3)
        yaw = 0
    end
    -- first: hand the game its own camera back
    local function giveCamera()
        if not shot.on or not cam then return end
        shot.on = false
        -- if the game itself moved the camera in between, its value stays
        if cam.CFrame == shot.myCf then cam.CFrame = shot.cf end
        if cam.FieldOfView == shot.myFov then cam.FieldOfView = shot.fov end
    end
    -- last: remember the game's camera, then look at the body
    local function takeCamera(dt)
        local r, char = bodyRoot()
        if THEME.stage ~= "Front view" or not r then return false end
        if not shot.on then shot.cf, shot.fov = cam.CFrame, cam.FieldOfView end
        shot.on = true
        local dir = viewDir(shot.angle + yaw)
        local far = math.max(clearTo(r.Position, dir, FULL, char), 3)
        shot.far = shot.far and shot.far + (far - shot.far) * math.min(1, dt * 8) or far
        local fov = math.clamp(math.deg(2 * math.atan(5 / (BODY_SHARE * 2 * shot.far))), 20, 85)
        local want = CFrame.lookAt(r.Position + dir * shot.far, r.Position)
        local k = Stage.vis > 0.985 and 1 or Stage.vis * Stage.vis * (3 - 2 * Stage.vis)
        if k < 1 and (shot.cf.Position - r.Position).Magnitude < 60 then
            -- swing around the body from where you were looking, instead of flying through it
            local a, b = shot.cf.LookVector, -dir
            local ya, yb = math.atan2(a.X, a.Z), math.atan2(b.X, b.Z)
            local pa, pb = math.asin(math.clamp(a.Y, -1, 1)), math.asin(b.Y)
            local yw = ya + ((yb - ya + math.pi) % (2 * math.pi) - math.pi) * k
            local pt = pa + (pb - pa) * k
            local d = Vector3.new(math.sin(yw) * math.cos(pt), math.sin(pt), math.cos(yw) * math.cos(pt))
            local at = shot.cf.Position:Lerp(r.Position, k) - d * (shot.far * k)
            want = CFrame.lookAt(at, at + d)
        end
        cam.CFrame = want
        cam.FieldOfView = shot.fov + (fov - shot.fov) * k
        shot.myCf, shot.myFov = cam.CFrame, cam.FieldOfView
        -- first person hides your own body, so show it while the menu is up
        if clock - shot.at > 0.5 then
            shot.at, shot.parts = clock, {}
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("BasePart") then shot.parts[#shot.parts + 1] = d end
            end
        end
        for _, d in ipairs(shot.parts) do
            local m = d.LocalTransparencyModifier
            if m > 0 then
                if shot.seen[d] == nil then shot.seen[d] = m end
                d.LocalTransparencyModifier = 0
            end
        end
        return true
    end
    local function dropCamera()
        giveCamera()
        for d, m in pairs(shot.seen) do
            pcall(function() d.LocalTransparencyModifier = m end)
        end
        shot.seen, shot.parts, shot.at = {}, {}, -1
    end

    -- where the body is drawn right now, in stage units
    local function placeBody()
        local char = LP and LP.Character
        local rootPart = char and char:FindFirstChild("HumanoidRootPart")
        realBody = rootPart ~= nil and THEME.stage ~= "Hologram"
        view.Visible = THEME.stage == "Hologram"
        if view.Visible and not model and clock - (Stage.tried or -9) > 1 then
            Stage.tried = clock
            loadModel()
        end
        if realBody or not rootPart then
            -- first person: your body is just under the screen, so the lines come up from there
            bodyAt, bodyUnit, bodySeen = V2(0, -STAGE_HALF), 0.6, false
            if realBody then
                local rel = cam.CFrame:PointToObjectSpace(rootPart.Position)
                if -rel.Z > 1.5 then
                    bodySeen = true
                    bodyUnit = depth / -rel.Z
                    bodyAt = V2(rel.X, rel.Y) * bodyUnit
                end
            end
            return
        end
        bodyAt, bodyUnit, bodySeen = V2(0, 0), fitK, true
        if not model then return end
        -- the copy stands upright in front of its own narrow camera and copies every joint of the real one
        local base = rootPart.CFrame:Inverse()
        for _, e in ipairs(pairsOf) do
            if e.from.Parent and e.to.Parent then e.to.CFrame = base * e.from.CFrame end
        end
        local dist = STAGE_HALF / fitK / holoTan
        local a = math.pi + yaw
        local dir = Vector3.new(math.sin(a), 0.05, math.cos(a))
        viewCam.CFrame = CFrame.lookAt(dir * dist, Vector3.new(0, 0, 0))
    end

    -- the spot on the body a window's line ends at. Arms and legs use the one on the window's own side,
    -- so a line never runs across the body
    local function bodyPoint(panel)
        local spot = STAGE_SPOTS[panel.bodyPart] or STAGE_SPOTS.Torso
        local side = panel.x < 0 and -1 or 1
        local limb = panel.bodyPart:match("^%a+ (%a+)$")
        if panel.bodyPart == "Head" and panel.y < -0.5 * fitK then
            -- a low window reaches the arm instead, the line to the head would cross it
            spot, limb = STAGE_SPOTS["Right Arm"], "Arm"
        end
        if not bodySeen then return V2(side * 0.9, 0.15 - STAGE_HALF) end
        local at
        if realBody then
            local char = LP.Character
            for _, name in ipairs(limb and { "Right " .. limb, "Left " .. limb } or { panel.bodyPart }) do
                local part = char and (char:FindFirstChild(name) or char:FindFirstChild(STAGE_SPOTS[name][3]))
                if part and part:IsA("BasePart") then
                    local rel = cam.CFrame:PointToObjectSpace(part.Position)
                    if rel.Z < -0.5 then
                        local here = V2(rel.X, rel.Y) * (depth / -rel.Z)
                        if not at or here.X * side > at.X * side then at = here end
                    end
                end
            end
        end
        if not at then
            at = bodyAt + V2(side * math.abs(spot[1]) * math.abs(math.cos(yaw)), spot[2]) * bodyUnit
        end
        at = at + V2(side * (panel.bodyPart == "Torso" and 1.15 or 0.7) * bodyUnit, 0)
        return V2(at.X, math.clamp(at.Y, 0.15 - STAGE_HALF, STAGE_HALF - 0.15))
    end

    ------------------------------------------------------------------ windows
    local function glyph(parent, list)
        for _, b in ipairs(list) do
            mk("Frame", {
                AnchorPoint = V2(0.5, 0.5), Position = OFF(b[1], b[2]), Size = OFF(b[3], b[4]), Rotation = b[5] or 0,
                BorderSizePixel = 0, BackgroundColor3 = WHITE,
            }, parent)
        end
    end

    local function newPanel(o)
        seq = seq + 1
        local p = {
            title = o.Title, w = o.W, h = STAGE_TITLE + 8, k = 0, born = o.Delay or 0, x = o.X or 0, y = 0, z = 0, want = 1,
            bodyPart = o.Part or "Torso", n = seq, sec = o.Sec, tab = o.Tab, nav = o.Nav,
        }
        mountPane(p)
        p.gui = mk("SurfaceGui", {
            Name = "ImperiumPanel", Adornee = p.part, Face = Enum.NormalId.Front, AlwaysOnTop = true, LightInfluence = 0,
            SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = V2(p.w * STAGE_RES, p.h * STAGE_RES),
            ClipsDescendants = true, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Active = true, MaxDistance = 1000,
        })
        p.gui.Parent = host
        surfacePanels[p.gui] = p
        p.canvas = V2(p.w * STAGE_RES, p.h * STAGE_RES)

        local holder = mk("Frame", { Size = OFF(p.w, p.h), BackgroundTransparency = 1 }, p.gui)
        mk("UIScale", { Scale = STAGE_RES }, holder)
        p.holder = holder
        for i = 1, 3 do
            local g = mk("Frame", { Position = OFF(4 - i, 4 - i), Size = U2(1, i * 2 - 8, 1, i * 2 - 8), BackgroundTransparency = 1 }, holder)
            local s = mk("UIStroke", { Thickness = 1, Transparency = 0.4 + i * 0.16, LineJoinMode = Enum.LineJoinMode.Miter }, g)
            reg(s, function(x) x.Color = THEME.accent end)
        end
        local body = mk("Frame", { Position = OFF(4, 4), Size = U2(1, -8, 1, -8), BorderSizePixel = 0, ClipsDescendants = true, Active = true }, holder)
        local bodyGrad = mk("UIGradient", { Rotation = 60 }, body)
        local edge = mk("UIStroke", { Thickness = 1.5, LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, body)
        local shine = {}
        for i, s in ipairs({ { 0.72, 60, 0.975 } }) do
            shine[i] = mk("Frame", {
                AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(s[1], 0.5), Size = OFF(s[2], 1200), Rotation = 34,
                BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = s[3],
            }, body)
        end
        local bar = mk("Frame", { Size = U2(1, 0, 0, STAGE_TITLE), BorderSizePixel = 0, Active = true, BackgroundColor3 = WHITE, ZIndex = 2 }, body)
        local barGrad = mk("UIGradient", {}, bar)
        local barLine = mk("Frame", { Position = U2(0, 0, 1, -1), Size = U2(1, 0, 0, 1), BorderSizePixel = 0, BackgroundTransparency = 0.35 }, bar)
        local mark = mk("Frame", { AnchorPoint = V2(0.5, 0.5), Position = OFF(16, 14), Size = OFF(12, 12), Rotation = 14, BorderSizePixel = 0, BackgroundColor3 = WHITE }, bar)
        local hole = mk("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = OFF(4, 4), BorderSizePixel = 0 }, mark)
        local title = mk("TextLabel", {
            Position = OFF(32, 0), Size = U2(1, -108, 1, 0), BackgroundTransparency = 1, Font = FONT, TextSize = #o.Title > 16 and 12 or 14, Text = o.Title,
            TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, bar)
        weight(title, Enum.FontWeight.Medium)
        reg(body, function(x)
            local a = THEME.accent
            x.BackgroundColor3 = WHITE
            x.BackgroundTransparency = THEME.mode == "solid" and 0 or 0.04
            bodyGrad.Color = ColorSequence.new(THEME.bg:Lerp(BLACK, 0.12), THEME.bg:Lerp(a, 0.08))
            edge.Color = a:Lerp(WHITE, 0.25)
            barGrad.Color = ColorSequence.new(a:Lerp(BLACK, 0.72), a:Lerp(BLACK, 0.42))
            barLine.BackgroundColor3 = a
            hole.BackgroundColor3 = a:Lerp(BLACK, 0.65)
        end)

        local function barButton(right, red, marks, tipText, cb)
            local b = mk("TextButton", {
                Position = U2(1, right, 0, 4), Size = OFF(20, 20), Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 3,
            }, bar)
            local s = mk("UIStroke", { Thickness = 1, LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
            local function paint(hover)
                local base = red and Color3.fromRGB(176, 42, 48) or look(BLACK, 0.55)
                b.BackgroundColor3 = hover and base:Lerp(WHITE, 0.25) or base
                s.Color = red and Color3.fromRGB(240, 120, 120) or look(WHITE, 0.2)
            end
            reg(b, function() paint(false) end)
            glyph(b, marks)
            b.MouseEnter:Connect(function() paint(true) end)
            b.MouseLeave:Connect(function() paint(false) end)
            b.MouseButton1Click:Connect(function() ctx.playSound("Click"); cb() end)
            ctx.tooltip(b, tipText)
        end
        barButton(-72, false, { { 10, 10, 9, 1 } }, "Shrink to the title bar", function() p.mini = not p.mini; p.big = false end)
        barButton(-48, false, { { 10, 6, 9, 1 }, { 10, 14, 9, 1 }, { 6, 10, 1, 9 }, { 14, 10, 1, 9 } }, "Make it bigger", function()
            p.big, p.mini = not p.big, false
        end)
        barButton(-24, true, { { 10, 10, 12, 1, 45 }, { 10, 10, 12, 1, -45 } }, o.Nav and "Close the menu" or "Close this window", function()
            if o.Nav then window:SetOpen(false) else Stage.close(p) end
        end)
        bar.InputBegan:Connect(function(i)
            if isPress(i) then
                local m = mouseUnits()
                Stage.drag = { p = p, dx = p.x - m.X, dy = p.y - m.Y }
                Stage.front(p)
                window:ClosePopup()
            end
        end)

        p.scroll = mk("ScrollingFrame", {
            Position = OFF(0, STAGE_TITLE), Size = U2(1, 0, 1, -STAGE_TITLE), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 5, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 2,
            ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never,
        }, body)
        reg(p.scroll, function(x) x.ScrollBarImageColor3 = THEME.accent end)
        mk("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8) }, p.scroll)
        p.scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function() window:ClosePopup() end)

        -- the line to the body: a flat piece, a slanted piece and a square at both ends
        local function piece(th, tr)
            local f = mk("Frame", { AnchorPoint = V2(0.5, 0.5), BorderSizePixel = 0, Size = OFF(0, th), BackgroundTransparency = tr }, layer)
            reg(f, function(x) x.BackgroundColor3 = THEME.accent:Lerp(WHITE, 0.2) end)
            return f
        end
        p.line = { piece(5, 0.86), piece(5, 0.86), piece(1.5, 0.05), piece(1.5, 0.05), piece(8, 0), piece(8, 0) }

        Stage.panels[#Stage.panels + 1] = p
        if o.Sec then
            o.Sec.frame.Parent = p.scroll
            o.Sec.head.Visible = false      -- the title bar already says it
            o.Sec.panel = p
        end
        return p
    end

    local function destroyPanel(p)
        local at = table.find(Stage.panels, p)
        if at then table.remove(Stage.panels, at) end
        if Stage.drag and Stage.drag.p == p then Stage.drag = nil end
        if p.sec then
            p.sec.frame.Parent = p.sec.home
            p.sec.head.Visible = true
            p.sec.panel = nil
        end
        surfacePanels[p.gui] = nil
        for _, f in ipairs(p.line) do f:Destroy() end
        p.gui:Destroy()
        p.part:Destroy()
        dirty = true
    end
    function Stage.close(p)
        if p.sec and p.sec.panel ~= p then return end
        window:ClosePopup()
        p.want = 0
        p.gone = true
        dirty = true
    end
    function Stage.front(p)
        for _, q in ipairs(Stage.panels) do q.z = math.max(0, q.z - 0.02) end
        p.z = 0.12
    end

    -- free space for section windows: one under the menu, two on the right. Moved windows don't count
    local function docked(col)
        local list = {}
        for _, p in ipairs(Stage.panels) do
            if not p.free and not p.gone and p.col == col then list[#list + 1] = p end
        end
        table.sort(list, function(a, b) return a.n < b.n end)
        return list
    end
    function Stage.openSection(tab, sec, delay)
        if sec.panel then
            if not sec.panel.gone then return Stage.front(sec.panel) end
            destroyPanel(sec.panel)
        end
        -- one section next to the menu (more if "Windows at once" allows it), the oldest makes room
        local max = math.clamp(tonumber(THEME.stageMax) or 1, 1, 3)
        local open = {}
        for _, c in ipairs({ 1, -1 }) do
            for _, q in ipairs(docked(c)) do if not q.nav then open[#open + 1] = q end end
        end
        table.sort(open, function(x, y) return x.n < y.n end)
        for i = 1, #open - max + 1 do Stage.close(open[i]) end
        local col = #docked(1) < (max == 3 and 2 or 1) and 1 or -1
        -- a section with a single settings list shows it right away
        if not sec.seen then
            sec.seen = true
            if #sec.groups == 1 then sec.groups[1](true) end
        end
        local p = newPanel({ Title = sec.title, W = 330, Sec = sec, Tab = tab, Part = sec.part or stagePartFor(sec.title), X = col, Delay = delay })
        p.col = col
        dirty = true
        return p
    end
    function Stage.selectTab(tab)
        Stage.tab = tab
        dirty = true
        for _, p in ipairs(Stage.panels) do
            if not p.nav and not p.free and p.tab ~= tab then Stage.close(p) end
        end
        Stage.auto = { tab = tab, left = math.clamp(tonumber(THEME.stageMax) or 1, 1, 3), n = 0, done = {} }
        Stage.fill()
    end
    -- the first section(s) of a tab open by themselves, also when the script adds them later
    function Stage.fill()
        local a = Stage.auto
        if not a then return end
        for _, sec in ipairs(a.tab.sections) do
            if a.left <= 0 then break end
            if not a.done[sec] and #sec.items > 0 then
                ctx.refresh(sec, "")
                a.done[sec] = true
                if sec.shown then
                    a.left, a.n = a.left - 1, a.n + 1
                    Stage.openSection(a.tab, sec, a.n * 0.07)
                end
            end
        end
        if a.left <= 0 then Stage.auto = nil end
    end

    ------------------------------------------------------------------ the menu window
    local function navRow(order, h, str, on, indent, cb)
        local b = mk("TextButton", {
            Size = U2(1, 0, 0, h), LayoutOrder = order, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            BackgroundColor3 = THEME.accent, BackgroundTransparency = on and 0.72 or 1,
        }, navList)
        local l = mk("TextLabel", {
            Position = OFF(indent, 0), Size = U2(1, -indent - 22, 1, 0), BackgroundTransparency = 1, Font = FONT, TextSize = indent > 30 and 13 or 15,
            Text = str, TextColor3 = THEME.text,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, b)
        if CUSTOM_FACE then l.FontFace = CUSTOM_FACE end
        b.MouseEnter:Connect(function() if not on then b.BackgroundTransparency = 0.88 end end)
        b.MouseLeave:Connect(function() if not on then b.BackgroundTransparency = 1 end end)
        b.MouseButton1Click:Connect(function() ctx.playSound("Click"); cb() end)
        return b
    end
    local function buildNav()
        for _, c in ipairs(navList:GetChildren()) do
            if c:IsA("GuiButton") then c:Destroy() end
        end
        local order = 0
        local function sectionRow(tab, sec, showTab)
            order = order + 1
            local on = sec.panel ~= nil and not sec.panel.gone
            local b = navRow(order, 25, showTab and (sec.title .. "  (" .. tab.Name .. ")") or sec.title, on, 34, function()
                Stage.auto = nil
                if sec.panel and not sec.panel.gone then Stage.close(sec.panel) else Stage.openSection(tab, sec) end
            end)
            if on then
                mk("Frame", { Position = OFF(20, 5), Size = U2(0, 3, 1, -10), BorderSizePixel = 0, BackgroundColor3 = look(WHITE, 0.25) }, b)
            end
            b.Name = "Section"
        end
        local all = {}
        for _, t in ipairs(window.tabs) do all[#all + 1] = t end
        if window.SettingsTab then all[#all + 1] = window.SettingsTab end
        if Stage.query ~= "" then
            for _, t in ipairs(all) do
                for _, sec in ipairs(t.sections) do
                    local hit = sec.name:find(Stage.query, 1, true) ~= nil
                    for _, it in ipairs(sec.items) do hit = hit or it.name:find(Stage.query, 1, true) ~= nil end
                    if hit then sectionRow(t, sec, true) end
                end
            end
            return
        end
        for _, t in ipairs(all) do
            order = order + 1
            local on = Stage.tab == t
            local b = navRow(order, 32, t.Internal and "UI settings" or t.Name, on, 14, function()
                if t.Internal then window:OpenSettings() else t.Select() end
            end)
            if on then
                mk("UIStroke", { Thickness = 1.5, Color = look(WHITE, 0.25), LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
            end
            local c = mk("Frame", { AnchorPoint = V2(0.5, 0.5), Position = U2(1, -16, 0.5, 0), Size = OFF(12, 12), Rotation = on and 90 or 0, BackgroundTransparency = 1 }, b)
            mk("Frame", { AnchorPoint = V2(0.5, 0.5), Position = OFF(6, 3.6), Size = OFF(8, 1.6), Rotation = 45, BorderSizePixel = 0, BackgroundColor3 = THEME.text }, c)
            mk("Frame", { AnchorPoint = V2(0.5, 0.5), Position = OFF(6, 8.4), Size = OFF(8, 1.6), Rotation = -45, BorderSizePixel = 0, BackgroundColor3 = THEME.text }, c)
            if on then
                for _, sec in ipairs(t.sections) do
                    if sec.shown then sectionRow(t, sec, false) end
                end
            end
        end
    end
    local function makeNav()
        navPanel = newPanel({ Title = ctx.title(), W = 250, Nav = true, Part = "Head", X = -1 })
        navPanel.col = -1
        navScroll = navPanel.scroll
        navList = mk("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, navScroll)
        mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 9) }, navList)
        mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, navList)
        navSearch = mk("TextBox", {
            Size = U2(1, 0, 0, 27), LayoutOrder = -1, BorderSizePixel = 0, Font = FONT, TextSize = 13, Text = Stage.query, PlaceholderText = "Search for a function...",
            ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
        }, navList)
        mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, navSearch)
        reg(navSearch, function(x)
            x.BackgroundColor3, x.BackgroundTransparency = THEME.box, 0.35
            x.TextColor3, x.PlaceholderColor3 = THEME.text, THEME.subtext
            dirty = true
        end)
        navSearch:GetPropertyChangedSignal("Text"):Connect(function()
            Stage.query = string.lower((navSearch.Text:gsub("^%s+", ""):gsub("%s+$", "")))
            dirty = true
        end)
    end

    ------------------------------------------------------------------ every frame
    local function line(f, a, b, th)
        local d = b - a
        f.Size = OFF(d.Magnitude, th)
        f.Position = OFF((a.X + b.X) / 2, (a.Y + b.Y) / 2)
        f.Rotation = math.deg(math.atan2(d.Y, d.X))
    end
    local function layoutColumns()
        for _, col in ipairs({ -1, 1 }) do
            local list = docked(col)
            local room = (STAGE_HALF * 2 - 1.8) / fitK * STAGE_PPU - 24 * math.max(0, #list - 1)
            local big
            for _, p in ipairs(list) do if p.big then big = p end end
            local small, need, count = 0, 0, 0
            for _, p in ipairs(list) do
                p.full = p.sec and (p.sec.frame.AbsoluteSize.Y / STAGE_RES + 16) or (p.nav and navList.AbsoluteSize.Y / STAGE_RES + 16) or 0
                p.full = p.full + STAGE_TITLE + 8
                if p.mini or (big and big ~= p) then p.goal = STAGE_TITLE + 8; small = small + p.goal
                else need = need + p.full; count = count + 1 end
            end
            local left = room - small
            for _, p in ipairs(list) do
                if not (p.mini or (big and big ~= p)) then
                    -- a short window gives its spare room to the long one
                    local fair = left / count
                    p.goal = math.min(p.full, math.max(fair, left - (need - p.full)), 500)
                end
            end
            local total = 24 * math.max(0, #list - 1)
            for _, p in ipairs(list) do total = total + p.goal end
            local y = total / STAGE_PPU * fitK / 2
            for _, p in ipairs(list) do
                local h = p.goal / STAGE_PPU * fitK
                p.tx, p.ty = col * (STAGE_HALF * vw / vh - (p.w / STAGE_PPU / 2 + 0.45) * fitK), y - h / 2
                y = y - h - 24 / STAGE_PPU * fitK
            end
        end
        for _, p in ipairs(Stage.panels) do
            if p.free then
                p.full = p.sec and (p.sec.frame.AbsoluteSize.Y / STAGE_RES + 16 + STAGE_TITLE + 8) or (p.nav and navList.AbsoluteSize.Y / STAGE_RES + 16 + STAGE_TITLE + 8) or p.h
                p.goal = p.mini and STAGE_TITLE + 8 or math.min(p.full, p.big and 500 or 330)
            end
        end
    end

    local function step(dt)
        cam = workspace.CurrentCamera
        if not cam then return end
        clock, tick = clock + dt, tick + dt
        local goal = Stage.open and 1 or 0
        Stage.vis = Stage.vis + (goal - Stage.vis) * (THEME.performance and 1 or math.min(1, dt * (goal == 1 and 7 or 12)))
        if goal == 0 and Stage.vis < 0.02 then return Stage.sleep() end
        local live = takeCamera(dt)

        local vp = cam.ViewportSize
        vw, vh = math.max(vp.X, 1), math.max(vp.Y, 1)
        tanHalf = math.tan(math.rad(cam.FieldOfView) / 2)
        depth = STAGE_HALF / tanHalf
        px = vh / 2 / STAGE_HALF
        fitK = math.min(1, STAGE_HALF * vw / vh / 9.3)

        placeBody()
        view.ImageTransparency = 1 - Stage.vis
        -- your body stays sharp and lit, what is behind it goes dark and soft
        local dimBy = tonumber(THEME.dim) or 0.45
        mountFx()
        dimFx.Brightness = -dimBy * (realBody and 0.22 or 0.5) * Stage.vis
        dimFx.Saturation = -0.3 * Stage.vis
        softFx.Enabled = live and not THEME.performance
        lamp.Enabled = live
        outline.Enabled = realBody and bodySeen
        if outline.Enabled then
            outline.Adornee, outline.OutlineColor = LP.Character, THEME.accent
            outline.OutlineTransparency = 1 - 0.65 * Stage.vis
        end
        if live then
            local r = bodyRoot()
            softFx.FocusDistance, softFx.FarIntensity = shot.far, math.min(1, dimBy * 1.8) * Stage.vis
            lampPart.CFrame = CFrame.new(cam.CFrame.Position:Lerp(r.Position, 0.45) + Vector3.new(0, 2.5, 0))
            lamp.Brightness = 1.4 * Stage.vis
        end

        if tick >= 0.1 then
            tick = 0
            for _, p in ipairs(Stage.panels) do
                if p.sec then ctx.refresh(p.sec, "") end
            end
            local sum = 0
            for i, t in ipairs(window.tabs) do sum = sum + #t.sections * i + 100 end
            if sum ~= Stage.sum then Stage.sum, dirty = sum, true end
            Stage.fill()
        end
        if dirty then dirty = false; buildNav() end
        layoutColumns()

        if Stage.drag then
            local d, m = Stage.drag, mouseUnits()
            local x, y = d.p.x, d.p.y
            if d.p.free or math.abs(m.X + d.dx - x) + math.abs(m.Y + d.dy - y) > 0.15 then
                local hx = STAGE_HALF * vw / vh
                d.p.free, d.p.tx, d.p.ty = true, math.clamp(m.X + d.dx, -hx, hx), math.clamp(m.Y + d.dy, -STAGE_HALF, STAGE_HALF)
                d.p.x, d.p.y = d.p.tx, d.p.ty
            end
        end
        if Stage.spin then yaw = Stage.spin.yaw + (UIS:GetMouseLocation().X - Stage.spin.x) * -0.01 end

        local base = cam.CFrame
        local snap = THEME.performance and 1 or math.min(1, dt * 12)
        for i = #Stage.panels, 1, -1 do
            local p = Stage.panels[i]
            p.born = p.born - dt
            local want = (Stage.open and p.born <= 0) and p.want or 0
            p.k = p.k + (want - p.k) * (THEME.performance and 1 or math.min(1, dt * (want == 1 and 9 or 14)))
            if p.gone and p.k < 0.03 then
                destroyPanel(p)
            else
                if not p.placed then p.placed, p.x, p.y, p.h = true, p.tx or 0, p.ty or 0, p.goal or p.h end
                p.x, p.y = p.x + ((p.tx or p.x) - p.x) * snap, p.y + ((p.ty or p.y) - p.y) * snap
                p.h = p.h + ((p.goal or p.h) - p.h) * snap
                if math.abs((p.goal or p.h) - p.h) < 0.5 then p.h = p.goal or p.h end
                local ch = math.floor(p.h * STAGE_RES + 0.5)
                if ch ~= p.canvas.Y then
                    p.canvas = V2(p.w * STAGE_RES, ch)
                    p.gui.CanvasSize = p.canvas
                    p.holder.Size = OFF(p.w, ch / STAGE_RES)
                end
                local hidden = p.sec ~= nil and p.sec.shown == false
                local show = p.k > 0.02 and not hidden
                p.gui.Enabled = show

                -- it grows out of the body and flies to its place
                local from = bodyPoint(p)
                local k = p.k
                local size = 0.05 + 0.95 * k
                local at = from:Lerp(V2(p.x, p.y), k)
                local wide, tall = p.w / STAGE_PPU * fitK * size, p.h / STAGE_PPU * fitK * size
                mountPane(p)
                p.part.Size = Vector3.new(wide, tall, 0.05)
                local side = math.clamp(p.x / (6 * fitK), -1, 1)
                local turn = -side * math.asin(math.min(0.5, 0.055 * depth / 7.85))
                p.part.CFrame = base * CFrame.new(at.X, at.Y, -depth + p.z) * CFrame.Angles(0, math.pi + turn, 0)

                local L = p.line
                local tie = show
                for _, f in ipairs(L) do f.Visible = tie end
                if tie then
                    local s = at.X < from.X and 1 or -1
                    local yv = tall / 2 - math.min(tall / 2, 1.1 * fitK * size)
                    -- the real edge of the tilted window, so the line really touches it
                    local w3 = p.part.CFrame * Vector3.new(-s * wide / 2, yv, 0)
                    local rel = base:PointToObjectSpace(w3)
                    local edgeAt = V2(rel.X, rel.Y) * (depth / math.max(-rel.Z, 0.05))
                    local a, c = toPixels(edgeAt), toPixels(from)
                    local gap = math.abs(c.X - a.X)
                    local mid = V2(a.X + s * math.min(gap * 0.45, 60), a.Y)
                    -- the body is behind this window: no line across it
                    if (from.X - edgeAt.X) * s < 0.15 then
                        for _, f in ipairs(L) do f.Visible = false end
                    end
                    line(L[1], a, mid, 5); line(L[2], mid, c, 5)
                    line(L[3], a, mid, 1.5); line(L[4], mid, c, 1.5)
                    L[5].Position, L[6].Position = OFF(a.X, a.Y), OFF(c.X, c.Y)
                    L[5].Size, L[6].Size = OFF(8, 8), OFF(8, 8)
                end
            end
        end
        -- a flat button would cover the 3D windows, so it steps aside while the mouse is on one
        local m, over = mouseUnits(), false
        for _, p in ipairs(Stage.panels) do
            local hw, hh = p.w / STAGE_PPU * fitK / 2 + 0.12, p.h / STAGE_PPU * fitK / 2 + 0.12
            if math.abs(m.X - p.x) < hw and math.abs(m.Y - p.y) < hh then over = true end
        end
        grab.Visible = Stage.open and (Stage.spin ~= nil or not over)
        ctx.followPopup()
    end

    ------------------------------------------------------------------ on and off
    local bound = "ImperiumStage" .. tostring(math.random(1, 1e6))
    local awake = false
    function Stage.sleep()
        if awake then
            awake = false
            pcall(function() RunService:UnbindFromRenderStep(bound) end)
            pcall(function() RunService:UnbindFromRenderStep(bound .. "First") end)
        end
        for i = #Stage.panels, 1, -1 do
            if Stage.panels[i].gone then destroyPanel(Stage.panels[i]) end
        end
        for _, p in ipairs(Stage.panels) do
            p.gui.Enabled = false
            unmount(p.part)
            p.k = 0
            for _, f in ipairs(p.line) do f.Visible = false end
        end
        if layer then layer.Visible = false end
        unmount(dimFx); unmount(softFx); unmount(lampPart); unmount(outline)
        dropCamera()
        dropModel()
    end
    local function wake()
        cam = workspace.CurrentCamera
        layer.Visible = true
        mountFx()
        outline.Parent = host
        if THEME.stage == "Hologram" then loadModel() end
        if not awake then pickAngle() end
        local n = 0
        for _, p in ipairs(Stage.panels) do p.born = n * 0.06; n = n + 1 end
        if not awake then
            awake = true
            RunService:BindToRenderStep(bound .. "First", Enum.RenderPriority.First.Value, function() pcall(giveCamera) end)
            -- after everything else that touches the camera, so the menu's view is the one you see
            RunService:BindToRenderStep(bound, Enum.RenderPriority.Last.Value + 10, function(dt)
                local ok, err = pcall(step, dt)
                if not ok and Stage.err ~= err then
                    Stage.err = err
                    warn("[ImperiumUI] 3D layout error: " .. tostring(err))
                end
            end)
        end
    end
    function Stage.show(want)
        if Stage.open == want and awake == want then return end
        Stage.open = want
        modal.Visible = want
        overlay.Visible = want or overlay.Visible
        ctx.floats(not want)
        if want then wake() else Stage.drag, Stage.spin = nil, nil; window:ClosePopup() end
    end

    function Stage.enable(want)
        if want == Stage.on then return end
        Stage.on = want
        window:ClosePopup()
        if want then
            cam = workspace.CurrentCamera
            layer = mk("Frame", { Name = "Stage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0, Visible = false }, gui)
            view = mk("ViewportFrame", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ImageTransparency = 1, ZIndex = 1,
                Ambient = Color3.fromRGB(150, 155, 165), LightColor = Color3.fromRGB(255, 255, 255), LightDirection = Vector3.new(-0.6, -1, 0.5),
            }, layer)
            viewCam = Instance.new("Camera")
            viewCam.FieldOfView = 30
            viewCam.Parent = view
            view.CurrentCamera = viewCam
            -- catches clicks beside the windows, so they turn the view instead of firing your gun
            grab = mk("TextButton", {
                Name = "Grab", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false,
                Text = "", AutoButtonColor = false,
            }, layer)
            grab.InputBegan:Connect(function(i)
                if isPress(i) and THEME.stage ~= "Game camera" then Stage.spin = { x = UIS:GetMouseLocation().X, yaw = yaw } end
            end)
            modal = mk("TextButton", { Size = OFF(0, 0), BackgroundTransparency = 1, Text = "", Modal = true, Visible = false }, gui)
            outline = mk("Highlight", { FillTransparency = 1, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false })
            makeNav()
            local t = window.current or window.tabs[1]
            if t then Stage.selectTab(t) end
        else
            Stage.open = false
            ctx.floats(true)
            Stage.sleep()
            for i = #Stage.panels, 1, -1 do destroyPanel(Stage.panels[i]) end
            layer:Destroy(); modal:Destroy(); outline:Destroy()
            for _, o in ipairs({ dimFx or false, softFx or false, lampPart or false }) do
                if o then o:Destroy() end
            end
            layer, view, viewCam, modal, dimFx, navPanel = nil, nil, nil, nil, nil, nil
            softFx, lamp, lampPart, outline, grab = nil, nil, nil, nil, nil
        end
    end
    function Stage.dirty() dirty = true end
    function Stage.destroy() if Stage.on then Stage.enable(false) end end

    connect(UIS.InputEnded, function(i)
        if isPress(i) then Stage.drag, Stage.spin = nil, nil end
    end)
    if LP then
        connect(LP.CharacterAdded, function()
            task.wait(1)
            if Stage.on and awake then
                if THEME.stage == "Hologram" then loadModel() end
                pickAngle()
            end
        end)
    end
    return Stage
end

function UI.newWindow(opts)
    opts = opts or {}
    if opts.Mode and MODES[opts.Mode] then THEME.mode = opts.Mode end
    if opts.Neon == false then THEME.border = "Off" end
    if opts.BorderEffect then THEME.border = opts.BorderEffect end
    if opts.NeonSpeed then THEME.speed = opts.NeonSpeed end
    if opts.NeonColor then THEME.neon = opts.NeonColor end
    if opts.Effect then THEME.effect = opts.Effect end
    if opts.MouseGlow ~= nil then THEME.mouseGlow = opts.MouseGlow end
    if opts.Watermark ~= nil then THEME.watermark = opts.Watermark end
    if opts.KeybindList ~= nil then THEME.keybindList = opts.KeybindList end
    if tonumber(opts.Opacity) then THEME.opacity = math.clamp(opts.Opacity, 0.2, 1) end
    if opts.Layout == "Split" or opts.Layout == "Top" or opts.Layout == "Character" then THEME.layout = opts.Layout end
    if table.find(STAGE_WHO, opts.Body) then THEME.stage = opts.Body end
    if opts.ThreeD ~= nil then THEME.threeD = opts.ThreeD and true or false end
    if tonumber(opts.Dim) then THEME.dim = math.clamp(opts.Dim, 0, 0.9) end
    WIN_W = THEME.layout == "Split" and BASE_W + SIDE_W or BASE_W
    if opts.Folder then fontFolder = opts.Folder end
    local window = { tabs = {}, current = nil, conns = {}, _listening = 0 }

    local function connect(sig, fn)
        local c = sig:Connect(fn)
        window.conns[#window.conns + 1] = c
        return c
    end

    local function dragger(hit, onMove, onStart, onEnd)
        local active = false
        hit.InputBegan:Connect(function(i)
            if isPress(i) then
                active = true
                local at = spotOn(hit, i, true)
                if onStart then onStart(at) end
                onMove(at)
            end
        end)
        connect(UIS.InputChanged, function(i)
            if active and isMove(i) then onMove(spotOn(hit, i)) end
        end)
        connect(UIS.InputEnded, function(i)
            if active and isPress(i) then
                active = false
                if onEnd then onEnd() end
            end
        end)
    end

    local gui = makeGui("ImperiumUI", 100)
    local lastFont, lastFace = FONT, CUSTOM_FACE
    reg(gui, function(g)
        if lastFont == FONT and lastFace == CUSTOM_FACE then return end
        lastFont, lastFace = FONT, CUSTOM_FACE
        for _, d in ipairs(g:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                if CUSTOM_FACE then d.FontFace = CUSTOM_FACE else d.Font = FONT end
            end
        end
        for _, wl in ipairs(weighted) do
            pcall(function()
                if CUSTOM_FACE then
                    wl.lbl.FontFace = Font.new(CUSTOM_FAMILY, wl.w)
                    return
                end
                local f = Font.fromEnum(FONT)
                f.Weight = wl.w
                wl.lbl.FontFace = f
            end)
        end
    end)

    local root = mk("Frame", {
        Name = "Root", Size = OFF(WIN_W, WIN_H), Visible = true,
        Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = V2(0.5, 0.5), BorderSizePixel = 0,
    }, gui)
    surface(root, "bg")
    stroke(root, "gold", 1)
    local rootScale = mk("UIScale", {}, root)

    local innerBorder = mk("Frame", { Position = OFF(4, 4), Size = U2(1, -8, 1, -8), BackgroundTransparency = 1 }, root)
    stroke(innerBorder, "gold", 1, 0.55)

    local overlay = mk("Frame", { Name = "Overlay", Visible = true, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 10 }, gui)

    local scale = 1
    local popupScales = {}
    local stage = nil
    local function scaleOf(obj) return panelOf(obj) and STAGE_RES or math.max(scale, 0.01) end
    local function showing() return root.Visible or (stage ~= nil and stage.on and stage.open) end
    local function fit()
        local vp = gui.AbsoluteSize
        if vp.X <= 0 or vp.Y <= 0 then return end
        scale = math.min(1, (vp.X - 16) / WIN_W, (vp.Y - 16) / WIN_H)
        rootScale.Scale = scale
        for _, s in ipairs(popupScales) do s.Scale = scale end
    end
    connect(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
    fit()

    local open, animToken, sliding, homePos = true, 0, false, nil
    local NK = NumberSequenceKeypoint.new
    local DEPTH = 7

    local dim = mk("Frame", {
        Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 0, Visible = false,
    }, gui)

    local depth = mk("Frame", { Name = "Depth", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0, Visible = false }, root)
    local shadowBottom = mk("Frame", {
        Position = U2(0, DEPTH + 6, 1, DEPTH), Size = U2(1, -6, 0, 18), BackgroundColor3 = BLACK, BorderSizePixel = 0,
    }, depth)
    mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NK(0, 0.5), NK(1, 1) }) }, shadowBottom)
    local shadowRight = mk("Frame", {
        Position = U2(1, DEPTH, 0, DEPTH + 6), Size = U2(0, 18, 1, -6), BackgroundColor3 = BLACK, BorderSizePixel = 0,
    }, depth)
    mk("UIGradient", { Rotation = 0, Transparency = NumberSequence.new({ NK(0, 0.5), NK(1, 1) }) }, shadowRight)
    local slabRight = mk("Frame", { Position = U2(1, 0, 0, DEPTH), Size = U2(0, DEPTH, 1, 0), BorderSizePixel = 0 }, depth)
    local slabBottom = mk("Frame", { Position = U2(0, DEPTH, 1, 0), Size = U2(1, 0, 0, DEPTH), BorderSizePixel = 0 }, depth)
    local slabEdgeRight = mk("Frame", { Position = U2(1, -1, 0, 0), Size = U2(0, 1, 1, 0), BorderSizePixel = 0, BackgroundTransparency = 0.45 }, slabRight)
    local slabEdgeBottom = mk("Frame", { Position = U2(0, 0, 1, -1), Size = U2(1, 0, 0, 1), BorderSizePixel = 0, BackgroundTransparency = 0.45 }, slabBottom)
    reg(depth, function()
        slabRight.BackgroundColor3 = gold():Lerp(BLACK, 0.62)
        slabBottom.BackgroundColor3 = gold():Lerp(BLACK, 0.8)
        slabEdgeRight.BackgroundColor3 = gold()
        slabEdgeBottom.BackgroundColor3 = gold()
    end)
    mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NK(0, 0), NK(1, 0.35) }) }, slabRight)
    local sheen = mk("Frame", { Size = U2(1, 0, 0, 140), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, depth)
    mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NK(0, 0.9), NK(1, 1) }) }, sheen)
    mk("Frame", {
        Position = OFF(1, 1), Size = U2(1, -2, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.82, BorderSizePixel = 0,
    }, depth)
    mk("Frame", {
        Position = OFF(1, 1), Size = U2(0, 1, 1, -2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, BorderSizePixel = 0,
    }, depth)

    local function dimGoal()
        if THEME.threeD and open and THEME.layout ~= "Character" then return 1 - math.clamp(tonumber(THEME.dim) or 0.45, 0, 0.9) end
        return 1
    end
    local function apply3D()
        depth.Visible = THEME.threeD and true or false
        local g = dimGoal()
        dim.BackgroundTransparency = g
        dim.Visible = g < 1
        if sliding and not THEME.threeD then
            sliding = false
            if homePos then root.Position = homePos end
            rootScale.Scale = scale
        end
    end
    reg(depth, apply3D)

    local mouseLocal = nil
    connect(UIS.InputChanged, function(i)
        if isMove(i) then
            local ap = root.AbsolutePosition
            local sc = math.max(scale, 0.01)
            local x, y = (i.Position.X - ap.X) / sc, (i.Position.Y - ap.Y) / sc
            if x >= 0 and y >= 0 and x <= WIN_W and y <= WIN_H then mouseLocal = V2(x, y) else mouseLocal = nil end
        end
    end)
    local env = { mouse = function() return mouseLocal end }

    local soundIds = {}
    for k, v in pairs(SOUNDS) do soundIds[k] = v end
    for k, v in pairs(opts.Sounds or {}) do soundIds[k] = v end
    local soundObjs = {}
    local function playSound(kind)
        if not THEME.sounds or not soundIds[kind] then return end
        local snd = soundObjs[kind]
        if not snd then
            snd = mk("Sound", { SoundId = soundIds[kind], PlaybackSpeed = kind == "Toggle" and 1.25 or 1 }, gui)
            soundObjs[kind] = snd
        end
        snd.Volume = math.clamp(tonumber(THEME.volume) or 0.5, 0, 1)
        pcall(function() snd.TimePosition = 0; snd:Play() end)
    end
    window.PlaySound = function(_, kind) playSound(kind) end

    local function ripple(obj, p)
        if THEME.performance or not THEME.ripple then return end
        local ap, sc = obj.AbsolutePosition, scaleOf(obj)
        local size = math.max(obj.AbsoluteSize.X, obj.AbsoluteSize.Y) / sc * 2.2
        local c = mk("Frame", {
            AnchorPoint = V2(0.5, 0.5), Position = OFF((p.X - ap.X) / sc, (p.Y - ap.Y) / sc), Size = OFF(0, 0),
            BackgroundColor3 = THEME.accent, BackgroundTransparency = 0.65, BorderSizePixel = 0,
        }, obj)
        mk("UICorner", { CornerRadius = UDim.new(1, 0) }, c)
        local tw = animate(c, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = OFF(size, size), BackgroundTransparency = 1 })
        tw.Completed:Connect(function() c:Destroy() end)
        tw:Play()
    end
    local function pressFx(obj, kind)
        obj.ClipsDescendants = true
        obj.InputBegan:Connect(function(i)
            if isPress(i) then
                ripple(obj, spotOn(obj, i, true))
                playSound(kind or "Click")
            end
        end)
    end

    local fx = mk("Frame", {
        Name = "FX", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 0,
    }, root)
    local fxLayer, fxObj, fxName = nil, nil, nil
    local function applyEffect()
        fx.Visible = not THEME.performance
        if fxName ~= THEME.effect then
            if fxLayer then fxLayer:Destroy() end
            fxLayer, fxObj = nil, nil
            fxName = THEME.effect
            local maker = EFFECTS[fxName]
            if maker then
                fxLayer = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1 }, fx)
                local ok, obj = pcall(maker, fxLayer, env)
                if ok then fxObj = obj else warn("[ImperiumUI] effect error: " .. tostring(obj)) end
            end
        end
        if fxObj and fxObj.tint then pcall(fxObj.tint, neonColor()) end
    end
    reg(fx, applyEffect)

    local spot = mk("Frame", { BackgroundTransparency = 1, ZIndex = 3, Visible = false }, fx)
    local spotRings = {}
    for i, r in ipairs({ 200, 160, 120, 85, 55, 30 }) do
        local c = mk("Frame", { Size = OFF(r, r), AnchorPoint = V2(0.5, 0.5), BorderSizePixel = 0, BackgroundTransparency = 1 }, spot)
        mk("UICorner", { CornerRadius = UDim.new(1, 0) }, c)
        spotRings[i] = c
    end
    reg(spot, function() for _, c in ipairs(spotRings) do c.BackgroundColor3 = neonColor() end end)
    local spotX, spotY, spotAlpha = WIN_W / 2, WIN_H / 2, 0

    local glowFrames, glowStrokes, glowBase = {}, {}, {}
    for i = 1, 4 do
        local g = mk("Frame", { Position = OFF(-i, -i), Size = U2(1, i * 2, 1, i * 2), BackgroundTransparency = 1 }, root)
        local base = 0.45 + i * 0.12
        local gs = mk("UIStroke", {
            Thickness = 1, Transparency = base,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter,
        }, g)
        reg(gs, function(o) o.Color = neonColor() end)
        glowFrames[i], glowStrokes[i], glowBase[i] = g, gs, base
    end
    local runner = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, root)
    local runStroke = mk("UIStroke", {
        Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter,
    }, runner)
    reg(runStroke, function(o) o.Color = neonColor():Lerp(Color3.new(1, 1, 1), 0.35) end)
    local runGrad = mk("UIGradient", {}, runStroke)
    local KP = NumberSequenceKeypoint.new
    local BORDER_KP = {
        Runner = NumberSequence.new({ KP(0, 1), KP(0.72, 1), KP(0.93, 0.15), KP(1, 0) }),
        Twin = NumberSequence.new({ KP(0, 0), KP(0.07, 0.15), KP(0.28, 1), KP(0.72, 1), KP(0.93, 0.15), KP(1, 0) }),
    }
    local function applyBorder()
        local st = THEME.border
        local glowOn = st ~= "Off"
        for i, g in ipairs(glowFrames) do
            g.Visible = glowOn
            glowStrokes[i].Transparency = glowBase[i]
        end
        runner.Visible = BORDER_KP[st] ~= nil
        if BORDER_KP[st] then runGrad.Transparency = BORDER_KP[st] end
    end
    reg(runner, applyBorder)

    local clock, angle = 0, 0
    connect(RunService.RenderStepped, function(dt)
        if not root.Visible then return end
        clock = clock + dt
        local st = THEME.border
        local period = math.max(tonumber(THEME.speed) or 4, 0.1)
        if BORDER_KP[st] and not THEME.performance then
            angle = (angle + dt * 360 / period) % 360
            runGrad.Rotation = angle
        elseif st == "Pulse" then
            local k = 0.5 + 0.5 * math.sin(clock * 2 * math.pi / period)
            for i, gs in ipairs(glowStrokes) do
                gs.Transparency = glowBase[i] + (1 - glowBase[i]) * (1 - k) * 0.85
            end
        end
        if fxObj and not THEME.performance then
            local ok, err = pcall(fxObj.update, dt * (tonumber(THEME.effectSpeed) or 1), clock)
            if not ok then warn("[ImperiumUI] effect error: " .. tostring(err)); fxObj = nil end
        end
        local target = (THEME.mouseGlow and mouseLocal and not THEME.performance) and 1 or 0
        spotAlpha = spotAlpha + (target - spotAlpha) * math.min(1, dt * 10)
        if mouseLocal then
            local f = math.min(1, dt * 18)
            spotX = spotX + (mouseLocal.X - spotX) * f
            spotY = spotY + (mouseLocal.Y - spotY) * f
        end
        spot.Visible = spotAlpha > 0.01
        if spot.Visible then
            spot.Position = OFF(spotX, spotY)
            for _, c in ipairs(spotRings) do c.BackgroundTransparency = 1 - 0.05 * spotAlpha end
        end
    end)

    local header = mk("Frame", { Size = U2(1, 0, 0, 38), BackgroundTransparency = 1, Active = true }, root)
    local emblemBtn = mk("TextButton", {
        Position = OFF(8, 2), Size = OFF(EMBLEM_W + 4, EMBLEM_H), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, BorderSizePixel = 0,
    }, header)
    local emblemHi = mk("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundTransparency = 1 }, emblemBtn)
    local emblemHiStroke = stroke(emblemHi, "accent", 1, 1)
    reg(emblemHi, function(o) o.BackgroundColor3 = THEME.accent end)
    local emblemHolder = mk("Frame", { Position = OFF(2, 0), Size = OFF(EMBLEM_W, EMBLEM_H), BackgroundTransparency = 1 }, emblemBtn)
    local pixelEmblem = buildEmblem(emblemHolder)
    local logoImg = mk("ImageLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Fit,
        Image = opts.Logo or "", Visible = opts.Logo ~= nil,
    }, emblemHolder)
    local logoGrad = mk("UIGradient", { Enabled = false }, logoImg)
    reg(logoImg, function(o) paintAccent(o, "ImageColor3", logoGrad) end)
    pixelEmblem.Visible = opts.Logo == nil
    local function setLogo(id)
        logoImg.Image = id
        logoImg.Visible = true
        pixelEmblem.Visible = false
    end

    local title = text(header, opts.Title or "Imperium", 19)
    title.Position = OFF(62, 6)
    title.Size = U2(1, -240, 0, 26)
    weight(title, Enum.FontWeight.Medium)

    local searchBox = mk("TextBox", {
        Position = U2(1, -168, 0, 9), Size = OFF(156, 20), BorderSizePixel = 0, Font = FONT, TextSize = 12,
        Text = "", PlaceholderText = "Search...", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
    }, header)
    mk("UIPadding", { PaddingLeft = UDim.new(0, 22), PaddingRight = UDim.new(0, 6) }, searchBox)
    surface(searchBox, "box")
    reg(searchBox, function(x) x.TextColor3 = THEME.text; x.PlaceholderColor3 = THEME.subtext end)
    local searchStroke = stroke(searchBox, "stroke", 1)
    searchBox.Focused:Connect(function() searchStroke.Color = THEME.accent end)
    searchBox.FocusLost:Connect(function() searchStroke.Color = THEME.stroke end)
    local mag = mk("Frame", { Size = OFF(12, 12), Position = OFF(-16, 4), BackgroundTransparency = 1 }, searchBox)
    local ring = mk("Frame", { Size = OFF(8, 8), BackgroundTransparency = 1 }, mag)
    mk("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
    local ringStroke = mk("UIStroke", { Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, ring)
    reg(ringStroke, function(o) o.Color = THEME.subtext end)
    local handle = mk("Frame", { Size = OFF(5, 2), Position = OFF(9.5, 9.5), AnchorPoint = V2(0.5, 0.5), Rotation = 45, BorderSizePixel = 0 }, mag)
    reg(handle, function(o) o.BackgroundColor3 = THEME.subtext end)

    local headLine = mk("Frame", { Position = OFF(11, 37), Size = U2(1, -22, 0, 1), BorderSizePixel = 0 }, root)
    accentFill(headLine, 0.22)

    local tabBar = mk("ScrollingFrame", {
        Position = OFF(13, 46), Size = U2(1, -26, 0, 33), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 3,
        HorizontalScrollBarInset = Enum.ScrollBarInset.None, ScrollBarImageTransparency = 0.2,
        ElasticBehavior = Enum.ElasticBehavior.Never,
    }, root)
    reg(tabBar, function(o) o.ScrollBarImageColor3 = THEME.accent end)
    mk("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingTop = UDim.new(0, 2) }, tabBar)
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

    local sideHolder = mk("Frame", {
        Name = "Sidebar", Position = OFF(10, 46), Size = U2(0, SIDE_W - 6, 1, -59), BorderSizePixel = 0, Visible = false,
    }, root)
    surface(sideHolder, "panel")
    stroke(sideHolder, "stroke", 1)
    local sideScroll = mk("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarImageTransparency = 0.3,
    }, sideHolder)
    reg(sideScroll, function(o) o.ScrollBarImageColor3 = THEME.accent end)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5),
    }, sideScroll)
    mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, sideScroll)

    local layoutShown = nil
    local function applyLayout()
        local split = THEME.layout == "Split"
        if layoutShown == split then return end
        layoutShown = split
        local w = split and BASE_W + SIDE_W or BASE_W
        local resized = w ~= WIN_W
        WIN_W = w
        root.Size = OFF(WIN_W, WIN_H)
        tabBar.Visible = not split
        sideHolder.Visible = split
        pages.Position = split and OFF(10 + SIDE_W, 46) or OFF(10, 82)
        pages.Size = split and U2(1, -(20 + SIDE_W), 1, -59) or U2(1, -20, 1, -95)
        for _, t in ipairs(window.tabs) do
            t.Button.Parent = split and sideScroll or tabBar
            if t.Paint then t.Paint() end
        end
        if resized then
            fit()
            fxName = nil
            applyEffect()
        end
    end
    reg(pages, applyLayout)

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
        local f = mk("Frame", { Visible = false, BorderSizePixel = 0, ZIndex = 20, ClipsDescendants = true }, overlay)
        local s = mk("UIScale", { Scale = scale }, f)
        popupScales[#popupScales + 1] = s
        surface(f, "popup")
        stroke(f, "gold", 1)
        return f
    end
    local function placePopup(frame, anchor, w, h, alignRight)
        local vp = overlay.AbsoluteSize
        local ov = overlay.AbsolutePosition
        local a, s, ps = anchor.AbsolutePosition, anchor.AbsoluteSize, scale
        local panel = panelOf(anchor)
        if panel then
            local from, to = fromPanel(panel, a), fromPanel(panel, a + s)
            ps = math.max((to.X - from.X) / math.max(s.X / STAGE_RES, 1), 0.3)
            -- the window is tilted: go by the edge the list lines up with
            local low = fromPanel(panel, a + (alignRight and s or V2(0, s.Y)))
            local top = alignRight and fromPanel(panel, a + V2(s.X, 0)) or from
            a, s = V2(from.X, top.Y), V2(to.X - from.X, low.Y - top.Y)
        end
        a = a - ov
        local sizer = frame:FindFirstChildOfClass("UIScale")
        if sizer then sizer.Scale = ps end
        local pw, ph = w * ps, h * ps
        local x = alignRight and (a.X + s.X - pw) or a.X
        local y = a.Y + s.Y + 3
        if y + ph > vp.Y - 4 then y = a.Y - ph - 3 end
        x = math.clamp(x, 4, math.max(4, vp.X - pw - 4))
        frame.Position = OFF(x, y)
    end
    local function openPopup(frame, anchor, w, h, alignRight, onClose)
        window:ClosePopup()
        placePopup(frame, anchor, w, h, alignRight)
        frame.Size = OFF(w, h)
        frame.Visible = true
        popup = { frame = frame, anchor = anchor, onClose = onClose, place = function() placePopup(frame, anchor, w, h, alignRight) end }
    end
    connect(UIS.InputBegan, function(i)
        if popup and isPress(i) then
            local p = pos(i)
            if not inside(popup.frame, p) and not inside(popup.anchor, p) then window:ClosePopup() end
        end
    end)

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
    local defaultToggleKey = toggleKey
    connect(UIS.InputBegan, function(i, gp)
        if toggleKey and not gp and window._listening == 0 and i.KeyCode == toggleKey then window:Toggle() end
    end)

    window.Gui = gui
    window.Root = root

    function window:SetOpen(want)
        if want == open then return end
        open = want
        animToken = animToken + 1
        local token = animToken
        if stage and stage.on then
            root.Visible, dim.Visible, sliding = false, false, false
            overlay.Visible = want
            stage.show(want)
            return
        end
        local threeD = THEME.threeD
        if want then
            root.Visible, overlay.Visible = true, true
            if threeD then
                local target = sliding and homePos or root.Position
                homePos, sliding = target, true
                root.Position = U2(0, -(WIN_W * scale) / 2 - 80, target.Y.Scale, target.Y.Offset)
                rootScale.Scale = scale * 0.94
                dim.Visible = true
                animate(dim, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = dimGoal() }):Play()
                animate(rootScale, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = scale }):Play()
                local tw = animate(root, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = target })
                tw.Completed:Connect(function()
                    if token == animToken then sliding = false end
                end)
                tw:Play()
            else
                rootScale.Scale = scale * 0.92
                animate(rootScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = scale }):Play()
            end
        else
            window:ClosePopup()
            if threeD then
                local from = sliding and homePos or root.Position
                homePos, sliding = from, true
                animate(dim, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
                local tw = animate(root, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                    Position = U2(0, -(WIN_W * scale) / 2 - 80, from.Y.Scale, from.Y.Offset),
                })
                tw.Completed:Connect(function()
                    if token ~= animToken then return end
                    root.Visible, overlay.Visible, dim.Visible = false, false, false
                    root.Position = homePos
                    rootScale.Scale = scale
                    sliding = false
                end)
                tw:Play()
            else
                local tw = animate(rootScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = scale * 0.92 })
                tw.Completed:Connect(function()
                    if token ~= animToken then return end
                    root.Visible, overlay.Visible = false, false
                    rootScale.Scale = scale
                end)
                tw:Play()
            end
        end
    end
    function window:Toggle() window:SetOpen(not open) end
    function window:_hideNow()
        open = false
        root.Visible, overlay.Visible, dim.Visible = false, false, false
        if stage and stage.on then stage.show(false) end
    end
    function window:IsOpen() return open end
    function window:SetTitle(t) title.Text = t end
    function window:SetAccent(c) UI.SetAccent(c) end
    function window:SetMode(m) UI.SetMode(m) end
    function window:GetMode() return THEME.mode end
    local lastBorder = THEME.border ~= "Off" and THEME.border or "Runner"
    function window:SetBorderEffect(name)
        if name ~= "Off" then lastBorder = name end
        THEME.border = name
        ApplyTheme()
    end
    function window:SetNeon(on) window:SetBorderEffect(on and lastBorder or "Off") end
    function window:SetNeonSpeed(seconds) THEME.speed = seconds end
    function window:SetNeonColor(c) THEME.neon = c or false; ApplyTheme() end
    function window:SetEffect(name) THEME.effect = name; ApplyTheme() end
    function window:SetEffectSpeed(x) THEME.effectSpeed = x end
    function window:SetMouseGlow(on) THEME.mouseGlow = on and true or false end

    local toasts = mk("Frame", {
        AnchorPoint = V2(1, 1), Position = U2(1, -16, 1, -16), Size = OFF(250, 400), BackgroundTransparency = 1,
    }, gui)
    local toastScale = mk("UIScale", { Scale = scale }, toasts)
    popupScales[#popupScales + 1] = toastScale
    mk("UIListLayout", {
        VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
    }, toasts)
    local toastN = 0
    function window:Notify(o)
        if type(o) == "string" then o = { Text = o } end
        o = o or {}
        toastN = toastN + 1
        playSound("Notify")
        local body = o.Text or ""
        local bodyH = TextService:GetTextSize(body, 12, FONT, V2(222, 1000)).Y
        local h = 10 + 16 + (body ~= "" and (4 + bodyH) or 0) + 10
        local slot = mk("Frame", { Size = OFF(250, h), BackgroundTransparency = 1, LayoutOrder = toastN }, toasts)
        local card = mk("Frame", { Size = UDim2.fromScale(1, 1), Position = OFF(270, 0), BorderSizePixel = 0 }, slot)
        reg(card, function(x) x.BackgroundColor3 = THEME.popup; x.BackgroundTransparency = 0.04 end)
        stroke(card, "gold", 1)
        local side = mk("Frame", { Size = U2(0, 2, 1, -10), Position = OFF(5, 5), BorderSizePixel = 0 }, card)
        accentFill(side)
        local t = text(card, o.Title or "Imperium", 13, "accent")
        t.Position, t.Size = OFF(16, 8), U2(1, -24, 0, 16)
        weight(t, Enum.FontWeight.Medium)
        if body ~= "" then
            local b = text(card, body, 12)
            b.Position, b.Size, b.TextWrapped = OFF(16, 28), U2(1, -26, 0, bodyH), true
        end
        animate(card, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = OFF(0, 0) }):Play()
        task.delay(o.Duration or 3, function()
            local tw = animate(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = OFF(270, 0) })
            tw.Completed:Connect(function() slot:Destroy() end)
            tw:Play()
        end)
    end

    local tip = mk("Frame", { Visible = false, BorderSizePixel = 0, ZIndex = 40 }, overlay)
    popupScales[#popupScales + 1] = mk("UIScale", { Scale = scale }, tip)
    surface(tip, "popup")
    stroke(tip, "gold", 1)
    local tipText = text(tip, "", 12)
    tipText.Position, tipText.TextWrapped, tipText.ZIndex = OFF(8, 5), true, 41
    local tipToken, mouseScreen = 0, V2(0, 0)
    local function placeTip()
        local ov, vp = overlay.AbsolutePosition, overlay.AbsoluteSize
        local w, h = tip.AbsoluteSize.X, tip.AbsoluteSize.Y
        local x = math.clamp(mouseScreen.X - ov.X + 14, 4, math.max(4, vp.X - w - 4))
        local y = mouseScreen.Y - ov.Y + 18
        if y + h > vp.Y - 4 then y = mouseScreen.Y - ov.Y - h - 8 end
        tip.Position = OFF(x, y)
    end
    connect(UIS.InputChanged, function(i)
        if isMove(i) then
            mouseScreen = pos(i)
            if tip.Visible then placeTip() end
        end
    end)
    local function attachTooltip(obj, str)
        if type(str) ~= "string" or str == "" then return end
        obj.MouseEnter:Connect(function()
            tipToken = tipToken + 1
            local tk = tipToken
            task.delay(0.35, function()
                if tk ~= tipToken or not showing() then return end
                local w = math.min(220, textWidth(str, 12) + 18)
                local th = TextService:GetTextSize(str, 12, FONT, V2(w - 16, 1000)).Y
                tip.Size = OFF(w, th + 10)
                tipText.Size = OFF(w - 16, th)
                tipText.Text = str
                tip.Visible = true
                placeTip()
            end)
        end)
        obj.MouseLeave:Connect(function()
            tipToken = tipToken + 1
            tip.Visible = false
        end)
    end
    function window:AttachTooltip(obj, str) attachTooltip(obj, str) end

    window.query = ""
    window._byName = {}
    local function resolveDep(dep)
        if type(dep) == "table" and type(dep.Get) == "function" then return dep end
        if type(dep) == "string" then
            local e = window.Flags[dep]
            if e and e.api then return e.api end
            return window._byName[dep] or window._byName[string.lower(dep)]
        end
        return nil
    end
    local function makeCheck(o, label)
        if type(o) ~= "table" then return nil end
        if type(o.VisibleIf) == "function" then return o.VisibleIf end
        local raw = o.DependsOn
        if raw == nil then return nil end
        if type(raw) ~= "table" and type(raw) ~= "string" then
            warn("[ImperiumUI] DependsOn on \"" .. tostring(label) .. "\" must be a control or a control name")
            return nil
        end
        local want = o.Value
        if want == nil then want = o.When end
        local warned = false
        return function()
            local dep = resolveDep(raw)
            if not dep then
                if not warned then
                    warned = true
                    warn("[ImperiumUI] DependsOn on \"" .. tostring(label) .. "\" could not find \"" .. tostring(raw) .. "\"")
                end
                return true
            end
            if dep.IsVisible and not dep:IsVisible() then return false end
            local v = dep:Get()
            if want == nil then
                if type(v) == "table" then return #v > 0 end
                return v ~= nil and v ~= false and v ~= ""
            end
            local wants = type(want) == "table" and want or { want }
            local vals = type(v) == "table" and v or { v }
            for _, a in ipairs(wants) do
                for _, b in ipairs(vals) do
                    if a == b or tostring(a) == tostring(b) then return true end
                end
            end
            return false
        end
    end
    local function passes(check)
        if not check then return true end
        local ok, r = pcall(check)
        return ok and r and true or false
    end

    local function refreshSection(sec, q)
        sec.shown = passes(sec.check)
        local secMatch = q ~= "" and sec.name:find(q, 1, true) ~= nil
        local entries, any = {}, false
        for _, it in ipairs(sec.items) do
            local depOk
            if it.forced ~= nil then depOk = it.forced else depOk = passes(it.check) end
            it.depOk = depOk and sec.shown
            local vis = depOk and (q == "" or secMatch or it.name:find(q, 1, true) ~= nil)
            if it.row.Visible ~= vis then it.row.Visible = vis end
            any = any or vis
            entries[#entries + 1] = { order = it.row.LayoutOrder, vis = vis }
        end
        for _, d in ipairs(sec.dividers) do entries[#entries + 1] = { order = d.LayoutOrder, divider = d } end
        table.sort(entries, function(a, b) return a.order < b.order end)
        local hasBefore, pending = false, nil
        for _, e in ipairs(entries) do
            if e.divider then
                e.divider.Visible = false
                if q == "" and hasBefore and not pending then
                    pending, hasBefore = e.divider, false
                end
            elseif e.vis then
                if pending then pending.Visible = true; pending = nil end
                hasBefore = true
            end
        end
        local vis = sec.shown and (any or (#sec.items == 0 and q == ""))
        if sec.frame.Visible ~= vis then sec.frame.Visible = vis end
    end

    local function applyFilter(t)
        if not t or not t.sections then return end
        for _, sec in ipairs(t.sections) do refreshSection(sec, window.query) end
    end
    window.Refresh = function() applyFilter(window.current) end

    local depT = 0
    connect(RunService.RenderStepped, function(dt)
        depT = depT + dt
        if depT < 0.1 or not root.Visible then return end
        depT = 0
        applyFilter(window.current)
    end)
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        window.query = string.lower((searchBox.Text:gsub("^%s+", ""):gsub("%s+$", "")))
        applyFilter(window.current)
    end)

    local function floating(position)
        local f = mk("Frame", { Position = position, Size = OFF(0, 24), AutomaticSize = Enum.AutomaticSize.X, BorderSizePixel = 0, Active = true }, gui)
        popupScales[#popupScales + 1] = mk("UIScale", { Scale = scale }, f)
        reg(f, function(x) x.BackgroundColor3 = THEME.popup; x.BackgroundTransparency = 0.08 end)
        stroke(f, "gold", 1)
        local df, dp
        dragger(f, function(p)
            if not df then return end
            local d = p - df
            f.Position = U2(dp.X.Scale, dp.X.Offset + d.X, dp.Y.Scale, dp.Y.Offset + d.Y)
        end, function(p) df, dp = p, f.Position end, function() df = nil end)
        return f
    end
    local function plain(parent, str, size, color)
        return mk("TextLabel", {
            BackgroundTransparency = 1, Font = FONT, TextSize = size, Text = str, TextColor3 = color,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, parent)
    end

    local wm = floating(OFF(16, 16))
    mk("UIPadding", { PaddingRight = UDim.new(0, 10) }, wm)
    local wmBar = mk("Frame", { Size = U2(0, 2, 1, -8), Position = OFF(4, 4), BorderSizePixel = 0 }, wm)
    accentFill(wmBar)
    local wmText = text(wm, "", 12)
    wmText.Position, wmText.Size, wmText.AutomaticSize = OFF(12, 0), U2(0, 0, 1, 0), Enum.AutomaticSize.X
    -- the two floating boxes would sit on top of the 3D windows, so they wait while those are open
    reg(wm, function(x) x.Visible = THEME.watermark and not (stage and stage.on and stage.open) and true or false end)
    local frames, fpsT, fps, wmT = 0, 0, 60, 1
    connect(RunService.RenderStepped, function(dt)
        frames, fpsT, wmT = frames + 1, fpsT + dt, wmT + dt
        if fpsT >= 0.5 then fps, frames, fpsT = math.floor(frames / fpsT + 0.5), 0, 0 end
        if wmT >= 0.5 and THEME.watermark then
            wmT = 0
            wmText.Text = string.format("%s  |  %d fps  |  %s", title.Text, fps, os.date("%H:%M"))
        end
    end)

    local kbl = floating(OFF(16, 48))
    kbl.Size, kbl.AutomaticSize = OFF(180, 0), Enum.AutomaticSize.Y
    mk("UIPadding", {
        PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 6),
    }, kbl)
    mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, kbl)
    local kbTitle = text(kbl, "Keybinds", 12, "accent")
    kbTitle.Size, kbTitle.LayoutOrder = U2(1, 0, 0, 16), 0
    weight(kbTitle, Enum.FontWeight.Medium)
    local kbLine = mk("Frame", { Size = U2(1, 0, 0, 1), BorderSizePixel = 0, LayoutOrder = 1 }, kbl)
    accentFill(kbLine, 0.22)
    local kbEntries, kbRows = {}, {}
    local function refreshKeybinds()
        for _, r in ipairs(kbRows) do r:Destroy() end
        kbRows = {}
        local n = 0
        for _, e in ipairs(kbEntries) do
            local k = e.key()
            if k then
                n = n + 1
                local r = mk("Frame", { Size = U2(1, 0, 0, 15), BackgroundTransparency = 1, LayoutOrder = 1 + n }, kbl)
                local on = e.state()
                local a = plain(r, e.name, 12, on and THEME.accent or THEME.text)
                a.Size = U2(1, -56, 1, 0)
                local b = plain(r, "[" .. k.Name .. "]", 12, on and THEME.accent or THEME.subtext)
                b.Size, b.Position, b.TextXAlignment = OFF(56, 15), U2(1, -56, 0, 0), Enum.TextXAlignment.Right
                kbRows[#kbRows + 1] = r
            end
        end
        if n == 0 then
            local r = plain(kbl, "none", 12, THEME.subtext)
            r.Size, r.LayoutOrder = U2(1, 0, 0, 15), 2
            kbRows[1] = r
        end
    end
    reg(kbl, function(x)
        x.Visible = THEME.keybindList and not (stage and stage.on and stage.open) and true or false
        refreshKeybinds()
    end)

    function window:SetWatermark(on) THEME.watermark = on and true or false; ApplyTheme() end
    function window:SetKeybindList(on) THEME.keybindList = on and true or false; ApplyTheme() end

    function window:Confirm(o)
        o = o or {}
        window:ClosePopup()
        local block = mk("TextButton", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1,
            Text = "", AutoButtonColor = false, ZIndex = 50,
        }, overlay)
        animate(block, TweenInfo.new(0.15), { BackgroundTransparency = 0.55 }):Play()
        local body = o.Text or ""
        local bodyH = body ~= "" and TextService:GetTextSize(body, 12, FONT, V2(232, 1000)).Y or 0
        local h = 12 + 18 + (bodyH > 0 and (6 + bodyH) or 0) + 14 + 21 + 12
        local ov = overlay.AbsolutePosition
        local rp, rs = root.AbsolutePosition, root.AbsoluteSize
        local cx, cy = rp.X + rs.X / 2 - ov.X, rp.Y + rs.Y / 2 - ov.Y
        local card = mk("Frame", { AnchorPoint = V2(0.5, 0.5), Position = OFF(cx, cy), Size = OFF(260, h), BorderSizePixel = 0 }, block)
        local cs = mk("UIScale", { Scale = scale * 0.9 }, card)
        animate(cs, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = scale }):Play()
        reg(card, function(x) x.BackgroundColor3 = THEME.popup; x.BackgroundTransparency = 0.02 end)
        stroke(card, "gold", 1)
        local t = text(card, o.Title or "Are you sure?", 14, "accent")
        t.Position, t.Size = OFF(14, 12), U2(1, -28, 0, 18)
        weight(t, Enum.FontWeight.Medium)
        if bodyH > 0 then
            local b = text(card, body, 12)
            b.Position, b.Size, b.TextWrapped = OFF(14, 36), OFF(232, bodyH), true
        end
        local done = false
        local function close(result)
            if done then return end
            done = true
            block:Destroy()
            fire(o.Callback, result)
        end
        local no = makeButton(card, { Name = o.CancelText or "Cancel", Callback = function() close(false) end }, pressFx)
        no.Position, no.Size = OFF(14, h - 33), OFF(112, 21)
        local yes = makeButton(card, { Name = o.ConfirmText or "Confirm", Callback = function() close(true) end }, pressFx)
        yes.Position, yes.Size = OFF(134, h - 33), OFF(112, 21)
        reg(yes, function(x) x.TextColor3 = THEME.accent end)
        block.MouseButton1Click:Connect(function() close(false) end)
    end

    local console = mk("Frame", {
        Position = U2(1, -396, 1, -300), Size = OFF(380, 220), BorderSizePixel = 0, Active = true,
    }, gui)
    popupScales[#popupScales + 1] = mk("UIScale", { Scale = scale }, console)
    reg(console, function(x)
        x.BackgroundColor3 = THEME.popup
        x.BackgroundTransparency = 0.04
        x.Visible = THEME.console and true or false
    end)
    stroke(console, "gold", 1)
    local conBar = mk("Frame", { Size = U2(1, 0, 0, 24), BackgroundTransparency = 1, Active = true }, console)
    local conTitle = text(conBar, "Output", 13, "accent")
    conTitle.Position, conTitle.Size = OFF(10, 0), U2(1, -150, 1, 0)
    weight(conTitle, Enum.FontWeight.Medium)
    local conLine = mk("Frame", { Position = OFF(8, 24), Size = U2(1, -16, 0, 1), BorderSizePixel = 0 }, console)
    accentFill(conLine, 0.22)
    local conList = mk("ScrollingFrame", {
        Position = OFF(8, 30), Size = U2(1, -16, 1, -38), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, console)
    reg(conList, function(x) x.ScrollBarImageColor3 = THEME.accent end)
    mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, conList)
    local conDF, conDP
    dragger(conBar, function(p)
        if not conDF then return end
        local d = p - conDF
        console.Position = U2(conDP.X.Scale, conDP.X.Offset + d.X, conDP.Y.Scale, conDP.Y.Offset + d.Y)
    end, function(p) conDF, conDP = p, console.Position end, function() conDF = nil end)

    local LOG_COLORS = {
        info = function() return THEME.text end,
        success = function() return Color3.fromRGB(110, 220, 140) end,
        warn = function() return Color3.fromRGB(255, 200, 80) end,
        error = function() return Color3.fromRGB(255, 95, 95) end,
    }
    local logLines, logN = {}, 0
    function window:Log(msg, kind)
        kind = LOG_COLORS[kind] and kind or "info"
        logN = logN + 1
        local line = string.format("[%s] %s", os.date("%H:%M:%S"), tostring(msg))
        local l = mk("TextLabel", {
            BackgroundTransparency = 1, Size = U2(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            Font = FONT, TextSize = 12, Text = line, TextWrapped = true, TextColor3 = LOG_COLORS[kind](),
            TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = logN,
        }, conList)
        logLines[#logLines + 1] = { label = l, text = line }
        if #logLines > 200 then
            logLines[1].label:Destroy()
            table.remove(logLines, 1)
        end
        task.defer(function() conList.CanvasPosition = V2(0, conList.AbsoluteCanvasSize.Y) end)
    end
    function window:Warn(msg) window:Log(msg, "warn") end
    function window:Error(msg) window:Log(msg, "error") end
    function window:Success(msg) window:Log(msg, "success") end
    function window:ClearLog()
        for _, ln in ipairs(logLines) do ln.label:Destroy() end
        logLines = {}
    end
    function window:SetConsole(on) THEME.console = on and true or false; ApplyTheme() end
    errorSinks[#errorSinks + 1] = function(m) window:Log(m, "error") end

    local function conButton(name, x, cb)
        local b = makeButton(conBar, { Name = name, Callback = cb }, pressFx)
        b.Position, b.Size, b.TextSize = U2(1, x, 0, 3), OFF(44, 18), 12
        return b
    end
    conButton("Clear", -150, function() window:ClearLog() end)
    conButton("Copy", -102, function()
        local all = {}
        for _, ln in ipairs(logLines) do all[#all + 1] = ln.text end
        if hasFn(setclipboard) then
            pcall(setclipboard, table.concat(all, "\n"))
            window:Notify({ Title = "Output", Text = "Copied " .. #all .. " lines" })
        else
            window:Notify({ Title = "Output", Text = "Clipboard is not available here" })
        end
    end)
    conButton("Hide", -54, function() window:SetConsole(false) end)

    pcall(function()
        connect(LogService.MessageOut, function(msg, mtype)
            if not THEME.captureOutput then return end
            if tostring(msg):find("[ImperiumUI]", 1, true) then return end
            local kind = "info"
            if mtype == Enum.MessageType.MessageWarning then kind = "warn"
            elseif mtype == Enum.MessageType.MessageError then kind = "error" end
            window:Log(msg, kind)
        end)
    end)

    window.Flags = {}
    local flagCount = {}
    local function register(o, base, api, get, set)
        if o.Save == false then return end
        local flag = o.Flag
        if not flag then
            flagCount[base] = (flagCount[base] or 0) + 1
            flag = flagCount[base] > 1 and (base .. "#" .. flagCount[base]) or base
        end
        api.Flag = flag
        window.Flags[flag] = { api = api, get = get, set = set }
    end

    local store = newStore(opts.Folder or "Imperium")
    window.Store = store
    function window:GetAsset(name) return UI.GetAsset(name, store.root) end
    function window:Image(o)
        o = o or {}
        o.Folder = o.Folder or store.root
        return UI.Image(o)
    end

    function window:ListConfigs() return store:list("configs") end
    function window:ConfigExists(name)
        name = cleanName(name)
        if name == "" then return false end
        return store:read("configs/" .. name .. ".json") ~= nil
    end
    function window:SaveConfig(name, noOverwrite)
        name = cleanName(name)
        if name == "" then return false, "enter a config name" end
        if noOverwrite and window:ConfigExists(name) then return false, "config already exists" end
        local cur = window.current
        if cur and cur.Internal then cur = window._lastTab end
        local data = { version = 1, tab = cur and cur.Name or nil, flags = {} }
        for flag, e in pairs(window.Flags) do
            local ok, v = pcall(e.get)
            if ok and v ~= nil then data.flags[flag] = v end
        end
        local json = encode(data)
        if not json then return false, "could not encode config" end
        store:write("configs/" .. name .. ".json", json)
        return true
    end
    function window:OverwriteConfig(name)
        name = cleanName(name)
        if name == "" then return false, "no config selected" end
        if not window:ConfigExists(name) then return false, "config not found" end
        return window:SaveConfig(name)
    end
    function window:LoadConfig(name)
        name = cleanName(name)
        local data = decode(store:read("configs/" .. name .. ".json"))
        if not data then return false, "config not found" end
        window:ApplyConfigData(data)
        return true
    end
    function window:GetConfigData()
        local cur = window.current
        if cur and cur.Internal then cur = window._lastTab end
        local data = { version = 1, tab = cur and cur.Name or nil, flags = {} }
        for flag, e in pairs(window.Flags) do
            local ok, v = pcall(e.get)
            if ok and v ~= nil then data.flags[flag] = v end
        end
        return data
    end
    function window:ApplyConfigData(data)
        for flag, v in pairs(data.flags or {}) do
            local e = window.Flags[flag]
            if e then pcall(e.set, v) end
        end
        if data.tab then
            for _, t in ipairs(window.tabs) do if t.Name == data.tab then t.Select() end end
        end
    end
    function window:ExportConfig()
        local json = encode(window:GetConfigData())
        return json and ("IMPC1:" .. b64enc(json)) or nil
    end
    function window:ExportTheme()
        local json = encode(window:GetAppearance())
        return json and ("IMPT1:" .. b64enc(json)) or nil
    end
    function window:ImportCode(code)
        code = tostring(code or ""):gsub("%s", "")
        local kind, payload = code:match("^(IMP[CT])1:(.+)$")
        if not kind then return false, "not an Imperium code" end
        local ok, raw = pcall(b64dec, payload)
        local data = ok and decode(raw)
        if not data then return false, "code is broken" end
        if kind == "IMPC" then
            window:ApplyConfigData(data)
            return true, "config"
        end
        window:ApplyAppearance(data)
        return true, "theme"
    end
    function window:DeleteConfig(name)
        name = cleanName(name)
        if name == "" then return false, "no config selected" end
        store:delete("configs/" .. name .. ".json")
        if window:GetAutoload() == name then store:delete("autoload.txt") end
        return true
    end
    function window:SetAutoload(name)
        name = cleanName(name)
        if name == "" then store:delete("autoload.txt") else store:write("autoload.txt", name) end
    end
    function window:GetAutoload()
        local n = store:read("autoload.txt")
        return n and cleanName(n) or nil
    end
    function window:LoadAutoloadConfig()
        local n = window:GetAutoload()
        if n and n ~= "" then return window:LoadConfig(n) end
        return false
    end

    local syncers = {}
    local function syncAppearance() for _, f in ipairs(syncers) do pcall(f) end end
    local defaultAppearance = snapshotAppearance()

    local function fullAppearance()
        local t = snapshotAppearance()
        t.menuKey = toggleKey and toggleKey.Name or false
        return t
    end
    defaultAppearance.menuKey = defaultToggleKey and defaultToggleKey.Name or false
    function window:GetAppearance() return fullAppearance() end
    function window:ApplyAppearance(t)
        if type(t) ~= "table" then return false end
        for _, k in ipairs(THEME_COLORS) do
            local c = t.colors and t2c(t.colors[k])
            if c then THEME[k] = c end
        end
        THEME.neon = t2c(t.neon) or false
        if MODES[t.mode] then THEME.mode = t.mode end
        if table.find(BORDER_NAMES, t.border) then THEME.border = t.border end
        if table.find(EFFECT_NAMES, t.effect) then THEME.effect = t.effect end
        if tonumber(t.speed) then THEME.speed = tonumber(t.speed) end
        if tonumber(t.effectSpeed) then THEME.effectSpeed = tonumber(t.effectSpeed) end
        if t.mouseGlow ~= nil then THEME.mouseGlow = t.mouseGlow and true or false end
        if tonumber(t.opacity) then THEME.opacity = math.clamp(tonumber(t.opacity), 0.2, 1) end
        if t.watermark ~= nil then THEME.watermark = t.watermark and true or false end
        if t.keybindList ~= nil then THEME.keybindList = t.keybindList and true or false end
        if type(t.font) == "string" and table.find(FONT_NAMES, t.font) then THEME.font = t.font end
        if t.layout == "Top" or t.layout == "Split" or t.layout == "Character" then THEME.layout = t.layout end
        if table.find(STAGE_WHO, t.stage) then THEME.stage = t.stage end
        if tonumber(t.stageMax) then THEME.stageMax = math.clamp(math.floor(t.stageMax), 1, 3) end
        if tonumber(t.dim) then THEME.dim = math.clamp(tonumber(t.dim), 0, 0.9) end
        for _, key in ipairs({ "gradient", "sounds", "ripple", "performance", "console", "captureOutput", "threeD" }) do
            if t[key] ~= nil then THEME[key] = t[key] and true or false end
        end
        if tonumber(t.volume) then THEME.volume = math.clamp(tonumber(t.volume), 0, 1) end
        if t.menuKey ~= nil then
            local k = false
            if type(t.menuKey) == "string" then pcall(function() k = Enum.KeyCode[t.menuKey] end) end
            toggleKey = k or false
        end
        ApplyTheme()
        syncAppearance()
        return true
    end
    function window:ApplyPreset(name)
        local p = PRESETS[name]
        if not p then return false end
        for k, c in pairs(p) do THEME[k] = c end
        THEME.neon = false
        ApplyTheme()
        syncAppearance()
        return true
    end
    function window:SaveAppearance()
        local json = encode(fullAppearance())
        if not json then return false end
        store:write("appearance.json", json)
        return true
    end
    function window:LoadAppearance()
        local t = decode(store:read("appearance.json"))
        if not t then return false end
        return window:ApplyAppearance(t)
    end
    function window:ResetAppearance() return window:ApplyAppearance(defaultAppearance) end
    fontFailSinks[#fontFailSinks + 1] = function(name)
        window:Notify({ Title = "Font", Text = name .. " needs getcustomasset and writefile, using the default font" })
        syncAppearance()
    end
    function window:SetLayout(name)
        if name ~= "Split" and name ~= "Top" and name ~= "Character" then return false end
        window._pickLayout(name)
        syncAppearance()
        return true
    end
    function window:GetLayout() return THEME.layout end
    function window:Set3D(on)
        THEME.threeD = on and true or false
        ApplyTheme()
        syncAppearance()
    end
    function window:Is3D() return THEME.threeD end
    function window:SetDim(amount)
        THEME.dim = math.clamp(tonumber(amount) or 0.45, 0, 0.9)
        ApplyTheme()
        syncAppearance()
    end
    function window:Destroy()
        if stage then pcall(stage.destroy) end
        for _, c in ipairs(window.conns) do pcall(function() c:Disconnect() end) end
        gui:Destroy()
    end

    function window:AddTab(to)
        to = to or {}
        local name = to.Name or "Tab"
        local width = to.Width or math.max(70, textWidth(name) + 30)

        local btn = mk("TextButton", {
            Size = OFF(width, 23), AutoButtonColor = false, BorderSizePixel = 0,
            Font = FONT, TextSize = TS, Text = name, LayoutOrder = #window.tabs + 1,
        }, (not to.Internal) and (layoutShown and sideScroll or tabBar) or nil)
        local st = mk("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter,
        }, btn)
        local tabGrad = mk("UIGradient", { Enabled = false }, st)
        pressFx(btn)
        local marker = mk("Frame", { Size = U2(0, 2, 1, -10), Position = OFF(4, 5), BorderSizePixel = 0, Visible = false }, btn)
        accentFill(marker)
        local function sizeBtn()
            if layoutShown then
                btn.Size = U2(1, 0, 0, 26)
            else
                btn.Size = OFF(to.Width or math.max(70, textWidth(name) + 30), 23)
            end
        end
        sizeBtn()

        local page = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pages)
        local tab = { Name = name, Button = btn, Page = page, sections = {} }

        local hover = false
        local function paint()
            local active = window.current == tab
            btn.TextColor3 = THEME.text
            btn.BackgroundColor3 = active and THEME.accent:Lerp(Color3.new(0, 0, 0), 0.78) or THEME.box
            btn.BackgroundTransparency = active and alpha("tab") or alpha("box")
            if active then
                paintAccent(st, "Color", tabGrad)
            else
                tabGrad.Enabled = false
                st.Color = hover and gold() or THEME.stroke
            end
            sizeBtn()
            marker.Visible = active and layoutShown == true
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
            if prev and prev ~= tab then
                prev.Page.Visible = false
                prev.Paint()
                local dir = (table.find(window.tabs, tab) or 0) > (table.find(window.tabs, prev) or 0) and 1 or -1
                page.Position = OFF(12 * dir, 0)
                animate(page, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = OFF(0, 0) }):Play()
            end
            page.Visible = true
            applyFilter(tab)
            if stage and stage.on and stage.tab ~= tab then stage.selectTab(tab) end
            if window._paintEmblem then window._paintEmblem(false) end
            if btn.Parent and layoutShown then
                local by = btn.AbsolutePosition.Y - sideScroll.AbsolutePosition.Y + sideScroll.CanvasPosition.Y
                local viewH = sideScroll.AbsoluteWindowSize.Y
                local cy = sideScroll.CanvasPosition.Y
                if by < cy then
                    sideScroll.CanvasPosition = V2(0, math.max(0, by - 4))
                elseif by + btn.AbsoluteSize.Y > cy + viewH then
                    sideScroll.CanvasPosition = V2(0, by + btn.AbsoluteSize.Y - viewH + 4)
                end
            elseif btn.Parent then
                local bx = btn.AbsolutePosition.X - tabBar.AbsolutePosition.X + tabBar.CanvasPosition.X
                local viewW = tabBar.AbsoluteWindowSize.X
                local cx = tabBar.CanvasPosition.X
                if bx < cx then
                    tabBar.CanvasPosition = V2(math.max(0, bx - 4), 0)
                elseif bx + btn.AbsoluteSize.X > cx + viewW then
                    tabBar.CanvasPosition = V2(bx + btn.AbsoluteSize.X - viewW + 4, 0)
                end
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

            local sname = so.Name or "Section"
            local head = mk("Frame", { Size = U2(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 0 }, sec)
            local dash = mk("Frame", { Size = OFF(11, 1), Position = U2(0, 6, 0.5, 0), BorderSizePixel = 0 }, head)
            accentFill(dash, 0.22)
            local tw = textWidth(sname, 14)
            local hl = text(head, sname, 14)
            hl.Position = OFF(23, 0)
            hl.Size = OFF(tw + 4, 20)
            weight(hl, Enum.FontWeight.Medium)
            local x0 = 23 + tw + 10
            local hline = mk("Frame", { Position = U2(0, x0, 0.5, 0), Size = U2(1, -x0 - 11, 0, 1), BorderSizePixel = 0 }, head)
            accentFill(hline, 0.22)
            reg(head, function()
                local w = textWidth(sname, 14)
                hl.Size = OFF(w + 4, 20)
                local nx = 23 + w + 10
                hline.Position, hline.Size = U2(0, nx, 0.5, 0), U2(1, -nx - 11, 0, 1)
            end)

            local body = mk("Frame", {
                Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1, LayoutOrder = 1,
            }, sec)
            mk("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 11) }, body)
            mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, body)

            -- in the 3D layout the section sits in its own window, so ask where it is right now
            local function setScroll(on)
                local s = sec.Parent
                if s and s:IsA("ScrollingFrame") then s.ScrollingEnabled = on end
            end

            local section = { Frame = sec }
            local secObj = { frame = sec, title = sname, head = head, home = scroll, part = STAGE_SPOTS[so.Part] and so.Part or nil, name = string.lower(sname), items = {}, groups = {}, dividers = {}, check = makeCheck(so, sname), shown = true }
            tab.sections[#tab.sections + 1] = secObj
            local n = 0
            local lastDivider = true

            local function nextOrder() n = n + 2; return n end
            local function row(h, name, o)
                lastDivider = false
                local r = mk("Frame", { Size = U2(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = nextOrder() }, body)
                secObj.items[#secObj.items + 1] = { row = r, name = string.lower(tostring(name or "")) }
                if o and o.Tooltip then attachTooltip(r, o.Tooltip) end
                return r
            end
            local function addDivider()
                if lastDivider then return end
                local d = mk("Frame", { Size = U2(1, 0, 0, 9), BackgroundTransparency = 1, LayoutOrder = nextOrder() }, body)
                local line = mk("Frame", { Size = U2(1, 0, 0, 1), Position = OFF(0, 4), BorderSizePixel = 0 }, d)
                reg(line, function(o) o.BackgroundColor3 = THEME.stroke end)
                secObj.dividers[#secObj.dividers + 1] = d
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

            function section:AddToggle(o)
                o = o or {}
                local r = row(16, o.Name, o)
                local box = mk("Frame", { Size = OFF(16, 16), BorderSizePixel = 0 }, r)
                local bst = stroke(box, "stroke", 1)
                local check = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, box)
                bar(check, 6, 2, 5, 9, 45)
                bar(check, 10, 2, 9.6, 7.6, -50)
                local lbl = text(r, o.Name or "Toggle", TS)
                lbl.Position = OFF(28, 0)
                lbl.Size = U2(1, -28, 1, 0)
                local click = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }, r)
                pressFx(click, "Toggle")

                local state = o.Default and true or false
                local checkScale = mk("UIScale", { Scale = state and 1 or 0 }, check)
                local animTok = 0
                local function paint(anim)
                    local col = state and THEME.accent:Lerp(Color3.new(0, 0, 0), 0.7) or THEME.box
                    local tr = state and alpha("check") or alpha("box")
                    if not anim then
                        box.BackgroundColor3, box.BackgroundTransparency = col, tr
                        check.Visible, checkScale.Scale = state, state and 1 or 0
                        return
                    end
                    animate(box, TweenInfo.new(0.15), { BackgroundColor3 = col, BackgroundTransparency = tr }):Play()
                    animTok = animTok + 1
                    local tk = animTok
                    if state then
                        check.Visible, checkScale.Scale = true, 0.3
                        animate(checkScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
                    else
                        local tw = animate(checkScale, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0 })
                        tw.Completed:Connect(function() if tk == animTok then check.Visible = false end end)
                        tw:Play()
                    end
                end
                reg(box, function() paint(false) end)
                click.MouseEnter:Connect(function() bst.Color = gold() end)
                click.MouseLeave:Connect(function() bst.Color = THEME.stroke end)

                local api = {}
                function api:Get() return state end
                function api:Set(v, silent)
                    local changed = state ~= (v and true or false)
                    state = v and true or false
                    paint(changed)
                    if not silent then fire(o.Callback, state) end
                end
                click.MouseButton1Click:Connect(function() api:Set(not state) end)
                register(o, tab.Name .. "/" .. sname .. "/" .. (o.Name or "Toggle"), api,
                    function() return state end,
                    function(v) api:Set(v == true) end)
                return api
            end

            function section:AddKeybind(o)
                o = o or {}
                maybeDivider(o)
                local r = row(38, o.Name, o)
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
                local mode = o.Mode or "Press"
                local active = false
                kbEntries[#kbEntries + 1] = {
                    name = o.Name or "Keybind",
                    key = function() return key end,
                    state = function() return mode ~= "Press" and active end,
                }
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
                            refreshKeybinds()
                            fire(o.Callback, key)
                        elseif isPress(i) and not inside(box, pos(i)) then
                            setListening(false)
                            paint()
                        end
                        return
                    end
                    if not gp and key and i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode == key then
                        if mode == "Toggle" then
                            active = not active
                            refreshKeybinds()
                            fire(o.Pressed, key, active)
                        elseif mode == "Hold" then
                            active = true
                            refreshKeybinds()
                            fire(o.Pressed, key, true)
                        else
                            fire(o.Pressed, key)
                        end
                    end
                end)
                connect(UIS.InputEnded, function(i)
                    if mode == "Hold" and active and key and i.KeyCode == key then
                        active = false
                        refreshKeybinds()
                        fire(o.Released or o.Pressed, key, false)
                    end
                end)
                local api = {}
                function api:Get() return key end
                function api:Set(k, silent)
                    key = k
                    paint()
                    refreshKeybinds()
                    if not silent then fire(o.Callback, key) end
                end
                function api:GetState() return active end
                register(o, tab.Name .. "/" .. sname .. "/" .. (o.Name or "Keybind"), api,
                    function() return key and key.Name or false end,
                    function(v)
                        local k = nil
                        if type(v) == "string" then pcall(function() k = Enum.KeyCode[v] end) end
                        api:Set(k)
                    end)
                return api
            end

            function section:AddSlider(o)
                o = o or {}
                maybeDivider(o)
                local min, max = o.Min or 0, o.Max or 100
                local step = o.Increment or 1
                local decimals = o.Decimals or ((step % 1 ~= 0) and 2 or 0)
                local value = math.clamp(o.Default or min, min, max)

                local r = row(32, o.Name, o)
                label(r, o.Name or "Slider")
                local track = mk("Frame", { Position = OFF(0, 20), Size = U2(1, -32, 0, 12), BorderSizePixel = 0 }, r)
                surface(track, "box")
                local tst = stroke(track, "stroke", 1)
                local holder = mk("Frame", { Position = OFF(2, 2), Size = U2(1, -4, 1, -4), BackgroundTransparency = 1 }, track)
                local fill = mk("Frame", { Size = U2(0, 0, 1, 0), BorderSizePixel = 0 }, holder)
                accentFill(fill)
                local valLbl = text(r, "", TS)
                valLbl.Position = U2(1, -30, 0, 18)
                valLbl.Size = OFF(24, 16)
                valLbl.TextXAlignment = Enum.TextXAlignment.Right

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
                    animate(fill, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = U2(t, 0, 1, 0) }):Play()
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
                    setScroll(false)
                end, function()
                    setScroll(true)
                end)

                local api = {}
                function api:Get() return value end
                function api:Set(v, silent)
                    value = snap(v)
                    paint()
                    if not silent then fire(o.Callback, value) end
                end
                register(o, tab.Name .. "/" .. sname .. "/" .. (o.Name or "Slider"), api,
                    function() return value end,
                    function(v) if tonumber(v) then api:Set(tonumber(v)) end end)
                return api
            end

            function section:AddDropdown(o)
                o = o or {}
                maybeDivider(o)
                local multi = o.Multi and true or false
                local hasLabel = o.Name ~= nil
                local r = row(hasLabel and 38 or 20, o.Name or o.Placeholder, o)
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
                local chosen = {}
                if multi then
                    for _, v in ipairs(type(o.Default) == "table" and o.Default or {}) do chosen[v] = true end
                elseif current == nil then
                    current = values[1]
                end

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

                local function selectedList()
                    local out = {}
                    for _, v in ipairs(values) do if chosen[v] then out[#out + 1] = v end end
                    return out
                end
                local function isSel(v)
                    if multi then return chosen[v] == true end
                    return v == current
                end

                local items = {}
                local function paintItems()
                    for _, it in ipairs(items) do
                        local sel = isSel(it.value)
                        it.btn.TextColor3 = sel and THEME.accent or THEME.text
                        it.btn.BackgroundColor3 = THEME.accent
                        it.btn.BackgroundTransparency = it.hover and 0.82 or (sel and 0.92 or 1)
                        it.mark.Visible = sel
                    end
                end
                reg(menu, function() paintItems() end)

                local function refreshText()
                    if multi then
                        local sel = selectedList()
                        local parts = {}
                        for _, v in ipairs(sel) do parts[#parts + 1] = tostring(v) end
                        box.Text = #parts > 0 and table.concat(parts, ", ") or (o.Placeholder or "None")
                    else
                        box.Text = current ~= nil and tostring(current) or (o.Placeholder or "")
                    end
                end

                local function setCurrent(v, silent)
                    if multi then
                        chosen = {}
                        for _, x in ipairs(type(v) == "table" and v or {}) do chosen[x] = true end
                    else
                        current = v
                    end
                    refreshText()
                    paintItems()
                    if not silent then fire(o.Callback, multi and selectedList() or current) end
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
                        accentFill(mark)
                        local it = { btn = b, value = v, mark = mark, hover = false }
                        b.MouseEnter:Connect(function() it.hover = true; paintItems() end)
                        b.MouseLeave:Connect(function() it.hover = false; paintItems() end)
                        b.MouseButton1Click:Connect(function()
                            playSound("Click")
                            if multi then
                                chosen[v] = not chosen[v] or nil
                                refreshText()
                                paintItems()
                                fire(o.Callback, selectedList())
                            else
                                window:ClosePopup()
                                setCurrent(v)
                            end
                        end)
                        items[#items + 1] = it
                    end
                    paintItems()
                end
                rebuild()
                setCurrent(multi and selectedList() or current, true)

                local function onClose()
                    animate(chev, TweenInfo.new(0.15), { Rotation = 0 }):Play()
                    bst.Color = THEME.stroke
                end
                box.MouseButton1Click:Connect(function()
                    if isOpen(menu) then
                        window:ClosePopup()
                    else
                        playSound("Click")
                        local w = box.AbsoluteSize.X / scaleOf(box)
                        local h = math.max(1, math.min(#values, 6)) * ITEM + 4
                        openPopup(menu, box, w, h, false, onClose)
                        menu.Size = OFF(w, 0)
                        animate(menu, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = OFF(w, h) }):Play()
                        animate(chev, TweenInfo.new(0.15), { Rotation = 180 }):Play()
                        bst.Color = THEME.accent
                    end
                end)

                local api = {}
                function api:Get() return multi and selectedList() or current end
                function api:Set(v, silent) setCurrent(v, silent) end
                function api:SetValues(newValues, keep)
                    values = newValues or {}
                    if isOpen(menu) then window:ClosePopup() end
                    rebuild()
                    if multi then
                        local still = {}
                        for _, v in ipairs(values) do if chosen[v] then still[v] = true end end
                        chosen = keep and still or {}
                        refreshText()
                        paintItems()
                        return
                    end
                    local found = false
                    for _, v in ipairs(values) do if v == current then found = true end end
                    if keep and found then paintItems() else setCurrent(values[1], true) end
                end
                register(o, tab.Name .. "/" .. sname .. "/" .. (o.Name or "Dropdown"), api,
                    function() return multi and selectedList() or current end,
                    function(v)
                        if multi then
                            local pick = {}
                            for _, want in ipairs(type(v) == "table" and v or {}) do
                                for _, x in ipairs(values) do
                                    if x == want or tostring(x) == tostring(want) then pick[#pick + 1] = x end
                                end
                            end
                            setCurrent(pick)
                            return
                        end
                        for _, x in ipairs(values) do
                            if x == v or tostring(x) == tostring(v) then setCurrent(x); return end
                        end
                    end)
                return api
            end

            function section:AddTextbox(o)
                o = o or {}
                local hasLabel = o.Name ~= nil and o.Placeholder ~= nil
                local r = row(hasLabel and 38 or 20, o.Name or o.Placeholder, o)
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
                function api:Set(t, silent)
                    box.Text = tostring(t or "")
                    if not silent then fire(o.Callback, box.Text, false) end
                end
                register(o, tab.Name .. "/" .. sname .. "/" .. (o.Name or o.Placeholder or "Textbox"), api,
                    function() return box.Text end,
                    function(v) api:Set(v) end)
                return api
            end

            function section:AddButton(o)
                o = o or {}
                local r = row(21, o.Name, o)
                local b = makeButton(r, o, pressFx)
                b.Size = UDim2.fromScale(1, 1)
                return b
            end

            function section:AddButtonRow(list)
                local names = {}
                for _, o in ipairs(list) do names[#names + 1] = o.Name or "" end
                local r = row(21, table.concat(names, " "))
                mk("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, r)
                local count = #list
                local out = {}
                for i, o in ipairs(list) do
                    local b = makeButton(r, o, pressFx)
                    b.LayoutOrder = i
                    b.Size = U2(1 / count, -(6 * (count - 1)) / count, 1, 0)
                    attachTooltip(b, o.Tooltip)
                    out[i] = b
                end
                return out
            end

            function section:AddParagraph(o)
                o = o or {}
                lastDivider = false
                local holder = mk("Frame", {
                    Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1, LayoutOrder = nextOrder(),
                }, body)
                mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
                local t = text(holder, o.Title or "", TS, "accent")
                t.Size, t.LayoutOrder = U2(1, 0, 0, 15), 1
                local b = text(holder, o.Text or "", 12, "sub")
                b.Size, b.AutomaticSize, b.TextWrapped, b.LayoutOrder = U2(1, 0, 0, 0), Enum.AutomaticSize.Y, true, 2
                local item = { row = holder, name = string.lower((o.Title or "") .. " " .. (o.Text or "")) }
                secObj.items[#secObj.items + 1] = item
                local api = {}
                function api:Set(title2, text2)
                    if title2 then t.Text = title2 end
                    if text2 then b.Text = text2 end
                end
                return api
            end

            function section:AddCharacterView(o)
                o = o or {}
                local h = o.Height or 220
                local r = row(h, o.Name or "Character", o)
                local vp = mk("ViewportFrame", {
                    Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, Active = true,
                    Ambient = Color3.fromRGB(170, 170, 170), LightColor = Color3.fromRGB(255, 255, 255),
                    LightDirection = Vector3.new(-1, -1, -1),
                }, r)
                surface(vp, "box")
                stroke(vp, "stroke", 1)
                local cam = Instance.new("Camera")
                cam.FieldOfView = 40
                cam.Parent = vp
                vp.CurrentCamera = cam
                local hint = text(vp, "drag to rotate, scroll to zoom", 11, "sub")
                hint.Position, hint.Size, hint.TextXAlignment = U2(0, 0, 1, -18), U2(1, -8, 0, 16), Enum.TextXAlignment.Right
                local empty = text(vp, "No character", 12, "sub")
                empty.Size, empty.TextXAlignment, empty.Visible = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, false

                local model, center, radius = nil, Vector3.new(), 3
                local yaw, pitch, zoom = math.pi, 0.12, 1
                local function place()
                    if not model then return end
                    local dist = radius / math.tan(math.rad(cam.FieldOfView / 2)) * zoom
                    local dir = Vector3.new(math.sin(yaw) * math.cos(pitch), math.sin(pitch), math.cos(yaw) * math.cos(pitch))
                    cam.CFrame = CFrame.lookAt(center + dir * dist, center)
                end
                local function load()
                    if model then model:Destroy(); model = nil end
                    local who = o.Player or LP
                    local char = who and who.Character
                    empty.Visible = char == nil
                    if not char then return end
                    local old = char.Archivable
                    char.Archivable = true
                    local ok, clone = pcall(function() return char:Clone() end)
                    char.Archivable = old
                    if not ok or not clone then empty.Visible = true; return end
                    for _, d in ipairs(clone:GetDescendants()) do
                        if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("ParticleEmitter") then
                            d:Destroy()
                        elseif d:IsA("BasePart") then
                            d.Anchored, d.CanCollide = true, false
                        end
                    end
                    local hum = clone:FindFirstChildOfClass("Humanoid")
                    if hum then pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end) end
                    clone:PivotTo(CFrame.new())
                    clone.Parent = vp
                    model = clone
                    local cf, size = clone:GetBoundingBox()
                    center = cf.Position
                    radius = math.max(size.Y, size.X) * 0.6
                    place()
                end

                local dragX, dragY, startYaw, startPitch
                dragger(vp, function(p)
                    if not dragX then return end
                    yaw = startYaw - (p.X - dragX) * 0.012
                    pitch = math.clamp(startPitch + (p.Y - dragY) * 0.008, -0.6, 0.9)
                    place()
                end, function(p)
                    dragX, dragY, startYaw, startPitch = p.X, p.Y, yaw, pitch
                    setScroll(false)
                end, function()
                    dragX = nil
                    setScroll(true)
                end)
                local over = false
                vp.MouseEnter:Connect(function() over = true; setScroll(false) end)
                vp.MouseLeave:Connect(function() over = false; setScroll(true) end)
                connect(UIS.InputChanged, function(i)
                    if over and i.UserInputType == Enum.UserInputType.MouseWheel then
                        zoom = math.clamp(zoom - i.Position.Z * 0.1, 0.5, 2.5)
                        place()
                    end
                end)
                if o.Spin then
                    connect(RunService.RenderStepped, function(dt)
                        if model and not dragX and showing() and vp.Visible then
                            yaw = yaw + dt * 0.6
                            place()
                        end
                    end)
                end
                local who = o.Player or LP
                if who then
                    connect(who.CharacterAdded, function()
                        task.wait(1)
                        load()
                    end)
                end
                task.defer(load)

                local api = {}
                function api:Refresh() load() end
                function api:GetModel() return model end
                return api
            end

            function section:AddLabel(o)
                o = o or {}
                lastDivider = false
                local l = text(body, o.Text or "", 12, "sub")
                l.Size = U2(1, 0, 0, 0)
                l.AutomaticSize = Enum.AutomaticSize.Y
                l.TextWrapped = true
                l.LayoutOrder = nextOrder()
                local item = { row = l, name = string.lower(o.Text or "") }
                secObj.items[#secObj.items + 1] = item
                local api = {}
                function api:Set(t) l.Text = t; item.name = string.lower(t) end
                return api
            end

            function section:AddColorPicker(o)
                o = o or {}
                local r = row(18, o.Name, o)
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
                    if ns > 0 and nv > 0 then h = nh end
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
                        pop.Size = OFF(W, 0)
                        animate(pop, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = OFF(W, H) }):Play()
                    end
                end)

                local api = {}
                function api:Get() return color end
                function api:Set(c, silent)
                    h, s, v = c:ToHSV()
                    refresh(c)
                    if not silent then fire(o.Callback, color) end
                end
                register(o, tab.Name .. "/" .. sname .. "/" .. (o.Name or "Color"), api,
                    function() return c2t(color) end,
                    function(v) local c = t2c(v); if c then api:Set(c) end end)
                return api
            end

            local WRAPPED = {
                "AddToggle", "AddKeybind", "AddSlider", "AddDropdown", "AddTextbox", "AddButton",
                "AddButtonRow", "AddColorPicker", "AddLabel", "AddParagraph", "AddCharacterView",
            }
            local HAS_SETTINGS = {
                AddToggle = true, AddKeybind = true, AddSlider = true, AddDropdown = true, AddTextbox = true, AddColorPicker = true,
            }

            local function attachSettings(api, parentItem, method, o)
                local group
                function api:AddSettings(go)
                    if group then return group.proxy end
                    go = go or {}
                    group = { expanded = false, shown = false }
                    local parentRow = parentItem.row

                    local frame = mk("Frame", {
                        Size = U2(1, 0, 0, 0), BackgroundTransparency = 1, ClipsDescendants = true,
                        Visible = false, LayoutOrder = parentRow.LayoutOrder + 1,
                    }, parentRow.Parent)
                    local inner = mk("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, frame)
                    mk("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4) }, inner)
                    mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, inner)
                    local line = mk("Frame", { Size = U2(0, 2, 1, -6), Position = OFF(2, 2), BorderSizePixel = 0, BackgroundTransparency = 0.45 }, frame)
                    accentFill(line)

                    local gItem = { row = frame, name = "", depOk = true }
                    gItem.check = function() return group.shown and parentItem.depOk ~= false end
                    secObj.items[#secObj.items + 1] = gItem

                    local labeled = type(o) == "table" and o.Name ~= nil
                    local gpos
                    if method == "AddToggle" then gpos = U2(1, -8, 0.5, 0)
                    elseif method == "AddColorPicker" then gpos = U2(1, -44, 0.5, 0)
                    elseif labeled and (method ~= "AddTextbox" or o.Placeholder ~= nil) then gpos = U2(1, -8, 0, 7)
                    else gpos = U2(1, -34, 0, 10) end
                    local gear = mk("TextButton", {
                        Size = OFF(16, 16), AnchorPoint = V2(0.5, 0.5), Position = gpos,
                        BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 3,
                    }, parentRow)
                    local icon = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 }, gear)
                    local teeth = {}
                    for i = 0, 7 do
                        local a = i * math.pi / 4
                        teeth[#teeth + 1] = mk("Frame", {
                            Size = OFF(3, 3), AnchorPoint = V2(0.5, 0.5), Position = OFF(8 + math.cos(a) * 6.2, 8 + math.sin(a) * 6.2),
                            Rotation = math.deg(a), BorderSizePixel = 0, ZIndex = 3,
                        }, icon)
                    end
                    local ring = mk("Frame", { Size = OFF(9, 9), AnchorPoint = V2(0.5, 0.5), Position = OFF(8, 8), BackgroundTransparency = 1, ZIndex = 3 }, icon)
                    mk("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
                    local ringStroke = mk("UIStroke", { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, ring)

                    local hover = false
                    local function paint()
                        local c = group.expanded and THEME.accent or (hover and THEME.text or THEME.subtext)
                        for _, t in ipairs(teeth) do t.BackgroundColor3 = c end
                        ringStroke.Color = c
                    end
                    reg(gear, function() paint() end)
                    gear.MouseEnter:Connect(function() hover = true; paint() end)
                    gear.MouseLeave:Connect(function() hover = false; paint() end)
                    attachTooltip(gear, go.Tooltip or "Settings")

                    local token = 0
                    local function setOpen(v)
                        v = v and true or false
                        if v == group.expanded and (v == group.shown) then return end
                        group.expanded = v
                        token = token + 1
                        local tk = token
                        paint()
                        animate(icon, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Rotation = v and 90 or 0 }):Play()
                        if v then
                            group.shown = true
                            frame.AutomaticSize = Enum.AutomaticSize.None
                            frame.Size = U2(1, 0, 0, 0)
                            refreshSection(secObj, window.query)
                            local h = inner.AbsoluteSize.Y / scaleOf(inner)
                            if h <= 0 then
                                frame.AutomaticSize = Enum.AutomaticSize.Y
                                return
                            end
                            local tw = animate(frame, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = U2(1, 0, 0, h) })
                            tw.Completed:Connect(function()
                                if tk == token and group.expanded then
                                    frame.AutomaticSize = Enum.AutomaticSize.Y
                                    frame.Size = U2(1, 0, 0, 0)
                                end
                            end)
                            tw:Play()
                        else
                            local h = frame.AbsoluteSize.Y / scaleOf(frame)
                            frame.AutomaticSize = Enum.AutomaticSize.None
                            frame.Size = U2(1, 0, 0, h)
                            local tw = animate(frame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = U2(1, 0, 0, 0) })
                            tw.Completed:Connect(function()
                                if tk == token and not group.expanded then
                                    group.shown = false
                                    refreshSection(secObj, window.query)
                                end
                            end)
                            tw:Play()
                        end
                    end
                    secObj.groups[#secObj.groups + 1] = setOpen
                    gear.MouseButton1Click:Connect(function()
                        playSound("Click")
                        setOpen(not group.expanded)
                    end)

                    local proxy = {}
                    local groupLast = true
                    local function inGroup(fn, ...)
                        local savedBody, savedLast = body, lastDivider
                        body, lastDivider = inner, groupLast
                        local results = table.pack(pcall(fn, ...))
                        groupLast = lastDivider
                        body, lastDivider = savedBody, savedLast
                        if not results[1] then error(results[2], 3) end
                        return table.unpack(results, 2, results.n)
                    end
                    for _, m in ipairs(WRAPPED) do
                        proxy[m] = function(_, co, ...)
                            local r = inGroup(section[m], section, co, ...)
                            if type(co) == "table" and type(co.Name) == "string" then
                                gItem.name = gItem.name .. " " .. string.lower(co.Name)
                            end
                            return r
                        end
                    end
                    function proxy:AddDivider() inGroup(addDivider) end
                    function proxy:Open() setOpen(true) end
                    function proxy:Close() setOpen(false) end
                    function proxy:Toggle() setOpen(not group.expanded) end
                    function proxy:IsOpen() return group.expanded end
                    group.proxy = proxy

                    if go.Open then
                        group.expanded, group.shown = true, true
                        frame.AutomaticSize = Enum.AutomaticSize.Y
                        icon.Rotation = 90
                    end
                    paint()
                    refreshSection(secObj, window.query)
                    return proxy
                end
            end

            for _, method in ipairs(WRAPPED) do
                local original = section[method]
                section[method] = function(self2, o, ...)
                    local before = #secObj.items
                    local api = original(self2, o, ...)
                    if #secObj.items > before then
                        local item = secObj.items[#secObj.items]
                        item.check = makeCheck(o, type(o) == "table" and (o.Name or o.Text or o.Title) or method)
                        item.depOk = true
                        if type(api) == "table" then
                            if type(o) == "table" and type(o.Name) == "string" then
                                window._byName[o.Name] = api
                                window._byName[string.lower(o.Name)] = api
                            end
                            function api:SetVisible(v)
                                if v == nil then item.forced = nil else item.forced = v and true or false end
                                refreshSection(secObj, window.query)
                            end
                            function api:IsVisible() return item.depOk ~= false and secObj.shown ~= false end
                            if HAS_SETTINGS[method] then attachSettings(api, item, method, o) end
                        end
                        refreshSection(secObj, window.query)
                    end
                    return api
                end
            end
            function section:SetVisible(v)
                secObj.check = v == false and function() return false end or nil
                refreshSection(secObj, window.query)
            end

            return section
        end

        tab.Internal = to.Internal and true or false
        if not to.Internal then
            window.tabs[#window.tabs + 1] = tab
            if #window.tabs == 1 then activate() end
        end
        return tab
    end

    function window:AddConfigSection(tab, side)
        local sec = tab:AddSection({ Name = "Config", Side = side or "Right" })
        local nameBox = sec:AddTextbox({ Placeholder = "Config Name", Save = false })
        local list = sec:AddDropdown({ Values = window:ListConfigs(), Placeholder = "No configs", Divider = false, Save = false })
        local autoLbl

        local function refresh(select)
            list:SetValues(window:ListConfigs(), true)
            if select then list:Set(select, true) end
            local a = window:GetAutoload()
            autoLbl:Set("Autoload: " .. (a or "none"))
        end
        local function selected()
            local n = list:Get()
            return n and tostring(n) or ""
        end

        sec:AddButtonRow({
            { Name = "Load", Callback = function()
                local n = selected()
                local ok, err = window:LoadConfig(n)
                window:Notify({ Title = "Config", Text = ok and ("Loaded " .. n) or err })
            end },
            { Name = "Save", Callback = function()
                local n = selected()
                if n == "" then n = nameBox:Get() end
                local ok, err = window:SaveConfig(n)
                if ok then refresh(cleanName(n)) end
                window:Notify({ Title = "Config", Text = ok and ("Saved " .. cleanName(n)) or err })
            end },
        })
        sec:AddButtonRow({
            { Name = "Create", Callback = function()
                local n = cleanName(nameBox:Get())
                local existed = n ~= "" and window:ConfigExists(n)
                local function create()
                    local ok, err = window:SaveConfig(n)
                    if ok then refresh(n); nameBox:Set("", true) end
                    window:Notify({ Title = "Config", Text = ok and ((existed and "Overwrote " or "Created ") .. n) or err })
                end
                if not existed then return create() end
                window:Confirm({
                    Title = "Overwrite config", Text = "\"" .. n .. "\" already exists. Replace it with your current settings?",
                    ConfirmText = "Overwrite",
                    Callback = function(yes) if yes then create() end end,
                })
            end },
            { Name = "Delete", Callback = function()
                local n = selected()
                if n == "" then return end
                window:Confirm({
                    Title = "Delete config", Text = "Delete \"" .. n .. "\"? This can't be undone.", ConfirmText = "Delete",
                    Callback = function(yes)
                        if not yes then return end
                        local ok, err = window:DeleteConfig(n)
                        if ok then refresh() end
                        window:Notify({ Title = "Config", Text = ok and ("Deleted " .. n) or err })
                    end,
                })
            end },
        })
        sec:AddButton({ Name = "Overwrite", Tooltip = "Replace the selected config with your current settings", Callback = function()
            local n = selected()
            if n == "" then
                window:Notify({ Title = "Config", Text = "Select a config first" })
                return
            end
            window:Confirm({
                Title = "Overwrite config", Text = "Replace \"" .. n .. "\" with your current settings? The old values are lost.",
                ConfirmText = "Overwrite",
                Callback = function(yes)
                    if not yes then return end
                    local ok, err = window:OverwriteConfig(n)
                    window:Notify({ Title = "Config", Text = ok and ("Overwrote " .. n) or err })
                end,
            })
        end })
        sec:AddDivider()
        sec:AddButton({ Name = "Set Autoload", Callback = function()
            local n = selected()
            if n == "" then return end
            window:SetAutoload(n)
            refresh()
            window:Notify({ Title = "Config", Text = n .. " will load on start" })
        end })
        autoLbl = sec:AddLabel({ Text = "" })
        sec:AddDivider()
        local codeBox = sec:AddTextbox({ Placeholder = "Share code", Save = false })
        local function share(code, what)
            if not code then return end
            if hasFn(setclipboard) and pcall(setclipboard, code) then
                window:Notify({ Title = "Share", Text = what .. " code copied" })
            else
                codeBox:Set(code, true)
                window:Notify({ Title = "Share", Text = what .. " code is in the box" })
            end
        end
        sec:AddButtonRow({
            { Name = "Copy config", Callback = function() share(window:ExportConfig(), "Config") end },
            { Name = "Copy theme", Callback = function() share(window:ExportTheme(), "Theme") end },
        })
        sec:AddButton({ Name = "Import code", Tooltip = "Paste a config or theme code in the box first", Callback = function()
            local ok, what = window:ImportCode(codeBox:Get())
            window:Notify({ Title = "Share", Text = ok and ("Imported " .. what) or what })
        end })
        refresh()
        return sec
    end

    function window:AddAppearanceSection(tab)
        local themeSec = tab:AddSection({ Name = "Theme", Side = "Left" })
        local preset = themeSec:AddDropdown({
            Name = "Preset", Values = PRESET_ORDER, Placeholder = "Custom", Save = false,
            Callback = function(n) window:ApplyPreset(n) end,
        })
        preset:Set(nil, true)
        local style = themeSec:AddDropdown({
            Name = "Style", Values = { "glass", "solid" }, Default = THEME.mode, Save = false,
            Callback = function(m) UI.SetMode(m) end,
            Tooltip = "Glass lets the game show through, solid does not",
        })
        local fontPick = themeSec:AddDropdown({
            Name = "Font", Values = FONT_NAMES, Default = THEME.font, Save = false, Divider = false,
            Callback = function(f) THEME.font = f; ApplyTheme() end,
        })
        local opacity = themeSec:AddSlider({
            Name = "Opacity", Min = 20, Max = 100, Default = math.floor((THEME.opacity or 1) * 100 + 0.5), Suffix = "%",
            Divider = false, Save = false, Tooltip = "How see-through the whole window is",
            Callback = function(v) THEME.opacity = v / 100; ApplyTheme() end,
        })
        themeSec:AddDivider()
        local pickers = {}
        local function colorRow(label, key)
            pickers[key] = themeSec:AddColorPicker({
                Name = label, Default = THEME[key], Save = false,
                Callback = function(c)
                    THEME[key] = c
                    if key == "box" then THEME.popup = c:Lerp(Color3.new(0, 0, 0), 0.08) end
                    preset:Set(nil, true)
                    ApplyTheme()
                end,
            })
        end
        colorRow("Accent", "accent")
        colorRow("Background", "bg")
        colorRow("Panels", "panel")
        colorRow("Boxes", "box")
        colorRow("Lines", "stroke")
        colorRow("Text", "text")
        colorRow("Muted text", "subtext")
        themeSec:AddDivider()
        local gradToggle = themeSec:AddToggle({
            Name = "Gradient accent", Default = THEME.gradient, Save = false,
            Tooltip = "Blend the accent into Accent 2 on lines, fills and the logo",
            Callback = function(on) THEME.gradient = on; ApplyTheme() end,
        })
        colorRow("Accent 2", "accent2")

        local fxSec = tab:AddSection({ Name = "Effects", Side = "Right" })
        local border = fxSec:AddDropdown({
            Name = "Border effect", Values = BORDER_NAMES, Default = THEME.border, Save = false,
            Callback = function(n) window:SetBorderEffect(n) end,
        })
        local neonPick = fxSec:AddColorPicker({
            Name = "Animation color", Default = neonColor(), Save = false,
            Callback = function(c) THEME.neon = c; ApplyTheme() end,
        })
        fxSec:AddButton({ Name = "Animation uses accent", Callback = function()
            THEME.neon = false
            ApplyTheme()
            neonPick:Set(neonColor(), true)
        end })
        local speed = fxSec:AddSlider({
            Name = "Animation speed", Min = 1, Max = 10, Increment = 0.5, Default = THEME.speed, Suffix = "s", Save = false,
            Callback = function(v) THEME.speed = v end,
        })
        local effect = fxSec:AddDropdown({
            Name = "Background effect", Values = EFFECT_NAMES, Default = THEME.effect, Save = false,
            Callback = function(n) window:SetEffect(n) end,
        })
        local effSpeed = fxSec:AddSlider({
            Name = "Effect speed", Min = 0.2, Max = 3, Increment = 0.1, Decimals = 1, Default = THEME.effectSpeed, Suffix = "x", Save = false,
            Callback = function(v) THEME.effectSpeed = v end,
        })
        local mglow = fxSec:AddToggle({
            Name = "Mouse glow", Default = THEME.mouseGlow, Save = false,
            Tooltip = "The spot under your mouse lights up",
            Callback = function(on) THEME.mouseGlow = on end,
        })
        local perfToggle = fxSec:AddToggle({
            Name = "Performance mode", Default = THEME.performance, Save = false,
            Tooltip = "Turns off effects and animations for weak devices",
            Callback = function(on) THEME.performance = on; ApplyTheme() end,
        })
        local wmToggle = fxSec:AddToggle({
            Name = "Watermark", Default = THEME.watermark, Save = false,
            Tooltip = "Floating title, fps and time label",
            Callback = function(on) window:SetWatermark(on) end,
        })
        local kbToggle = fxSec:AddToggle({
            Name = "Keybind list", Default = THEME.keybindList, Save = false,
            Tooltip = "Floating list of your bound keys",
            Callback = function(on) window:SetKeybindList(on) end,
        })
        fxSec:AddDivider()
        fxSec:AddButtonRow({
            { Name = "Save", Callback = function()
                window:SaveAppearance()
                window:Notify({ Title = "Appearance", Text = "Appearance saved" })
            end },
            { Name = "Reset", Callback = function()
                window:Confirm({
                    Title = "Reset appearance", Text = "Go back to the default look?", ConfirmText = "Reset",
                    Callback = function(yes)
                        if not yes then return end
                        window:ResetAppearance()
                        preset:Set(nil, true)
                        window:Notify({ Title = "Appearance", Text = "Back to default" })
                    end,
                })
            end },
        })

        syncers[#syncers + 1] = function()
            for key, pk in pairs(pickers) do pk:Set(THEME[key], true) end
            style:Set(THEME.mode, true)
            border:Set(THEME.border, true)
            neonPick:Set(neonColor(), true)
            speed:Set(THEME.speed, true)
            effect:Set(THEME.effect, true)
            effSpeed:Set(THEME.effectSpeed, true)
            mglow:Set(THEME.mouseGlow, true)
            wmToggle:Set(THEME.watermark, true)
            kbToggle:Set(THEME.keybindList, true)
            opacity:Set(math.floor((THEME.opacity or 1) * 100 + 0.5), true)
            fontPick:Set(THEME.font, true)
            gradToggle:Set(THEME.gradient, true)
            perfToggle:Set(THEME.performance, true)
        end
        return themeSec, fxSec
    end

    stage = makeStage({
        window = window, gui = gui, overlay = overlay, connect = connect, playSound = playSound, tooltip = attachTooltip, refresh = refreshSection,
        title = function() return title.Text end,
        floats = function(on)
            wm.Visible = on and THEME.watermark and true or false
            kbl.Visible = on and THEME.keybindList and true or false
        end,
        followPopup = function() if popup and popup.place then popup.place() end end,
    })
    window.Stage = stage
    reg(overlay, function()
        local want = THEME.layout == "Character"
        if stage.on == want then return end
        if want then
            searchBox.Text = ""
            root.Visible, dim.Visible, sliding = false, false, false
            stage.enable(true)
            stage.show(open)
        else
            stage.enable(false)
            root.Visible, overlay.Visible = open, open
            rootScale.Scale = scale
            applyFilter(window.current)
        end
    end)
    -- picking the layout by hand also brings the blue look, but only over the untouched default colours
    local flatLook = nil
    function window._pickLayout(name)
        local was = THEME.layout
        THEME.layout = name
        if name == "Character" and was ~= name then
            local stock = true
            for k, c in pairs(PRESETS.Imperium) do stock = stock and THEME[k] == c end
            if stock then
                flatLook = true
                for k, c in pairs(PRESETS.Hologram) do THEME[k] = c end
            end
        elseif was == "Character" and name ~= was and flatLook then
            flatLook = nil
            for k, c in pairs(PRESETS.Imperium) do THEME[k] = c end
        end
        ApplyTheme()
    end

    local settingsTab = window:AddTab({ Name = "Settings", Internal = true })
    window.SettingsTab = settingsTab
    window._lastTab = nil

    window:AddAppearanceSection(settingsTab)

    local iface = settingsTab:AddSection({ Name = "Interface", Side = "Left" })
    local menuKeyBind = iface:AddKeybind({
        Name = "Menu key", Default = toggleKey or nil, Save = false,
        Tooltip = "Key that shows and hides the menu",
        Callback = function(k) toggleKey = k or false end,
    })
    syncers[#syncers + 1] = function() menuKeyBind:Set(toggleKey or nil, true) end
    iface:AddButtonRow({
        { Name = "Center", Tooltip = "Move the window back to the middle", Callback = function()
            root.Position = UDim2.fromScale(0.5, 0.5)
        end },
        { Name = "Hide", Tooltip = "Hide the menu (menu key opens it)", Callback = function() window:SetOpen(false) end },
    })
    local layoutPick = iface:AddDropdown({
        Name = "Tab layout", Values = { "Top", "Split", "Character" }, Default = THEME.layout, Save = false,
        Tooltip = "Top keeps the tabs in a bar, Split gives them a side panel, Character floats every section around your body in 3D",
        Callback = function(v) window._pickLayout(v); syncAppearance() end,
    })
    local bodyPick = iface:AddDropdown({
        Name = "Character view", Values = STAGE_WHO, Default = THEME.stage, Save = false, Divider = false, DependsOn = layoutPick, Value = "Character",
        Tooltip = "Game camera: the windows come out of your real body and the camera stays as it is. Front view: the camera swings in front of you while the menu is open. Hologram: a copy of your body",
        Callback = function(v) THEME.stage = v end,
    })
    local maxPick = iface:AddSlider({
        Name = "Windows at once", Min = 1, Max = 3, Default = THEME.stageMax, Save = false, Divider = false, DependsOn = layoutPick, Value = "Character",
        Tooltip = "How many sections can be open next to the menu. A window you drag away stays and does not count",
        Callback = function(v) THEME.stageMax = v end,
    })
    local threeToggle = iface:AddToggle({
        Name = "3D mode", Default = THEME.threeD, Save = false,
        Tooltip = "Depth edges, and the window slides in from the left over a dimmed game",
        Callback = function(on) THEME.threeD = on; ApplyTheme() end,
    })
    local dimSlider = iface:AddSlider({
        Name = "Dim amount", Min = 0, Max = 90, Default = math.floor(THEME.dim * 100 + 0.5), Suffix = "%", Save = false,
        Tooltip = "How dark the game gets behind the menu (3D mode and the Character layout)",
        Callback = function(v) THEME.dim = v / 100; ApplyTheme() end,
    })
    local soundToggle = iface:AddToggle({
        Name = "Click sounds", Default = THEME.sounds, Save = false,
        Callback = function(on) THEME.sounds = on end,
    })
    local volume = iface:AddSlider({
        Name = "Volume", Min = 0, Max = 100, Default = math.floor(THEME.volume * 100 + 0.5), Suffix = "%", Save = false, Divider = false,
        Callback = function(v) THEME.volume = v / 100 end,
    })
    local rippleToggle = iface:AddToggle({
        Name = "Click ripple", Default = THEME.ripple, Save = false,
        Callback = function(on) THEME.ripple = on end,
    })
    local consoleToggle = iface:AddToggle({
        Name = "Output window", Default = THEME.console, Save = false,
        Tooltip = "Panel for messages and errors (window:Log)",
        Callback = function(on) window:SetConsole(on) end,
    })
    local captureToggle = iface:AddToggle({
        Name = "Capture game output", Default = THEME.captureOutput, Save = false,
        Tooltip = "Also show the game's own prints, warnings and errors",
        Callback = function(on) THEME.captureOutput = on end,
    })
    syncers[#syncers + 1] = function()
        layoutPick:Set(THEME.layout, true)
        bodyPick:Set(THEME.stage, true)
        maxPick:Set(THEME.stageMax, true)
        threeToggle:Set(THEME.threeD, true)
        dimSlider:Set(math.floor(THEME.dim * 100 + 0.5), true)
        soundToggle:Set(THEME.sounds, true)
        volume:Set(math.floor(THEME.volume * 100 + 0.5), true)
        rippleToggle:Set(THEME.ripple, true)
        consoleToggle:Set(THEME.console, true)
        captureToggle:Set(THEME.captureOutput, true)
    end
    iface:AddButton({ Name = "Unload UI", Tooltip = "Remove the whole UI", Callback = function()
        window:Confirm({
            Title = "Unload UI", Text = "Remove the whole interface? Run the script again to get it back.", ConfirmText = "Unload",
            Callback = function(yes) if yes then window:Destroy() end end,
        })
    end })

    local about = settingsTab:AddSection({ Name = "About", Side = "Left" })
    about:AddParagraph({ Title = "Imperium UI v" .. UI.Version, Text = "Click the emblem to get back to your tabs." })
    about:AddParagraph({
        Title = "What's new",
        Text = "Character layout: every section is a floating 3D window tied to your body. Pick it under Tab layout.",
    })

    window:AddConfigSection(settingsTab, "Right")

    local function paintEmblem(hover)
        local open = window.current == settingsTab
        emblemHi.BackgroundTransparency = open and 0.85 or (hover and 0.93 or 1)
        emblemHiStroke.Transparency = open and 0.2 or (hover and 0.6 or 1)
    end
    function window:OpenSettings()
        if window.current ~= settingsTab then
            window._lastTab = window.current
            settingsTab.Select()
        end
        paintEmblem(false)
    end
    function window:CloseSettings()
        if window.current == settingsTab then
            local back = window._lastTab or window.tabs[1]
            if back then back.Select() end
        end
        paintEmblem(false)
    end
    emblemBtn.MouseButton1Click:Connect(function()
        if window.current == settingsTab then window:CloseSettings() else window:OpenSettings() end
    end)
    emblemBtn.MouseEnter:Connect(function() paintEmblem(true) end)
    emblemBtn.MouseLeave:Connect(function() paintEmblem(false) end)
    attachTooltip(emblemBtn, "UI settings")
    window._paintEmblem = paintEmblem

    if not opts.Logo and opts.FetchLogo ~= false then
        task.spawn(function()
            local id = loadLogoAsset(store.root, opts.LogoUrl or LOGO_URL)
            if id and gui.Parent then setLogo(id) end
        end)
    end

    if opts.AutoLoadAppearance ~= false then window:LoadAppearance() end

    local intro = opts.Intro
    if intro == nil then intro = activeLoaders == 0 end
    if intro then
        window:_hideNow()
        local introDone = false
        task.spawn(function()
            pcall(function()
                local l = UI.Loader({ Title = title.Text, Text = "Loading interface", Folder = store.root, Logo = opts.Logo, Timeout = 5 })
                for i = 1, 10 do
                    l:Set(nil, i / 10)
                    task.wait(0.06)
                end
                l:Done("Ready")
            end)
            if not introDone then
                introDone = true
                if gui.Parent then window:SetOpen(true) end
            end
        end)
        task.delay(3, function()
            if not introDone then
                introDone = true
                if gui.Parent then window:SetOpen(true) end
            end
        end)
    end

    return window
end

UI.new = UI.newWindow
return UI
