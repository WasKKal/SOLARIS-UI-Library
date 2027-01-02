local Solaris = {}
Solaris.__index = Solaris

local C = {
    Paper = Color3.fromRGB(255, 246, 232),
    Card  = Color3.fromRGB(255, 251, 242),
    Ink   = Color3.fromRGB(43, 27, 23),
    Muted = Color3.fromRGB(140, 106, 84),
    Edge  = Color3.fromRGB(201, 162, 122),
    Sun   = Color3.fromRGB(255, 107, 53),
    Amber = Color3.fromRGB(255, 183, 3),
    Rose  = Color3.fromRGB(230, 57, 70),
    Mint  = Color3.fromRGB(74, 178, 128),
}

local FONT = Enum.Font.Gotham
local FONT_B = Enum.Font.GothamBold
local FONT_D = Enum.Font.GothamBlack

local Z_OFFSET = 1000000

local function inst(cls, parent, props)
    local o = Instance.new(cls)
    if props then
        if Z_OFFSET ~= 0 and o:IsA("GuiObject") then
            props.ZIndex = (props.ZIndex or 1) + Z_OFFSET
        end
        for k, v in pairs(props) do o[k] = v end
    end
    if parent then o.Parent = parent end
    return o
end
local LucideModule = nil
local LucideCache = {}
local LUCIDE_URLS = {
    "https://gcore.jsdelivr.net/gh/WasKKal/DeltaExecutor-UI-Rebuild@lucide-v6/lucide/init.lua",
    "https://cdn.jsdelivr.net/gh/WasKKal/DeltaExecutor-UI-Rebuild@lucide-v6/lucide/init.lua",
    "https://raw.githubusercontent.com/WasKKal/DeltaExecutor-UI-Rebuild@lucide-v6/lucide/init.lua",
}
local function httpGet(url)
    local ok, res = pcall(function()
        if type(_G.httpGet) == "function" then return _G.httpGet(url) end
        if type(request) == "function" then
            local r = request({ Url = url, Method = "GET" })
            return r and (r.Body or r.body)
        end
        if type(syn) == "table" and type(syn.request) == "function" then
            local r = syn.request({ Url = url, Method = "GET" })
            return r and (r.Body or r.body)
        end
        if game and type(game.HttpGet) == "function" then return game:HttpGet(url) end
        return nil
    end)
    return ok and res or nil
end
local function loadLucide()
    if LucideModule then return LucideModule end
    local content
    for _, url in ipairs(LUCIDE_URLS) do
        local ok, res = pcall(httpGet, url)
        if ok and type(res) == "string" and #res > 5000 then content = res break end
        if type(task) == "table" and type(task.wait) == "function" then task.wait(0.3) end
    end
    if not content then return nil end
    local func = loadstring(content)
    if not func then return nil end
    local ok, module = pcall(func)
    if not ok or type(module) ~= "table" or type(module.GetAsset) ~= "function" then return nil end
    LucideModule = module
    return LucideModule
end
local function applyIcon(imageLabel, icon, color)
    if type(icon) ~= "string" or #icon == 0 then return false end
    if LucideCache[icon] == nil then
        local asset = nil
        local mod = loadLucide()
        if mod then
            local ok, a = pcall(mod.GetAsset, icon)
            if ok and a and a.Url then asset = a end
        end
        LucideCache[icon] = asset or false
    end
    local asset = LucideCache[icon]
    if not asset then return false end
    imageLabel.Image = asset.Url
    if asset.ImageRectOffset then
        imageLabel.ImageRectOffset = asset.ImageRectOffset
        imageLabel.ImageRectSize = asset.ImageRectSize
    end
    imageLabel.ImageColor3 = color or Color3.new(1, 1, 1)
    imageLabel.ScaleType = Enum.ScaleType.Fit
    return true
end
local function resolveHolder()
    local function try(fn)
        local ok, v = pcall(fn)
        if ok and v ~= nil then return v end
        return nil
    end
    local h = try(function()
        if type(gethui) == "function" then return gethui() end
        return nil
    end)
    if not h then h = try(function()
        if type(get_hidden_gui) == "function" then return get_hidden_gui() end
        return nil
    end) end
    if not h then h = try(function()
        local lp = game:GetService("Players").LocalPlayer
        if not lp then return nil end
        if lp.PlayerGui then return lp.PlayerGui end
        if lp.FindFirstChild then local pg = lp:FindFirstChild("PlayerGui"); if pg then return pg end end
        if lp.WaitForChild then return lp:WaitForChild("PlayerGui", 2) end
        return nil
    end) end
    if h then return h end
    h = try(function() return game:GetService("CoreGui") end); if h then return h end
    return nil
end
local function corner(p, r) return inst("UICorner", p, { CornerRadius = UDim.new(0, r or 10) }) end
local function stroke(p, col, t, a)
    return inst("UIStroke", p, { Color = col or C.Stroke, Thickness = t or 1, Transparency = a or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual })
end
local function grad(p, c1, c2, rot)
    p.BackgroundColor3 = Color3.new(1, 1, 1)
    return inst("UIGradient", p, { Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(1, c2) }), Rotation = rot or 0 })
end
local function label(p, txt, size, col, bold, xal, font)
    return inst("TextLabel", p, {
        BackgroundTransparency = 1, Text = txt or "", TextSize = size or 14,
        TextColor3 = col or C.Text, Font = font or (bold and FONT_B or FONT),
        TextXAlignment = xal or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center, RichText = false,
    })
end
local DEFAULT_ICONS = {
    Toggle = "toggle-right", Button = "send", Slider = "gauge",
    Dropdown = "list-filter", Paragraph = "align-left", ColorPicker = "palette",
}

local CKEYS = { "Paper", "Card", "Ink", "Muted", "Edge", "Sun", "Amber", "Rose", "Mint" }
local THEMES = {
    Solaris = C,
    Midnight = { Paper = Color3.fromRGB(16, 18, 34), Card = Color3.fromRGB(24, 27, 48), Ink = Color3.fromRGB(232, 238, 255),
        Muted = Color3.fromRGB(138, 148, 180), Edge = Color3.fromRGB(56, 64, 104), Sun = Color3.fromRGB(96, 132, 255),
        Amber = Color3.fromRGB(255, 200, 87), Rose = Color3.fromRGB(170, 96, 255), Mint = Color3.fromRGB(56, 189, 248) },
    Aurora = { Paper = Color3.fromRGB(10, 26, 24), Card = Color3.fromRGB(16, 38, 35), Ink = Color3.fromRGB(224, 255, 246),
        Muted = Color3.fromRGB(128, 168, 158), Edge = Color3.fromRGB(44, 86, 78), Sun = Color3.fromRGB(46, 213, 170),
        Amber = Color3.fromRGB(251, 191, 36), Rose = Color3.fromRGB(124, 108, 255), Mint = Color3.fromRGB(163, 230, 53) },
    Ember = { Paper = Color3.fromRGB(28, 20, 18), Card = Color3.fromRGB(38, 28, 25), Ink = Color3.fromRGB(255, 236, 220),
        Muted = Color3.fromRGB(186, 150, 130), Edge = Color3.fromRGB(92, 66, 56), Sun = Color3.fromRGB(255, 122, 69),
        Amber = Color3.fromRGB(255, 186, 73), Rose = Color3.fromRGB(226, 54, 74), Mint = Color3.fromRGB(122, 196, 136) },
    Lagoon = { Paper = Color3.fromRGB(235, 246, 250), Card = Color3.fromRGB(248, 253, 255), Ink = Color3.fromRGB(9, 38, 56),
        Muted = Color3.fromRGB(92, 124, 140), Edge = Color3.fromRGB(168, 200, 214), Sun = Color3.fromRGB(20, 160, 190),
        Amber = Color3.fromRGB(245, 176, 65), Rose = Color3.fromRGB(37, 99, 235), Mint = Color3.fromRGB(46, 190, 140) },
    Noir = { Paper = Color3.fromRGB(243, 240, 232), Card = Color3.fromRGB(252, 250, 245), Ink = Color3.fromRGB(20, 20, 22),
        Muted = Color3.fromRGB(110, 110, 114), Edge = Color3.fromRGB(190, 186, 176), Sun = Color3.fromRGB(200, 58, 44),
        Amber = Color3.fromRGB(196, 142, 52), Rose = Color3.fromRGB(140, 32, 30), Mint = Color3.fromRGB(60, 120, 102) },
}
local THEME_ORDER = { "Solaris", "Midnight", "Aurora", "Ember", "Lagoon", "Noir" }
local function themeSpec(spec)
    if type(spec) == "string" then
        local t = THEMES[spec]
        if t then return t, spec end
        local low = string.lower(spec)
        for n, v in pairs(THEMES) do
            if string.lower(n) == low then return v, n end
        end
        return nil
    end
    if type(spec) == "table" then return spec end
    return nil
end
Solaris.GetThemes = function()
    local out = {}
    for i, n in ipairs(THEME_ORDER) do out[i] = n end
    return out
end
Solaris.GetTheme = function(name)
    local t = type(name) == "table" and name or THEMES[name]
    if not t and type(name) == "string" then
        local low = string.lower(name)
        for n, v in pairs(THEMES) do
            if string.lower(n) == low then t = v break end
        end
    end
    if not t then return nil end
    local out = {}
    for _, k in ipairs(CKEYS) do out[k] = t[k] end
    return out
end

