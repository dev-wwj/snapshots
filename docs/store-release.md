# 商店发布材料

安装包里的名称、权限说明、隐私清单、包名和字体已经准备好。下面是填 App Store Connect 和 Play 后台时用的文案。商店截图由 `test/dev/store_screenshots_test.dart` 从真实界面导出，并加上与设备一致的系统状态栏（与 [App Store 素材规范](https://developer.apple.com/app-store/asset-best-practices/) 中「应用使用中」截图一致）；不要用纯设计稿冒充界面。

版本以 `pubspec.yaml` 的 `1.0.0+26121702` 为准。构建号是 `yyMMdd` 加两位序号，当天从 `01` 起。iOS 包名 `com.fydd.camera`，Android 与 macOS 包名 `com.snapshots.snapshots`。两个包名第一次上传之后都不能改。

## 上传密钥

正式包读取 `android/key.properties`，这个文件不提交。没有它时，本地 `flutter run --release` 仍用 debug 签名，不能拿去上架。

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

把 `android/key.properties.example` 复制为 `android/key.properties`，填密码，并把 `storeFile` 写成密钥文件的绝对路径。上传到 Play 后启用 Play 应用签名，上传密钥只留在本机。

## 隐私政策

托管下面全文，把网址填进两个商店。支持页和版权文案见 [support.md](support.md)、[copyright.md](copyright.md)。

### 中文

随手拍把拍摄的照片和识别出的文字只保存在这台设备上。

- 相机用于拍摄证件、文件和车牌。相册用于选择已有图片，以及在你确认后保存裁剪图。
- 识别在设备上完成，照片和识别结果不会上传。
- 没有账号，没有广告，也不做跨应用追踪。
- 分享由你发起，内容只交给你选中的本机应用。
- 你可以在记录里删除照片和识别结果。卸载应用会一并删除仍留在应用内的数据；已经保存到系统相册的图片由系统相册管理。
- 界面字体随安装包提供，正式版不为此联网。

### English

Easy Snapshot keeps the photos you take and the text it recognizes on this device.

- The camera is used to photograph documents and plates. The photo library is used to pick an existing picture and, when you confirm, to save a cropped image.
- Recognition runs on the device. Photos and recognized text are not uploaded.
- There is no account, no advertising, and no cross-app tracking.
- Sharing happens only when you start it, and only to an app you choose on this device.
- You can delete a record, including its photo and recognized text. Uninstalling the app deletes data still stored inside it. Pictures already saved to the system library stay with that library.
- The interface fonts are included in the app. The release build does not download them.

## App Store

目标仍包含 iPhone 和 iPad（`TARGETED_DEVICE_FAMILY = 1,2`），所以除了 iPhone 截图，还要 iPad 截图。若之后改成只上 iPhone，可以去掉 iPad 截图。

| 项 | 填写 |
| --- | --- |
| 名称 | 随手拍 |
| 副标题 | 随手拍摄，OCR 整理资料 |
| 英文副标题 | Snap, OCR, organize |
| 主要语言 | 简体中文 |
| 英文名 | Easy Snapshot |
| 类别 | 工具 |
| 关键词 | 证件,车牌,扫描,护照,驾照,识别 |
| 版权 | Copyright © 2026 fydd. All rights reserved. |
| 支持网址 | 发布 [support.md](support.md) 后的 https 地址 |
| 年龄分级 | 没有不受限网页、没有用户生成内容的公开分享、没有赌博。按问卷选 4+ |
| 出口合规 | 安装包已标记不使用非豁免加密，上传时选「否」 |

对外短句和不能写的范围见 [marketing.md](marketing.md)。

描述：

随手拍用来拍摄证件、文件和车牌，并在这台设备上整理识别结果。

照片和文字只保存在本机。你可以按国家切换常用证件和车牌，复制或分享某一条记录，也可以随时删除。

英文描述：

Easy Snapshot photographs documents and plates, then keeps the recognized text on this device.

Photos and text stay on the device. You can switch the document and plate set by country, copy or share a record, and delete it at any time.

隐私营养标签：

- 数据类型：照片或视频
- 用于追踪：否
- 关联用户身份：否
- 用途：App 功能
- 不声明诊断、广告或联系人

识别出的姓名和证件号随照片留在本机，开发者拿不到。问卷若把「从不离开设备、开发者无法访问」单独列为不必披露，仍按上面的照片一项填写，避免审核认为相机应用漏报照片。

截图在 `docs/store-screenshots/`。重新生成：

```bash
SNAPSHOT_SCREENSHOTS=1 flutter test --update-goldens test/dev/store_screenshots_test.dart
dart run test/dev/scale_store_screenshots.dart
dart run test/dev/flatten_store_pngs.dart
```

**设备截图**（每张为不透明 PNG，含状态栏 / 主页指示条）：

- `iphone-6.9/`、`iphone-6.5/`：1320 × 2868、1284 × 2778（6.5″ 档）
- `ipad-13/`：2064 × 2752
- `play-phone/`：1080 × 2400，Play 手机截图用这一组

每个设备目录四张：`01-capture` 证件拍摄、`02-library` 记录、`03-detail` 详情、`04-settings` 设置（含国家）。

在 App Store Connect 可为每张截图填**显示名称**（不必画进图里），建议：

| 文件 | 显示名称（简体） |
| --- | --- |
| 01-capture | 本机拍摄证件 |
| 02-library | 按人整理记录 |
| 03-detail | 查看识别详情 |
| 04-settings | 隐私与语言在本机设置 |

**推广素材**（新版产品页，见同上 Apple 文档）：

- `creative/search-results-zh.png`：3840 × 2560（3:2），App 搜索结果
- `creative/product-page-header-zh.png`：3840 × 1646（约 21∶9），产品页置顶横图

图中短文案已用副标题「随手拍摄，OCR 整理资料」；上架前在后台核对安全区，避免与系统 UI 重叠。

1024 图标用 `design/app-icon/exports/app_icon_1024.png`。

## Play

| 项 | 填写 |
| --- | --- |
| 应用名 | 随手拍 |
| 默认语言 | 简体中文 |
| 英文名 | Easy Snapshot |
| 简短说明 | 在本机拍摄证件和车牌，识别结果不上传。 |
| 完整说明 | 与上面的中文描述相同；英文商店语言用英文描述 |
| 类别 | 工具 |
| 内容分级 | 问卷里没有暴力、色情、赌博或用户间交流 |

数据安全：

- 不收集会离开设备的数据，不与第三方共享
- 正式版没有联网权限；识别、记录和字体都在安装包或本机完成
- 照片通过系统选择器读取，不申请「所有照片」权限
- 用户可在应用内删除记录

图形：

- 高分辨率图标 512 × 512，从现有 1024 图标缩小
- 置顶大图 1024 × 500，底色 `#F4F7F6`，标记用 `design/app-icon/exports/adaptive_foreground_1024.png`
- 手机竖屏截图用 `docs/store-screenshots/play-phone/`

## 还要你本人填写

- 隐私政策的公开网址
- 把 [support.md](support.md) 发布出去之后的支持网址
- Play 置顶大图 1024 × 500
- 本机的 `android/key.properties` 与上传密钥
