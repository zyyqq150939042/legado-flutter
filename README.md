# Legado Flutter（开源阅读跨平台重构版）

本项目以 [mgz0227/legado-Harmony](https://github.com/mgz0227/legado-Harmony)（公开提交 `24a7f41`）为功能与架构蓝本，使用 **Flutter + Riverpod + Sqflite + GoRouter + Dio** 从零重构，面向 **Android & iOS** 提供完整核心阅读闭环。

## 架构映射（HarmonyOS ArkTS -> Flutter Dart）

| legado-Harmony 模块 | Flutter 重构对应模块 | 说明 |
| --- | --- | --- |
| `entry/pages/Index.ets` | `lib/features/shell/main_shell_page.dart` + `lib/core/router/app_router.dart` | 4 Tab 底部导航（书架 / 发现 / 订阅 / 我的）与 `GoRouter` 状态保活路由 |
| `entry/database/*` (RDB + DAO) | `lib/core/database/app_database.dart` + `dao/*.dart` | Sqflite 7 张核心表（书籍、分组、章节缓存、书源、订阅源、净化规则、历史） |
| `entry/common/constants/Theme.ets` | `lib/core/theme/app_theme.dart` + `theme_provider.dart` | 5 套官方预设主题色（活力橙/中国红/琥珀黄/天空蓝/翡翠绿）+ 自定义色 + 深色模式 |
| `entry/pages/view/BookShelf.ets` | `lib/features/bookshelf/*` | 列表/网格切换、分组筛选、新建分组、置顶/排序、本地 TXT/EPUB 批量导入 |
| `readerLibrary` + `ReaderPage3.ets` | `lib/features/reader/*` | `TextPainter` 精准分页 + **覆盖 / 仿真 / 滑动 / 上下滚动** 4 种翻页引擎 + 目录抽屉 + 排版/亮度/净化 |
| `entry/pages/view/Find/*` & `BookSource/*` | `lib/features/explore/*` + `lib/features/book_source/*` + `rule_analyzer.dart` | 兼容 Legado 3.0 JSON 书源（文件/URL/粘贴导入）、多源聚合搜索、发现频道与全链路调试器 |
| `entry/pages/view/Subscription/*` | `lib/features/subscription/*` + `rss_service.dart` | RSS 2.0 / Atom XML 订阅解析与内置 WebView 阅读 |
| `entry/pages/view/myCenter/*` | `lib/features/profile/*` + `webdav_service.dart` | 阅读时长统计、替换净化管理、WebDAV 备份恢复、在线缓存清理 |

## 云端自动打包 APK（GitHub Actions，推荐）

本仓库已内置 [.github/workflows/build_apk.yml](.github/workflows/build_apk.yml)，无需在本机安装 Flutter / Java / Android SDK：

1. 将本目录推送到你的 GitHub 仓库（`main` 或 `master` 分支），或在 GitHub 网页端打开仓库的 **Actions** -> **Build Android APK** -> 点击 **Run workflow**。
2. 云端会自动完成：补齐 Android Gradle 工程（保留自定义权限清单） -> `flutter pub get` -> `flutter analyze` -> `flutter test` -> 编译 Release APK。
3. 构建完成后（约 3~5 分钟），在工作流页面底部的 **Artifacts** 区域即可直接下载：
   - `legado-flutter-universal-release.apk`（全架构通用包）
   - `legado-flutter-arm64-v8a-release.apk`（主流 64 位安卓手机精简包）
4. 如果推送 `v*` 标签（如 `v1.0.0`），还会自动创建 **GitHub Release** 并附上 APK 下载链接。

## 本地运行指南

> 提示：本工程已包含全部 Dart 业务代码、单元测试以及 Android/iOS 权限清单模板。安装 Flutter SDK（`>= 3.27.0`）后，按以下步骤补齐平台构建外壳并运行：

```bash
# 1. 在项目根目录补齐 Android & iOS 平台工程外壳（不会覆盖 lib/、pubspec.yaml 与测试文件）
flutter create . --platforms=android,ios --org io.legado

# 2. 获取依赖
flutter pub get

# 3. 运行静态检查与单元测试
flutter analyze
flutter test

# 4. 启动到 Android / iOS 设备或模拟器
flutter run
```

## 内置开箱体验

首次启动应用时，SQLite 会自动初始化：
- 默认书架分组（`全部` / `本地` / `未分组`）
- 内置示例电子书《开源阅读 Flutter 使用指南》（3 章），可直接点开体验 4 种翻页模式、目录跳转与排版设置
- 2 条常用正则替换净化规则与 2 个示例 RSS 订阅源
