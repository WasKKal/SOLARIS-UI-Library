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
    local self = setmetatable({ _tabs = {}, _rows = 0, _rowsList = {}, _config = {} }, Solaris)
    local BASE_C = C
    local C = setmetatable({}, { __index = BASE_C })
    if type(opts.Theme) == "table" then for k, v in pairs(opts.Theme) do C[k] = v end end
    local FONT = (type(opts.Fonts) == "table" and opts.Fonts.Regular) or FONT
    local FONT_B = (type(opts.Fonts) == "table" and opts.Fonts.Bold) or FONT_B
    local FONT_D = (type(opts.Fonts) == "table" and opts.Fonts.Display) or FONT_D
    local _label = label
    local label = function(p, txt, size, col, bold, xal, font)
        return _label(p, txt, size, col, bold, xal, font or (bold and FONT_B or FONT))
    end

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
    local radius = 22
    local baseScale = 1
    local offX, offY = 0, 0
    local main = inst("Frame", gui, { Name = "Main", Size = UDim2.fromOffset(W, H),
        Position = UDim2.new(0.5, offX - W * baseScale / 2, 0.5, offY - H * baseScale / 2),
        BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 1 })
    corner(main, radius); stroke(main, C.Edge, 2, 0)
    self.main = main
    local mainScale = inst("UIScale", main, { Scale = baseScale })
    self.Scale = mainScale

    local banner = inst("Frame", main, { Name = "Banner", Size = UDim2.fromOffset(W, 96),
        BackgroundColor3 = C.Sun, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2 })
    corner(banner, radius); grad(banner, C.Sun, C.Rose, 0)
    banner.Active = true
    local stripeHolder = inst("Frame", banner, { Name = "Stripes", Size = UDim2.fromOffset(270, 132), Position = UDim2.new(1, -270, 0, -20),
        BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
    for i = 1, 7 do
        inst("Frame", stripeHolder, { Size = UDim2.fromOffset(12, 520), Position = UDim2.fromOffset(i * 34 - 20, -210),
            Rotation = 18, BackgroundColor3 = C.Paper, BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 2 })
    end
    local bt = label(banner, opts.WindowTitle or "SOLARIS", 34, C.Ink, true, nil, FONT_D)
    bt.Position = UDim2.fromOffset(22, 10); bt.Size = UDim2.fromOffset(280, 44); bt.ZIndex = 3
    local bi = label(banner, opts.Info or "RETRO SUNSET · 日落复古仪表盘", 12, C.Ink, false)
    bi.Position = UDim2.fromOffset(24, 56); bi.Size = UDim2.fromOffset(400, 22); bi.ZIndex = 3
    if opts.ShowRPM ~= false then
        local badge = inst("Frame", banner, { Name = "RPM", Size = UDim2.fromOffset(72, 72), Position = UDim2.fromOffset(546, 6.5),
            BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 3 })
        corner(badge, 36); stroke(badge, C.Ink, 2, 0)
        local b78 = label(badge, opts.RPM or "78", 26, C.Ink, true, Enum.TextXAlignment.Center, FONT_D)
        b78.Size = UDim2.new(1, 0, 0.50, 0); b78.Position = UDim2.new(0, 0, 0, 10); b78.ZIndex = 4
        local brpm = label(badge, "RPM", 10, C.Rose, true, Enum.TextXAlignment.Center)
        brpm.Size = UDim2.new(1, 0, 0.30, 0); brpm.Position = UDim2.new(0, 0, 0.56, 0); brpm.ZIndex = 4
    end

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
        return b, sh
    end
    local closeBtn, closeSh = ctrlButton(3, C.Ink, C.Paper, "Close")
    local closeX = label(closeBtn, "×", 15, C.Paper, true, Enum.TextXAlignment.Center, FONT_B)
    closeX.Size = UDim2.new(1, 0, 1, 0); closeX.Position = UDim2.fromOffset(0, -1); closeX.ZIndex = 5
    local hideBtn, hideSh = ctrlButton(29, C.Paper, C.Ink, "Hide")
    ctrlBar(hideBtn, 10, 0, C.Ink, 5)
    local scaleBtn, scaleSh = ctrlButton(55, C.Paper, C.Ink, "Scale")
    local scaleTx = label(scaleBtn, tostring(math.floor(baseScale * 100 + 0.5)), 8, C.Ink, true,
        Enum.TextXAlignment.Center, FONT_D)
    scaleTx.Size = UDim2.new(1, 0, 1, 0); scaleTx.Position = UDim2.fromOffset(0, -0.5); scaleTx.ZIndex = 5

    local scaleSteps = { baseScale, baseScale * 0.85, baseScale * 0.7 }
    local scaleIdx = 1
    local function applyScale(s)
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
    local rDot = inst("Frame", restore, { Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 31 })
    corner(rDot, 5)

    function self:Close()
        if type(opts.OnClose) == "function" then opts.OnClose(self) else gui:Destroy() end
    end
    function self:Minimize()
        if type(opts.OnHide) == "function" then opts.OnHide(self) else main.Visible = false; restore.Visible = true end
    end
    function self:Restore()
        if type(opts.OnShow) == "function" then opts.OnShow(self) else main.Visible = true; restore.Visible = false end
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

    local tabNames = {}
    local tabbar = nil
    local TAB_W = 126
    local TAB_GAP = 6
    local TAB_PAD = 5
    local TAB_MAX = 600
    local function buildTabBar()
        if tabbar then tabbar:Destroy() end
        local n = #tabNames
        if n == 0 then
            tabbar = inst("Frame", main, { Name = "TabBar", Size = UDim2.fromOffset(0, 0),
                Position = UDim2.fromOffset(20, 104), BackgroundTransparency = 1, Visible = false, ZIndex = 2 })
            return
        end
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

    local body = inst("ScrollingFrame", main, { Name = "Body", Size = UDim2.fromOffset(600, 310), Position = UDim2.fromOffset(20, 152),
        BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(0, 0, 0, 420), ScrollBarThickness = 0, ZIndex = 2 })
    self.body = body
    inst("UIListLayout", body, { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder })
    inst("UIPadding", body, { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingTop = UDim.new(0, 2) })

    local gauge, gaugeObj, gaugeRefs, gaugeStats = nil, nil, nil, nil
    local function buildGauge()
        gauge = inst("Frame", main, { Name = "Gauge", Size = UDim2.fromOffset(196, 310), Position = UDim2.fromOffset(20, 152),
            BackgroundColor3 = C.Card, BorderSizePixel = 0, Visible = true, ZIndex = 2 })
        corner(gauge, 16); stroke(gauge, C.Edge, 2, 0)
        local lh = label(gauge, "SYSTEM STATUS", 11, C.Ink, true)
        lh.Position = UDim2.fromOffset(14, 12); lh.Size = UDim2.fromOffset(160, 18); lh.ZIndex = 3
        inst("Frame", gauge, { Size = UDim2.fromOffset(168, 1), Position = UDim2.fromOffset(14, 34),
            BackgroundColor3 = C.Edge, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 3 })
        local ring = inst("Frame", gauge, { Size = UDim2.fromOffset(140, 140), Position = UDim2.fromOffset(28, 48),
            BackgroundColor3 = C.Sun, BorderSizePixel = 0, ZIndex = 3 })
        corner(ring, 70); grad(ring, C.Sun, C.Rose, 90)
        local ringIn = inst("Frame", ring, { Size = UDim2.fromOffset(116, 116), Position = UDim2.fromOffset(12, 12),
            BackgroundColor3 = C.Card, BorderSizePixel = 0, ZIndex = 4 })
        corner(ringIn, 58)
        local gv = label(ringIn, "65", 44, C.Ink, true, Enum.TextXAlignment.Center, FONT_D)
        gv.Size = UDim2.new(1, 0, 0.66, 0); gv.Position = UDim2.new(0, 0, 0, 6); gv.ZIndex = 5
        local gl = label(ringIn, "WALK SPEED", 9, C.Rose, true, Enum.TextXAlignment.Center)
        gl.Size = UDim2.new(1, 0, 0.28, 0); gl.Position = UDim2.new(0, 0, 0.66, 0); gl.ZIndex = 5
        gaugeRefs = { title = lh, value = gv, label = gl, footer = nil, stats = {} }
        gaugeStats = { { "FPS", 0.86, C.Sun }, { "PING", 0.42, C.Mint } }
        for i = 1, 2 do
            local y = 206 + (i - 1) * 38
            local sl = label(gauge, gaugeStats[i][1], 10, C.Ink, true)
            sl.Position = UDim2.fromOffset(14, y); sl.Size = UDim2.fromOffset(60, 16); sl.ZIndex = 3
            local st = inst("Frame", gauge, { Size = UDim2.fromOffset(168, 6), Position = UDim2.fromOffset(14, y + 18),
                BackgroundColor3 = C.Edge, BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 3 })
            corner(st, 3)
            local sf = inst("Frame", st, { Size = UDim2.fromScale(math.max(0, math.min(1, gaugeStats[i][2])), 1),
                BackgroundColor3 = gaugeStats[i][3], BorderSizePixel = 0, ZIndex = 4 })
            corner(sf, 3)
            gaugeRefs.stats[i] = { name = sl, fill = sf }
        end
        local lf = label(gauge, "1978 EDITION · ANALOG", 9, C.Muted, false)
        lf.Position = UDim2.fromOffset(14, 284); lf.Size = UDim2.fromOffset(170, 16); lf.ZIndex = 3
        gaugeRefs.footer = lf
        body.Size = UDim2.fromOffset(388, 310)
        body.Position = UDim2.fromOffset(232, 152)
    end
    local function applyStats(t)
        if type(t) ~= "table" then return end
        for i = 1, 2 do
            local d = t[i]
            if type(d) == "table" then
                gaugeStats[i][1] = d[1] or gaugeStats[i][1]
                gaugeStats[i][2] = d[2] or gaugeStats[i][2]
                gaugeStats[i][3] = d[3] or gaugeStats[i][3]
            end
        end
        for i = 1, 2 do
            local ref = gaugeRefs.stats[i]
            ref.name.Text = tostring(gaugeStats[i][1])
            ref.fill.Size = UDim2.fromScale(math.max(0, math.min(1, gaugeStats[i][2] or 0)), 1)
            ref.fill.BackgroundColor3 = gaugeStats[i][3]
        end
    end
    gaugeObj = { _kind = "Gauge", Value = 65 }
    function gaugeObj:Get() return self.Value end
    function gaugeObj:Set(s)
        self.Value = s
        if gaugeRefs then gaugeRefs.value.Text = tostring(s) end
    end
    gaugeObj.SetValue = gaugeObj.Set
    function gaugeObj:SetTitle(s) if gaugeRefs then gaugeRefs.title.Text = tostring(s) end end
    function gaugeObj:SetLabel(s) if gaugeRefs then gaugeRefs.label.Text = tostring(s) end end
    function gaugeObj:SetFooter(s) if gaugeRefs then gaugeRefs.footer.Text = tostring(s) end end
    function gaugeObj:SetStats(t) applyStats(t) end
    function self:AddGauge(o)
        o = o or {}
        if not gauge then buildGauge() end
        gaugeRefs.title.Text = tostring(o.Title or "SYSTEM STATUS")
        gaugeObj.Value = o.Value or 65
        gaugeRefs.value.Text = tostring(o.Value or 65)
        gaugeRefs.label.Text = tostring(o.Label or "WALK SPEED")
        gaugeRefs.footer.Text = tostring(o.Footer or "1978 EDITION · ANALOG")
        applyStats(o.Stats)
        return gaugeObj
    end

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
        function tab:AddGauge(o) return self._win:AddGauge(o) end
        table.insert(self._tabs, tab)
        return tab
    end

    local function sameCol(a, b)
        return a and b and math.abs(a.R - b.R) < 0.01 and math.abs(a.G - b.G) < 0.01 and math.abs(a.B - b.B) < 0.01
    end

    function self:_row(kind, o)
        o = o or {}
        self._rows = self._rows + 1
        local rowh = o.RowHeight or (kind == "Paragraph" and 56 or 44)
        local accentFrom = o.Accent or C.Sun
        local accentTo = o.AccentTo or C.Rose
        local accentW = o.AccentWidth or 5
        local card = inst("Frame", self.body, { Size = UDim2.new(1, -4, 0, rowh),
            BackgroundColor3 = o.Background or C.Card, BorderSizePixel = 0, ClipsDescendants = true,
            Visible = o.Visible ~= false, LayoutOrder = self._rows, ZIndex = 2 })
        corner(card, o.Radius or 10); stroke(card, o.BorderColor or C.Edge, 1, 0)
        local accent = inst("Frame", card, { Size = UDim2.fromOffset(accentW, rowh + 10), Position = UDim2.fromOffset(0, -5),
            BackgroundColor3 = accentFrom, BorderSizePixel = 0, ZIndex = 3 })
        corner(accent, 2); grad(accent, accentFrom, accentTo, 90)
        local obj = { Value = o.Default, _kind = kind, _cb = o.Callback, _configKey = o.ConfigKey }
        local tx = label(card, o.Title or kind, 14, C.Ink, true)
        tx.Position = UDim2.fromOffset(15, 5); tx.Size = UDim2.fromOffset(210, 20); tx.ZIndex = 3
        local sub = label(card, o.Info or o.Desc or "Solaris module", 10, C.Muted, false)
        sub.Position = UDim2.fromOffset(15, 26); sub.Size = UDim2.fromOffset(210, 16); sub.ZIndex = 3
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
        function obj:SetVisible(b) card.Visible = b and true or false end
        function obj:SetDisabled(b)
            for _, c in ipairs(card:GetChildren()) do
                if c:IsA("GuiButton") then c.Active = not b end
            end
        end
        function obj:Get() return self.Value end
        obj.Set = function(self, v) self:SetValue(v) end
        table.insert(self._rowsList, obj)

        if kind == "Toggle" then
            local on = o.Default and true or false
            local track = inst("TextButton", card, { Size = UDim2.fromOffset(54, 26), Position = UDim2.new(1, -68, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = on and accentFrom or C.Edge,
                BackgroundTransparency = on and 0 or 0.45, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 3 })
            corner(track, 13)
            local tg = grad(track, accentFrom, accentTo, 0)
            tg.Enabled = on
            local knob = inst("Frame", track, { Size = UDim2.fromOffset(20, 20),
                Position = UDim2.new(on and 1 or 0, on and -23 or 3, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.Paper, BorderSizePixel = 0, ZIndex = 4 })
            corner(knob, 10)
            function obj:SetValue(v)
                on = v and true or false
                self.Value = on
                track.BackgroundColor3 = on and accentFrom or C.Edge
                track.BackgroundTransparency = on and 0 or 0.45
                tg.Enabled = on
                knob.Position = UDim2.new(on and 1 or 0, on and -23 or 3, 0.5, 0)
                if self._configKey then self._win._config[self._configKey] = on end
            end
            obj._win = self
            track.MouseButton1Click:Connect(function()
                obj:SetValue(not on)
                emit(on)
            end)
        elseif kind == "Button" then
            local b = inst("TextButton", card, { Size = UDim2.fromOffset(o.ButtonWidth or 120, 30),
                Position = UDim2.new(1, -(o.ButtonWidth or 120) - 14, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = accentFrom, BorderSizePixel = 0,
                Text = o.ButtonText or "LAUNCH", TextSize = 12, Font = FONT_D, TextColor3 = C.Paper,
                AutoButtonColor = false, ZIndex = 3 })
            corner(b, 15); grad(b, accentFrom, accentTo, 0); stroke(b, C.Ink, 1, 0.2)
            function obj:SetText(s) b.Text = tostring(s) end
            function obj:SetValue(v) b.Text = tostring(v); self.Value = v end
            b.MouseButton1Click:Connect(function() emit(obj.Value) end)
        elseif kind == "Slider" then
            local minV, maxV, stepV = o.Min or 0, o.Max or 100, o.Step or 0
            local curV = o.Default or minV
            local track = inst("Frame", card, { Size = UDim2.new(1, -30, 0, 8), Position = UDim2.fromOffset(15, 30),
                BackgroundColor3 = C.Edge, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 3 })
            corner(track, 4)
            local fill = inst("Frame", track, { Size = UDim2.fromScale(0.05, 1),
                BackgroundColor3 = accentFrom, BorderSizePixel = 0, ZIndex = 4 })
            corner(fill, 4); grad(fill, accentFrom, accentTo, 0)
            local valTx = inst("TextLabel", card, { Size = UDim2.fromOffset(60, 20), Position = UDim2.new(1, -70, 0, 4),
                BackgroundTransparency = 1, Text = tostring(curV), TextSize = 14, Font = FONT_D,
                TextColor3 = accentTo, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3 })
            local function refresh()
                local pct = (curV - minV) / math.max(0.0001, maxV - minV)
                fill.Size = UDim2.fromScale(math.max(0, math.min(1, pct)), 1)
                valTx.Text = tostring(math.floor(curV * 100 + 0.5) / 100)
            end
            refresh()
            function obj:SetMinMax(mn, mx) minV, maxV = mn, mx; self:SetValue(curV) end
            function obj:SetValue(v)
                curV = math.max(minV, math.min(maxV, tonumber(v) or minV))
                self.Value = curV
                refresh()
                if self._configKey then self._win._config[self._configKey] = curV end
            end
            obj._win = self
            local hit = inst("TextButton", card, { Size = UDim2.new(1, -30, 0, 22), Position = UDim2.fromOffset(15, 23),
                BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 5 })
            local function pick(input)
                local ax = track.AbsolutePosition.X
                local aw = math.max(1, track.AbsoluteSize.X)
                local p = math.max(0, math.min(1, (input.Position.X - ax) / aw))
                local v = minV + p * (maxV - minV)
                if stepV > 0 then v = minV + math.floor((v - minV) / stepV + 0.5) * stepV end
                obj:SetValue(v)
                emit(curV)
            end
            hit.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    pick(input)
                end
            end)
        elseif kind == "Dropdown" then
            local options = o.Options or { "Default" }
            local curV = o.Default or options[1] or "Select"
            local cap = inst("TextButton", card, { Size = UDim2.fromOffset(148, 28), Position = UDim2.new(1, -160, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.Paper, BorderSizePixel = 0,
                Text = "", AutoButtonColor = false, ZIndex = 3 })
            corner(cap, 14); stroke(cap, C.Edge, 1, 0)
            local cur = label(cap, curV, 12, C.Ink, true, Enum.TextXAlignment.Center)
            cur.Size = UDim2.new(1, -20, 1, 0); cur.ZIndex = 4
            local arrow = inst("ImageLabel", cap, { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(1, -20, 0.5, -7),
                BackgroundTransparency = 1, ZIndex = 4 }); applyIcon(arrow, "chevron-down", accentTo)
            function obj:SetOptions(t)
                options = t or {}
                self:SetValue(options[1])
            end
            function obj:SetValue(v)
                curV = v
                self.Value = v
                cur.Text = tostring(v)
                if self._configKey then self._win._config[self._configKey] = v end
            end
            obj._win = self
            cap.MouseButton1Click:Connect(function()
                local idx = 1
                for i, v in ipairs(options) do if v == curV then idx = i break end end
                idx = (idx % math.max(1, #options)) + 1
                obj:SetValue(options[idx])
                emit(curV)
            end)
        elseif kind == "Paragraph" then
            sub.Text = o.Text or ""
            sub.Size = UDim2.new(1, -32, 0, rowh - 28); sub.Position = UDim2.fromOffset(15, 26); sub.TextWrapped = true
            function obj:SetValue(v) self.Value = v; sub.Text = tostring(v) end
        elseif kind == "ColorPicker" then
            local curV = o.Default or accentFrom
            local sw = inst("TextButton", card, { Size = UDim2.fromOffset(46, 26), Position = UDim2.new(1, -60, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = curV,
                BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 3 })
            corner(sw, 10); stroke(sw, C.Ink, 1.5, 0)
            function obj:SetValue(v)
                curV = v
                self.Value = v
                sw.BackgroundColor3 = v
                if self._configKey then self._win._config[self._configKey] = v end
            end
            obj._win = self
            sw.MouseButton1Click:Connect(function()
                local swatches = { C.Sun, C.Amber, C.Rose, C.Mint, C.Ink }
                local idx = 1
                for i, c in ipairs(swatches) do if sameCol(c, curV) then idx = i break end end
                idx = (idx % #swatches) + 1
                obj:SetValue(swatches[idx])
                emit(curV)
            end)
        end
        if o.Disabled then obj:SetDisabled(true) end
        return obj
    end

    local foot = inst("Frame", main, { Size = UDim2.fromOffset(600, 16), Position = UDim2.fromOffset(20, 468),
        BackgroundTransparency = 1, ZIndex = 2 })
    inst("Frame", foot, { Size = UDim2.fromOffset(600, 1), BackgroundColor3 = C.Edge, BackgroundTransparency = 0.4, BorderSizePixel = 0, ZIndex = 2 })
    local ft = label(foot, opts.Title or "SOLARIS", 9, C.Muted, true)
    ft.Position = UDim2.fromOffset(0, 3); ft.Size = UDim2.fromOffset(300, 12); ft.ZIndex = 3
    local dot = inst("Frame", foot, { Size = UDim2.fromOffset(7, 7), Position = UDim2.new(1, -10, 0, 5),
        BackgroundColor3 = C.Mint, BorderSizePixel = 0, ZIndex = 3 }); corner(dot, 4)

    function self:ShowNotify(o)
        o = o or {}
        local nw = o.Width or 250
        local from = o.Accent or C.Sun
        local to = o.AccentTo or C.Rose
        local toast = inst("Frame", gui, { Size = UDim2.fromOffset(nw, 62),
            Position = o.Position or UDim2.new(1, -nw - 26, 1, -84),
            BackgroundColor3 = o.Background or C.Card, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 20 })
        corner(toast, o.Radius or 14); stroke(toast, from, 2, 0)
        local accent = inst("Frame", toast, { Size = UDim2.fromOffset(o.AccentWidth or 5, 74), Position = UDim2.fromOffset(0, -6),
            BackgroundColor3 = from, BorderSizePixel = 0, ZIndex = 21 }); corner(accent, 2); grad(accent, from, to, 90)
        local ni = inst("ImageLabel", toast, { Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(14, 9),
            BackgroundTransparency = 1, ZIndex = 22 }); applyIcon(ni, o.Icon or "bell", to)
        local t = label(toast, o.Title or "Solaris", 14, C.Ink, true, nil, FONT_D)
        t.Position = UDim2.fromOffset(42, 8); t.Size = UDim2.fromOffset(nw - 54, 24); t.ZIndex = 21
        local s = label(toast, o.Info or "", 11, C.Muted)
        s.Position = UDim2.fromOffset(16, 34); s.Size = UDim2.fromOffset(nw - 30, 20); s.ZIndex = 21
        return toast
    end

    return self
end

return Solaris
