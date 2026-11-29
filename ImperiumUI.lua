--!nocheck
-- Imperium UI Library v2.4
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
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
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

    -- animation / effects
    neon        = false,    -- animation colour, false = follow accent
    border      = "Runner", -- Runner, Twin, Pulse, Static, Off
    speed       = 4,        -- seconds per border lap / pulse
    effect      = "Net",    -- background effect, see EFFECT_NAMES
    effectSpeed = 1,        -- background effect speed multiplier
    mouseGlow   = true,     -- soft light that follows the mouse
    opacity     = 1,        -- 0.2 .. 1, how see-through the whole window is
    watermark   = true,     -- floating "Imperium | fps | time" label
    keybindList = true,     -- floating list of bound keys
}

local THEME_COLORS = { "accent", "bg", "panel", "box", "popup", "stroke", "text", "subtext" }
local BORDER_NAMES = { "Runner", "Twin", "Pulse", "Static", "Off" }
local EFFECT_NAMES = { "None", "Net", "Grid", "Embers", "Stars", "Shine", "Rain", "Snow", "Aurora", "Matrix" }

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local PRESET_ORDER = { "Imperium", "Crimson", "Emerald", "Royal", "Amethyst", "Frost", "Mono" }
local PRESETS = {
    Imperium = { accent = rgb(240, 192, 80),  bg = rgb(18, 18, 18), panel = rgb(13, 13, 13), box = rgb(24, 24, 24), popup = rgb(22, 22, 22), stroke = rgb(80, 80, 80), text = rgb(235, 235, 235), subtext = rgb(150, 150, 150) },
    Crimson  = { accent = rgb(232, 72, 85),   bg = rgb(20, 14, 15), panel = rgb(14, 10, 11), box = rgb(28, 19, 20), popup = rgb(26, 18, 19), stroke = rgb(92, 60, 63), text = rgb(240, 230, 230), subtext = rgb(160, 140, 142) },
    Emerald  = { accent = rgb(80, 220, 140),  bg = rgb(13, 19, 16), panel = rgb(9, 14, 11),  box = rgb(19, 27, 22), popup = rgb(17, 25, 20), stroke = rgb(58, 88, 70), text = rgb(228, 240, 232), subtext = rgb(140, 160, 148) },
    Royal    = { accent = rgb(100, 150, 255), bg = rgb(14, 16, 23), panel = rgb(10, 11, 17), box = rgb(21, 24, 33), popup = rgb(19, 22, 31), stroke = rgb(62, 70, 98), text = rgb(230, 234, 245), subtext = rgb(140, 146, 168) },
    Amethyst = { accent = rgb(180, 120, 255), bg = rgb(18, 14, 23), panel = rgb(12, 10, 17), box = rgb(27, 21, 34), popup = rgb(25, 19, 32), stroke = rgb(80, 64, 100), text = rgb(238, 232, 245), subtext = rgb(155, 145, 170) },
    Frost    = { accent = rgb(140, 220, 255), bg = rgb(15, 19, 23), panel = rgb(10, 13, 16), box = rgb(22, 28, 33), popup = rgb(20, 26, 31), stroke = rgb(66, 84, 98), text = rgb(232, 240, 246), subtext = rgb(142, 158, 170) },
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
    return t
end

-- background transparency per surface, per mode
local MODES = {
    glass = { bg = 0.32, panel = 0.5, box = 0.4, popup = 0.04 },
    solid = { bg = 0,    panel = 0,    box = 0,    popup = 0 },
}

-- final transparency = mode base, then scaled by the opacity slider
-- (popups stay readable). unknown keys = solid surface scaled by opacity.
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

local function hasFnEarly(f) return type(f) == "function" end
-- winged sword traced from the Imperium logo, 46 x 35 pixels.
-- 1..3 = dark/mid/light, 4..6 = same shades at half coverage (soft edges)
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
        for _, r in ipairs(runs) do r.f.BackgroundColor3 = shades[r.shade] end
    end)
    return e
end

