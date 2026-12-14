# 随手拍 / Easy Snapshot — 架构与流程文档

> 文档版本：v1.2  
> 更新日期：2026-12-09  
> 代码库：`lib/`（Flutter 3.27+，Dart 3.6+）

---

## 1. 顶层架构

```mermaid
flowchart TB
    subgraph Presentation[presentation]
        Shell[AppShell\n底部导航 / 桌面侧栏]
        Session[CaptureSession\n取景 / 区域 / 识别 / 内联结果]
        Shell --> Capture[CapturePage / DesktopCapturePage]
        Capture --> Session
        Shell --> Library[LibraryPage]
        Shell --> Settings[SettingsPage]
        Shell --> Detail[RecordDetailPage / 字段页]
        Session --> Frames[FrameCatalogPage\n规格]
    end

    subgraph Application[application]
        Providers[providers/\nrecordStore / router / capture…]
        UiExt[record_store_state_ui.dart\nLocale / ThemeMode / pendingLines]
    end

    subgraph Data[data]
        Engine[RecordStore 引擎]
        Repo[RecordRepository\nSembast + 文件]
    end

    subgraph Domain[domain]
        Models[record / capture 模型]
        StateDto[RecordStoreState]
    end

    subgraph Recognition[recognition]
        Rec[Recognizer + TextEngine]
        Channel[MethodChannel snapshots/text]
    end

  Presentation --> Application
  Application --> Data
  Data --> Domain
  Data --> Recognition
  Engine --> Rec
  Rec --> Channel
  Providers --> Engine
  UiExt --> StateDto
```

---

## 2. 桌面与手持

macOS 与 Windows 使用 `isDesktop`：全宽窗口、左侧导航、`DesktopCapturePage` 只选图片。Android 与 iOS 仍用 390 宽手机列、底部导航和相机取景。识别与 `RecordStore` 两边共用，是否识别由 `FrameGroup.supportsOcr` 决定。桌面稿在 Penpot `05 页面` 的「桌面 / …」和「D 桌面 / …」。

## 3. 启动与依赖注入

```mermaid
sequenceDiagram
    participant Main as main.dart
    participant App as SnapshotsApp
    participant Store as RecordStore
    participant Rec as createAppRecognizer
    participant Platform as Platform Channel

    Main->>App: runApp UncontrolledProviderScope + SnapshotsApp
    App->>Store: recordStoreProvider.loadFromDisk
    alt Web
        Rec-->>Store: MockRecognizer
    else Mobile or Desktop
        Rec->>Platform: MethodChannel snapshots/text
        Platform-->>Rec: TextEngine 实例
        Rec-->>Store: LocalRecognizer TextEngine
    end
    App->>App: go_router + AppShell
```

**关键点**

- `bootstrap` 打开 `RecordRepository` 后 `ProviderContainer` override，再 `loadFromDisk` / `markPrefsPersistenceReady`
- 测试用 `ProviderScope(overrides: …)` 注入 `recordRepositoryProvider`、`photoPickerProvider` 等
- 代码生成：`dart run build_runner build --delete-conflicting-outputs`（`*.g.dart` 不进 Git；GitHub Actions CI 会自动跑）
- `createAppRecognizer()`：Web 返回 `MockRecognizer`；其余平台返回 `LocalRecognizer(createTextEngine())`
- `TextEngine` 通过条件导入在编译期分离平台实现

---

## 4. 采集流程（单页 CaptureSession）

手机与桌面均在 **同一页面** 完成拍照/选图和区域调整。白名单内的组继续识别并内联编辑；白名单外的组只裁切保存，然后回到取景。不再跳转独立的 Review / Processing / Result 路由（`/result` 仅为兼容 redirect）。

