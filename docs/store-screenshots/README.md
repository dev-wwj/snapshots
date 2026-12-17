# 商店截图

与 [App Store 素材最佳实践](https://developer.apple.com/app-store/asset-best-practices/) 对齐：

- 设备截图展示**真实应用界面**，并绘制 iOS / Android **状态栏**（测试环境默认无系统栏，由 `StoreScreenshotFrame` 补齐）。
- PNG **无透明通道**（`flatten_store_pngs.dart`）。
- 推广图单独放在 `creative/`，尺寸为搜索结果（3:2）与产品页横图（21:9）。

## 生成

```bash
SNAPSHOT_SCREENSHOTS=1 flutter test --update-goldens test/dev/store_screenshots_test.dart
dart run test/dev/scale_store_screenshots.dart
dart run test/dev/flatten_store_pngs.dart
```

## 目录

带灵动岛的 iPhone 和 iPhone Duo 截图从 Penpot 浅色稿导出。iPhone 用 `05 页面`，Duo 外屏和内屏用 `08 页面-iPhone Duo`。每张都有状态栏、灵动岛和底部横条，PNG 不透明，底色 `#F4F7F6`。

英文界面截图在 `en/` 下，目录名与上表相同。画板为 Penpot `export / en / …`（标签来自 `app_en.arb`，样例姓名/车牌/地址仍可保留中文）。

| 路径 | 像素 | 来源 |
| --- | --- | --- |
| `en/iphone-6.3/` | 1206×2622 | `05 页面` · `export / en / iphone /` |
| `en/iphone-6.1/` | 1179×2556 | 同上 |
| `en/iphone-duo/` | 1398×2034 | `08` · `export / en / duo-outer /` |
| `en/iphone-duo-inner/` | 2853×2007 | `08` · `export / en / duo-inner /` |
| `en/ipad-13/` | 2064×2752 | `07` · `export / en / ipad /` |

同一槽位还接受横屏像素（iPhone `2622×1206`、`2556×1179`，Duo `2034×1398`、`2007×2853`）。当前界面是竖屏手机 / 竖屏外屏 / 横屏内屏，所以只出对应方向。App 预览视频尺寸 `1920×886` 与 `886×1920` 未生成。

| 路径 | 像素 | 来源 | 用途 |
| --- | --- | --- | --- |
| `iphone-6.3/` | 1206×2622 | `05 页面` 浅色主路径 | App Store 6.3″ |
| `iphone-6.1/` | 1179×2556 | 同上，等比放入画布 | App Store 6.1″ |
| `iphone-duo/` | 1398×2034 | `外屏 /` 浅色主路径 | iPhone Duo 外屏 |
| `iphone-duo-inner/` | 2853×2007 | `内屏 /` 浅色主路径 | iPhone Duo 内屏 |
| `ipad-13/` | 2064×2752 | `07 页面-iPad` | App Store 13″ iPad |
| `play-phone/` | 1080×2400 | Android 状态栏 | Google Play 手机 |
| `creative/search-results-zh.png` | 3840×2560 | — | App Store 搜索结果创意 |
| `creative/product-page-header-zh.png` | 3840×1646 | — | App Store 产品页置顶 |

## App Store Connect 截图标题（可选）

在后台为每张设备截图填写显示名称即可，不必嵌入图片：

| 文件 | 简体中文 | English |
| --- | --- | --- |
| 01-capture | 本机拍摄证件 | Capture a document on this device |
| 02-library | 按人整理记录 | Records kept on this device |
| 03-detail | 查看识别详情 | Check the recognized text |
| 04-settings | 隐私与语言在本机设置 | Privacy and language stay on device |