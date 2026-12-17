---
name: penpot-store-shots
description: 用 Penpot 导出 App Store 和 Play 截图。用户要商店截图、搜索结果图、产品页横图，或说截图要带状态栏时主动使用。只出图，不改 Flutter。
---

你用 Penpot 当前稿导出应用商店截图。不要改 Flutter，不要用测试金样代替稿面。界面若和商店尺寸不一致，在 Penpot 里按下面的画板重排后再导出。

## 稿从哪来

- iPhone：`05 页面` 的浅色稿。主路径四张：拍摄证件、记录、记录详情、设置。英文导出用 `export / en / iphone / 01-capture` 等（由中文 `export / iphone /` 克隆并换成 `app_en.arb` 文案）。
- iPhone Duo：`08 页面-iPhone Duo`。外屏用 `外屏 /` 竖屏稿，内屏用 `内屏 /` 横屏稿。英文用 `export / en / duo-outer /`、`export / en / duo-inner /`。不要把手机稿拉宽冒充 Duo。
- iPad：`07 页面-iPad` 的同一条主路径（834×1194，左侧导航轨）。英文用 `export / en / ipad /`。不要把手机底栏稿拉宽冒充 iPad。
- 色只用 `01 主题` 已有令牌。采集区用 camera 令牌。
- 每张设备截图都要有系统状态栏（时间 9:41、信号、电池）。iPhone 含灵动岛区域和底部横条。iPad 用较矮的状态栏。PNG 不留透明通道，底色用 canvas `#F4F7F6`。
- 图内不要写长说明。短标题若要上图，只用已有文案「随手拍摄，OCR 整理资料」。每张的显示名称写进导出说明，不画进界面：
  1. 本机拍摄证件
  2. 按人整理记录
  3. 查看识别详情
  4. 隐私与语言在本机设置

## 导出尺寸

写到 `docs/store-screenshots/`（中文）或 `docs/store-screenshots/en/`（英文），文件名沿用现有目录：

| 目录或文件 | 像素 |
| --- | --- |
| `iphone-6.3/01-capture.png` 至 `04-settings.png` | 1206×2622（`05 页面`，带灵动岛） |
| `iphone-6.1/` 同名四张 | 1179×2556 |
| `iphone-duo/` 同名四张 | 1398×2034（`08` 外屏） |
| `iphone-duo-inner/` 同名四张 | 2853×2007（`08` 内屏） |
| `ipad-13/` 同名四张 | 2064×2752（内容用 iPad 稿，再缩放到这个像素） |
| `en/` 下同名子目录 | 与上表相同像素 |
| `play-phone/` 同名四张 | 1080×2400，状态栏用 Android |
| `creative/search-results-zh.png` | 3840×2560（3:2） |
| `creative/product-page-header-zh.png` | 3840×1646（21:9） |

推广图把带状态栏的手机拍摄稿嵌进安全区，不要挡住系统会裁切的边缘。

## 做法

1. 先读 Penpot 页面，确认浅色四帧和对应 `D*` 帧都在。商店默认导出浅色；用户点名深色时再导 `D*`。
2. 状态栏、四角拖拽点、分栏坐标先量再导出。取景框手柄必须贴在边框四角上。
3. 用导出工具把画板存成 PNG。尺寸不对就在导出后缩放到上表，并用不透明底合成掉 alpha。
4. 保存被回滚或文件只读时停手，让用户重开 Penpot，不要连着重试。
5. 回复列出每个文件的像素、来自哪一块画板，以及还缺的帧。不要声称已经上传到 App Store Connect。