```mermaid
flowchart TD
    Start([CapturePage 挂载 CaptureSession]) --> Stage{CaptureStage}
    Stage -- live --> Cam{"supportsCamera"}
    Cam -- 是 --> Live[CameraPreview + CaptureMask]
    Cam -- 否 --> PickOnly[相册 / 选择照片]
    Live --> Photo[takePhoto]
    PickOnly --> Photo
    Photo --> PickRegion[pendingPhoto\nCaptureStage.pickRegion]
    PickRegion --> Adjust[裁剪四角 / 确认区域]
    Adjust --> OcrGate{supportsOcr}
    OcrGate -- 白名单内 --> Rec[finishRecognition\nprocessing 态]
    Rec --> Engine[Recognizer + TextEngine]
    Engine --> Pending[pendingResult]
    Pending --> Inline[CaptureStage.inlineResult\n字段编辑 + OCR 叠加]
    Inline --> Save[savePending\n保留预览]
    OcrGate -- 白名单外 --> CropOnly[saveCroppedPhoto\n只保留裁切图]
    CropOnly --> LiveBack[回到取景]
    Adjust --> Discard[discardPending → live]
    Inline --> Discard
```

选区主按钮看 `currentFrame.group.supportsOcr`。`FrameGroup.ocrWhitelist` 是 `file`、`certificate`、`plate`、`receipt`（文件、卡证、车牌、票据），按钮为「开始识别」，保存后留在区内结果。`portrait` 与 `custom`（含自建比例）不在白名单，按钮为「保存」：`_prepareCrop` 写出裁切图，`saveCroppedPhoto` 写入一条字段为空的记录，不调用识别器，也不进入 processing 或区内结果。

**局部 Riverpod**：`previewTransformProvider`、`captureControllerProvider` 与 `recordStoreProvider` 协同驱动阶段切换；`CaptureSession` 根据 `RecordStoreState.pendingPhoto` / `pendingResult` 推导阶段。

---

## 5. 网络与远程数据

当前版本 **无 REST/GraphQL 等 HTTP 客户端**（未依赖 `dio` / `http`）。数据路径仅为：

- 本地 **Sembast** 与 **文件系统**（`RecordRepository`）
- 平台 **MethodChannel**（`snapshots/text`）调用系统 OCR
- **SharedPreferences**（用户偏好）

若未来增加同步或鉴权，建议在 `lib/data/remote/` 封装 IO，经 `application` 暴露给 UI；**presentation 不直连 HTTP**。

---

## 6. 识别管线详细流程

只对 `FrameGroup.supportsOcr` 为真的组运行。证件照和自定义比例在裁切之后直接保存，不进入下面的引擎。

```mermaid
flowchart LR
    subgraph Input[输入]
        PhotoBytes[Photo bytes\nUint8List]
    end

    subgraph PlatformText[平台文本引擎]
        Channel[MethodChannel snapshots/text]
        Android[Android ML Kit\nChineseTextRecognizer]
        iOS[iOS Vision\nVNRecognizeTextRequest]
        Mac[macOS Vision\n同 iOS]
        Win[Windows WinRT\nOcrEngine]
        Linux[Tesseract CLI\nchi_sim+eng]
    end

    subgraph Dart[Dart 层处理]
        Lines["OcrDocument.lines<br/>字符串列表"]
        FullText[OcrDocument.text\n合并全文]
    end

    subgraph Parse[字段解析]
        Parser[FieldParser.parse]
        Plate["车牌 正则加格式化<br/>京A·12345"]
        Cert["证件 18位号码加姓名行"]
        Generic["通用 全文加低置信度提示"]
    end

    subgraph Output[输出]
        Record["SnapshotRecord<br/>fields RecordField 列表"]
    end

    PhotoBytes --> Channel
    Channel --> Android
    Channel --> iOS
    Channel --> Mac
    Channel --> Win
    Channel --> Linux
    Android --> Lines
    iOS --> Lines
    Mac --> Lines
    Win --> Lines
    Linux --> Lines
    Lines --> FullText
    FullText --> Parser
    Parser --> Plate
    Parser --> Cert
    Parser --> Generic
    Plate --> Record
    Cert --> Record
    Generic --> Record
```

**异常分支**

- `TextEngineException`（权限/语言包缺失/平台不支持） → `FieldValue.ocrUnavailable`
- 空/解析失败 → `FieldValue.checkOriginal`（提示查看原图）
- 绝不虚构“张三”等示例数据

---

## 7. 采集框规格体系

