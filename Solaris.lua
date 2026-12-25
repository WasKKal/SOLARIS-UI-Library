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

local function inst(cls, parent, props)
    local o = Instance.new(cls)
    if props then for k, v in pairs(props) do o[k] = v end end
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
        local lp = game:GetService("Players").LocalPlayer
        if not lp then return nil end
        if lp.PlayerGui then return lp.PlayerGui end
        return nil
    end)
    if not h then h = try(function()
        local lp = game:GetService("Players").LocalPlayer
        if not lp then return nil end
        if lp.FindFirstChild then local pg = lp:FindFirstChild("PlayerGui"); if pg then return pg end end
        if lp.WaitForChild then return lp:WaitForChild("PlayerGui", 2) end
        return nil
    end) end
    if h then return h end
    if type(gethui) == "function" then h = try(gethui); if h then return h end end
    if type(get_hidden_gui) == "function" then h = try(get_hidden_gui); if h then return h end end
    h = try(function() return game:GetService("CoreGui") end); if h then return h end
    return nil
end
local function corner(p, r) return inst("UICorner", p, { CornerRadius = UDim.new(0, r or 10) }) end
local function stroke(p, col, t, a)
    return inst("UIStroke", p, { Color = col or C.Stroke, Thickness = t or 1, Transparency = a or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual })
end
local function grad(p, c1, c2, rot)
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


