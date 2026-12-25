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

-- 创建窗口 仅保留基础标题与 RPM 徽章配置
local Win = Solaris.CreateWindow({
    Title = "SOLARIS", -- 底栏标识
    WindowTitle = "SOLARIS", -- 标题栏大标题
    Info = "RETRO SUNSET · 日落复古仪表盘", -- 标题栏副标题
    ShowRPM = true, -- 显示右上角 RPM 机械圆章徽章 不填默认显示
    RPM = "78", -- RPM 机械圆章数字
    -- Theme = { Sun = Color3.fromRGB(255, 122, 61) }, -- 覆盖任意调色板键 可选
    -- Fonts = { Regular = Enum.Font.Gotham, Bold = Enum.Font.GothamBold, Display = Enum.Font.GothamBlack }, -- 覆盖字体 可选
    OnScale = function(scale) -- 比例切换时追加回调 不覆盖默认切换行为
        print("[Solaris] 当前比例", math.floor(scale * 100 + 0.5) .. "%")
    end,
})

-- 选项卡按需添加 无默认选项卡 点击页签会滑动切换并淡入对应控件
local General = Win:AddTab("General")
local Visual = Win:AddTab("Visual")
local System = Win:AddTab("System")

-- 左侧仪表盘作为控件按需调用 未调用时右侧控件区左右占满
local gauge = General:AddGauge({
    Title = "SYSTEM STATUS", -- 仪表盘标题
    Value = "65", -- 中心数值
    Label = "WALK SPEED", -- 数值下方标注
    Footer = "1978 EDITION · ANALOG", -- 底部小字
    Stats = { -- 两条统计 { 名称, 比例(0~1), 颜色 }
        { "FPS", 0.86, Color3.fromRGB(255, 107, 53) },
        { "PING", 0.42, Color3.fromRGB(74, 178, 128) },
    },
})
-- gauge:SetValue(88) / gauge:SetTitle("...") / gauge:SetLabel("...") / gauge:SetFooter("...") / gauge:SetStats({...})

-- 所有交互均带过渡动画 开关滑钮 / 滑条填充 / 按钮按压 / 下拉展开 / 页签滑块 / 通知滑入 / 窗口淡入淡出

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

-- 下拉菜单 点击展开选项列表 选中后收起 可用 SetOptions 重设列表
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