-- the clean logo image is downloaded once from the repo and cached in the
-- config folder, then shown with getcustomasset (executors only)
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
    local function tweenBg(c, t)
        TweenService:Create(b, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = c }):Play()
    end
    b.MouseButton1Down:Connect(function() tweenBg(THEME.accent:Lerp(THEME.box, 0.72), 0.08) end)
    b.MouseButton1Up:Connect(function() tweenBg(THEME.box, 0.3) end)
    b.MouseLeave:Connect(function() tweenBg(THEME.box, 0.3) end)
    b.MouseButton1Click:Connect(function() fire(o.Callback) end)
    return b
end

----------------------------------------------------------------------
-- background effects. each builder gets a layer frame (design pixels,
-- WIN_W x WIN_H) and returns { tint = fn(color), update = fn(dt, t) }
----------------------------------------------------------------------
local function dot(parent, size, tr)
    local d = mk("Frame", {
        Size = OFF(size, size), AnchorPoint = V2(0.5, 0.5), BorderSizePixel = 0, BackgroundTransparency = tr or 0,
    }, parent)
    mk("UICorner", { CornerRadius = UDim.new(1, 0) }, d)
    return d
end

local EFFECTS = {}

-- moving dots joined by lines when close, plus lines to the mouse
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

-- faint grid that brightens near the mouse and breathes slowly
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

-- glowing sparks drifting upward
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

-- twinkling stars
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

-- a soft diagonal shine that sweeps across every few seconds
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

-- diagonal rain streaks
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

-- slow falling snow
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

-- soft drifting colour bands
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

-- falling columns of characters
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

----------------------------------------------------------------------
-- storage for configs and appearance. uses the executor file functions
-- when they exist, otherwise keeps data in memory for this session.
----------------------------------------------------------------------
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

