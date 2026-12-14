# 应用图标

线条以 `reference/ocr_icon-ref.png` 为准，不改线形。渲染色只用主题色。

## 提示词

> Trace the supplied OCR frame icon exactly. Keep every stroke, corner radius, mountain polyline, and the OCR letterforms. Recolor the black ink to #087F70. Do not redraw, simplify, or add a badge, photo, shutter, or extra type. Place the same artwork on a solid #F4F7F6 square for the launcher, and on a transparent square for the adaptive foreground.

## 资产

| 文件 | 底 | 用途 |
|------|----|------|
| `app_mark.svg` | 透明 | Android adaptive 前景 |
| `app_icon_light.svg` | `#F4F7F6` | iOS、macOS、Windows、Web 整图 |

Penpot `02 资源`：库组件 `app-mark`、`app-icon-light`，以及同名 200px 预览。

## 平台

- iOS：1024 不透明，系统再切圆角。
- Android adaptive：前景为透明 Mark，底色 `#F4F7F6`。
- macOS / Windows：同一张浅色 1024。
- Web：192 与 512，含 maskable；`theme_color` `#087F70`，`background_color` `#F4F7F6`。
