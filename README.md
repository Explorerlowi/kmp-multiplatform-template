# kmp-multiplatform-template

Kotlin Multiplatform 多端应用模板：Clean Architecture + MVVM，共享业务层，支持 Android / iOS / Desktop。

## 模块结构

```text
:androidApp      # Android Compose 客户端
:desktopApp      # Compose Desktop 客户端
:iosApp/         # SwiftUI + CocoaPods（非 Gradle 模块）
:shared          # KMP 共享业务与基础设施
:core:design     # 设计系统（Light/Dark tokens）
:core:test       # 测试工具占位
```

## 技术栈

- Kotlin Multiplatform、Coroutines、Koin
- Ktor Client（平台引擎：OkHttp / Darwin）
- Compose（Android / Desktop）+ Material3
- multiplatform-settings
- i18n：`AppStringId` + 各端资源

## 快速开始

> Windows 使用 `.\gradlew`；macOS/Linux 使用 `./gradlew`。

### Android

```bash
./gradlew :androidApp:assembleDebug
# 或在 Android Studio 中运行 androidApp
```

### Desktop

```bash
./gradlew :desktopApp:run
```

### iOS（需 macOS）

详见 [iosApp/SETUP.md](iosApp/SETUP.md)：

```bash
./gradlew :shared:generateDummyFramework
cd iosApp && pod install
open iosApp.xcworkspace
```

## 开新项目

推荐用脚本从模板复制并改名（Windows PowerShell）：

```powershell
.\scripts\init-from-template.ps1 `
  -PackageName com.acme.todo `
  -ProjectName TodoApp `
  -AppName "Todo" `
  -AppNameZh "待办" `
  -InitGit
```

可选参数：`-OutputDir`、`-Homepage`、`-RemoveLoginSample`、`-InPlace`（直接改当前目录，慎用）。

生成的项目会保留 `AGENTS.md` 与 Cursor 规则；不会拷贝本仓库的 `README.md`、`CHECKLIST-BEFORE-NEW-PROJECT.md`、`scripts/`。

然后按 [CHECKLIST-BEFORE-NEW-PROJECT.md](CHECKLIST-BEFORE-NEW-PROJECT.md) 处理图标、多环境、签名等剩余事项。

## 开发规范

- Cursor / Agent：见 [AGENTS.md](AGENTS.md) 与 `.cursor/rules/kmp.mdc`
- 签名：复制 `keystore.properties.example` → `keystore.properties`（勿提交）

## 示例功能

模板自带 **Login** 垂直样例（mock 登录），覆盖 shared / Android / Desktop / iOS。可保留作参考，或按 CHECKLIST 删除后开始业务开发。

## License

按你的仓库策略补充 License。