function Solaris.CreateWindow(opts)
    opts = opts or {}
    local self = setmetatable({ _tabs = {}, _rows = 0 }, Solaris)
    local gui = inst("ScreenGui", nil, { Name = "SolarisUI", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 10 })
    local holder = resolveHolder()
    if holder then gui.Parent = holder end
    self.gui = gui

    local haloA = inst("ImageLabel", gui, { Size = UDim2.fromOffset(380, 380), Position = UDim2.fromOffset(-110, -110),
        BackgroundTransparency = 1, ImageTransparency = 0.82, ZIndex = 0 })
    corner(haloA, 190); grad(haloA, C.Sun, C.Rose, 45)
    local haloB = inst("ImageLabel", gui, { Size = UDim2.fromOffset(340, 340), Position = UDim2.new(1, -100, 1, -110),
        BackgroundTransparency = 1, ImageTransparency = 0.85, ZIndex = 0 })
    corner(haloB, 170); grad(haloB, C.Amber, C.Rose, 135)

    local W, H = 640, 490
    local main = inst("Frame", gui, { Name = "Main", Size = UDim2.fromOffset(W, H),
        Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2), BackgroundColor3 = C.Paper,
        BorderSizePixel = 0, ZIndex = 1 })
    corner(main, 22); stroke(main, C.Edge, 2, 0)
    self.main = main

    local banner = inst("Frame", main, { Name = "Banner", Size = UDim2.fromOffset(W, 92),
        BackgroundColor3 = C.Sun, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2 })
    corner(banner, 22); grad(banner, C.Sun, C.Rose, 0)
    local stripeHolder = inst("Frame", banner, { Size = UDim2.fromOffset(260, 92), Position = UDim2.new(1, -270, 0, 0),
        BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
    for i = 1, 7 do
        inst("Frame", stripeHolder, { Size = UDim2.fromOffset(12, 300), Position = UDim2.fromOffset(i * 34 - 20, -130),
            Rotation = 18, BackgroundColor3 = C.Paper, BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 2 })
    end
    local bt = label(banner, "SOLARIS", 34, C.Ink, true, nil, FONT_D); bt.Position = UDim2.fromOffset(22, 10); bt.Size = UDim2.fromOffset(280, 44); bt.ZIndex = 3
    local bi = label(banner, opts.Info or "RETRO SUNSET · 日落复古仪表盘", 12, C.Ink, false); bi.Position = UDim2.fromOffset(24, 56); bi.Size = UDim2.fromOffset(400, 22); bi.ZIndex = 3
    local badge = inst("Frame", banner, { Size = UDim2.fromOffset(60, 60), Position = UDim2.fromOffset(552, 6),
        BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 3 })
    corner(badge, 30); stroke(badge, C.Ink, 2, 0)
    local b78 = label(badge, "78", 22, C.Ink, true, Enum.TextXAlignment.Center, FONT_D)
    b78.Size = UDim2.new(1, 0, 0.50, 0); b78.Position = UDim2.new(0, 0, 0, 9); b78.ZIndex = 4
    local brpm = label(badge, "RPM", 9, C.Rose, true, Enum.TextXAlignment.Center)
    brpm.Size = UDim2.new(1, 0, 0.34, 0); brpm.Position = UDim2.new(0, 0, 0.62, 0); brpm.ZIndex = 4

    inst("Frame", banner, { Size = UDim2.fromOffset(1, 64), Position = UDim2.fromOffset(494, 7),
        BackgroundColor3 = C.Ink, BackgroundTransparency = 0.22, BorderSizePixel = 0, ZIndex = 3 })
    local function ctrlBar(parent, w, rot, col, z)
        local b = inst("Frame", parent, { Size = UDim2.fromOffset(w, 2), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0), Rotation = rot, BackgroundColor3 = col,
            BorderSizePixel = 0, ZIndex = z })
        corner(b, 1)
        return b
    end
    local function ctrlButton(y, bg, fg, name)
        local sh = inst("Frame", banner, { Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(509, y + 1),
            BackgroundColor3 = C.Ink, BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = 3 })
        corner(sh, 11)
        local b = inst("TextButton", banner, { Name = name, Size = UDim2.fromOffset(22, 22),
            Position = UDim2.fromOffset(508, y), BackgroundColor3 = bg, BorderSizePixel = 0,
            Text = "", AutoButtonColor = false, ZIndex = 4 })
        corner(b, 11); stroke(b, C.Ink, 1.2, 0)
        return b
    end
    local closeBtn = ctrlButton(3, C.Ink, C.Paper, "Close")
    local closeX = label(closeBtn, "×", 15, C.Paper, true, Enum.TextXAlignment.Center, FONT_B)
    closeX.Size = UDim2.new(1, 0, 1, 0); closeX.Position = UDim2.fromOffset(0, -1); closeX.ZIndex = 5
    local hideBtn = ctrlButton(29, C.Paper, C.Ink, "Hide")
    ctrlBar(hideBtn, 10, 0, C.Ink, 5)
    local scaleBtn = ctrlButton(55, C.Paper, C.Ink, "Scale")
    local scaleTx = label(scaleBtn, "100", 8, C.Ink, true, Enum.TextXAlignment.Center, FONT_D)
    scaleTx.Size = UDim2.new(1, 0, 1, 0); scaleTx.Position = UDim2.fromOffset(0, -0.5); scaleTx.ZIndex = 5

    local scaleSteps = { 1, 0.85, 0.7 }
    local scaleIdx = 1
    local mainScale = inst("UIScale", main, { Scale = 1 })
    self.Scale = mainScale
    local function applyScale(s)
        mainScale.Scale = s
        main.Position = UDim2.new(0.5, -W * s / 2, 0.5, -H * s / 2)
    end
    local restore = inst("TextButton", gui, { Name = "Restore", Size = UDim2.fromOffset(38, 38),
        Position = UDim2.new(1, -56, 0, 20), BackgroundColor3 = C.Sun, BorderSizePixel = 0,
        Text = "", AutoButtonColor = false, Visible = false, ZIndex = 30 })
    corner(restore, 19); stroke(restore, C.Ink, 2, 0)
    local rDot = inst("Frame", restore, { Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 31 })
    corner(rDot, 5)
    closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)
    hideBtn.MouseButton1Click:Connect(function() main.Visible = false; restore.Visible = true end)
    restore.MouseButton1Click:Connect(function() main.Visible = true; restore.Visible = false end)
    scaleBtn.MouseButton1Click:Connect(function()
        scaleIdx = (scaleIdx % #scaleSteps) + 1
        local s = scaleSteps[scaleIdx]
        applyScale(s)
        scaleTx.Text = tostring(math.floor(s * 100 + 0.5))
    end)

    local cap = inst("Frame", banner, { Size = UDim2.fromOffset(W, 12), Position = UDim2.fromOffset(0, 80),
        BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 2 })

    local tabNames = opts.Tabs or { "GENERAL", "VISUAL", "SYSTEM" }
    local tabbar = nil
    local TAB_W, TAB_GAP, TAB_PAD, TAB_MAX = 126, 6, 5, 600
    local function buildTabBar()
        if tabbar then tabbar:Destroy() end
        local n = #tabNames
        local contentW = TAB_PAD * 2 + n * TAB_W + math.max(0, n - 1) * TAB_GAP
        local scroll = contentW > TAB_MAX
        local barW = math.min(contentW, TAB_MAX)
        local props = {
            Name = "TabBar", Size = UDim2.fromOffset(barW, 38),
            Position = scroll and UDim2.fromOffset(20, 104) or UDim2.new(0.5, -barW / 2, 0, 104),
            BackgroundColor3 = C.Card, BorderSizePixel = 0, ZIndex = 2,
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
        for i, tn in ipairs(tabNames) do
            local tp = inst("TextButton", tabbar, { Size = UDim2.fromOffset(TAB_W, 30),
                Position = UDim2.fromOffset(TAB_PAD + (i - 1) * (TAB_W + TAB_GAP), 4),
                BackgroundColor3 = i == 1 and C.Sun or C.Card, BackgroundTransparency = i == 1 and 0 or 1,
                BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 3 })
            corner(tp, 15)
            if i == 1 then grad(tp, C.Sun, C.Rose, 0); stroke(tp, C.Ink, 1, 0.15) end
            local tt = label(tp, tn, 11, i == 1 and C.Paper or C.Ink, true, Enum.TextXAlignment.Center)
            tt.Size = UDim2.new(1, 0, 1, 0); tt.ZIndex = 4
        end
    end
    buildTabBar()
    self.GetTabBar = function() return tabbar end

    local left = inst("Frame", main, { Name = "Gauge", Size = UDim2.fromOffset(196, 310), Position = UDim2.fromOffset(20, 152),
        BackgroundColor3 = C.Card, BorderSizePixel = 0, ZIndex = 2 })
    corner(left, 16); stroke(left, C.Edge, 2, 0)
    local lh = label(left, "SYSTEM STATUS", 11, C.Ink, true); lh.Position = UDim2.fromOffset(14, 12); lh.Size = UDim2.fromOffset(160, 18); lh.ZIndex = 3
    inst("Frame", left, { Size = UDim2.fromOffset(168, 1), Position = UDim2.fromOffset(14, 34),
        BackgroundColor3 = C.Edge, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 3 })
    local ring = inst("Frame", left, { Size = UDim2.fromOffset(140, 140), Position = UDim2.fromOffset(28, 48),
        BackgroundColor3 = C.Sun, BorderSizePixel = 0, ZIndex = 3 })
    corner(ring, 70); grad(ring, C.Sun, C.Rose, 90)
    local ringIn = inst("Frame", ring, { Size = UDim2.fromOffset(116, 116), Position = UDim2.fromOffset(12, 12),
        BackgroundColor3 = C.Card, BorderSizePixel = 0, ZIndex = 4 })
    corner(ringIn, 58)
    local gv = label(ringIn, "65", 44, C.Ink, true, Enum.TextXAlignment.Center, FONT_D)
    gv.Size = UDim2.new(1, 0, 0.66, 0); gv.Position = UDim2.new(0, 0, 0, 6); gv.ZIndex = 5
    local gl = label(ringIn, "WALK SPEED", 9, C.Rose, true, Enum.TextXAlignment.Center)
    gl.Size = UDim2.new(1, 0, 0.28, 0); gl.Position = UDim2.new(0, 0, 0.66, 0); gl.ZIndex = 5
    local statNames = { "FPS", "PING" }
    local statCols = { C.Sun, C.Mint }
    local statPct = { 0.86, 0.42 }
    for i = 1, 2 do
        local y = 206 + (i - 1) * 38
        local sl = label(left, statNames[i], 10, C.Ink, true); sl.Position = UDim2.fromOffset(14, y); sl.Size = UDim2.fromOffset(60, 16); sl.ZIndex = 3
        local st = inst("Frame", left, { Size = UDim2.fromOffset(168, 6), Position = UDim2.fromOffset(14, y + 18),
            BackgroundColor3 = C.Edge, BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 3 })
        corner(st, 3)
        local sf = inst("Frame", st, { Size = UDim2.fromScale(statPct[i], 1), BackgroundColor3 = statCols[i], BorderSizePixel = 0, ZIndex = 4 })
        corner(sf, 3)
    end
    local lf = label(left, "1978 EDITION · ANALOG", 9, C.Muted, false); lf.Position = UDim2.fromOffset(14, 284); lf.Size = UDim2.fromOffset(170, 16); lf.ZIndex = 3

    local body = inst("ScrollingFrame", main, { Name = "Body", Size = UDim2.fromOffset(388, 310), Position = UDim2.fromOffset(232, 152),
        BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(0, 0, 0, 420), ScrollBarThickness = 0, ZIndex = 2 })
    self.body = body
    inst("UIListLayout", body, { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder })
    inst("UIPadding", body, { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingTop = UDim.new(0, 2) })

    function self:AddTab(name, icon)
        local key = tostring(name or "TAB"):upper()
        local found = false
        for _, tn in ipairs(tabNames) do if tn == key then found = true break end end
        if not found then
            tabNames[#tabNames + 1] = key
            buildTabBar()
        end
        local tab = { _win = self, _name = name }
        function tab:AddToggle(o) return self._win:_row("Toggle", o) end
        function tab:AddButton(o) return self._win:_row("Button", o) end
        function tab:AddSlider(o) return self._win:_row("Slider", o) end
        function tab:AddDropdown(o) return self._win:_row("Dropdown", o) end
        function tab:AddParagraph(o) return self._win:_row("Paragraph", o) end
        function tab:AddColorPicker(o) return self._win:_row("ColorPicker", o) end
        table.insert(self._tabs, tab)
        return tab
    end

    function self:_row(kind, o)
        o = o or {}
        self._rows = self._rows + 1
        local rowh = kind == "Paragraph" and 56 or 44
        local card = inst("Frame", self.body, { Size = UDim2.new(1, -4, 0, rowh),
            BackgroundColor3 = C.Card, BorderSizePixel = 0, ClipsDescendants = true, LayoutOrder = self._rows, ZIndex = 2 })
        corner(card, 10); stroke(card, C.Edge, 1, 0)
        local accent = inst("Frame", card, { Size = UDim2.fromOffset(5, rowh + 10), Position = UDim2.fromOffset(0, -5),
            BackgroundColor3 = C.Sun, BorderSizePixel = 0, ZIndex = 3 })
        corner(accent, 2); grad(accent, C.Sun, C.Rose, 90)
        local obj = { Value = o.Default, _kind = kind }
        local tx = label(card, o.Title or kind, 14, C.Ink, true); tx.Position = UDim2.fromOffset(15, 5); tx.Size = UDim2.fromOffset(210, 20); tx.ZIndex = 3
        local sub = label(card, o.Desc or "Solaris module", 10, C.Muted, false); sub.Position = UDim2.fromOffset(15, 26); sub.Size = UDim2.fromOffset(210, 16); sub.ZIndex = 3
        if kind == "Slider" then sub.Visible = false end

        if kind == "Toggle" then
            local on = o.Default and true or false
            local track = inst("TextButton", card, { Size = UDim2.fromOffset(54, 26), Position = UDim2.new(1, -68, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = on and C.Sun or C.Edge,
                BackgroundTransparency = on and 0 or 0.45, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 3 })
            corner(track, 13)
            if on then grad(track, C.Sun, C.Rose, 0) end
            local knob = inst("Frame", track, { Size = UDim2.fromOffset(20, 20), Position = UDim2.new(on and 1 or 0, on and -23 or 3, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 4 })
            corner(knob, 10)
            function obj:SetValue(v) on = v and true or false; obj.Value = on; track.BackgroundColor3 = on and C.Sun or C.Edge end
            obj.Get = function() return on end
        elseif kind == "Button" then
            local b = inst("TextButton", card, { Size = UDim2.fromOffset(120, 30), Position = UDim2.new(1, -134, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.Sun, BorderSizePixel = 0, Text = "LAUNCH",
                TextSize = 12, Font = FONT_D, TextColor3 = C.Paper, AutoButtonColor = false, ZIndex = 3 })
            corner(b, 15); grad(b, C.Sun, C.Rose, 0); stroke(b, C.Ink, 1, 0.2)
        elseif kind == "Slider" then
            local track = inst("Frame", card, { Size = UDim2.new(1, -30, 0, 8), Position = UDim2.fromOffset(15, 30),
                BackgroundColor3 = C.Edge, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 3 })
            corner(track, 4)
            local pct = ((o.Default or 0) - (o.Min or 0)) / math.max(1, (o.Max or 100) - (o.Min or 0))
            local fill = inst("Frame", track, { Size = UDim2.fromScale(math.max(0.05, pct), 1),
                BackgroundColor3 = C.Sun, BorderSizePixel = 0, ZIndex = 4 })
            corner(fill, 4); grad(fill, C.Sun, C.Rose, 0)
            inst("TextLabel", card, { Size = UDim2.fromOffset(60, 20), Position = UDim2.new(1, -70, 0, 4),
                BackgroundTransparency = 1, Text = tostring(o.Default or 0), TextSize = 14, Font = FONT_D,
                TextColor3 = C.Rose, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3 })
        elseif kind == "Dropdown" then
            local cap = inst("TextButton", card, { Size = UDim2.fromOffset(148, 28), Position = UDim2.new(1, -160, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.Paper, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 3 })
            corner(cap, 14); stroke(cap, C.Edge, 1, 0)
            local cur = label(cap, o.Default or (o.Options and o.Options[1]) or "Select", 12, C.Ink, true, Enum.TextXAlignment.Center)
            cur.Size = UDim2.new(1, -20, 1, 0); cur.ZIndex = 4
            local arrow = inst("ImageLabel", cap, { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(1, -20, 0.5, -7),
                BackgroundTransparency = 1, ZIndex = 4 }); applyIcon(arrow, "chevron-down", C.Rose)
            function obj:Set(v) cur.Text = tostring(v); obj.Value = v end
        elseif kind == "Paragraph" then
            sub.Text = o.Text or ""
            sub.Size = UDim2.new(1, -32, 0, 28); sub.Position = UDim2.fromOffset(15, 26); sub.TextWrapped = true
        elseif kind == "ColorPicker" then
            local sw = inst("TextButton", card, { Size = UDim2.fromOffset(46, 26), Position = UDim2.new(1, -60, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = o.Default or C.Sun,
                BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 3 })
            corner(sw, 10); stroke(sw, C.Ink, 1.5, 0)
        end
        return obj
    end

    local foot = inst("Frame", main, { Size = UDim2.fromOffset(600, 16), Position = UDim2.fromOffset(20, 468),
        BackgroundTransparency = 1, ZIndex = 2 })
    inst("Frame", foot, { Size = UDim2.fromOffset(600, 1), BackgroundColor3 = C.Edge, BackgroundTransparency = 0.4, BorderSizePixel = 0, ZIndex = 2 })
    local ft = label(foot, opts.Title or "SOLARIS", 9, C.Muted, true); ft.Position = UDim2.fromOffset(0, 3); ft.Size = UDim2.fromOffset(300, 12); ft.ZIndex = 3
    local dot = inst("Frame", foot, { Size = UDim2.fromOffset(7, 7), Position = UDim2.new(1, -10, 0, 5),
        BackgroundColor3 = C.Mint, BorderSizePixel = 0, ZIndex = 3 }); corner(dot, 4)

    function self:ShowNotify(o)
        o = o or {}
        local toast = inst("Frame", gui, { Size = UDim2.fromOffset(250, 62), Position = UDim2.new(1, -276, 1, -84),
            BackgroundColor3 = C.Card, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 20 })
        corner(toast, 14); stroke(toast, C.Sun, 2, 0)
        local accent = inst("Frame", toast, { Size = UDim2.fromOffset(5, 74), Position = UDim2.fromOffset(0, -6),
            BackgroundColor3 = C.Sun, BorderSizePixel = 0, ZIndex = 21 }); corner(accent, 2); grad(accent, C.Sun, C.Rose, 90)
        local ni = inst("ImageLabel", toast, { Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(14, 9),
            BackgroundTransparency = 1, ZIndex = 22 }); applyIcon(ni, "bell", C.Rose)
        local t = label(toast, o.Title or "Solaris", 14, C.Ink, true, nil, FONT_D); t.Position = UDim2.fromOffset(42, 8); t.Size = UDim2.fromOffset(196, 24); t.ZIndex = 21
        local s = label(toast, o.Info or "", 11, C.Muted); s.Position = UDim2.fromOffset(16, 34); s.Size = UDim2.fromOffset(220, 20); s.ZIndex = 21
    end

    return self
end

return Solaris
