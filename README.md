# Flutter CEF Demo

一个最小 Flutter 桌面示例，使用 [`webview_cef`](https://pub.dev/packages/webview_cef) 将 CEF（Chromium Embedded Framework）嵌入 Flutter 应用。

## 功能

- 桌面端 CEF WebView（Windows / macOS / Linux）。
- 地址栏输入与自动补全 `https://`。
- 后退、前进、刷新和打开 DevTools。
- 页面标题、URL 与加载进度同步到 Flutter UI。
- 示例注入一段 JavaScript，展示 `webview_cef` 的用户脚本入口。

## 运行方式

> 需要本机安装 Flutter SDK，并开启目标桌面平台支持。

```bash
flutter pub get
flutter run -d windows   # Windows
flutter run -d macos     # macOS
flutter run -d linux     # Linux
```

如果你的 Flutter 没有开启桌面端支持，可以先运行：

```bash
flutter config --enable-windows-desktop
flutter config --enable-macos-desktop
flutter config --enable-linux-desktop
```

## 关键文件

- `pubspec.yaml`：声明 Flutter 应用和 `webview_cef` 依赖。
- `lib/main.dart`：CEF 初始化、WebView 创建、导航栏和浏览器 UI。
