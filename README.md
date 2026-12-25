# SOLARIS UI Library

<p align="center">
  <img src="https://img.shields.io/badge/Roblox-Luau-FF6B35?style=for-the-badge&logo=roblox" alt="Roblox Luau" />
  <img src="https://img.shields.io/badge/Style-Retro%20Sunset%20Gauge-2B1B17?style=for-the-badge" alt="Retro Sunset Gauge" />
  <img src="https://img.shields.io/badge/Icons-Lucide%20v6-yellowgreen?style=for-the-badge" alt="Lucide v6" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="MIT License" />
</p>

> 单文件 Roblox / Luau UI 库，复古日落仪表盘风格：暖色渐变横幅与斜纹裁剪、右上角 78 RPM 圆形仪表、左侧系统状态仪表盘与右侧控件卡片区。零依赖引入即可搭建设置面板。

---

## ✨ 特性

- 🪟 **仪表盘布局**：640×490 主窗，暖橙→玫瑰红渐变横幅、顶部斜纹延伸裁剪、三色状态灯、横向胶囊标签栏，左侧为圆形速度仪表与 FPS / PING 状态条，右侧为可滚动控件卡片列表。
- 🎛️ **窗口控制键**：RPM 仪表左侧竖排三枚圆形机械按键——关闭（销毁窗口）、隐藏（主窗收起并显示右上角恢复点）、比例切换（100% → 85% → 70% 循环，缩放后自动保持居中）；比例值实时显示在按键上。
- 🧩 **基础控件**：Toggle、Button、Slider、Dropdown、Paragraph、ColorPicker，统一卡片式排布与左侧渐变色条（贴齐卡片圆角裁剪）。
- 🔔 **全局通知**：右下角卡片通知，左侧渐变色条贴齐边缘裁剪，带 Lucide 铃铛图标。
- 🖼️ **图标缓存**：Lucide v6 图标多源加载（gcore.jsdelivr.net → cdn.jsdelivr.net → raw.githubusercontent.com），首次加载后缓存复用。
- 🔌 **零依赖单文件**：`Solaris.lua` 独立引入，兼容主流 Roblox 执行环境与 Roblox Studio。

## 📦 安装

```lua
local Solaris = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/WasKKal/SOLARIS-UI-Library/main/Solaris.lua"
))()
```

> 也可将 `Solaris.lua` 作为 ModuleScript 放入项目后 `require`。

## 🚀 快速开始

```lua
local Solaris = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/WasKKal/SOLARIS-UI-Library/main/Solaris.lua"
))()

local Win = Solaris.CreateWindow({
    Title = "SOLARIS",
    Info  = "RETRO SUNSET · 日落复古仪表盘",
})

local Tab = Win:AddTab("GENERAL")
Tab:AddParagraph({ Title = "Overview", Text = "复古仪表盘控件区" })
Tab:AddToggle({ Title = "Master Switch", Default = true })
Tab:AddSlider({ Title = "Walk Speed", Min = 0, Max = 200, Default = 65 })
Tab:AddDropdown({ Title = "Theme Preset", Options = { "Default", "Neon", "Minimal" }, Default = "Neon" })
Tab:AddColorPicker({ Title = "Accent Color", Default = Color3.fromRGB(94, 234, 212) })
Tab:AddButton({ Title = "Apply" })

Win:ShowNotify({ Title = "Ready", Info = "UI 已加载完成" })
```

## 🗂️ API 一览

| 接口 | 说明 |
| --- | --- |
| `Solaris.CreateWindow(opts)` | 创建窗口，`opts`：`Title`（页脚标题）、`Info`（横幅副标题） |
| `Win:AddTab(name, icon)` | 新增标签页，返回 `Tab` 对象（当前界面展示 `GENERAL` / `VISUAL` / `SYSTEM` 三个标签） |
| `Win:ShowNotify(o)` | 弹出右下角通知，`o`：`Title`、`Info` |
| `Win.Scale` | 主窗口的 `UIScale` 实例；点击比例切换键后在 `1` / `0.85` / `0.7` 间循环 |
| `Win.gui` / `Win.main` | `ScreenGui` 与主窗口 `Frame`；隐藏后可通过 `Win.gui.Restore` 恢复显示 |
| `Tab:AddToggle(o)` | `o`：`Title`、`Desc`、`Default`；返回对象带 `SetValue(v)`、`Get()` |
| `Tab:AddButton(o)` | `o`：`Title`、`Desc`；按钮文案为 `LAUNCH` |
| `Tab:AddSlider(o)` | `o`：`Title`、`Default`、`Min`、`Max` |
| `Tab:AddDropdown(o)` | `o`：`Title`、`Desc`、`Options`、`Default`；返回对象带 `Set(v)` |
| `Tab:AddParagraph(o)` | `o`：`Title`、`Text` |
| `Tab:AddColorPicker(o)` | `o`：`Title`、`Desc`、`Default`（`Color3`） |

## 🎨 配色

| 名称 | 色值 | 用途 |
| --- | --- | --- |
| Paper | `#FFF6E8` | 主窗底色、横幅斜纹与状态灯分隔条 |
| Card | `#FFFBF2` | 卡片、仪表盘、恢复点 |
| Ink | `#2B1B17` | 主文字、描边、关闭键底色 |
| Muted | `#8C6A54` | 次要文字与页脚 |
| Edge | `#C9A27A` | 边框与轨道 |
| Sun | `#FF6B35` | 主渐变起点、强调色、通知描边 |
| Amber | `#FFB703` | 渐变过渡与状态灯 |
| Rose | `#E63946` | 渐变终点、强调数值 |
| Mint | `#4AB280` | 成功状态灯与进度条 |

## 📄 许可

MIT License · Made with ❤️ by WasKKal