function Solaris.CreateWindow(opts)
    opts = opts or {}
    local self = setmetatable({
        _tabs = {}, _rows = 0, _rowsList = {}, _config = {}, _closePopups = {}, _pages = {}, _pageH = {}, _pageAcc = {},
        _toasts = {}, _themeHooks = {}, _themeTweens = {},
    }, Solaris)
    local BASE_C = C
    local C = setmetatable({}, { __index = BASE_C })
    local themeName, themeCustom = "Solaris", nil
    if type(opts.Theme) == "string" then
        local tt, canon = themeSpec(opts.Theme)
        if tt then
            for k, v in pairs(tt) do C[k] = v end
            themeName = canon or opts.Theme
        end
    elseif type(opts.Theme) == "table" then
        for k, v in pairs(opts.Theme) do C[k] = v end
        themeName, themeCustom = "Custom", opts.Theme
    end
    local FONT = (type(opts.Fonts) == "table" and opts.Fonts.Regular) or FONT
    local FONT_B = (type(opts.Fonts) == "table" and opts.Fonts.Bold) or FONT_B
    local FONT_D = (type(opts.Fonts) == "table" and opts.Fonts.Display) or FONT_D

    local colorTags = setmetatable({}, { __mode = "k" })
    local tagN = 0
    local function keyOfCol(col, pal)
        if typeof(col) ~= "Color3" then return nil end
        pal = pal or C
        for _, k in ipairs(CKEYS) do
            local c = pal[k]
            if c and math.abs(c.R - col.R) < 0.004 and math.abs(c.G - col.G) < 0.004 and math.abs(c.B - col.B) < 0.004 then
                return k
            end
        end
        return nil
    end
    local function tagOf(o)
        local tags = colorTags[o]
        if not tags then
            tagN = tagN + 1
            tags = { props = {}, seq = tagN }
            colorTags[o] = tags
        end
        return tags
    end
    local function retagProp(o, prop, col)
        local k = col and keyOfCol(col) or nil
        if k then
            tagOf(o).props[prop] = k
        else
            local tags = colorTags[o]
            if tags then tags.props[prop] = nil end
        end
    end
    local baseInst = inst
    local inst = function(cls, parent, props)
        local o = baseInst(cls, parent, props)
        if props then
            for k, v in pairs(props) do
                if typeof(v) == "Color3" then retagProp(o, k, v) end
            end
        end
        return o
    end
    local baseStroke = stroke
    local stroke = function(p, col, t, a)
        local st = baseStroke(p, col, t, a)
        if col then retagProp(st, "Color", col) end
        return st
    end
    local baseGrad = grad
    local grad = function(p, c1, c2, rot)
        local g = baseGrad(p, c1, c2, rot)
        local k1, k2 = keyOfCol(c1), keyOfCol(c2)
        if k1 or k2 then tagOf(g).grad = { keys = { k1, k2 }, cols = { c1, c2 } } end
        return g
    end
    local baseIcon = applyIcon
    local applyIcon = function(img, icon, color)
        local ok = baseIcon(img, icon, color)
        if ok and color then retagProp(img, "ImageColor3", color) end
        return ok
    end
    local _label = label
    local label = function(p, txt, size, col, bold, xal, font)
        local l = _label(p, txt, size, col, bold, xal, font or (bold and FONT_B or FONT))
        if col then retagProp(l, "TextColor3", col) end
        return l
    end

    local TweenService = game:GetService("TweenService")
    local uis = game:GetService("UserInputService")

    local function play(holder, key, target, dur, goal, style, dir, delay)
        if holder and key then
            local old = holder[key]
            if old and type(old) == "table" and old.Cancel then pcall(function() old:Cancel() end) end
        end
        local info = TweenInfo.new(dur or 0.2, style or Enum.EasingStyle.Quad,
            dir or Enum.EasingDirection.Out, 0, false, delay or 0)
        local t = TweenService:Create(target, info, goal)
        t:Play()
        if holder and key then holder[key] = t end
        return t
    end

    local function initRowStrokes(obj)
        local list = {}
        if obj._stroke then list[1] = { inst = obj._stroke, base = obj._stroke.Transparency } end
        for _, d in ipairs(obj._card:GetDescendants()) do
            if d:IsA("UIStroke") then list[#list + 1] = { inst = d, base = d.Transparency } end
        end
        obj._strokes = list
    end
    local function setRowStrokes(obj, val)
        for _, s in ipairs(obj._strokes or {}) do s.inst.Transparency = val end
    end
    local function tweenRowStrokes(obj, dur, delay, toBase)
        for i, s in ipairs(obj._strokes or {}) do
            play(obj, "_rowStroke" .. i, s.inst, dur,
                { Transparency = toBase and s.base or 1 },
                Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, delay)
        end
    end

    local function closeAllPopups(except)
        for _, fn in ipairs(self._closePopups) do
            if fn ~= except then pcall(fn) end
        end
    end

    local function inRect(g, x, y)
        local ok, ap, sz = pcall(function() return g.AbsolutePosition, g.AbsoluteSize end)
        if not ok or not ap or not sz then return false end
        return x >= ap.X and x <= ap.X + sz.X and y >= ap.Y and y <= ap.Y + sz.Y
    end

    local gui = inst("ScreenGui", nil, { Name = "SolarisUI", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 10 + Z_OFFSET })
    local holder = resolveHolder()
    if holder then gui.Parent = holder end
    self.gui = gui

    local W, H = 640, 490
    local radius = 22
    local baseScale = 1
    local offX, offY = 0, 0
    local main = inst("CanvasGroup", gui, { Name = "Main", Size = UDim2.fromOffset(W, H),
        Position = UDim2.new(0.5, offX - W * baseScale / 2, 0.5, offY - H * baseScale / 2 + 18),
        BackgroundColor3 = C.Paper, BorderSizePixel = 0, GroupTransparency = 1, ZIndex = 1 })
    corner(main, radius)
    local mainStroke = stroke(main, C.Edge, 2, 0)
    mainStroke.Transparency = 1
    self.main = main
    local border = inst("Frame", main, { Name = "Border", Size = UDim2.new(1, -2, 1, -2),
        Position = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 70 })
    corner(border, radius - 1)
    local borderStroke = stroke(border, C.Edge, 2, 0)
    borderStroke.Transparency = 1
    local function fadeWindow(a, dur, style, dir)
        play(self, "_mainStrokeTw", mainStroke, dur, { Transparency = a }, style, dir)
        play(self, "_borderStrokeTw", borderStroke, dur, { Transparency = a }, style, dir)
    end
    local mainScale = inst("UIScale", main, { Scale = baseScale * 0.96 })
    self.Scale = mainScale

    local banner = inst("Frame", main, { Name = "Banner", Size = UDim2.fromOffset(W, 96),
        BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2 })
    banner.Active = true
    local bannerFill = inst("Frame", banner, { Name = "BannerFill", Size = UDim2.fromOffset(W, 96 + radius),
        BackgroundColor3 = C.Sun, BorderSizePixel = 0, ZIndex = 1 })
    corner(bannerFill, radius); grad(bannerFill, C.Sun, C.Rose, 0)
    local stripeHolder = inst("Frame", banner, { Name = "Stripes", Size = UDim2.fromOffset(270, 132), Position = UDim2.new(1, -270, 0, -20),
        BackgroundTransparency = 1, ZIndex = 2 })
    for i = 1, 7 do
        inst("Frame", stripeHolder, { Size = UDim2.fromOffset(12, 520), Position = UDim2.fromOffset(i * 34 - 20, -210),
            Rotation = 18, BackgroundColor3 = C.Paper, BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 2 })
    end
    local themeSweep = inst("Frame", banner, { Name = "ThemeSweep", Size = UDim2.fromOffset(110, 150),
        Position = UDim2.fromOffset(-200, -24), Rotation = 18, BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2, Visible = false })
    self._themeSweep = themeSweep
    local bt = label(banner, opts.WindowTitle or "SOLARIS", 34, C.Ink, true, nil, FONT_D)
    bt.Position = UDim2.fromOffset(12, 10); bt.Size = UDim2.fromOffset(280, 44); bt.ZIndex = Z_OFFSET + 3
    bt.TextTransparency = 1
    local bi = label(banner, opts.Info or "RETRO SUNSET · 日落复古仪表盘", 12, C.Ink, false)
    bi.Position = UDim2.fromOffset(14, 56); bi.Size = UDim2.fromOffset(400, 22); bi.ZIndex = Z_OFFSET + 3
    bi.TextTransparency = 1
    local badge, badgeStroke, b78, brpm, badgePulse, badgePulseStroke, badgeNumScale, badgeScale
        = nil, nil, nil, nil, nil, nil, nil, nil
    local badgeD, badgeX, badgeBaseY, badgeMin, badgeMax, badgeNum = 60, W - 82, 11, 0, 100, "78"
    if opts.ShowRPM ~= false then
        local bOpts = {}
        if type(opts.RPM) == "table" then
            for k, v in pairs(opts.RPM) do bOpts[k] = v end
        end
        if type(opts.RPMBadge) == "table" then
            for k, v in pairs(opts.RPMBadge) do bOpts[k] = v end
        end
        if bOpts.Show == false or bOpts.Enabled == false then bOpts = nil end
        if bOpts then
            badgeD = math.max(24, tonumber(bOpts.Size) or 60)
            badgeX = W - badgeD - 22
            badgeBaseY = 41 - badgeD / 2
            badgeMin = tonumber(bOpts.Min) or 0
            badgeMax = tonumber(bOpts.Max) or 100
            if badgeMax <= badgeMin then badgeMax = badgeMin + 1 end
            if type(opts.RPM) ~= "table" and opts.RPM ~= nil then badgeNum = opts.RPM end
            if bOpts.Number ~= nil then badgeNum = bOpts.Number end
            local numSize = math.max(10, math.floor(22 * badgeD / 60 + 0.5))
            local lblSize = math.max(7, math.floor(9 * badgeD / 60 + 0.5))
            badge = inst("Frame", banner, { Name = "RPM", Size = UDim2.fromOffset(badgeD, badgeD),
                Position = UDim2.fromOffset(badgeX, badgeBaseY - 10), BackgroundColor3 = C.Paper,
                BorderSizePixel = 0, ZIndex = 3 })
            corner(badge, math.floor(badgeD / 2 + 0.5))
            badgeStroke = stroke(badge, C.Ink, 2, 1)
            badgeScale = inst("UIScale", badge, { Scale = 1 })
            badgePulse = inst("Frame", badge, { Name = "RPMPulse", Size = UDim2.fromOffset(badgeD, badgeD),
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 4 })
            inst("UICorner", badgePulse, { CornerRadius = UDim.new(0.5, 0) })
            badgePulseStroke = stroke(badgePulse, C.Sun, 1.5, 1)
            b78 = label(badge, tostring(badgeNum), numSize, C.Ink, true, Enum.TextXAlignment.Center, FONT_D)
            b78.Size = UDim2.new(1, 0, 0.50, 0); b78.Position = UDim2.new(0.5, 0, 0.40, 0)
            b78.AnchorPoint = Vector2.new(0.5, 0.5); b78.ZIndex = Z_OFFSET + 5
            b78.TextTransparency = 1
            badgeNumScale = inst("UIScale", b78, { Scale = 1 })
            brpm = label(badge, tostring(bOpts.Label or "RPM"), lblSize, C.Rose, true, Enum.TextXAlignment.Center)
            brpm.Size = UDim2.new(1, 0, 0.28, 0); brpm.Position = UDim2.new(0, 0, 0.60, 0); brpm.ZIndex = Z_OFFSET + 5
            brpm.TextTransparency = 1
        end
    end
    local function badgeRatio(v)
        local n = tonumber(v)
        if not n then return 0 end
        return math.max(0, math.min(1, (n - badgeMin) / math.max(0.0001, badgeMax - badgeMin)))
    end
    local function syncBadgeNumber(v)
        badgeNum = v
        if not badge then return end
        b78.Text = tostring(v)
    end
    local function pulseBadge()
        if not badge or not badge.Visible then return end
        play(self, "_rpmNumPop", badgeNumScale, 0.09, { Scale = 1.16 },
            Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        play(self, "_rpmNumSettle", badgeNumScale, 0.34, { Scale = 1 },
            Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.09)
        local reach = 1.14 + badgeRatio(badgeNum) * 0.24
        local d0 = badgeD * 0.90
        badgePulse.Size = UDim2.fromOffset(d0, d0)
        badgePulseStroke.Transparency = 0.05
        play(self, "_rpmPulseSize", badgePulse, 0.46, { Size = UDim2.fromOffset(badgeD * reach, badgeD * reach) },
            Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
        play(self, "_rpmPulseStroke", badgePulseStroke, 0.46, { Transparency = 1 },
            Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    end
    if badge then syncBadgeNumber(badgeNum) end

    inst("Frame", banner, { Size = UDim2.fromOffset(1, 62), Position = UDim2.fromOffset(494, 10),
        BackgroundColor3 = C.Ink, BackgroundTransparency = 0.22, BorderSizePixel = 0, ZIndex = 3 })
    local function ctrlBar(parent, w, rot, col, z)
        local b = inst("Frame", parent, { Size = UDim2.fromOffset(w, 2), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0), Rotation = rot, BackgroundColor3 = col,
            BorderSizePixel = 0, ZIndex = z })
        corner(b, 1)
        return b
    end
    local function ctrlButton(y, bg, fg, name)
        local sh = inst("Frame", banner, { Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(511, y + 1),
            BackgroundColor3 = C.Ink, BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = 3 })
        corner(sh, 9)
        local b = inst("TextButton", banner, { Name = name, Size = UDim2.fromOffset(18, 18),
            Position = UDim2.fromOffset(510, y), BackgroundColor3 = bg, BorderSizePixel = 0,
            Text = "", AutoButtonColor = false, ZIndex = 4 })
        corner(b, 9); stroke(b, C.Ink, 1.2, 0)
        return b, sh
    end
    local closeBtn, closeSh = ctrlButton(11, C.Ink, C.Paper, "Close")
    local closeX = label(closeBtn, "×", 13, C.Paper, true, Enum.TextXAlignment.Center, FONT_B)
    closeX.Size = UDim2.new(1, 0, 1, 0); closeX.Position = UDim2.fromOffset(0, -1); closeX.ZIndex = Z_OFFSET + 5
    local hideBtn, hideSh = ctrlButton(32, C.Paper, C.Ink, "Hide")
    ctrlBar(hideBtn, 8, 0, C.Ink, 5)
    local scaleBtn, scaleSh = ctrlButton(53, C.Paper, C.Ink, "Scale")
    local scaleTx = label(scaleBtn, tostring(math.floor(baseScale * 100 + 0.5)), 7, C.Ink, true,
        Enum.TextXAlignment.Center, FONT_D)
    scaleTx.Size = UDim2.new(1, 0, 1, 0); scaleTx.Position = UDim2.fromOffset(0, -0.5); scaleTx.ZIndex = Z_OFFSET + 5

    local scaleSteps = { baseScale, baseScale * 0.85, baseScale * 0.7 }
    local scaleIdx = 1
    local function applyScale(s)
        closeAllPopups()
        local cx = main.Position.X.Offset + W * mainScale.Scale / 2
        local cy = main.Position.Y.Offset + H * mainScale.Scale / 2
        mainScale.Scale = s
        main.Position = UDim2.new(0.5, cx - W * s / 2, 0.5, cy - H * s / 2)
        scaleTx.Text = tostring(math.floor(s * 100 + 0.5))
    end
    local restore = inst("TextButton", gui, { Name = "Restore", Size = UDim2.fromOffset(38, 38),
        Position = UDim2.new(1, -56, 0, 20), BackgroundColor3 = C.Sun, BorderSizePixel = 0,
        Text = "", AutoButtonColor = false, Visible = false, ZIndex = 30 })
    corner(restore, 19); stroke(restore, C.Ink, 2, 0)
    local restoreScale = inst("UIScale", restore, { Scale = 0.4 })
    local rRing = inst("Frame", restore, { Name = "RestoreRing", Size = UDim2.fromOffset(28, 28),
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 31 })
    corner(rRing, 14); stroke(rRing, C.Paper, 1, 0.55)
    local rDot = inst("Frame", restore, { Name = "RestoreDot", Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 32 })
    corner(rDot, 3)

    local hidden, closed = false, false
    local function miniTarget(sc)
        return UDim2.new(1, -37 - W * sc / 2, 0, 39 - H * sc / 2)
    end
    function self:Close()
        if type(opts.OnClose) == "function" then opts.OnClose(self); return end
        if closed then return end
        closed = true
        hidden = true
        closeAllPopups()
        local t = play(self, "_visTw", main, 0.12, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        play(self, "_minScaleTw", mainScale, 0.12, { Scale = mainScale.Scale * 0.94 },
            Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        fadeWindow(1, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        t.Completed:Connect(function()
            if closed then gui:Destroy() end
        end)
    end
    function self:Minimize()
        if type(opts.OnHide) == "function" then opts.OnHide(self); return end
        if hidden then return end
        hidden = true
        closeAllPopups()
        local prevScale = mainScale.Scale
        self._restorePos = main.Position
        self._restoreScale = prevScale
        local miniScale = prevScale * 0.18
        local t = play(self, "_visTw", main, 0.20, { GroupTransparency = 1 },
            Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        play(self, "_minPosTw", main, 0.20, { Position = miniTarget(miniScale) },
            Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        play(self, "_minScaleTw", mainScale, 0.20, { Scale = miniScale },
            Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        fadeWindow(1, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        t.Completed:Connect(function()
            if not hidden then return end
            main.Visible = false
            main.Position = self._restorePos
            mainScale.Scale = self._restoreScale
            restore.Visible = true
            restoreScale.Scale = 0.4
            rDot.Size = UDim2.fromOffset(6, 6)
            play(self, "_restorePopTw", restoreScale, 0.26, { Scale = 1 },
                Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            play(self, "_rDotTw", rDot, 0.26, { Size = UDim2.fromOffset(10, 10) },
                Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end)
    end
    function self:Restore()
        if type(opts.OnShow) == "function" then opts.OnShow(self); return end
        hidden = false
        restore.Visible = false
        local targetPos = self._restorePos or main.Position
        local targetScale = self._restoreScale or mainScale.Scale
        local miniScale = targetScale * 0.18
        main.Position = miniTarget(miniScale)
        mainScale.Scale = miniScale
        main.GroupTransparency = 1
        main.Visible = true
        mainStroke.Transparency = 1
        borderStroke.Transparency = 1
        play(self, "_visTw", main, 0.30, { GroupTransparency = 0 },
            Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
        play(self, "_minPosTw", main, 0.30, { Position = targetPos },
            Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
        play(self, "_minScaleTw", mainScale, 0.30, { Scale = targetScale },
            Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        fadeWindow(0, 0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    end
    function self:SetScale(s)
        scaleIdx = 0
        for i, v in ipairs(scaleSteps) do if math.abs(v - s) < 0.001 then scaleIdx = i break end end
        applyScale(s)
        if type(opts.OnScale) == "function" then opts.OnScale(s) end
    end
    function self:GetConfig() return self._config end
    function self:SetConfig(t)
        if type(t) ~= "table" then return end
        for _, row in ipairs(self._rowsList) do
            if row._configKey and t[row._configKey] ~= nil then row:SetValue(t[row._configKey]) end
        end
    end
    function self:SetTitle(s) bt.Text = tostring(s) end
    function self:SetInfo(s) bi.Text = tostring(s) end
    local badgeShown = badge ~= nil
    function self:GetRPM() return badgeNum end
    function self:SetRPM(v, instant)
        if type(v) == "table" then self:SetRPMBadge(v); return end
        if not badge or v == nil then return end
        syncBadgeNumber(v)
        if not instant then pulseBadge() end
    end
    function self:SetRPMVisible(b)
        if not badge then return end
        b = b and true or false
        badgeShown = b
        if b then
            badge.Visible = true
            badgeScale.Scale = 0.4
            play(self, "_rpmVisScale", badgeScale, 0.32, { Scale = 1 },
                Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        else
            local tw = play(self, "_rpmVisScale", badgeScale, 0.16, { Scale = 0.4 },
                Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tw.Completed:Connect(function()
                if not badgeShown then badge.Visible = false end
            end)
        end
    end
    function self:SetRPMBadge(t)
        if not badge or type(t) ~= "table" then return end
        if t.Min ~= nil then badgeMin = tonumber(t.Min) or badgeMin end
        if t.Max ~= nil then badgeMax = tonumber(t.Max) or badgeMax end
        if badgeMax <= badgeMin then badgeMax = badgeMin + 1 end
        if t.Label ~= nil and brpm then brpm.Text = tostring(t.Label) end
        if t.Show ~= nil or t.Enabled ~= nil then
            local sv = t.Show
            if sv == nil then sv = t.Enabled end
            self:SetRPMVisible(sv)
        end
        if t.Number ~= nil then self:SetRPM(t.Number) else syncBadgeNumber(badgeNum) end
    end

    closeBtn.MouseButton1Click:Connect(function() self:Close() end)
    hideBtn.MouseButton1Click:Connect(function() self:Minimize() end)
    restore.MouseButton1Click:Connect(function() self:Restore() end)
    scaleBtn.MouseButton1Click:Connect(function()
        scaleIdx = (scaleIdx % #scaleSteps) + 1
        applyScale(scaleSteps[scaleIdx])
        if type(opts.OnScale) == "function" then opts.OnScale(scaleSteps[scaleIdx]) end
    end)

    do
        local dragging, startOffX, startOffY, startInput = false, 0, 0, nil
        banner.InputBegan:Connect(function(input)
            if dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                closeAllPopups()
                startOffX, startOffY = main.Position.X.Offset, main.Position.Y.Offset
                startInput = input.Position
            end
        end)
        banner.InputChanged:Connect(function(input)
            if not dragging or not startInput then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                main.Position = UDim2.new(0.5, startOffX + (input.Position.X - startInput.X),
                    0.5, startOffY + (input.Position.Y - startInput.Y))
            end
        end)
        banner.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging, startInput = false, nil
            end
        end)
    end

    local cap = inst("Frame", banner, { Name = "Cap", Size = UDim2.fromOffset(W, 12), Position = UDim2.fromOffset(0, 84),
        BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 2 })

    local body = inst("ScrollingFrame", main, { Name = "Body", Size = UDim2.fromOffset(600, 310), Position = UDim2.fromOffset(20, 152),
        BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(0, 0, 0, 4), ScrollBarThickness = 0, ZIndex = 2 })
    self.body = body
    inst("UIPadding", body, { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) })

    local tabNames = {}
    local tabbar = nil
    local tabBtns = {}
    local pill = nil
    local tabAnim = {}
    local activeTab = 1
    local TAB_W = 126
    local TAB_GAP = 6
    local TAB_PAD = 5
    local TAB_MAX = 600

    local updatePanel = nil
    local pillSheen = nil

    local function enterRow(row, delay, dur)
        delay = delay or 0.05
        dur = dur or 0.24
        local c = row._card
        c.GroupTransparency = 1
        setRowStrokes(row, 1)
        if row._scale then row._scale.Scale = 0.972 end
        if row._accent then row._accent.Size = UDim2.fromOffset(row._accentW, 0) end
        play(row, "_fadeTw", c, dur, { GroupTransparency = 0 },
            Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, delay)
        if row._scale then
            play(row, "_riseTw", row._scale, dur + 0.12, { Scale = 1 },
                Enum.EasingStyle.Back, Enum.EasingDirection.Out, delay)
        end
        if row._accent then
            play(row, "_spineTw", row._accent, dur + 0.10,
                { Size = UDim2.fromOffset(row._accentW, row._accentH) },
                Enum.EasingStyle.Back, Enum.EasingDirection.Out, delay + 0.02)
        end
        tweenRowStrokes(row, dur, delay, true)
    end

    local function selectTab(idx)
        if idx == activeTab or not self._pages[idx] then return end
        closeAllPopups()
        activeTab = idx
        for i, pg in ipairs(self._pages) do pg.Visible = (i == idx) end
        local ph = self._pageH[idx] or 4
        body.CanvasSize = UDim2.new(0, 0, 0, ph)
        local px = TAB_PAD + (idx - 1) * (TAB_W + TAB_GAP)
        if pill and tabBtns[idx] then
            local dist = math.abs(px - pill.Position.X.Offset)
            local stretch = math.min(30, 8 + dist * 0.13)
            play(tabAnim, "pill", pill, 0.32, { Position = UDim2.fromOffset(px, 4) },
                Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            pill.Size = UDim2.fromOffset(TAB_W, 30)
            play(tabAnim, "pillStretch", pill, 0.11, { Size = UDim2.fromOffset(TAB_W + stretch, 30) },
                Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            play(tabAnim, "pillSettle", pill, 0.30, { Size = UDim2.fromOffset(TAB_W, 30) },
                Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.11)
            if pillSheen then
                pillSheen.Position = UDim2.fromOffset(-24, -8)
                pillSheen.BackgroundTransparency = 0.58
                play(tabAnim, "pillSheen", pillSheen, 0.42, {
                    Position = UDim2.fromOffset(TAB_W + stretch + 10, -8), BackgroundTransparency = 0.94,
                }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0.02)
            end
            for i, b in pairs(tabBtns) do
                local target = (i == idx) and C.Paper or C.Ink
                if b.txt.TextColor3 ~= target then
                    play(b, "col", b.txt, 0.18, { TextColor3 = target })
                end
                retagProp(b.txt, "TextColor3", target)
            end
            local curBtn = tabBtns[idx]
            if curBtn and curBtn.scale then
                curBtn.scale.Scale = 0.90
                play(curBtn, "labelPop", curBtn.scale, 0.34, { Scale = 1 },
                    Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.02)
            end
            if tabbar and tabbar.ClassName == "ScrollingFrame" then
                local cw = tabbar.CanvasSize.X.Offset or 0
                local vw = tabbar.AbsoluteSize.X / math.max(0.001, mainScale.Scale)
                local tx = px - TAB_PAD
                local want = 0
                if tx + TAB_W > vw then want = tx + TAB_W - vw end
                want = math.max(0, math.min(want, math.max(0, cw - vw)))
                tabbar.CanvasPosition = Vector2.new(want, 0)
            end
        end
        local k = 0
        if updatePanel then updatePanel(false) end
        for _, row in ipairs(self._rowsList) do
            if row._tabIdx == idx and row._card.Visible then
                enterRow(row, 0.075 + k * 0.032, 0.26)
                k = k + 1
            end
        end
    end

    local function buildTabBar()
        if tabbar then tabbar:Destroy() end
        tabBtns = {}
        pill = nil
        tabAnim = {}
        local n = #tabNames
        if n == 0 then
            tabbar = inst("Frame", main, { Name = "TabBar", Size = UDim2.fromOffset(0, 0),
                Position = UDim2.fromOffset(20, 104), BackgroundTransparency = 1, Visible = false, ZIndex = 2 })
            return
        end
        if activeTab > n then activeTab = 1 end
        local contentW = TAB_PAD * 2 + n * TAB_W + math.max(0, n - 1) * TAB_GAP
        local scroll = contentW > TAB_MAX
        local barW = math.min(contentW, TAB_MAX)
        local props = {
            Name = "TabBar", Size = UDim2.fromOffset(barW, 38), Position = UDim2.fromOffset(20, 104),
            BackgroundColor3 = C.Card, BorderSizePixel = 0, Visible = true, ZIndex = 2,
        }
        if scroll then
            props.ScrollingDirection = Enum.ScrollingDirection.X
            props.ScrollBarThickness = 0
            props.CanvasSize = UDim2.new(0, contentW, 0, 38)
            props.HorizontalScrollBarInset = Enum.ScrollBarInset.None
            props.VerticalScrollBarInset = Enum.ScrollBarInset.None
            tabbar = inst("ScrollingFrame", main, props)
        else
            tabbar = inst("Frame", main, props)
        end
        corner(tabbar, 19); stroke(tabbar, C.Edge, 1, 0)
        local active = math.min(activeTab, n)
        pill = inst("CanvasGroup", tabbar, { Name = "Pill", Size = UDim2.fromOffset(TAB_W, 30),
            Position = UDim2.fromOffset(TAB_PAD + (active - 1) * (TAB_W + TAB_GAP), 4),
            BackgroundColor3 = C.Sun, BorderSizePixel = 0, ZIndex = 3 })
        corner(pill, 15); grad(pill, C.Sun, C.Rose, 0); stroke(pill, C.Ink, 1, 0.15)
        pillSheen = inst("Frame", pill, { Name = "PillSheen", Size = UDim2.fromOffset(12, 46),
            Position = UDim2.fromOffset(-24, -8), Rotation = 18, BackgroundColor3 = C.Paper,
            BackgroundTransparency = 0.94, BorderSizePixel = 0, ZIndex = 4 })
        for i, tn in ipairs(tabNames) do
            local btn = inst("TextButton", tabbar, { Name = "Tab" .. i, Size = UDim2.fromOffset(TAB_W, 30),
                Position = UDim2.fromOffset(TAB_PAD + (i - 1) * (TAB_W + TAB_GAP), 4),
                BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 6 })
            local tt = label(btn, tn, 11, i == active and C.Paper or C.Ink, true, Enum.TextXAlignment.Center)
            tt.Size = UDim2.new(1, 0, 1, 0); tt.ZIndex = Z_OFFSET + 5
            local tsc = inst("UIScale", tt, { Scale = 1 })
            tabBtns[i] = { btn = btn, txt = tt, scale = tsc }
            btn.MouseButton1Click:Connect(function() selectTab(i) end)
        end
    end
    buildTabBar()
    self.GetTabBar = function() return tabbar end

    local GAUGE_N = 44
    local layoutAnim = {}

    local function mixCol(a, b, t)
        return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
    end

    local panelMode = "wide"
    updatePanel = function(instant)
        local curTab = self._tabs[activeTab]
        local curH = nil
        if curTab and curTab._gauge and curTab._gaugeShown then curH = curTab._gauge end
        local curG = curH and curH._obj or nil
        local hasPanel = curG ~= nil
        local bx, bw = 20, 600
        if hasPanel then bx, bw = 232, 388 end
        if instant then
            panelMode = hasPanel and "narrow" or "wide"
            body.Position = UDim2.fromOffset(bx, 152)
            body.Size = UDim2.fromOffset(bw, 310)
            for _, tb in ipairs(self._tabs) do
                local h = tb._gauge
                if h then
                    local on = (h == curH)
                    h._obj.Visible = on
                    h._obj.Position = UDim2.fromOffset(20, 152)
                    h._obj.GroupTransparency = on and 0 or 1
                    h._stroke.Transparency = on and 0 or 1
                end
            end
            return
        end
        local leaving = false
        for _, tb in ipairs(self._tabs) do
            local h = tb._gauge
            if h and h._obj ~= curG and h._obj.Visible and h._obj.GroupTransparency < 0.999 then
                leaving = true
            end
        end
        if hasPanel then
            if panelMode ~= "narrow" then
                play(layoutAnim, "bodyPos", body, 0.14, { Position = UDim2.fromOffset(bx, 152) },
                    Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                play(layoutAnim, "bodySize", body, 0.14, { Size = UDim2.fromOffset(bw, 310) },
                    Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            end
            panelMode = "narrow"
        else
            if panelMode == "narrow" then
                play(layoutAnim, "bodyPos", body, 0.26, { Position = UDim2.fromOffset(bx, 152) },
                    Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0.05)
                play(layoutAnim, "bodySize", body, 0.26, { Size = UDim2.fromOffset(bw, 310) },
                    Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0.05)
            end
            panelMode = "wide"
        end
        local inDelay = leaving and 0.07 or 0.015
        for _, tb in ipairs(self._tabs) do
            local h = tb._gauge
            local g = h and h._obj
            if g then
                if g == curG then
                    local fresh = (not g.Visible) or g.GroupTransparency > 0.999
                    if fresh then
                        g.Visible = true
                        g.Position = UDim2.fromOffset(-16, 152)
                        g.GroupTransparency = 1
                        h._stroke.Transparency = 1
                    end
                    play(h._anim, "show", g, 0.28, { Position = UDim2.fromOffset(20, 152) },
                        Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, inDelay)
                    play(h._anim, "fade", g, 0.15, { GroupTransparency = 0 },
                        Enum.EasingStyle.Quart, Enum.EasingDirection.Out, inDelay + 0.025)
                    play(h._anim, "stroke", h._stroke, 0.26, { Transparency = 0 },
                        Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, inDelay)
                    if fresh and h._intro then h:_intro(inDelay + 0.05) end
                elseif g.Visible then
                    local myH = h
                    local tw = play(h._anim, "show", g, 0.16, { Position = UDim2.fromOffset(-12, 152) },
                        Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                    play(h._anim, "fade", g, 0.16, { GroupTransparency = 1 },
                        Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                    play(h._anim, "stroke", h._stroke, 0.16, { Transparency = 1 },
                        Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                    tw.Completed:Connect(function()
                        local showNow = false
                        local nowTab = self._tabs[activeTab]
                        if nowTab and nowTab._gauge == myH and myH._tab._gaugeShown then showNow = true end
                        if not showNow and g.GroupTransparency > 0.999 then g.Visible = false end
                    end)
                end
            end
        end
    end

    local function resolveStatColor(spec, pct)
        if typeof(spec) == "Color3" then return spec end
        if type(spec) == "function" then
            local ok, c = pcall(spec, pct)
            if ok and typeof(c) == "Color3" then return c end
        elseif type(spec) == "table" then
            local chosen = nil
            for _, stop in ipairs(spec) do
                if type(stop) == "table" and typeof(stop[2]) == "Color3" then
                    chosen = stop[2]
                    if pct <= (tonumber(stop[1]) or 1) then break end
                end
            end
            if chosen then return chosen end
        end
        return C.Mint
    end
    local function sameCol(a, b)
        return a ~= nil and b ~= nil and math.abs(a.R - b.R) < 0.002
            and math.abs(a.G - b.G) < 0.002 and math.abs(a.B - b.B) < 0.002
    end
    local function statIndex(h, key)
        local n = tonumber(key)
        if n and h._stats[n] then return n end
        if type(key) == "string" then
            local q = string.lower(key)
            for i = 1, 2 do
                if string.lower(tostring(h._stats[i][1])) == q then return i end
            end
        end
        return nil
    end
    local function applyOneStat(h, i, instant, base)
        local ref = h.Refs.stats[i]
        local entry = h._stats[i]
        local pct = math.max(0, math.min(1, tonumber(entry[2]) or 0))
        local col = resolveStatColor(entry[3], pct)
        h._statCol[i] = col
        retagProp(ref.fill, "BackgroundColor3", col)
        ref.name.Text = tostring(entry[1])
        if instant then
            ref.fill.Size = UDim2.fromScale(pct, 1)
            ref.fill.BackgroundColor3 = col
            ref.sheen.Position = UDim2.fromOffset(-16, -4)
            ref.sheen.BackgroundTransparency = 0.9
            ref.tip.Size = UDim2.fromOffset(3, 6)
            ref.tip.BackgroundTransparency = 0.45
            ref.name.TextColor3 = C.Ink
            return
        end
        local d = base or 0
        play(h, "stat" .. i, ref.fill, 0.36, { Size = UDim2.fromScale(pct, 1) },
            Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, d)
        if not sameCol(ref.fill.BackgroundColor3, col) then
            play(h, "statCol" .. i, ref.fill, 0.30, { BackgroundColor3 = col },
                Enum.EasingStyle.Quad, Enum.EasingDirection.Out, d)
        end
        ref.sheen.Position = UDim2.fromOffset(-16, -4)
        ref.sheen.BackgroundTransparency = 0.4
        play(h, "sheen" .. i, ref.sheen, 0.48, {
            Position = UDim2.new(1, 10, 0, -4), BackgroundTransparency = 0.88,
        }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, d + 0.10)
        ref.tip.Size = UDim2.fromOffset(5, 6)
        ref.tip.BackgroundTransparency = 0.2
        play(h, "tip" .. i, ref.tip, 0.34, {
            Size = UDim2.fromOffset(3, 6), BackgroundTransparency = 0.45,
        }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, d + 0.08)
        ref.name.TextColor3 = col
        play(h, "statLbl" .. i, ref.name, 0.42, { TextColor3 = C.Ink },
            Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, d + 0.08)
    end
    local function applyGaugeStats(h, t, instant, base)
        if type(t) ~= "table" then return end
        base = base or 0
        for i = 1, 2 do
            local d = t[i]
            if type(d) == "table" then
                if d[1] ~= nil then h._stats[i][1] = d[1] end
                if d[2] ~= nil then h._stats[i][2] = d[2] end
                if d[3] ~= nil then h._stats[i][3] = d[3]; h._statDefaults[i] = d[3] end
            end
        end
        for i = 1, 2 do applyOneStat(h, i, instant, base + (i - 1) * 0.05) end
    end

    local function makeGauge(tab, o)
        o = o or {}
        local gauge = inst("CanvasGroup", main, { Name = "Gauge", Size = UDim2.fromOffset(196, 310),
            Position = UDim2.fromOffset(20, 152), BackgroundColor3 = C.Card, BorderSizePixel = 0,
            Visible = false, GroupTransparency = 1, ZIndex = 3 })
        corner(gauge, 16)
        local gStroke = stroke(gauge, C.Edge, 2, 0)
        gStroke.Transparency = 1
        local lh = label(gauge, tostring(o.Title or "SYSTEM STATUS"), 11, C.Ink, true)
        lh.Position = UDim2.fromOffset(14, 12); lh.Size = UDim2.fromOffset(164, 18); lh.ZIndex = Z_OFFSET + 3
        inst("Frame", gauge, { Size = UDim2.fromOffset(168, 1), Position = UDim2.fromOffset(14, 34),
            BackgroundColor3 = C.Edge, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 3 })
        local ring = inst("Frame", gauge, { Size = UDim2.fromOffset(140, 140), Position = UDim2.fromOffset(28, 48),
            BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3 })
        local ringIn = inst("Frame", ring, { Size = UDim2.fromOffset(100, 100), Position = UDim2.fromOffset(20, 20),
            BackgroundColor3 = C.Card, BorderSizePixel = 0, ZIndex = 5 })
        corner(ringIn, 50)
        local gv = label(ringIn, tostring(o.Value ~= nil and o.Value or 60), 32, C.Ink, true,
            Enum.TextXAlignment.Center, FONT_D)
        gv.Size = UDim2.new(1, 0, 0.62, 0); gv.Position = UDim2.new(0.5, 0, 0.39, 0)
        gv.AnchorPoint = Vector2.new(0.5, 0.5); gv.ZIndex = Z_OFFSET + 6
        local gvScale = inst("UIScale", gv, { Scale = 1 })
        local gl = label(ringIn, tostring(o.Label or "FPS"), 9, C.Rose, true, Enum.TextXAlignment.Center)
        gl.Size = UDim2.new(1, 0, 0.28, 0); gl.Position = UDim2.new(0, 0, 0.60, 0); gl.ZIndex = Z_OFFSET + 6
        local ticks, tickCols = {}, {}
        for i = 1, GAUGE_N do
            local a = (i - 1) / GAUGE_N * math.pi * 2
            local tk = inst("Frame", ring, { Name = "Tick" .. i, Size = UDim2.fromOffset(4, 10), AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset(70 + math.sin(a) * 59, 70 - math.cos(a) * 59),
                Rotation = math.deg(a), BackgroundColor3 = C.Edge, BackgroundTransparency = 0.55,
                BorderSizePixel = 0, ZIndex = 4 })
            corner(tk, 2)
            ticks[i] = tk
            tickCols[i] = mixCol(C.Sun, C.Rose, (i - 1) / math.max(1, GAUGE_N - 1))
        end
        local stats = { { "FPS", 0.86, C.Sun }, { "PING", 0.42, C.Mint } }
        local refs = { title = lh, value = gv, label = gl, footer = nil, stats = {}, ticks = ticks, tickCols = tickCols }
        for i = 1, 2 do
            local y = 206 + (i - 1) * 38
            local sl = label(gauge, stats[i][1], 10, C.Ink, true)
            sl.Position = UDim2.fromOffset(14, y); sl.Size = UDim2.fromOffset(60, 16); sl.ZIndex = Z_OFFSET + 4
            local st = inst("Frame", gauge, { Size = UDim2.fromOffset(168, 6), Position = UDim2.fromOffset(14, y + 18),
                BackgroundColor3 = C.Edge, BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 4 })
            corner(st, 3)
            local sf = inst("CanvasGroup", st, { Name = "StatFill", Size = UDim2.fromScale(0, 1),
                BackgroundColor3 = stats[i][3], BorderSizePixel = 0, ZIndex = 5 })
            corner(sf, 3)
            local sh = inst("Frame", sf, { Name = "StatSheen", Size = UDim2.fromOffset(8, 14),
                Position = UDim2.fromOffset(-16, -4), Rotation = 18, BackgroundColor3 = C.Paper,
                BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 6 })
            local tip = inst("Frame", sf, { Name = "StatTip", Size = UDim2.fromOffset(3, 6),
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                BackgroundColor3 = C.Paper, BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 7 })
            corner(tip, 2)
            refs.stats[i] = { name = sl, fill = sf, sheen = sh, tip = tip }
        end
        local lf = label(gauge, tostring(o.Footer or "1978 EDITION · ANALOG"), 8, C.Muted, false)
        lf.Position = UDim2.fromOffset(14, 284); lf.Size = UDim2.fromOffset(170, 16); lf.ZIndex = Z_OFFSET + 4
        refs.footer = lf
        local h = { _kind = "Gauge", Value = 60, Min = o.Min or 0, Max = o.Max or 100,
            _tab = tab, _obj = gauge, _stroke = gStroke, _anim = {}, _tickAnim = {}, _themeAnim = {}, _lit = -1,
            Refs = refs, _stats = stats, _statDefaults = { stats[1][3], stats[2][3] },
            _statCol = { resolveStatColor(stats[1][3], stats[1][2]), resolveStatColor(stats[2][3], stats[2][2]) } }
        function h:_paint(pct, instant)
            local active = math.floor(math.max(0, math.min(1, pct)) * GAUGE_N + 0.5)
            local prev = self._lit
            self._pct = pct
            if prev == active and not instant then return end
            for i = 1, GAUGE_N do
                local tk = ticks[i]
                if i <= active then
                    tk.BackgroundColor3 = tickCols[i]
                    retagProp(tk, "BackgroundColor3", tickCols[i])
                    tk.BackgroundTransparency = 0
                    if instant then
                        tk.Size = UDim2.fromOffset(4, 10)
                    elseif i > prev then
                        tk.Size = UDim2.fromOffset(3, 6)
                        local d = math.min(0.16, (i - math.max(1, prev + 1)) * 0.012)
                        play(self._tickAnim, i, tk, 0.28, { Size = UDim2.fromOffset(4, 10) },
                            Enum.EasingStyle.Back, Enum.EasingDirection.Out, d)
                    end
                else
                    tk.BackgroundColor3 = C.Edge
                    retagProp(tk, "BackgroundColor3", C.Edge)
                    tk.BackgroundTransparency = 0.55
                    if instant then
                        tk.Size = UDim2.fromOffset(4, 10)
                    elseif i <= prev then
                        tk.Size = UDim2.fromOffset(5, 11)
                        play(self._tickAnim, i, tk, 0.18, { Size = UDim2.fromOffset(4, 10) },
                            Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    end
                end
            end
            self._lit = active
        end
        function h:_retint(remap, anim)
            for i = 1, GAUGE_N do
                tickCols[i] = mixCol(C.Sun, C.Rose, (i - 1) / math.max(1, GAUGE_N - 1))
            end
            local pct = self._pct or 0
            local active = math.floor(math.max(0, math.min(1, pct)) * GAUGE_N + 0.5)
            for i = 1, GAUGE_N do
                if i <= active then
                    local tk = ticks[i]
                    if anim then
                        play(self._themeAnim, "tick" .. i, tk, 0.32, { BackgroundColor3 = tickCols[i] },
                            Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0.04 + i * 0.004)
                    else
                        tk.BackgroundColor3 = tickCols[i]
                    end
                    retagProp(tk, "BackgroundColor3", tickCols[i])
                end
            end
            for i = 1, 2 do
                local d = self._statDefaults[i]
                if d ~= nil then
                    local nc = remap and remap(d) or d
                    self._statDefaults[i] = nc
                    if sameCol(self._stats[i][3], d) then self._stats[i][3] = nc end
                end
                local col = resolveStatColor(self._stats[i][3], self._stats[i][2])
                self._statCol[i] = col
                retagProp(refs.stats[i].fill, "BackgroundColor3", col)
            end
        end
        function h:_intro(delay)
            delay = delay or 0
            local active = math.max(0, math.min(GAUGE_N, self._lit < 0 and 0 or self._lit))
            for i = 1, active do
                local tk = ticks[i]
                tk.Size = UDim2.fromOffset(2, 5)
                play(self._tickAnim, i, tk, 0.30, { Size = UDim2.fromOffset(4, 10) },
                    Enum.EasingStyle.Back, Enum.EasingDirection.Out, delay + 0.03 + i * 0.006)
            end
            gvScale.Scale = 0.78
            play(self, "_introNum", gvScale, 0.36, { Scale = 1 },
                Enum.EasingStyle.Back, Enum.EasingDirection.Out, delay + 0.08)
            for i = 1, 2 do
                local ref = refs.stats[i]
                local pct = math.max(0, math.min(1, self._stats[i][2] or 0))
                local col = resolveStatColor(self._stats[i][3], pct)
                local d = delay + 0.05 + (i - 1) * 0.04
                ref.fill.Size = UDim2.fromScale(0, 1)
                ref.fill.BackgroundColor3 = col
                self._statCol[i] = col
                ref.name.TextColor3 = col
                play(self, "introBar" .. i, ref.fill, 0.34, { Size = UDim2.fromScale(pct, 1) },
                    Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, d)
                play(self, "introLbl" .. i, ref.name, 0.34, { TextColor3 = C.Ink },
                    Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, d + 0.05)
                ref.tip.Size = UDim2.fromOffset(5, 6)
                ref.tip.BackgroundTransparency = 0.2
                play(self, "introTip" .. i, ref.tip, 0.30, {
                    Size = UDim2.fromOffset(3, 6), BackgroundTransparency = 0.45,
                }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, d + 0.04)
            end
        end
        function h:SetValue(v, instant)
            local n = tonumber(v)
            if n == nil then n = self.Value end
            local changed = (n ~= self.Value)
            self.Value = n
            local show = (n == math.floor(n)) and math.floor(n) or (math.floor(n * 10 + 0.5) / 10)
            refs.value.Text = tostring(show)
            local span = math.max(0.0001, (self.Max or 100) - (self.Min or 0))
            self:_paint((n - (self.Min or 0)) / span, instant)
            if instant then
                gvScale.Scale = 1
            elseif changed then
                play(self, "_numPop", gvScale, 0.10, { Scale = 1.12 },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                play(self, "_numSettle", gvScale, 0.34, { Scale = 1 },
                    Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.10)
            end
        end
        h.Set = h.SetValue
        function h:Get() return self.Value end
        h.GetValue = h.Get
        function h:SetTitle(s) refs.title.Text = tostring(s) end
        function h:SetLabel(s) refs.label.Text = tostring(s) end
        function h:SetFooter(s) refs.footer.Text = tostring(s) end
        function h:SetStats(t, instant) applyGaugeStats(self, t, instant) end
        function h:GetStat(key)
            local i = statIndex(self, key)
            if not i then return nil end
            return { name = self._stats[i][1], ratio = self._stats[i][2], color = self._statCol[i] }
        end
        function h:SetStat(key, value, color, instant)
            local i = statIndex(self, key)
            if not i then return nil end
            if value ~= nil then self._stats[i][2] = value end
            if color ~= nil then self._stats[i][3] = color end
            applyOneStat(self, i, instant)
            return self:GetStat(i)
        end
        function h:SetStatColor(key, color, instant)
            local i = statIndex(self, key)
            if not i then return nil end
            self._stats[i][3] = (color == nil) and self._statDefaults[i] or color
            if color == nil then
                local pct = math.max(0, math.min(1, tonumber(self._stats[i][2]) or 0))
                local col = resolveStatColor(self._stats[i][3], pct)
                self._statCol[i] = col
                if instant then
                    self.Refs.stats[i].fill.BackgroundColor3 = col
                else
                    play(self, "statCol" .. i, self.Refs.stats[i].fill, 0.30,
                        { BackgroundColor3 = col }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                end
            else
                applyOneStat(self, i, instant)
            end
            return self:GetStat(i)
        end
        function h:SetRange(mn, mx)
            if mn ~= nil then self.Min = mn end
            if mx ~= nil then self.Max = mx end
            self:SetValue(self.Value, true)
        end
        function h:SetVisible(b)
            tab._gaugeShown = b and true or false
            if tab._idx == activeTab then updatePanel(false) end
        end
        h.Show = function(t) t:SetVisible(true) end
        h.Hide = function(t) t:SetVisible(false) end
        h.IsVisible = function() return tab._gaugeShown end
        h:SetValue(o.Value ~= nil and o.Value or 60, true)
        applyGaugeStats(h, o.Stats, true)
        self._themeHooks[#self._themeHooks + 1] = function(remap, anim) h:_retint(remap, anim) end
        return h
    end

    local function applyGaugeOptions(h, o)
        if o.Min ~= nil then h.Min = o.Min end
        if o.Max ~= nil then h.Max = o.Max end
        if o.Title ~= nil then h:SetTitle(o.Title) end
        if o.Label ~= nil then h:SetLabel(o.Label) end
        if o.Footer ~= nil then h:SetFooter(o.Footer) end
        if o.Stats ~= nil then h:SetStats(o.Stats) end
        if o.Value ~= nil then h:SetValue(o.Value, true) end
    end

    function self:AddTab(name, icon)
        local key = tostring(name or "TAB"):upper()
        local found = false
        for _, tn in ipairs(tabNames) do if tn == key then found = true break end end
        if not found then tabNames[#tabNames + 1] = key end
        local idx = #self._tabs + 1
        local page = inst("Frame", body, { Name = "Page" .. idx, Size = UDim2.new(1, 0, 0, 4),
            Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
            Visible = idx == activeTab, ZIndex = 2 })
        inst("UIListLayout", page, { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder })
        self._pages[idx] = page
        self._pageH[idx] = 4
        self._pageAcc[idx] = 4
        local tab = { _win = self, _name = name, _idx = idx, _page = page }
        function tab:AddToggle(o) return self._win:_row("Toggle", o, self) end
        function tab:AddButton(o) return self._win:_row("Button", o, self) end
        function tab:AddSlider(o) return self._win:_row("Slider", o, self) end
        function tab:AddDropdown(o) return self._win:_row("Dropdown", o, self) end
        function tab:AddInput(o) return self._win:_row("Input", o, self) end
        function tab:AddParagraph(o) return self._win:_row("Paragraph", o, self) end
        function tab:AddColorPicker(o) return self._win:_row("ColorPicker", o, self) end
        function tab:AddGauge(o)
            o = o or {}
            if not self._gauge then
                self._gaugeShown = true
                self._gauge = makeGauge(self, o)
            else
                applyGaugeOptions(self._gauge, o)
            end
            if self._idx == activeTab then updatePanel(false) end
            return self._gauge
        end
        table.insert(self._tabs, tab)
        if not found then buildTabBar() end
        return tab
    end

    local function sameCol(a, b)
        return a and b and math.abs(a.R - b.R) < 0.01 and math.abs(a.G - b.G) < 0.01 and math.abs(a.B - b.B) < 0.01
    end

    function self:_row(kind, o, tab)
        o = o or {}
        self._rows = self._rows + 1
        local rowh = o.RowHeight or (kind == "Paragraph" and 56 or 44)
        local tabObj = tab or self._tabs[activeTab]
        local tabIdx = tabObj and tabObj._idx or activeTab
        local page = tabObj and tabObj._page or self._pages[activeTab] or self.body
        local accentFrom = o.Accent or C.Sun
        local accentTo = o.AccentTo or C.Rose
        local accentW = o.AccentWidth or 5
        local card = inst("CanvasGroup", page, { Size = UDim2.new(1, -4, 0, rowh),
            BackgroundColor3 = o.Background or C.Card, BorderSizePixel = 0,
            Visible = o.Visible ~= false, LayoutOrder = self._rows, ZIndex = 2 })
        corner(card, o.Radius or 10)
        local cardStroke = stroke(card, o.BorderColor or C.Edge, 1, 0)
        local accent = inst("Frame", card, { Size = UDim2.fromOffset(accentW, rowh + 10), Position = UDim2.fromOffset(0, -5),
            BackgroundColor3 = accentFrom, BorderSizePixel = 0, ZIndex = 3 })
        corner(accent, 2); grad(accent, accentFrom, accentTo, 90)
        local obj = { Value = o.Default, _kind = kind, _cb = o.Callback, _configKey = o.ConfigKey,
            _card = card, _stroke = cardStroke, _tabIdx = tabIdx, _userVisible = o.Visible ~= false,
            _accent = accent, _accentW = accentW, _accentH = rowh + 10,
            _scale = inst("UIScale", card, { Scale = 1 }) }
        local tx = label(card, o.Title or kind, 14, C.Ink, true)
        tx.Position = UDim2.fromOffset(15, 5); tx.Size = UDim2.fromOffset(230, 20); tx.ZIndex = Z_OFFSET + 3
        local sub = label(card, o.Info or o.Desc or "Solaris module", 10, C.Muted, false)
        sub.Position = UDim2.fromOffset(15, 26); sub.Size = UDim2.fromOffset(230, 16); sub.ZIndex = Z_OFFSET + 3
        if kind == "Slider" then sub.Visible = false end
        local function emit(v)
            obj.Value = v
            if obj._configKey then self._config[obj._configKey] = v end
            if type(obj._cb) == "function" then obj._cb(v) end
        end
        if obj._configKey then self._config[obj._configKey] = obj.Value end
        function obj:SetTitle(s) tx.Text = tostring(s) end
        function obj:SetInfo(s) sub.Text = tostring(s) end
        function obj:SetCallback(fn) self._cb = fn end
        function obj:SetVisible(b)
            self._userVisible = b and true or false
            card.Visible = self._userVisible
        end
        function obj:SetDisabled(b)
            for _, c in ipairs(card:GetChildren()) do
                if c:IsA("GuiButton") then c.Active = not b end
            end
        end
        function obj:Get() return self.Value end
        obj.Set = function(self, v) self:SetValue(v) end
        table.insert(self._rowsList, obj)

        self._pageAcc[tabIdx] = (self._pageAcc[tabIdx] or 4) + rowh + 5
        local ph = math.max(4, self._pageAcc[tabIdx] - 3)
        self._pageH[tabIdx] = ph
        if tabObj and tabObj._page then tabObj._page.Size = UDim2.new(1, 0, 0, ph) end
        if tabIdx == activeTab then body.CanvasSize = UDim2.new(0, 0, 0, ph) end

        if kind == "Toggle" then
            local on = o.Default and true or false
            local track = inst("TextButton", card, { Name = "Toggle", Size = UDim2.fromOffset(54, 26), Position = UDim2.new(1, -68, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.Edge, BackgroundTransparency = 0.45,
                BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 3 })
            corner(track, 13)
            local glow = inst("Frame", track, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = accentFrom,
                BackgroundTransparency = on and 0 or 1, BorderSizePixel = 0, ZIndex = 3 })
            corner(glow, 13); grad(glow, accentFrom, accentTo, 0)
            local knob = inst("Frame", track, { Name = "Knob", Size = UDim2.fromOffset(20, 20),
                Position = UDim2.new(on and 1 or 0, on and -23 or 3, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 5 })
            corner(knob, 10)
            local knobGrip = inst("Frame", knob, { Name = "KnobGrip", Size = UDim2.fromOffset(2, 8),
                Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = C.Ink, BorderSizePixel = 0, ZIndex = 6 })
            corner(knobGrip, 1)
            local function targetPos(v) return UDim2.new(v and 1 or 0, v and -23 or 3, 0.5, 0) end
            function obj:SetValue(v, instant)
                on = v and true or false
                self.Value = on
                if instant then
                    knob.Position = targetPos(on)
                    knob.Size = UDim2.fromOffset(20, 20)
                    glow.BackgroundTransparency = on and 0 or 1
                else
                    play(obj, "_knobTw", knob, 0.22, { Position = targetPos(on) },
                        Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                    play(obj, "_knobSquash", knob, 0.09, { Size = UDim2.fromOffset(23, 18) },
                        Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    play(obj, "_knobSettle", knob, 0.22, { Size = UDim2.fromOffset(20, 20) },
                        Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.09)
                    play(obj, "_glowTw", glow, 0.18, { BackgroundTransparency = on and 0 or 1 })
                end
                if self._configKey then self._win._config[self._configKey] = on end
            end
            obj._win = self
            track.MouseButton1Click:Connect(function()
                obj:SetValue(not on)
                emit(on)
            end)
        elseif kind == "Button" then
            local bw = o.ButtonWidth or 120
            local basePos = UDim2.new(1, -bw - 14, 0.5, 0)
            local bBg = inst("Frame", card, { Name = "ButtonBg", Size = UDim2.fromOffset(bw, 30), Position = basePos,
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = accentFrom, BorderSizePixel = 0, ZIndex = 3 })
            corner(bBg, 15); grad(bBg, accentFrom, accentTo, 0)
            local bStroke = stroke(bBg, C.Ink, 1, 0.2)
            local bClip = inst("CanvasGroup", bBg, { Name = "ButtonClip", Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3 })
            corner(bClip, 15)
            local bSheen = inst("Frame", bClip, { Name = "Sheen", Size = UDim2.fromOffset(14, 46),
                Position = UDim2.fromOffset(-26, -8), Rotation = 18, BackgroundColor3 = C.Paper,
                BackgroundTransparency = 0.84, BorderSizePixel = 0, ZIndex = 3 })
            local bTxt = label(card, o.ButtonText or "LAUNCH", 12, C.Paper, true, Enum.TextXAlignment.Center, FONT_D)
            bTxt.Size = UDim2.fromOffset(bw, 30); bTxt.Position = basePos
            bTxt.AnchorPoint = Vector2.new(0, 0.5); bTxt.ZIndex = Z_OFFSET + 5
            local b = inst("TextButton", card, { Name = "Button", Size = UDim2.fromOffset(bw, 30), Position = basePos,
                AnchorPoint = Vector2.new(0, 0.5), BackgroundTransparency = 1, BorderSizePixel = 0,
                Text = "", AutoButtonColor = false, ZIndex = 4 })
            local function sweepSheen()
                bSheen.Position = UDim2.fromOffset(-26, -8)
                play(obj, "_btnSheen", bSheen, 0.42, { Position = UDim2.fromOffset(bw + 20, -8) },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            end
            function obj:SetText(s) bTxt.Text = tostring(s) end
            function obj:SetValue(v) bTxt.Text = tostring(v); self.Value = v end
            b.MouseEnter:Connect(function()
                local p = UDim2.new(1, -bw - 14, 0.5, -1)
                play(obj, "_btnHover", bBg, 0.14, { Position = p },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                play(obj, "_btnHoverTxt", bTxt, 0.14, { Position = p },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                play(obj, "_btnStrokeTw", bStroke, 0.14, { Transparency = 0 })
                sweepSheen()
            end)
            b.MouseLeave:Connect(function()
                play(obj, "_btnHover", bBg, 0.16, { Position = basePos },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                play(obj, "_btnHoverTxt", bTxt, 0.16, { Position = basePos },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                play(obj, "_btnStrokeTw", bStroke, 0.16, { Transparency = 0.2 })
            end)
            b.MouseButton1Down:Connect(function()
                local p = UDim2.new(1, -bw - 14, 0.5, 2)
                play(obj, "_btnTw", bBg, 0.07, {
                    Position = p, Size = UDim2.fromOffset(bw - 4, 28),
                }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                play(obj, "_btnTxtTw", bTxt, 0.07, { Position = UDim2.new(1, -bw - 14, 0.5, 3) })
            end)
            b.MouseButton1Up:Connect(function()
                play(obj, "_btnTw", bBg, 0.28, {
                    Position = basePos, Size = UDim2.fromOffset(bw, 30),
                }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                play(obj, "_btnTxtTw", bTxt, 0.28, { Position = basePos },
                    Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            end)
            b.MouseButton1Click:Connect(function() sweepSheen(); emit(obj.Value) end)
        elseif kind == "Slider" then
            local minV, maxV, stepV = o.Min or 0, o.Max or 100, o.Step or 0
            local curV = math.max(minV, math.min(maxV, o.Default or minV))
            local track = inst("Frame", card, { Name = "Track", Size = UDim2.new(1, -30, 0, 8), Position = UDim2.fromOffset(15, 30),
                BackgroundColor3 = C.Edge, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 3 })
            corner(track, 4)
            local fill = inst("Frame", track, { Size = UDim2.fromScale(0, 1),
                BackgroundColor3 = accentFrom, BorderSizePixel = 0, ZIndex = 4 })
            corner(fill, 4); grad(fill, accentFrom, accentTo, 0)
            local knob = inst("Frame", track, { Name = "Knob", Size = UDim2.fromOffset(6, 18),
                Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = C.Ink, BorderSizePixel = 0, ZIndex = 6 })
            corner(knob, 3)
            local knobGrip = inst("Frame", knob, { Name = "KnobGrip", Size = UDim2.fromOffset(2, 8),
                Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 7 })
            corner(knobGrip, 1)
            local valTx = inst("TextLabel", card, { Size = UDim2.fromOffset(60, 20), Position = UDim2.new(1, -70, 0, 4),
                BackgroundTransparency = 1, Text = tostring(curV), TextSize = 14, Font = FONT_D,
                TextColor3 = accentTo, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3 })
            local function pctOf(v)
                return math.max(0, math.min(1, (v - minV) / math.max(0.0001, maxV - minV)))
            end
            local pct0 = pctOf(curV)
            fill.Size = UDim2.fromScale(pct0, 1)
            knob.Position = UDim2.new(pct0, 0, 0.5, 0)
            local function sync(instant, dur)
                local pct = pctOf(curV)
                valTx.Text = tostring(math.floor(curV * 100 + 0.5) / 100)
                if instant then
                    fill.Size = UDim2.fromScale(pct, 1)
                    knob.Position = UDim2.new(pct, 0, 0.5, 0)
                else
                    local d = dur or 0.24
                    play(obj, "_fillTw", fill, d, { Size = UDim2.fromScale(pct, 1) },
                        Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                    play(obj, "_knobTw", knob, d, { Position = UDim2.new(pct, 0, 0.5, 0) },
                        Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                end
            end
            function obj:SetMinMax(mn, mx) minV, maxV = mn, mx; self:SetValue(curV, true) end
            function obj:SetValue(v, instant, dur)
                curV = math.max(minV, math.min(maxV, tonumber(v) or minV))
                self.Value = curV
                sync(instant, dur)
                if self._configKey then self._win._config[self._configKey] = curV end
            end
            obj._win = self
            local hit = inst("TextButton", card, { Name = "SliderHit", Size = UDim2.new(1, -30, 0, 22), Position = UDim2.fromOffset(15, 23),
                BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 5 })
            local dragging = false
            local function pick(input)
                local ax = track.AbsolutePosition.X
                local aw = math.max(1, track.AbsoluteSize.X)
                local p = math.max(0, math.min(1, (input.Position.X - ax) / aw))
                local v = minV + p * (maxV - minV)
                if stepV > 0 then v = minV + math.floor((v - minV) / stepV + 0.5) * stepV end
                obj:SetValue(v, false, 0.09)
                emit(curV)
            end
            hit.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    play(obj, "_knobSizeTw", knob, 0.12, { Size = UDim2.fromOffset(8, 20) },
                        Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    pick(input)
                end
            end)
            uis.InputChanged:Connect(function(input)
                if not dragging then return end
                if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                    pick(input)
                end
            end)
            uis.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    if dragging then
                        dragging = false
                        play(obj, "_knobSizeTw", knob, 0.2, { Size = UDim2.fromOffset(6, 18) },
                            Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                    end
                end
            end)
        elseif kind == "Dropdown" then
            local options = {}
            for i, v in ipairs(o.Options or { "Default" }) do options[i] = v end
            local curV = o.Default or options[1] or "Select"
            local capBtn = inst("TextButton", card, { Name = "Dropdown", Size = UDim2.fromOffset(148, 28), Position = UDim2.new(1, -160, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.Paper, BorderSizePixel = 0,
                Text = "", AutoButtonColor = false, ZIndex = 3 })
            corner(capBtn, 14); stroke(capBtn, C.Edge, 1, 0)
            local cur = label(capBtn, tostring(curV), 12, C.Ink, true, Enum.TextXAlignment.Left)
            cur.Size = UDim2.new(1, -34, 1, 0); cur.Position = UDim2.fromOffset(14, 0); cur.ZIndex = Z_OFFSET + 4
            local arrow = inst("ImageLabel", capBtn, { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(1, -22, 0.5, -7),
                BackgroundTransparency = 1, ZIndex = 4 }); applyIcon(arrow, "chevron-down", accentTo)

            local MENU_W, ITEM_H, MENU_PAD, ITEM_GAP = 176, 28, 5, 2
            local menu = inst("CanvasGroup", main, { Name = "DropdownMenu", Size = UDim2.fromOffset(MENU_W, 0),
                Position = UDim2.fromOffset(0, 0), BackgroundColor3 = C.Card, BorderSizePixel = 0,
                GroupTransparency = 0, Visible = false, ZIndex = 60 })
            corner(menu, 12)
            local menuStroke = stroke(menu, C.Edge, 1, 0)
            local list = inst("ScrollingFrame", menu, { Name = "List", Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
                ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 61 })
            inst("UIListLayout", list, { Padding = UDim.new(0, ITEM_GAP), SortOrder = Enum.SortOrder.LayoutOrder })
            inst("UIPadding", list, { PaddingLeft = UDim.new(0, MENU_PAD), PaddingRight = UDim.new(0, MENU_PAD),
                PaddingTop = UDim.new(0, MENU_PAD), PaddingBottom = UDim.new(0, MENU_PAD) })
            local items = {}
            local closeMenu
            local menuState = {}
            local menuOpen = false
            local outsideConn = nil

            local function refreshItems()
                for _, it in ipairs(items) do
                    local sel = it.val == curV
                    if it.hover then pcall(function() it.hover:Cancel() end); it.hover = nil end
                    local tc = sel and C.Paper or C.Ink
                    it.lbl.TextColor3 = tc
                    retagProp(it.lbl, "TextColor3", tc)
                    it.dot.Visible = sel
                    it.btn.BackgroundTransparency = sel and 0 or 1
                end
            end

            local function buildItems()
                for _, ch in ipairs(list:GetChildren()) do
                    if ch:IsA("GuiButton") then ch:Destroy() end
                end
                items = {}
                for i, v in ipairs(options) do
                    local vv = v
                    local ib = inst("TextButton", list, { Name = "Option" .. i, Size = UDim2.new(1, 0, 0, ITEM_H),
                        LayoutOrder = i, BackgroundColor3 = C.Sun, BackgroundTransparency = 1,
                        BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 62 })
                    corner(ib, 8)
                    local txt = label(ib, tostring(vv), 12, C.Ink, true)
                    txt.Position = UDim2.fromOffset(12, 0); txt.Size = UDim2.new(1, -34, 1, 0); txt.ZIndex = Z_OFFSET + 63
                    local dot = inst("Frame", ib, { Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, -12, 0.5, 0),
                        BackgroundColor3 = C.Paper, BorderSizePixel = 0, Visible = false, ZIndex = 63 })
                    corner(dot, 3)
                    local it = { btn = ib, val = vv, lbl = txt, dot = dot }
                    items[i] = it
                    ib.MouseEnter:Connect(function()
                        if curV ~= vv then
                            it.hover = play(it, "hover", ib, 0.12, { BackgroundTransparency = 0.86 })
                        end
                    end)
                    ib.MouseLeave:Connect(function()
                        if curV ~= vv then
                            it.hover = play(it, "hover", ib, 0.12, { BackgroundTransparency = 1 })
                        end
                    end)
                    ib.MouseButton1Click:Connect(function()
                        obj:SetValue(vv)
                        emit(vv)
                        closeMenu()
                    end)
                end
                list.CanvasSize = UDim2.new(0, 0, 0,
                    MENU_PAD * 2 + #options * ITEM_H + math.max(0, #options - 1) * ITEM_GAP)
                refreshItems()
            end

            local function contentH()
                return MENU_PAD * 2 + math.max(1, #options) * ITEM_H + math.max(0, #options - 1) * ITEM_GAP
            end

            local function openMenu()
                if menuOpen then return end
                closeAllPopups(closeMenu)
                menuOpen = true
                local sc = mainScale.Scale
                local ox = (capBtn.AbsolutePosition.X + capBtn.AbsoluteSize.X - main.AbsolutePosition.X) / sc - MENU_W
                ox = math.max(8, math.min(ox, W - MENU_W - 8))
                local topY = (capBtn.AbsolutePosition.Y - main.AbsolutePosition.Y) / sc
                local botY = topY + capBtn.AbsoluteSize.Y / sc
                local below = (H - 16) - (botY + 4)
                local above = topY - 4 - 16
                local full = contentH()
                local usedH = math.min(full, math.max(72, below))
                local up = false
                if below < math.min(full, 130) and above > below then
                    up = true
                    usedH = math.min(full, math.max(72, above))
                end
                local finalY = up and (topY - 4 - usedH) or (botY + 4)
                local startY = up and (topY - 4) or (botY + 4)
                menuState.startY = startY
                menuState.ox = ox
                menu.Position = UDim2.fromOffset(ox, startY)
                menu.Size = UDim2.fromOffset(MENU_W, 1)
                menu.GroupTransparency = 0.25
                menuStroke.Transparency = 0.25
                menu.Visible = true
                play(menuState, "menu", menu, 0.2, {
                    Size = UDim2.fromOffset(MENU_W, usedH), Position = UDim2.fromOffset(ox, finalY), GroupTransparency = 0,
                }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                play(menuState, "menuStroke", menuStroke, 0.2, { Transparency = 0 },
                    Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                play(menuState, "arrow", arrow, 0.2, { Rotation = 180 }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                outsideConn = uis.InputBegan:Connect(function(input)
                    if not menuOpen then return end
                    local t = input and input.UserInputType
                    if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
                    local p = input.Position
                    if inRect(capBtn, p.X, p.Y) or inRect(menu, p.X, p.Y) then return end
                    closeMenu()
                end)
            end

            closeMenu = function(instant)
                if not menuOpen then return end
                menuOpen = false
                if outsideConn then pcall(function() outsideConn:Disconnect() end); outsideConn = nil end
                play(menuState, "arrow", arrow, 0.22, { Rotation = 0 }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                if instant then
                    menu.Visible = false
                    menu.GroupTransparency = 0
                    menuStroke.Transparency = 0
                    return
                end
                local t = play(menuState, "menu", menu, 0.26, {
                    Size = UDim2.fromOffset(MENU_W, 1),
                    Position = UDim2.fromOffset(menuState.ox or menu.Position.X.Offset, menuState.startY or menu.Position.Y.Offset),
                    GroupTransparency = 1,
                }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
                play(menuState, "menuStroke", menuStroke, 0.26, { Transparency = 1 },
                    Enum.EasingStyle.Quart, Enum.EasingDirection.In)
                t.Completed:Connect(function()
                    if not menuOpen then
                        menu.Visible = false
                        menu.GroupTransparency = 0
                        menuStroke.Transparency = 0
                    end
                end)
            end

            buildItems()
            table.insert(self._closePopups, closeMenu)

            function obj:SetOptions(t)
                options = {}
                for i, v in ipairs(t or {}) do options[i] = v end
                if #options == 0 then options[1] = "Default" end
                buildItems()
                self:SetValue(options[1], true)
                if menuOpen then closeMenu(true) end
            end
            function obj:SetValue(v, instant)
                curV = v
                self.Value = v
                cur.Text = tostring(v)
                refreshItems()
                if self._configKey then self._win._config[self._configKey] = v end
            end
            obj._win = self
            capBtn.MouseButton1Click:Connect(function()
                if menuOpen then closeMenu() else openMenu() end
            end)
        elseif kind == "Input" then
            local def = o.Default ~= nil and tostring(o.Default) or (o.Value ~= nil and tostring(o.Value) or "")
            local placeholder = o.Placeholder ~= nil and tostring(o.Placeholder)
                or (o.PlaceholderText ~= nil and tostring(o.PlaceholderText) or "Type here...")
            obj.Value = def
            local internal, focused, focusState = false, false, {}
            local field = inst("Frame", card, { Name = "InputField", Size = UDim2.fromOffset(148, 28),
                Position = UDim2.new(1, -160, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 3 })
            corner(field, 14)
            local fieldStroke = stroke(field, C.Edge, 1, 0)
            local box = inst("TextBox", card, { Name = "InputBox", Size = UDim2.fromOffset(124, 28),
                Position = UDim2.new(1, -148, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
                BackgroundTransparency = 1, BorderSizePixel = 0, Text = def,
                PlaceholderText = placeholder, PlaceholderColor3 = C.Muted, TextColor3 = C.Ink,
                TextSize = o.TextSize or 12, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center, ClearTextOnFocus = o.ClearTextOnFocus == true,
                MaxLength = o.MaxLength or 0, NumbersOnly = o.NumbersOnly == true,
                ReadOnly = o.ReadOnly == true, Active = o.Disabled ~= true, ZIndex = Z_OFFSET + 4 })
            local function setFocusVisual(on)
                focused = on
                local bg, bd = on and C.Card or C.Paper, on and C.Sun or C.Edge
                retagProp(field, "BackgroundColor3", bg)
                retagProp(fieldStroke, "Color", bd)
                play(focusState, "bg", field, 0.16, { BackgroundColor3 = bg },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                play(focusState, "st", fieldStroke, 0.16, { Color = bd },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                play(obj, "_focusAccent", accent, 0.22,
                    { Size = UDim2.fromOffset(accentW + (on and 3 or 0), rowh + 10) },
                    Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            end
            box.Focused:Connect(function()
                if not focused then setFocusVisual(true) end
            end)
            box.FocusLost:Connect(function()
                if focused then setFocusVisual(false) end
            end)
            box:GetPropertyChangedSignal("Text"):Connect(function()
                if internal then return end
                obj.Value = box.Text
                if obj._configKey then self._config[obj._configKey] = box.Text end
                emit(box.Text)
            end)
            function obj:SetValue(v, fire)
                local s = tostring(v == nil and "" or v)
                internal = true
                box.Text = s
                internal = false
                self.Value = s
                if self._configKey then self._win._config[self._configKey] = s end
                if fire then emit(s) end
            end
            obj.Set = function(self, v) self:SetValue(v) end
            function obj:SetPlaceholder(s)
                box.PlaceholderText = tostring(s == nil and "" or s)
            end
            function obj:SetDisabled(b)
                box.Active = not b
                for _, c in ipairs(card:GetChildren()) do
                    if c:IsA("GuiButton") then c.Active = not b end
                end
            end
            obj._win = self
        elseif kind == "Paragraph" then
            sub.Text = o.Text or ""
            sub.Size = UDim2.new(1, -32, 0, rowh - 28); sub.Position = UDim2.fromOffset(15, 26); sub.TextWrapped = true
            function obj:SetValue(v) self.Value = v; sub.Text = tostring(v) end
        elseif kind == "ColorPicker" then
            local curV = o.Default or accentFrom
            local sw = inst("TextButton", card, { Name = "Swatch", Size = UDim2.fromOffset(46, 26), Position = UDim2.new(1, -60, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = curV,
                BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 3 })
            corner(sw, 10); stroke(sw, C.Ink, 1.5, 0)
            local swClip = inst("CanvasGroup", sw, { Name = "SwatchClip", Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 4 })
            corner(swClip, 10)
            local swSheen = inst("Frame", swClip, { Name = "SwSheen", Size = UDim2.fromOffset(10, 34),
                Position = UDim2.fromOffset(-18, -4), Rotation = 18, BackgroundColor3 = C.Paper,
                BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 4 })
            function obj:SetValue(v, instant)
                curV = v
                self.Value = v
                if instant then sw.BackgroundColor3 = v
                else play(obj, "_swTw", sw, 0.28, { BackgroundColor3 = v }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out) end
                if self._configKey then self._win._config[self._configKey] = v end
            end
            sw.MouseEnter:Connect(function()
                play(obj, "_swHover", sw, 0.14, { Size = UDim2.fromOffset(48, 27) },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            end)
            sw.MouseLeave:Connect(function()
                play(obj, "_swHover", sw, 0.18, { Size = UDim2.fromOffset(46, 26) },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            end)
            sw.MouseButton1Down:Connect(function()
                play(obj, "_pressTw", sw, 0.07, { Size = UDim2.fromOffset(41, 23), Rotation = -3 },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            end)
            sw.MouseButton1Up:Connect(function()
                play(obj, "_pressTw", sw, 0.28, { Size = UDim2.fromOffset(46, 26), Rotation = 0 },
                    Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            end)
            obj._win = self
            sw.MouseButton1Click:Connect(function()
                local swatches = { C.Sun, C.Amber, C.Rose, C.Mint, C.Ink }
                local idx = 1
                for i, c in ipairs(swatches) do if sameCol(c, curV) then idx = i break end end
                idx = (idx % #swatches) + 1
                obj:SetValue(swatches[idx])
                swSheen.Position = UDim2.fromOffset(-18, -4)
                swSheen.BackgroundTransparency = 0.68
                play(obj, "_swSheen", swSheen, 0.34, {
                    Position = UDim2.fromOffset(62, -4), BackgroundTransparency = 0.9,
                }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                emit(curV)
            end)
        end
        initRowStrokes(obj)
        if o.Disabled then obj:SetDisabled(true) end
        return obj
    end

    local foot = inst("Frame", main, { Size = UDim2.fromOffset(600, 16), Position = UDim2.fromOffset(20, 468),
        BackgroundTransparency = 1, ZIndex = 2 })
    inst("Frame", foot, { Size = UDim2.fromOffset(600, 1), BackgroundColor3 = C.Edge, BackgroundTransparency = 0.4, BorderSizePixel = 0, ZIndex = 2 })
    local ft = label(foot, opts.Title or "SOLARIS", 9, C.Muted, true)
    ft.Position = UDim2.fromOffset(0, 3); ft.Size = UDim2.fromOffset(300, 12); ft.ZIndex = Z_OFFSET + 3
    local dot = inst("Frame", foot, { Size = UDim2.fromOffset(7, 7), Position = UDim2.new(1, -10, 0, 5),
        BackgroundColor3 = C.Mint, BorderSizePixel = 0, ZIndex = 3 }); corner(dot, 4)

    function self:ShowNotify(o)
        o = o or {}
        local nw = o.Width or 250
        local nh = 62
        local from = o.Accent or C.Sun
        local to = o.AccentTo or C.Rose
        local duration = o.Duration
        if duration == nil then duration = 3.6 end
        local custom = o.Position ~= nil
        local base = o.Position or UDim2.new(1, -nw - 26, 1, -84)
        local list = self._toasts
        if #list >= 4 then
            local old = list[1]
            if old and old.Dismiss then old.Dismiss(true) end
        end
        local toast = inst("CanvasGroup", gui, { Name = "Notify", Size = UDim2.fromOffset(nw, nh),
            Position = UDim2.fromOffset(base.X.Offset + 22, base.Y.Offset), BackgroundColor3 = o.Background or C.Card,
            BorderSizePixel = 0, GroupTransparency = 1, ZIndex = 20 })
        corner(toast, o.Radius or 14)
        local toastStroke = stroke(toast, from, 2, 0)
        toastStroke.Transparency = 1
        local accent = inst("Frame", toast, { Size = UDim2.fromOffset(o.AccentWidth or 5, 74), Position = UDim2.fromOffset(0, -6),
            BackgroundColor3 = from, BorderSizePixel = 0, ZIndex = 21 })
        corner(accent, 2); grad(accent, from, to, 90)
        local ni = inst("ImageLabel", toast, { Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(14, 9),
            BackgroundTransparency = 1, ZIndex = 22 }); applyIcon(ni, o.Icon or "bell", to)
        local t = label(toast, o.Title or "Solaris", 14, C.Ink, true, nil, FONT_D)
        t.Position = UDim2.fromOffset(42, 8); t.Size = UDim2.fromOffset(nw - 54, 24); t.ZIndex = Z_OFFSET + 21
        local s = label(toast, o.Info or "", 11, C.Muted)
        s.Position = UDim2.fromOffset(16, 34); s.Size = UDim2.fromOffset(nw - 30, 20); s.ZIndex = Z_OFFSET + 21
        local lifeTrack = inst("Frame", toast, { Name = "LifeTrack", Size = UDim2.new(1, 0, 0, 4),
            Position = UDim2.new(0, 0, 1, -4), BackgroundColor3 = C.Edge, BackgroundTransparency = 0.6,
            BorderSizePixel = 0, ZIndex = 22 })
        local life = inst("Frame", lifeTrack, { Name = "Life", Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = from, BorderSizePixel = 0, ZIndex = 23 })
        corner(life, 2); grad(life, from, to, 0)
        if not (duration and duration > 0) then lifeTrack.Visible = false end
        local hit = inst("TextButton", toast, { Name = "Hit", Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 26 })
        local rec = { obj = toast, w = nw, h = nh, base = base, custom = custom, closed = false, paused = false }
        function rec.Slot(i)
            if rec.custom then
                return UDim2.new(rec.base.X.Scale, rec.base.X.Offset, rec.base.Y.Scale, rec.base.Y.Offset + i * (nh + 10))
            end
            return UDim2.new(1, -nw - 26, 1, -84 - i * (nh + 10))
        end
        function rec.Dismiss(instant)
            if rec.closed then return end
            rec.closed = true
            if rec.lifeTw then pcall(function() rec.lifeTw:Cancel() end) end
            local idx = table.find(list, rec)
            if idx then table.remove(list, idx) end
            for i, r in ipairs(list) do
                if not r.closed then
                    play(r, "_stackTw", r.obj, 0.22, { Position = r.Slot(i - 1) },
                        Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
                end
            end
            if instant then
                if toast.Parent then toast:Destroy() end
                return
            end
            local cur = toast.Position
            local tw = play(rec, "_outTw", toast, 0.18, {
                Position = UDim2.new(cur.X.Scale, cur.X.Offset + 26, cur.Y.Scale, cur.Y.Offset),
                GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            play(rec, "_outStrokeTw", toastStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tw.Completed:Connect(function()
                if toast.Parent then toast:Destroy() end
            end)
        end
        rec.slot = #list
        table.insert(list, rec)
        local target = rec.Slot(rec.slot)
        toast.Position = UDim2.new(target.X.Scale, target.X.Offset + 22, target.Y.Scale, target.Y.Offset)
        play(rec, "_inTw", toast, 0.28, { Position = target, GroupTransparency = 0 },
            Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
        play(rec, "_inStrokeTw", toastStroke, 0.28, { Transparency = 0 },
            Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
        if duration and duration > 0 then
            local lt = TweenService:Create(life, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })
            rec.lifeTw = lt
            lt:Play()
            lt.Completed:Connect(function()
                if not rec.closed and not rec.paused then rec.Dismiss(false) end
            end)
        end
        hit.MouseEnter:Connect(function()
            if rec.closed or not rec.lifeTw then return end
            rec.paused = true
            pcall(function() rec.lifeTw:Pause() end)
        end)
        hit.MouseLeave:Connect(function()
            if rec.closed or not rec.lifeTw then return end
            rec.paused = false
            pcall(function() rec.lifeTw:Play() end)
        end)
        hit.MouseButton1Click:Connect(function()
            if rec.closed then return end
            if type(o.Callback) == "function" then pcall(o.Callback, self) end
            rec.Dismiss(false)
        end)
        return toast
    end

    local function onScreen(x)
        local p = x
        local guard = 0
        while p and p ~= main and guard < 40 do
            local okV, vis = pcall(function() return p.Visible end)
            if okV and vis == false then return false end
            local okP, par = pcall(function() return p.Parent end)
            if not okP then return false end
            p = par
            guard = guard + 1
        end
        return p == main
    end

    function self:GetTheme()
        if themeCustom then return themeCustom end
        return themeName
    end
    function self:GetThemes() return Solaris.GetThemes() end

    function self:SetTheme(spec, o)
        if spec == nil then spec = "Solaris" end
        local tt, canon = themeSpec(spec)
        if not tt then return false end
        o = o or {}
        local prev = {}
        for _, k in ipairs(CKEYS) do prev[k] = C[k] end
        for _, k in ipairs(CKEYS) do C[k] = BASE_C[k] end
        for k, v in pairs(tt) do C[k] = v end
        if type(spec) == "string" then
            themeName, themeCustom = canon or spec, nil
        else
            themeName, themeCustom = "Custom", spec
        end
        for _, tw in ipairs(self._themeTweens) do pcall(function() tw:Cancel() end) end
        self._themeTweens = {}
        local anim = not o.instant
        local function remap(col)
            local k = keyOfCol(col, prev)
            if k then return C[k] end
            return col
        end
        for _, hook in ipairs(self._themeHooks) do pcall(hook, remap, anim) end
        local pool = {}
        for obj, tags in pairs(colorTags) do
            local okR, alive = pcall(function() return obj.Parent ~= nil end)
            if okR and alive then
                pool[#pool + 1] = { obj = obj, tags = tags, on = anim and onScreen(obj) }
            end
        end
        table.sort(pool, function(a, b) return (a.tags.seq or 0) < (b.tags.seq or 0) end)
        local onN = 0
        for _, e in ipairs(pool) do if e.on then onN = onN + 1 end end
        local rank = 0
        for _, e in ipairs(pool) do
            local obj, tags = e.obj, e.tags
            local delay = 0
            if e.on then
                rank = rank + 1
                delay = math.min(0.12, (rank - 1) / math.max(1, onN - 1) * 0.12)
            end
            if tags.grad then
                local gd = tags.grad
                local c1 = (gd.keys[1] and C[gd.keys[1]]) or gd.cols[1]
                local c2 = (gd.keys[2] and C[gd.keys[2]]) or gd.cols[2]
                if c1 and c2 then
                    local cs = ColorSequence.new({ ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(1, c2) })
                    pcall(function() obj.Color = cs end)
                end
            end
            for prop, key in pairs(tags.props) do
                local target = C[key]
                if target then
                    if e.on then
                        local tw = TweenService:Create(obj, TweenInfo.new(0.34, Enum.EasingStyle.Cubic,
                            Enum.EasingDirection.Out, 0, false, delay), { [prop] = target })
                        tw:Play()
                        self._themeTweens[#self._themeTweens + 1] = tw
                    else
                        pcall(function() obj[prop] = target end)
                    end
                end
            end
        end
        local sw = self._themeSweep
        if anim then
            if sw then
                self._themeSeq = (self._themeSeq or 0) + 1
                local mySeq = self._themeSeq
                sw.Visible = true
                sw.Position = UDim2.fromOffset(-180, -24)
                sw.BackgroundTransparency = 1
                play(self, "_themeSweepMove", sw, 0.56, { Position = UDim2.fromOffset(W + 140, -24) },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                play(self, "_themeSweepIn", sw, 0.16, { BackgroundTransparency = 0.45 },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                local outTw = play(self, "_themeSweepOut", sw, 0.34, { BackgroundTransparency = 1 },
                    Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0.2)
                outTw.Completed:Connect(function()
                    if self._themeSeq == mySeq then sw.Visible = false end
                end)
            end
            play(self, "_themeStripe", stripeHolder, 0.18, { Position = UDim2.new(1, -270 + 26, 0, -20) },
                Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            play(self, "_themeStripeBack", stripeHolder, 0.36, { Position = UDim2.new(1, -270, 0, -20) },
                Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.18)
            if pillSheen then
                pillSheen.Position = UDim2.fromOffset(-24, -8)
                pillSheen.BackgroundTransparency = 0.5
                play(tabAnim, "themeSheen", pillSheen, 0.46, {
                    Position = UDim2.fromOffset(TAB_W + 36, -8), BackgroundTransparency = 0.94,
                }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            end
            for i, row in ipairs(self._rowsList) do
                local a = row._accent
                if a and onScreen(a) then
                    local d = 0.04 + math.min(0.16, i * 0.012)
                    play(row, "_themeAccent", a, 0.14, { Size = UDim2.fromOffset(row._accentW + 6, row._accentH) },
                        Enum.EasingStyle.Quad, Enum.EasingDirection.Out, d)
                    play(row, "_themeAccentBack", a, 0.30, { Size = UDim2.fromOffset(row._accentW, row._accentH) },
                        Enum.EasingStyle.Back, Enum.EasingDirection.Out, d + 0.14)
                end
            end
            if badge and badge.Visible then pulseBadge() end
        else
            if sw then sw.Visible = false; sw.BackgroundTransparency = 1 end
            if pillSheen then
                pillSheen.BackgroundTransparency = 0.94
                pillSheen.Position = UDim2.fromOffset(-24, -8)
            end
        end
        return true
    end

    local openPos = UDim2.new(main.Position.X.Scale, main.Position.X.Offset,
        main.Position.Y.Scale, main.Position.Y.Offset - 18)
    play(self, "_openTw", main, 0.42, { GroupTransparency = 0, Position = openPos },
        Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
    play(self, "_openScaleTw", mainScale, 0.42, { Scale = baseScale },
        Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    fadeWindow(0, 0.34, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    play(self, "_openTitleTw", bt, 0.32, { Position = UDim2.fromOffset(22, 10), TextTransparency = 0 },
        Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0.05)
    play(self, "_openInfoTw", bi, 0.32, { Position = UDim2.fromOffset(24, 56), TextTransparency = 0 },
        Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0.10)
    if badge then
        play(self, "_openBadgeTw", badge, 0.36, { Position = UDim2.fromOffset(badgeX, badgeBaseY) },
            Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.08)
        play(self, "_openBadgeStrokeTw", badgeStroke, 0.28, { Transparency = 0 },
            Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0.12)
        play(self, "_openBadgeTxtTw", b78, 0.28, { TextTransparency = 0 },
            Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0.12)
        if brpm then
            play(self, "_openBadgeTxt2Tw", brpm, 0.28, { TextTransparency = 0 },
                Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0.16)
        end
    end
    local entryK = 0
    for _, row in ipairs(self._rowsList) do
        if row._tabIdx == activeTab and row._card.Visible then
            enterRow(row, 0.05 + entryK * 0.022, 0.22)
            entryK = entryK + 1
        end
    end

    return self
end

return Solaris