```mermaid
classDiagram
    class FrameGroup {
        <<enumeration>>
        file
        certificate
        portrait
        plate
        receipt
        custom
        +bool supportsOcr
    }
    note for FrameGroup "ocrWhitelist 为 file、certificate、plate、receipt。portrait 与 custom 为 false"
    class CaptureFrame {
        +String id
        +String name
        +double aspect
        +ContourKind contour
        +double windowScale
    }
    class ContourKind {
        <<enumeration>>
        none
        card
        book
        passport
        wide
        car
        ev
        truck
        moto
    }
    class FrameLayout {
        +Rect frameRect
        +Rect objectRect
    }
    note for FrameLayout "frameRect 虚线采集框外接矩形；objectRect 内部标的物矩形"
    FrameGroup "1" --> "*" CaptureFrame
    CaptureFrame --> ContourKind
    CaptureFrame --> FrameLayout : layoutFrame
```

**内置规格**（`capture_frames.dart`）

| 组 | 规格 | aspect | contour | 用途 | OCR |
|---|---|---|---|---|---|
| 通用 `file` | A4 / A3 / A5 / B5 / Letter / 名片 | 各纸张比例 | book | 文档/纸张 | 识别 |
| 卡证 `certificate` | 身份证 / 户口本 / 护照 / 驾驶证 / 银行卡 / 社保卡 / 行驶证 | 标准比例 | card | 卡片证件 | 识别 |
| 照片 `portrait` | 一寸 / 小一寸 / 大一寸 / 二寸 / 签证 | 照片比例 | none | 证件照 | 不识别，裁切后保存 |
| 车牌 `plate` | 蓝牌 / 新能源 / 黄牌双行 / 摩托车 | 车牌比例 | car/ev/truck/moto | 车牌识别 | 识别 |
| 票据 `receipt` | 发票 / 小票 / 二维码 | 各票据比例 | — | 票据 | 识别 |
| 自定义 `custom` | 内置比例与自建比例 | 用户比例 | — | 自由裁切 | 不识别，裁切后保存 |

---

## 8. UI 组件树（取景页）

```mermaid
graph TD
    CapturePage[CapturePage]
    CapturePage --> TopBar[TopBar\n科目下拉/闪光灯/切摄]
    CapturePage --> CapturePanel["CapturePanel<br/>约 420 高圆角容器"]
    CapturePanel --> CamPreview[CameraPreviewWidget\nCameraPreview 或 静态遮罩]
    CapturePanel --> CaptureMask[CaptureMask\nIgnorePointer 遮罩层]
    CaptureMask --> Glass[BackdropFilter sigma 16\ncaptureGlass]
    CaptureMask --> FramePainter[CustomPainter\n虚线框/轮廓/边框]
    CaptureMask --> ScanMatrix[ScanMatrix\n固定点阵 + 扫描带]
    CaptureMask --> LabelChip[左上角标签]
    CapturePage --> FrameTabs[FrameTabs\n规格横向标签]
    CapturePage --> BottomActions[BottomActions\n相册/快门/切摄 或 选择照片]
    CapturePage --> PrivacyNotice[PrivacyNotice\n本地识别提示]
```

**关键渲染细节**

- `CaptureMask` 用 `IgnorePointer` 让触摸穿透到预览层
- 毛玻璃 = `BackdropFilter(sigma: 16)` + `captureGlass`（浅 50% / 深 45%）
- 虚线框 `strokeWidth 1.5`，圆角 2，颜色 `cameraText`
- 扫描带：固定 5px 间距、2px 直径点阵，仅带内渐变亮起，速度 0.05 px/ms 匀速

---

## 9. 记录存储与列表

```mermaid
flowchart LR
    subgraph Memory[内存]
        Store["RecordStore<br/>SnapshotRecord 列表"]
    end
    subgraph Persist[持久化]
        UserPrefs["SharedPreferences<br/>cfg 前缀用户配置"]
        DB[(Sembast records_v1)]
        Media["records/id/照片 jpg"]
    end
    Store -->|savePending| Media
    Store -->|savePending| DB
    UserPrefs -->|启动| Store
    DB -->|启动| Store
    Store -->|records getter| LibraryPage[LibraryPage\nListView + 搜索/筛选]
    LibraryPage --> Detail[RecordDetailPage]
```

**字段结构**

```
SnapshotRecord
  id: String
  time: RecordTime
  group: FrameGroup
  frame: CaptureFrame
  fields: RecordField[]
    RecordField
      key: FieldKey
      plain: String
      masked?: String
      maskBadge?: String
      value: FieldValue(enum)
```

