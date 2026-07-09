# KMP Multiplatform Template — Agent / 开发说明

本文件说明模板**已实现**能力与规范中的**约定项**差异，避免按文档实现尚未落地的能力。

完整规范见：`.cursor/rules/KMP-Development-Specifications.mdc`

## 已实现

| 能力 | 说明 |
|------|------|
| 模块 | `:androidApp`、`:shared`、`:desktopApp`、`:core:design`、`:core:test`；`iosApp/` + CocoaPods |
| 架构样例 | `feature/login`：data(remote/local/repository) → domain → presentation |
| DI | Koin：`appModule()` + `expect/actual platformModule()` |
| 网络 | `ApiClient` + 平台 `HttpClientEngine`；`ApiConfig.BASE_URL` 占位 |
| 错误 | `AppError` + `AppResult` |
| 平台能力 | `platformLog`、`TimeProvider`、`Settings`、`StringsProvider` |
| 设计系统 | `:core:design` Light/Dark + `noRippleClickable` |
| i18n | `AppStringId`；Android / iOS / Desktop 均有映射 |
| BaseViewModel | `presentation/viewmodel/BaseViewModel` |
| 签名 | 可选 `keystore.properties`（见 example） |
| 镜像 | `settings.gradle.kts` 含阿里云镜像 |

## 约定但未强制落地（后续可加）

| 项 | 说明 |
|----|------|
| BuildKonfig / 多环境 | CHECKLIST 建议项；当前用 `ApiConfig.BASE_URL` |
| ktlint / Spotless | 规范要求，模板未预置插件 |
| SKIE / KMP-NativeCoroutines | iOS Bridge 暂用轮询；生产建议替换 |
| `:core:test` 工具库 | 仅占位，无 Fake 实现 |
| AppResult 全量替换 | Login 样例已用；新代码应优先 `AppResult` |

## 模块命名

- Android 模块名为 **`:androidApp`**（不是 `:app`）
- Desktop 模块名为 **`:desktopApp`**
- iOS 为独立 Xcode 工程，不通过 `settings.gradle.kts` include

## 包名占位

默认 `com.example.myapp`。开新项目时按 CHECKLIST 全局替换。
