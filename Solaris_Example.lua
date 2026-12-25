-- SOLARIS UI Library 完整示例
-- 演示窗口定制、选项卡、全部控件、取值/改值、配置读写与通知

local LIB_URLS = {
    "https://raw.githubusercontent.com/WasKKal/SOLARIS-UI-Library/main/Solaris.lua",
    "https://cdn.jsdelivr.net/gh/WasKKal/SOLARIS-UI-Library@main/Solaris.lua",
} -- 库源地址

-- 逐个尝试拉取 任一成功即可
local Solaris = nil
local failReason = nil
for _, url in ipairs(LIB_URLS) do
    local ok, mod = pcall(function()
        local src = game:HttpGet(url)
        if type(src) ~= "string" or #src < 1000 then return nil end
        local fn = loadstring(src)
        if not fn then return nil end
        return fn()
    end)
    if ok and type(mod) == "table" and type(mod.CreateWindow) == "function" then
        Solaris = mod
        break
    end
    if ok then
        if failReason == nil then failReason = "库返回内容无效" end
    else
        failReason = tostring(mod)
    end
end
if not Solaris then
    warn("[Solaris] 加载库失败：" .. tostring(failReason or "未知原因"))
    return
end

-- 创建窗口
local Win = Solaris.CreateWindow({
    Title = "SOLARIS", -- 底栏标识
    WindowTitle = "SOLARIS", -- 标题栏大标题
    Info = "RETRO SUNSET · 日落复古仪表盘", -- 标题栏副标题
    Proportion = 90, -- 初始窗口比例百分比 100 为 640x490 原始尺寸
    -- Position = Vector2.new(0, -20), -- 相对屏幕中心的初始偏移 可选
    -- Radius = 22, -- 窗口圆角 可选
    Tabs = { "GENERAL", "VISUAL", "SYSTEM" }, -- 初始选项卡 后续可用 AddTab 追加 超过最大宽度自动横向滑动
    -- TabWidth = 126, -- 单个选项卡宽度 可选
    -- TabGap = 6, -- 选项卡间距 可选
    -- TabMaxWidth = 600, -- 选项卡栏最大宽度 超出后变为横向滑动容器
    -- Draggable = true, -- 按住标题栏拖动窗口 支持鼠标与触摸
    -- ShowGauge = true, -- 显示左侧仪表盘
    -- ShowFooter = true, -- 显示底部状态条
    -- ShowTabBar = true, -- 显示选项卡栏
    -- CloseEnabled = true, -- 显示关闭键
    -- HideEnabled = true, -- 显示隐藏键
    -- ScaleEnabled = true, -- 显示比例切换键
    GaugeTitle = "SYSTEM STATUS", -- 仪表盘标题
    GaugeValue = "65", -- 仪表盘中心数值
    GaugeLabel = "WALK SPEED", -- 仪表盘数值下方标注
    ShowRPM = true, -- 显示右上角 RPM 机械圆章徽章 不填默认显示
    RPM = "78", -- RPM 机械圆章数字
    GaugeFooter = "1978 EDITION · ANALOG", -- 仪表盘底部小字
    GaugeStats = { -- 仪表盘下方两条统计 { 名称, 比例(0~1), 颜色 }
        { "FPS", 0.86, Color3.fromRGB(255, 107, 53) },
        { "PING", 0.42, Color3.fromRGB(74, 178, 128) },
    },
    -- Theme = { Sun = Color3.fromRGB(255, 122, 61) }, -- 覆盖任意调色板键 可选
    -- Fonts = { Regular = Enum.Font.Gotham, Bold = Enum.Font.GothamBold, Display = Enum.Font.GothamBlack }, -- 覆盖字体 可选
    OnScale = function(scale) -- 比例切换时追加回调 不覆盖默认切换行为
        print("[Solaris] 当前比例", math.floor(scale * 100 + 0.5) .. "%")
    end,
})

local General = Win:AddTab("General")
local Visual = Win:AddTab("Visual")
local System = Win:AddTab("System")

-- 通用控件参数
-- Title / Info / Default / Callback / ConfigKey
-- Accent / AccentTo / AccentWidth / RowHeight / Radius / Background / BorderColor / Visible / Disabled

-- 段落 仅展示文字
General:AddParagraph({
    Title = "Overview",
    Text = "一段说明文字，展示正文排版与行距配色的差异。",
})

-- 开关 支持 Get / Set / SetValue
local master = General:AddToggle({
    Title = "Master Switch",
    Info = "启用全部功能",
    Default = true,
    ConfigKey = "master", -- 自动写入 GetConfig() 并在 SetConfig 时回填
    Callback = function(v)
        print("[Solaris] Master Switch =", v)
    end,
})

