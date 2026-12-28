-- SOLARIS UI Library 完整示例
-- 演示窗口定制、动态面板、选项卡、全部控件、取值/改值、配置读写与通知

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
-- 界面自动挂载到 gethui() 隐藏容器 全部控件层级统一抬升 1000000
local Win = Solaris.CreateWindow({
    Title = "SOLARIS", -- 底栏标识
    WindowTitle = "SOLARIS", -- 标题栏大标题
    Info = "RETRO SUNSET · 日落复古仪表盘", -- 标题栏副标题
    ShowRPM = true, -- 显示右上角 RPM 机械圆章徽章 不填默认显示
    RPM = "78", -- RPM 机械圆章数字 可传数字或字符串 也可直接传配置表
    RPMBadge = { -- 徽章定制 全部可选
        Size = 60, -- 直径
        Label = "RPM", -- 圆章下方小字
        Min = 0, -- 动态游标量程下限
        Max = 100, -- 动态游标量程上限 决定游标绕圆角度
        -- X = 558, Y = 11, -- 徽章在标题栏中的位置 不填自动靠右
        -- Background = Color3.fromRGB(255, 246, 232), -- 底色
        -- Border = Color3.fromRGB(43, 27, 23), -- 描边色
        -- BorderWidth = 2, -- 描边粗细
        -- NumberColor = Color3.fromRGB(43, 27, 23), -- 数字颜色
        -- LabelColor = Color3.fromRGB(230, 57, 70), -- 标签颜色
        -- DotColor = Color3.fromRGB(255, 183, 3), -- 游标与脉冲环颜色
        -- NumberSize = 22, LabelSize = 9, -- 字号
        -- LabelVisible = true, -- 是否显示下方标签
    },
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

-- 左侧面板跟随所属选项卡 仅该页存在 切到无面板页时控件自动向左铺满
-- 面板是圆形进度条 刻度随数值点亮 支持 Min / Max 映射进度范围
local gauge = General:AddGauge({
    Title = "FRAME RATE", -- 面板标题
    Min = 0, -- 进度下限
    Max = 240, -- 进度上限 决定圆形进度条刻度比例
    Value = 60, -- 当前数值
    Label = "FPS", -- 数值下方标注
    Footer = "1978 EDITION · ANALOG", -- 底部小字
    Stats = { -- 两条统计 { 名称, 比例(0~1), 颜色 }
        { "LOAD", 0.25, Color3.fromRGB(255, 107, 53) },
        { "PING", 0.42, Color3.fromRGB(74, 178, 128) },
    },
})
-- gauge:Get() / gauge:SetValue(v) / gauge:SetRange(min, max) / gauge:SetTitle("...") / gauge:SetLabel("...")
-- gauge:SetFooter("...") / gauge:SetStats({...}) / gauge:Show() / gauge:Hide()
-- 统计进度条改值带微动效 填充过渡 + 扫光 + 亮边脉冲 + 标签闪色 传入第二参数 true 可即时落位

-- 所有交互均带过渡动画 开关滑钮 / 滑条填充 / 按钮按压 / 下拉展开 / 页签滑块 / 面板让位 / 通知滑入淡出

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

-- FPS 滑条 调用 setfpscap() 并同步圆形进度条
local fps = General:AddSlider({
    Title = "FPS Cap",
    Info = "调用 setfpscap() 动态变更圆形进度条",
    Min = 30,
    Max = 240,
    Step = 5,
    Default = 60,
    ConfigKey = "fps",
    Callback = function(v)
        if type(setfpscap) == "function" then setfpscap(v) end
        gauge:SetValue(v)
        print("[Solaris] FPS Cap =", v, "· Gauge =", gauge:Get())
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
                .. " · FPS=" .. tostring(cfg.fps)
                .. " · " .. tostring(cfg.preset),
        })
    end,
})

-- 视觉页 无面板 控件自动铺满整行
Visual:AddParagraph({
    Title = "Appearance",
    Text = "本页没有左侧面板，控件向左铺满；切回 General 时面板会滑入并让位。",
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

-- 系统页 演示动态面板与方法调用
System:AddParagraph({
    Title = "Runtime",
    Text = "面板按需挂载：打开开关会在当前页动态生成面板并挤开控件，关闭后控件重新铺满。",
})

local dynPanel = nil
System:AddToggle({
    Title = "Telemetry Panel",
    Info = "按需挂载左侧面板",
    Default = false,
    ConfigKey = "telemetry",
    Callback = function(v)
        if v then
            if not dynPanel then
                dynPanel = System:AddGauge({
                    Title = "TELEMETRY",
                    Min = 0,
                    Max = 100,
                    Value = 42,
                    Label = "LOAD",
                    Footer = "DYNAMIC PANEL · 按需挂载",
                    Stats = {
                        { "CPU", 0.42, Color3.fromRGB(255, 107, 53) },
                        { "MEM", 0.28, Color3.fromRGB(74, 178, 128) },
                    },
                })
            else
                dynPanel:Show()
            end
        elseif dynPanel then
            dynPanel:Hide()
        end
    end,
})

System:AddButton({
    Title = "Mutate Controls",
    Info = "动态改写控件值",
    ButtonText = "MUTATE",
    Callback = function()
        master:Set(false)
        fps:SetValue(144)
        preset:SetOptions({ "Aurora", "Solaris", "Noir" })
        preset:SetValue("Solaris")
        accent:SetValue(Color3.fromRGB(255, 107, 53))
        apply:SetText("APPLIED")
        glow:SetCallback(function(v) print("[Solaris] Glow 回调已替换 =", v) end)
        gauge:SetStats({
            { "LOAD", 0.68, Color3.fromRGB(255, 107, 53) },
            { "PING", 0.54, Color3.fromRGB(74, 178, 128) },
        })
        Win:SetRPM(120) -- 动态改徽章数值 数字弹跳 + 游标滑动 + 脉冲环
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

-- 通知说明
-- 默认 3.6 秒自动淡出 不常驻
-- 鼠标移入暂停计时 移出继续 点击通知立即关闭
-- 多条通知自动堆叠 最多同时显示 4 条 超出先移除最早一条
-- Win:ShowNotify({ Title, Info, Width, Duration, Icon, Accent, AccentTo, Background, Radius, Position, Callback })

-- 窗口方法一览
-- Win:SetTitle("SOLARIS") -- 改底栏标识
-- Win:SetInfo("新的副标题") -- 改标题栏副标题
-- Win:SetScale(0.85) -- 直接设置比例 (0~1 小数)
-- Win:Minimize() -- 隐藏主窗并显示右上角恢复圆点
-- Win:Restore() -- 恢复主窗
-- Win:Close() -- 销毁界面
-- Win:GetConfig() / Win:SetConfig({ master = true, fps = 120 }) -- 读写带 ConfigKey 的控件值
-- Win:GetTabBar() -- 获取选项卡栏实例
-- Win:SetRPM(120) / Win:GetRPM() -- 动态改徽章数字 带弹跳与游标动画
-- Win:SetRPMBadge({ Label = "SPD", Background = Color3.fromRGB(10, 40, 60), Min = 0, Max = 300 }) -- 运行时改徽章样式
-- Win:SetRPMVisible(false) / Win:SetRPMVisible(true) -- 徽章收起与弹出

Win:ShowNotify({
    Title = "Ready",
    Info = "UI 已加载完成 · 通知 3.6 秒后自动消退",
})
