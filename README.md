# snapshots

A new Flutter project.

## 开发

状态管理使用 Riverpod（`lib/application/providers/` + 代码生成）。

- 修改 `@riverpod` 后本地执行：`dart run build_runner build --delete-conflicting-outputs`
- `*.g.dart` **不提交**（见 `.gitignore`）；克隆仓库或 CI 在 `flutter analyze` / `flutter test` 前会先生成

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