----------------------------------------------------------------------
-- library
----------------------------------------------------------------------
local UI = {
    Theme = THEME, Registry = registry, ApplyTheme = ApplyTheme,
    Presets = PRESETS, PresetOrder = PRESET_ORDER, Effects = EFFECTS,
    EffectNames = EFFECT_NAMES, BorderNames = BORDER_NAMES,
}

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
    if opts.Neon == false then THEME.border = "Off" end
    if opts.BorderEffect then THEME.border = opts.BorderEffect end
    if opts.NeonSpeed then THEME.speed = opts.NeonSpeed end
    if opts.NeonColor then THEME.neon = opts.NeonColor end
    if opts.Effect then THEME.effect = opts.Effect end
    if opts.MouseGlow ~= nil then THEME.mouseGlow = opts.MouseGlow end
    if opts.Watermark ~= nil then THEME.watermark = opts.Watermark end
    if opts.KeybindList ~= nil then THEME.keybindList = opts.KeybindList end
    if tonumber(opts.Opacity) then THEME.opacity = math.clamp(opts.Opacity, 0.2, 1) end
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
    -- mouse position inside the window, in design pixels (nil = outside)
    ------------------------------------------------------------------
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

    ------------------------------------------------------------------
    -- background effect layer (behind every control)
    ------------------------------------------------------------------
    local fx = mk("Frame", {
        Name = "FX", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 0,
    }, root)
    local fxLayer, fxObj, fxName = nil, nil, nil
    local function applyEffect()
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

    -- mouse glow: stacked soft circles that follow the pointer
    local spot = mk("Frame", { BackgroundTransparency = 1, ZIndex = 3, Visible = false }, fx)
    local spotRings = {}
    for i, r in ipairs({ 200, 160, 120, 85, 55, 30 }) do
        local c = mk("Frame", { Size = OFF(r, r), AnchorPoint = V2(0.5, 0.5), BorderSizePixel = 0, BackgroundTransparency = 1 }, spot)
        mk("UICorner", { CornerRadius = UDim.new(1, 0) }, c)
        spotRings[i] = c
    end
    reg(spot, function() for _, c in ipairs(spotRings) do c.BackgroundColor3 = neonColor() end end)
    local spotX, spotY, spotAlpha = WIN_W / 2, WIN_H / 2, 0

    ------------------------------------------------------------------
    -- neon border: glow layers + running light
    ------------------------------------------------------------------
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

    ------------------------------------------------------------------
    -- one render loop for border, effect and mouse glow
    ------------------------------------------------------------------
    local clock, angle = 0, 0
    connect(RunService.RenderStepped, function(dt)
        if not root.Visible then return end
        clock = clock + dt
        local st = THEME.border
        local period = math.max(tonumber(THEME.speed) or 4, 0.1)
        if BORDER_KP[st] then
            angle = (angle + dt * 360 / period) % 360
            runGrad.Rotation = angle
        elseif st == "Pulse" then
            local k = 0.5 + 0.5 * math.sin(clock * 2 * math.pi / period)
            for i, gs in ipairs(glowStrokes) do
                gs.Transparency = glowBase[i] + (1 - glowBase[i]) * (1 - k) * 0.85
            end
        end
        if fxObj then
            local ok, err = pcall(fxObj.update, dt * (tonumber(THEME.effectSpeed) or 1), clock)
            if not ok then warn("[ImperiumUI] effect error: " .. tostring(err)); fxObj = nil end
        end
        local target = (THEME.mouseGlow and mouseLocal) and 1 or 0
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

    ------------------------------------------------------------------
    -- header
    ------------------------------------------------------------------
    local header = mk("Frame", { Size = U2(1, 0, 0, 38), BackgroundTransparency = 1, Active = true }, root)
    -- emblem button: click to open the built-in UI settings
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
    reg(logoImg, function(o) o.ImageColor3 = THEME.accent end)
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

    -- search box (filters controls in the open tab)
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
        local f = mk("Frame", { Visible = false, BorderSizePixel = 0, ZIndex = 20, ClipsDescendants = true }, overlay)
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
    local defaultToggleKey = toggleKey
    connect(UIS.InputBegan, function(i, gp)
        if toggleKey and not gp and window._listening == 0 and i.KeyCode == toggleKey then window:Toggle() end
    end)

    ------------------------------------------------------------------
    -- window api
    ------------------------------------------------------------------
    window.Gui = gui
    window.Root = root

    local open, animToken = true, 0
    function window:SetOpen(want)
        if want == open then return end
        open = want
        animToken = animToken + 1
        local token = animToken
        if want then
            root.Visible, overlay.Visible = true, true
            rootScale.Scale = scale * 0.92
            TweenService:Create(rootScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = scale }):Play()
        else
            window:ClosePopup()
            local tw = TweenService:Create(rootScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = scale * 0.92 })
            tw.Completed:Connect(function()
                if token ~= animToken then return end
                root.Visible, overlay.Visible = false, false
                rootScale.Scale = scale
            end)
            tw:Play()
        end
    end
    function window:Toggle() window:SetOpen(not open) end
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

    ------------------------------------------------------------------
    -- notifications (bottom right, slide in)
    ------------------------------------------------------------------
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
        local body = o.Text or ""
        local bodyH = TextService:GetTextSize(body, 12, FONT, V2(222, 1000)).Y
        local h = 10 + 16 + (body ~= "" and (4 + bodyH) or 0) + 10
        local slot = mk("Frame", { Size = OFF(250, h), BackgroundTransparency = 1, LayoutOrder = toastN }, toasts)
        local card = mk("Frame", { Size = UDim2.fromScale(1, 1), Position = OFF(270, 0), BorderSizePixel = 0 }, slot)
        reg(card, function(x) x.BackgroundColor3 = THEME.popup; x.BackgroundTransparency = 0.04 end)
        stroke(card, "gold", 1)
        local side = mk("Frame", { Size = U2(0, 2, 1, -10), Position = OFF(5, 5), BorderSizePixel = 0 }, card)
        reg(side, function(x) x.BackgroundColor3 = THEME.accent end)
        local t = text(card, o.Title or "Imperium", 13, "accent")
        t.Position, t.Size = OFF(16, 8), U2(1, -24, 0, 16)
        weight(t, Enum.FontWeight.Medium)
        if body ~= "" then
            local b = text(card, body, 12)
            b.Position, b.Size, b.TextWrapped = OFF(16, 28), U2(1, -26, 0, bodyH), true
        end
        TweenService:Create(card, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = OFF(0, 0) }):Play()
        task.delay(o.Duration or 3, function()
            local tw = TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = OFF(270, 0) })
            tw.Completed:Connect(function() slot:Destroy() end)
            tw:Play()
        end)
    end

    ------------------------------------------------------------------
    -- tooltips: pass Tooltip = "text" to any control
    ------------------------------------------------------------------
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
                if tk ~= tipToken or not root.Visible then return end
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

    ------------------------------------------------------------------
    -- search filter
    ------------------------------------------------------------------
    window.query = ""
    local function applyFilter(t)
        if not t or not t.sections then return end
        local q = window.query
        for _, sec in ipairs(t.sections) do
            local secMatch = q ~= "" and sec.name:find(q, 1, true) ~= nil
            local any = false
            for _, it in ipairs(sec.items) do
                local vis = q == "" or secMatch or it.name:find(q, 1, true) ~= nil
                it.row.Visible = vis
                any = any or vis
            end
            for _, d in ipairs(sec.dividers) do d.Visible = q == "" end
            sec.frame.Visible = q == "" or any
        end
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        window.query = string.lower((searchBox.Text:gsub("^%s+", ""):gsub("%s+$", "")))
        applyFilter(window.current)
    end)

    ------------------------------------------------------------------
    -- floating widgets: watermark + keybind list (stay visible when the menu is hidden)
    ------------------------------------------------------------------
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

    -- watermark
    local wm = floating(OFF(16, 16))
    mk("UIPadding", { PaddingRight = UDim.new(0, 10) }, wm)
    local wmBar = mk("Frame", { Size = U2(0, 2, 1, -8), Position = OFF(4, 4), BorderSizePixel = 0 }, wm)
    reg(wmBar, function(x) x.BackgroundColor3 = THEME.accent end)
    local wmText = text(wm, "", 12)
    wmText.Position, wmText.Size, wmText.AutomaticSize = OFF(12, 0), U2(0, 0, 1, 0), Enum.AutomaticSize.X
    reg(wm, function(x) x.Visible = THEME.watermark and true or false end)
    local frames, fpsT, fps, wmT = 0, 0, 60, 1
    connect(RunService.RenderStepped, function(dt)
        frames, fpsT, wmT = frames + 1, fpsT + dt, wmT + dt
        if fpsT >= 0.5 then fps, frames, fpsT = math.floor(frames / fpsT + 0.5), 0, 0 end
        if wmT >= 0.5 and THEME.watermark then
            wmT = 0
            wmText.Text = string.format("%s  |  %d fps  |  %s", title.Text, fps, os.date("%H:%M"))
        end
    end)

    -- keybind list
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
    reg(kbLine, function(x) x.BackgroundColor3 = gold() end)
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
        x.Visible = THEME.keybindList and true or false
        refreshKeybinds()
    end)

    function window:SetWatermark(on) THEME.watermark = on and true or false; ApplyTheme() end
    function window:SetKeybindList(on) THEME.keybindList = on and true or false; ApplyTheme() end

    ------------------------------------------------------------------
    -- flags: every control with Save ~= false gets a flag so configs can store it
    ------------------------------------------------------------------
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

    function window:ListConfigs() return store:list("configs") end
    function window:SaveConfig(name)
        name = cleanName(name)
        if name == "" then return false, "enter a config name" end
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
    function window:LoadConfig(name)
        name = cleanName(name)
        local data = decode(store:read("configs/" .. name .. ".json"))
        if not data then return false, "config not found" end
        for flag, v in pairs(data.flags or {}) do
            local e = window.Flags[flag]
            if e then pcall(e.set, v) end
        end
        if data.tab then
            for _, t in ipairs(window.tabs) do if t.Name == data.tab then t.Select() end end
        end
        return true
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
    -- call this after all your tabs and controls exist
    function window:LoadAutoloadConfig()
        local n = window:GetAutoload()
        if n and n ~= "" then return window:LoadConfig(n) end
        return false
    end

    ------------------------------------------------------------------
    -- appearance
    ------------------------------------------------------------------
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
        }, (not to.Internal) and tabBar or nil)
        local st = mk("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter,
        }, btn)

        local page = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, pages)
        local tab = { Name = name, Button = btn, Page = page, sections = {} }

        local hover = false
        local function paint()
            local active = window.current == tab
            btn.TextColor3 = THEME.text
            btn.BackgroundColor3 = active and THEME.accent:Lerp(Color3.new(0, 0, 0), 0.78) or THEME.box
            btn.BackgroundTransparency = active and alpha("tab") or alpha("box")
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
            if prev and prev ~= tab then
                prev.Page.Visible = false
                prev.Paint()
                -- slide the new page in from the side of the tab you came from
                local dir = (table.find(window.tabs, tab) or 0) > (table.find(window.tabs, prev) or 0) and 1 or -1
                page.Position = OFF(12 * dir, 0)
                TweenService:Create(page, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = OFF(0, 0) }):Play()
            end
            page.Visible = true
            applyFilter(tab)
            if window._paintEmblem then window._paintEmblem(false) end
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
            local secObj = { frame = sec, name = string.lower(sname), items = {}, dividers = {} }
            tab.sections[#tab.sections + 1] = secObj
            local n = 0
            local lastDivider = true -- no divider above the first control

            local function nextOrder() n = n + 1; return n end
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

            ------------------------------------------------------------
            -- toggle (checkbox)
            ------------------------------------------------------------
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

                local state = o.Default and true or false
                local checkScale = mk("UIScale", { Scale = state and 1 or 0 }, check)
                local animTok = 0
                local function paint(animate)
                    local col = state and THEME.accent:Lerp(Color3.new(0, 0, 0), 0.7) or THEME.box
                    local tr = state and alpha("check") or alpha("box")
                    if not animate then
                        box.BackgroundColor3, box.BackgroundTransparency = col, tr
                        check.Visible, checkScale.Scale = state, state and 1 or 0
                        return
                    end
                    TweenService:Create(box, TweenInfo.new(0.15), { BackgroundColor3 = col, BackgroundTransparency = tr }):Play()
                    animTok = animTok + 1
                    local tk = animTok
                    if state then
                        check.Visible, checkScale.Scale = true, 0.3
                        TweenService:Create(checkScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
                    else
                        local tw = TweenService:Create(checkScale, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0 })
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

            ------------------------------------------------------------
            -- keybind
            ------------------------------------------------------------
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
                local mode = o.Mode or "Press" -- Press, Toggle, Hold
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

                local r = row(32, o.Name, o)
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
                    TweenService:Create(fill, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = U2(t, 0, 1, 0) }):Play()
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
                register(o, tab.Name .. "/" .. sname .. "/" .. (o.Name or "Slider"), api,
                    function() return value end,
                    function(v) if tonumber(v) then api:Set(tonumber(v)) end end)
                return api
            end

            ------------------------------------------------------------
            -- dropdown
            ------------------------------------------------------------
            function section:AddDropdown(o)
                o = o or {}
                maybeDivider(o)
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
                    box.Text = current ~= nil and tostring(current) or (o.Placeholder or "")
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
                    TweenService:Create(chev, TweenInfo.new(0.15), { Rotation = 0 }):Play()
                    bst.Color = THEME.stroke
                end
                box.MouseButton1Click:Connect(function()
                    if isOpen(menu) then
                        window:ClosePopup()
                    else
                        local w = box.AbsoluteSize.X / scale
                        local h = math.max(1, math.min(#values, 6)) * ITEM + 4
                        openPopup(menu, box, w, h, false, onClose)
                        menu.Size = OFF(w, 0)
                        TweenService:Create(menu, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = OFF(w, h) }):Play()
                        TweenService:Create(chev, TweenInfo.new(0.15), { Rotation = 180 }):Play()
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
                register(o, tab.Name .. "/" .. sname .. "/" .. (o.Name or "Dropdown"), api,
                    function() return current end,
                    function(v)
                        for _, x in ipairs(values) do
                            if x == v or tostring(x) == tostring(v) then setCurrent(x); return end
                        end
                    end)
                return api
            end

            ------------------------------------------------------------
            -- textbox
            ------------------------------------------------------------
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

            ------------------------------------------------------------
            -- buttons
            ------------------------------------------------------------
            function section:AddButton(o)
                o = o or {}
                local r = row(21, o.Name, o)
                local b = makeButton(r, o)
                b.Size = UDim2.fromScale(1, 1)
                return b
            end

            -- AddButtonRow({ {Name="Load", Callback=f}, {Name="Save", Callback=f} })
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
                    local b = makeButton(r, o)
                    b.LayoutOrder = i
                    b.Size = U2(1 / count, -(6 * (count - 1)) / count, 1, 0)
                    attachTooltip(b, o.Tooltip)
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
                local item = { row = l, name = string.lower(o.Text or "") }
                secObj.items[#secObj.items + 1] = item
                local api = {}
                function api:Set(t) l.Text = t; item.name = string.lower(t) end
                return api
            end

            ------------------------------------------------------------
            -- colour picker: saturation/value square, hue bar, R G B inputs
            ------------------------------------------------------------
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
                        pop.Size = OFF(W, 0)
                        TweenService:Create(pop, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = OFF(W, H) }):Play()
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

            return section
        end

        tab.Internal = to.Internal and true or false
        if not to.Internal then
            window.tabs[#window.tabs + 1] = tab
            if #window.tabs == 1 then activate() end
        end
        return tab
    end

    ------------------------------------------------------------------
    -- ready-made Config section (matches the mockup)
    ------------------------------------------------------------------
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
                local ok, err = window:SaveConfig(n)
                if ok then refresh(n); nameBox:Set("", true) end
                window:Notify({ Title = "Config", Text = ok and ("Created " .. n) or err })
            end },
            { Name = "Delete", Callback = function()
                local n = selected()
                local ok, err = window:DeleteConfig(n)
                if ok then refresh() end
                window:Notify({ Title = "Config", Text = ok and ("Deleted " .. n) or err })
            end },
        })
        sec:AddDivider()
        sec:AddButton({ Name = "Set Autoload", Callback = function()
            local n = selected()
            if n == "" then return end
            window:SetAutoload(n)
            refresh()
            window:Notify({ Title = "Config", Text = n .. " will load on start" })
        end })
        autoLbl = sec:AddLabel({ Text = "" })
        refresh()
        return sec
    end

    ------------------------------------------------------------------
    -- ready-made Appearance tab content
    ------------------------------------------------------------------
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
                window:ResetAppearance()
                preset:Set(nil, true)
                window:Notify({ Title = "Appearance", Text = "Back to default" })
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
        end
        return themeSec, fxSec
    end

    ------------------------------------------------------------------
    -- built-in Settings page, opened with the emblem. holds every UI
    -- feature so user tabs never need to set them up.
    ------------------------------------------------------------------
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
    iface:AddButton({ Name = "Unload UI", Tooltip = "Remove the whole UI", Callback = function() window:Destroy() end })
    iface:AddLabel({ Text = "Imperium UI v2.4  |  click the emblem to go back" })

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
    -- selecting a normal tab also leaves settings, so keep the emblem in sync
    window._paintEmblem = paintEmblem

    -- clean logo image (falls back to the traced pixel emblem)
    if not opts.Logo and opts.FetchLogo ~= false then
        task.spawn(function()
            local id = loadLogoAsset(store.root, opts.LogoUrl or LOGO_URL)
            if id and gui.Parent then setLogo(id) end
        end)
    end

    if opts.AutoLoadAppearance ~= false then window:LoadAppearance() end

    return window
end

UI.new = UI.newWindow
return UI