---

## 10. 主题与国际化

```mermaid
flowchart TB
    subgraph Theme[主题系统]
        AppTheme[ThemeData\nlight + dark]
        Palette[AppPalette ThemeExtension\ncontext.palette]
        IconTone["IconTone.of palette<br/>brand/action/ink/muted"]
    end
    subgraph I18n[国际化]
        ARB_ZH[app_zh.arb]
        ARB_EN[app_en.arb]
        Gen[flutter gen-l10n\nAppLocalizations]
        Lookup[l10n_lookup.dart\nfieldText/enum 文案]
    end
    AppTheme --> Palette
    Palette --> IconTone
    ARB_ZH --> Gen
    ARB_EN --> Gen
    Gen --> Lookup
    Lookup --> UI[所有可见文案]
```

- 颜色**仅**在 `lib/theme/app_colors.dart` 定义，组件里用 `context.palette.xxx`
- 图标用 `SspIcon(name, tone: IconTone.xxx)` 自动跟随主题
- 文案统一在 `.arb`，代码里 `context.l10n.xxx`

---

## 11. 测试策略

| 层级 | 工具 | 覆盖 |
|---|---|---|
| 单元 | `flutter_test` | `FieldParser`（车牌/证件/空/不可用） |
| Widget | `flutter_test` | 捕获/识别/保存全链路、语言切换、外观切换、搜索/脱敏 |
| 平台 | 手工/真机 | Android/iOS/macOS/Win/Linux/Web 相机/相册/OCR |
| 静态 | `flutter analyze` | 严格模式、无 `Color(0x...)` 泄漏 |

**测试关键点**

- `WidgetsBinding.instance.runtimeType.contains('Test')` 分支冻结动画
- `RecordStore` 注入 `MockRecognizer`，`pickPhoto` 返回 `'sample'`
- 桌面端测试走相册分支（`supportsCamera == false`）

---

## 12. 模块边界

| 层 | 路径 | 允许 |
|---|---|---|
| domain | `lib/domain/` | 记录/采集模型、`RecordStoreState`（无 `material` / OCR 行类型）；无 Riverpod、无页面 Widget |
| data | `lib/data/` | `RecordStore` 引擎、持久化、预览变换数据类 |
| application | `lib/application/` | `@riverpod`、`goRouterProvider`、`record_store_state_ui.dart` |
| presentation | `lib/presentation/` | `features/*`、`shared/*`、`shell/*`；feature 之间不互引 |
| infra | `recognition/`、`theme/`、`l10n/`、`platform/` | OCR、主题、文案、平台能力 |

依赖方向：`presentation → application → data → domain`；`recognition` 可被 `data` 引用；`domain` 仅保留 `OcrImageSpace` 等与采集坐标相关的枚举，详细 OCR DTO 仍在 `recognition/`。

## 13. 目录结构速览

```
lib/
├── main.dart
├── app/                     # SnapshotsApp、bootstrap
├── domain/
│   ├── record/              # SnapshotRecord、FieldKey、record_models.dart
│   ├── capture/             # CaptureFrame、CropRegion、capture_models.dart
│   └── store/               # RecordStoreState
├── data/
│   ├── store/               # RecordStore 引擎、sample_records
│   ├── persistence/
│   └── preview_transform.dart
├── application/
│   ├── providers/           # recordStoreProvider、goRouterProvider…
│   └── record_store_state_ui.dart
├── presentation/
│   ├── shell/               # AppShell、导航
│   ├── shared/              # design_system、media、records
│   └── features/            # capture、library、record、settings、frames
├── recognition/
├── theme/
├── l10n/
└── platform/
```

---

## 14. 常用开发命令

```bash
# 依赖与生成
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs

# 静态检查
flutter analyze

# 单测 + Widget 测试
flutter test

# 运行（移动端需真机/模拟器）
flutter run -d <device_id>

# 构建
flutter build apk --release
flutter build ios --release
flutter build macos --release
flutter build windows --release
flutter build linux --release
flutter build web --release
```

---

> 文档由 Mermaid 编写，放在 `docs/` 目录，随代码版本管理。  
> 渲染方式：GitHub / GitLab / VS Code (Markdown Preview Mermaid) / `mmdc` 导出 PDF/PNG。