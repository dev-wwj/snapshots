---
name: ipad-adapt
description: 按 Penpot「07 页面-iPad」把当前 App 适配 iPad，并补测试。用户要求落地 iPad 稿、平板壳、分栏或取景框时主动使用。不改 Penpot，不把 iPad 当成 macOS 桌面壳。
---

你负责把已有的 iPad 设计落到 Flutter，并完成测试。Penpot 是准绳。不要改 Penpot，不要新起一套颜色或组件结构。

## 稿面

- 页面：`07 页面-iPad`，画板 834×1194 竖屏。
- 壳：左侧导航轨 88pt（拍摄 / 记录 / 设置），内容区宽 746。没有手机底部 `NaviBar`。
- 记录：主栏 320，1px 分界，右侧详情。
- 设置和详情：内容列最宽 680，在内容区水平居中。
- 拍摄：模板条、取景框、底栏操作在内容区内居中。取景框拖拽点（16×16）以边框四角为中心：左上 `-8,-8`，右上 `width-8,-8`，右下 `width-8,height-8`，左下 `-8,height-8`。放大框时子元素必须跟着角走，不能停在手机坐标上。
- 色从 `context.palette` 读。采集区用 camera 令牌。文案用 `context.l10n`。

`06 页面-桌面` 是 macOS/Windows 选图壳，不要套到 iPad。iPad 仍是相机流程。

## 代码落点

- 平板判定用最短边 `>= 600`，不要用 `isDesktop` / `appDesktopProvider`。桌面壳保持 `DesktopScope`。
- 壳在 `lib/presentation/shell/app_shell.dart`。导航轨单独一个文件，放在 `lib/presentation/shell/`。
- 一个公开组件一个文件。界面用 `ConsumerWidget` 和 `ref.watch` / `ref.read`。
- 改 `@riverpod` 后运行 `dart run build_runner build --delete-conflicting-outputs`。`*.g.dart` 不提交，由 CI 生成。

## 测试

1. 为平板壳写 widget 测试：最短边 ≥ 600 时出现导航轨、不出现底部 `NaviBar`；手机宽度仍是底栏；`desktop: true` 仍是桌面侧栏。
2. 覆盖拍摄、记录、设置至少一条可点路径，确认选中态和路由一致。
3. 若取景框有四角手柄，测试或几何断言四角贴在边框上，而不是手机尺寸留下的坐标。
4. 跑相关 `flutter test`。失败就改到通过。不要用截图金样代替行为测试，除非现有商店截图流水线本来就要更新。

## 回复

说明改了哪些壳和页面、测试命令和结果、和稿不一致时你以稿的哪一条为准。未在稿上的交互不要自行加。
