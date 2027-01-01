# SOLARIS UI Library

<p align="center">
  <img src="https://img.shields.io/badge/Roblox-Luau-FF6B35?style=for-the-badge&logo=roblox" alt="Roblox Luau" />
  <img src="https://img.shields.io/badge/Aesthetic-Retro%20Sunset%20Gauge-2B1B17?style=for-the-badge" alt="Retro Sunset Gauge" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="MIT License" />
</p>

> 一场停留在 1978 年的日落：暖橙缓缓沉入玫瑰红，米白纸张承托深墨线条，机械仪表带着余温。

## 风格语言

**日落渐变** — 核心色调由落日橙过渡到玫瑰红，饱和而克制，像傍晚最后一束打在挡风玻璃上的光。渐变不做冷色穿插，始终保持暖调的统一情绪。

**纸与墨** — 底色是带一点奶油感的米白，近似旧仪表手册与黑胶内页的纸色；文字与描边使用深咖墨色而非纯黑，让对比更柔和、更有年代质感。次要信息退为浅棕，安静地辅佐主内容。

**斜切纹样** — 半透明纸色斜线以固定倾角切过暖色渐变，边缘利落裁断，带来速度感与胶片分镜般的节奏，是整套风格最具辨识度的装饰语言。

**机械圆章** — 圆形徽记、圆角按键与细描边共同构成模拟仪表的观感；粗黑数字配小号大写字母标注，像转速表与刻度盘上被打磨过的印刷字样。

**圆润与秩序** — 轮廓偏圆润，边角柔和而不松垮；色条以渐变收束于圆角边缘，既有手作印刷的温润，也保留工业制式的严谨。

**字体与图标** — Gotham 家族承担字形气质：Black 用于数字与标识，Bold 用于标题与标签，Regular 用于说明文字；Lucide 线性图标以细笔画呼应墨线，不做厚重的实心装饰。

**情绪** — 怀旧、温热、缓慢、可触摸。它不追求冷峻的科技感，而更像一台保养良好的老式座驾仪表：可靠、明晰，带着一点点浪漫。

## 色板

| 色彩 | 色值 | 气质 |
| --- | --- | --- |
| Paper | `#FFF6E8` | 旧纸与日光 |
| Card | `#FFFBF2` | 浅一号的纸面 |
| Ink | `#2B1B17` | 深咖墨线 |
| Muted | `#8C6A54` | 褪色的印刷注脚 |
| Edge | `#C9A27A` | 晒暖的金属细边 |
| Sun | `#FF6B35` | 落日主光 |
| Amber | `#FFB703` | 余晖过渡 |
| Rose | `#E63946` | 暮色收尾 |
| Mint | `#4AB280` | 一点清冽的点缀 |

## 主题

默认主题 **Solaris** 是日落纸墨配色，另附五套同结构主题，创建时指定或运行时切换均可：

| 主题 | 气质 |
| --- | --- |
| Solaris | 1978 日落 · 米白纸面，落日橙过渡到玫瑰红 |
| Midnight | 午夜靛蓝 · 深海军蓝纸面，电光蓝遇紫罗兰 |
| Aurora | 极光翡翠 · 深墨绿纸面，青绿与极光紫流转 |
| Ember | 余烬暖夜 · 深棕黑纸面，炉火橙与朱红 |
| Lagoon | 潟湖浅滩 · 冷白纸面，湖水青过渡到深海蓝 |
| Noir | 宣纸墨韵 · 素纸墨字，只留一抹朱砂 |

每套主题共用九个语义色位：`Paper / Card / Ink / Muted / Edge / Sun / Amber / Rose / Mint`，标题栏渐变、斜纹、卡片、控件与圆章都由这组色位统一驱动。`Solaris.GetThemes()` 取主题名列表，`Solaris.GetTheme(name)` 取色表副本，`CreateWindow({ Theme = "Midnight" })` 指定初始主题，也可传表覆盖任意色位作为自定义主题。

运行时调用 `Win:SetTheme(name)`：全窗按视觉层次错峰过渡颜色，标题栏掠过一道斜向光带、斜纹轻微位移，选项卡滑块扫光、卡片色条脉冲、圆章涟漪依次呼应；传入表即为自定义主题，`Win:SetTheme(name, { instant = true })` 可跳过动画直接落位，`Win:GetTheme()` 返回当前主题名或自定义表。

## 📄 许可

MIT License · Made with ❤️ by WasKKal