-- 滑动条 Min / Max / Step 可选 SetMinMax 动态改范围
local speed = General:AddSlider({
    Title = "Walk Speed",
    Min = 0,
    Max = 200,
    Step = 1,
    Default = 65,
    ConfigKey = "walkSpeed",
    Callback = function(v)
        print("[Solaris] Walk Speed =", v)
    end,
})

-- 下拉菜单 选项点击循环切换 可用 SetOptions 重设列表
local preset = General:AddDropdown({
    Title = "Theme Preset",
    Options = { "Default", "Neon", "Minimal" },
    Default = "Neon",
    ConfigKey = "preset",
    Callback = function(v)
        print("[Solaris] Theme Preset =", v)
    end,
})

-- 颜色选择 点击色块在预设色之间循环 也可 SetValue(Color3.fromRGB(...))
local accent = General:AddColorPicker({
    Title = "Accent Color",
    Default = Color3.fromRGB(94, 234, 212),
    ConfigKey = "accent",
    Callback = function(c)
        print("[Solaris] Accent =", c)
    end,
})

-- 按钮 ButtonText / ButtonWidth 可选 SetText 动态改文字
local apply = General:AddButton({
    Title = "Apply",
    Info = "应用当前配置并弹出通知",
    ButtonText = "LAUNCH",
    Callback = function()
        local cfg = Win:GetConfig()
        Win:ShowNotify({
            Title = "Ready",
            Info = "Master=" .. tostring(cfg.master)
                .. " · Speed=" .. tostring(cfg.walkSpeed)
                .. " · " .. tostring(cfg.preset),
        })
    end,
})

-- 视觉页
Visual:AddParagraph({
    Title = "Appearance",
    Text = "下拉菜单与颜色可随时通过代码改写，示例见 System 页按钮。",
})

local glow = Visual:AddToggle({
    Title = "Sunset Glow",
    Info = "标题栏暖色光晕",
    Default = true,
    Accent = Color3.fromRGB(255, 183, 3),
    AccentTo = Color3.fromRGB(230, 57, 70),
})

local radiusSlider = Visual:AddSlider({
    Title = "Card Radius",
    Min = 4,
    Max = 16,
    Step = 1,
    Default = 10,
    ConfigKey = "cardRadius",
})

-- 系统页 演示方法调用
System:AddParagraph({
    Title = "Runtime",
    Text = "按钮直接调用窗口方法：改值、重设选项、缩放、最小化。",
})

System:AddButton({
    Title = "Mutate Controls",
    Info = "动态改写控件值",
    ButtonText = "MUTATE",
    Callback = function()
        master:Set(false)
        speed:SetValue(120)
        preset:SetOptions({ "Aurora", "Solaris", "Noir" })
        preset:SetValue("Solaris")
        accent:SetValue(Color3.fromRGB(255, 107, 53))
        apply:SetText("APPLIED")
        glow:SetCallback(function(v) print("[Solaris] Glow 回调已替换 =", v) end)
        Win:ShowNotify({ Title = "已改写", Info = "Toggles / Slider / Dropdown / Color", Accent = Color3.fromRGB(74, 178, 128) })
    end,
})

System:AddButton({
    Title = "Window Controls",
    Info = "缩放 · 最小化 · 恢复",
    ButtonText = "SHRINK",
    Callback = function()
        Win:SetScale(0.75)
        Win:ShowNotify({ Title = "75%", Info = "调用 Win:SetScale(0.75)", Width = 280 })
    end,
})

-- 窗口方法一览
-- Win:SetTitle("SOLARIS") -- 改底栏标识
-- Win:SetInfo("新的副标题") -- 改标题栏副标题
-- Win:SetScale(0.85) -- 直接设置比例 (0~1 小数)
-- Win:Minimize() -- 隐藏主窗并显示右上角恢复圆点
-- Win:Restore() -- 恢复主窗
-- Win:Close() -- 销毁界面
-- Win:GetConfig() / Win:SetConfig({ master = true, walkSpeed = 80 }) -- 读写带 ConfigKey 的控件值
-- Win:GetTabBar() -- 获取选项卡栏实例
-- Win:ShowNotify({ Title = "提示", Info = "内容", Width = 250 }) -- 弹出通知 支持 Icon / Accent / AccentTo / Position / Background / Radius

Win:ShowNotify({
    Title = "Ready",
    Info = "UI 已加载完成 · 这是通知样式预览",
})
