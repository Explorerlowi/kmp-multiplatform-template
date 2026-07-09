# 基于本模板开始新项目前的必做事项

在基于此 KMP 模板创建新项目时，请按以下顺序完成配置与替换，避免后续包名、应用名、环境等不一致。

> **Gradle 命令说明**：本文档中的 `./gradlew` 为 Unix/Mac 写法；Windows 请使用 `.\gradlew` 或 `gradlew.bat`。

---

## 零、一键初始化（推荐）

标识类改名（包名、项目名、应用名、源码目录）可用脚本自动完成：

```powershell
.\scripts\init-from-template.ps1 `
  -PackageName com.acme.todo `
  -ProjectName TodoApp `
  -AppName "Todo" `
  -AppNameZh "待办" `
  -InitGit
```

脚本会：复制模板到新目录 → 替换文本 → 重命名 `com/example/myapp` 目录树。  
复制时**会带上** `AGENTS.md` / `.cursor/rules`；**不会拷贝** `README.md`、`CHECKLIST-BEFORE-NEW-PROJECT.md`、`scripts/`（这些仅留在模板仓库）。  
完成后仍需按本文后续章节处理图标、SDK、多环境、Login 示例取舍等。

---

## 一、项目与应用标识

### 1. 确定并统一包名

- **约定**：根包名统一为 `com.<公司/团队>.<项目名>`（如 `com.acme.myapp`）。
- **需要修改的位置**：
  - **Gradle**
    - `androidApp/build.gradle.kts`：`namespace`、`applicationId`
    - `shared/build.gradle.kts`：`namespace`（android 块内）
  - **源码目录与包声明**
    - 将 `com/example/myapp` 重命名为你的包路径（如 `com/acme/myapp`）
    - 涉及的 source set：`commonMain`、`androidMain`、`desktopMain`、`iosMain`
  - Desktop：`desktopApp/.../com/example/myapp/desktop/`
    - 所有 `.kt` 文件中的 `package` 声明改为新包名
    - 所有 `import com.example.myapp.*` 改为新包名
  - **AndroidManifest**
    - `androidApp/src/main/AndroidManifest.xml` 中的 `android:name=".App"`、`android:name=".MainActivity"` 等类引用需要与实际包路径匹配
  - **iOS 相关**
    - `iosApp/` 目录下 Swift 文件中如有引用 shared 模块的 import，需确认与新包名一致
    - `shared/build.gradle.kts` 中 cocoapods 的 `podfile` 路径（若重命名了 iosApp 目录）

**提示**：可用 IDE 全局替换 `com.example.myapp` → `com.你的公司.你的项目`，再重命名 `example/myapp` 目录结构。

### 2. 修改项目与应用名称

- **Gradle 根项目名**
  - `settings.gradle.kts`：`rootProject.name = "你的项目名"`（当前值 `"KMPMultiplatformTemplate"`）
- **应用显示名（Android）**
  - `androidApp/src/main/res/values/strings.xml`：`app_name`
  - `androidApp/src/main/res/values-zh-rCN/strings.xml`：同上
- **Desktop**
  - `desktopApp/build.gradle.kts`：`packageName`
  - `desktopApp/.../Main.kt`：窗口 `title`
  - `desktopApp/src/desktopMain/resources/app.properties`：`version`
- **iOS**
  - Xcode 工程中的 Display Name、Bundle Identifier 等需与包名/应用名一致
  - 详见 `iosApp/SETUP.md`

### 3. 修改版本号与 SDK 配置

- **Android 版本号**
  - `androidApp/build.gradle.kts`：`versionCode`、`versionName`（当前为 `1` / `"1.0"`）
  - 确定版本号命名策略（如语义化版本 `major.minor.patch`）
- **SDK 版本检查**
  - `compileSdk` / `targetSdk`（当前 `34`）：检查是否需要升级以满足 Google Play 最新要求
  - `minSdk`（当前 `24`）：根据目标用户群确定最低版本
  - 注意 `shared/build.gradle.kts` 的 android 块中也有 `compileSdk` 和 `minSdk`，需保持一致

### 4. 替换应用图标

- `AndroidManifest.xml` 中引用了 `@drawable/ic_launcher` 和 `@drawable/ic_launcher_round`
- 替换 `androidApp/src/main/res/` 下各分辨率的启动图标
- iOS 端替换 `Assets.xcassets` 中的 AppIcon

### 5. CocoaPods 与 iOS 配置

本模板已包含完整的 iOS 端代码（`iosApp/`），使用 CocoaPods 集成 shared 模块。

- **如果需要 iOS 端**，更新以下配置：
  - `shared/build.gradle.kts` → cocoapods 块：
    - `summary`：改为项目描述（当前为占位文本）
    - `homepage`：改为项目主页地址（当前为占位文本）
    - `ios.deploymentTarget`：确认最低 iOS 版本（当前 `"14.1"`）
  - `iosApp/Podfile`：
    - `platform :ios, '14.1'`：与上面的 `deploymentTarget` 保持一致
- **如果不需要 iOS 端**，移除以下内容：
  - 删除 `iosApp/` 目录
  - `settings.gradle.kts` 中移除 `:iosApp`（如有）
  - `shared/build.gradle.kts` 中移除 `iosX64()`、`iosArm64()`、`iosSimulatorArm64()`、`cocoapods` 块、`iosMain` source set

---

## 二、开发规范与配置

### 5b. Desktop / core 模块

- **Desktop**：默认已 include `:desktopApp`。若不需要桌面端：
  - 从 `settings.gradle.kts` 移除 `:desktopApp`
  - 删除 `desktopApp/`
  - 可选：从 `shared` 移除 `jvm("desktop")` 与 `desktopMain`
- **`:core:design`**：主题 token 在 `core/design/.../theme/`；按品牌改 Light/Dark 色值即可
- **`:core:test`**：测试工具占位；有 Fake 需求时再填充

### 5c. 签名与镜像

- **签名**：复制根目录 `keystore.properties.example` → `keystore.properties` 并填写；文件已在 `.gitignore`
- **镜像**：`settings.gradle.kts` 已配置阿里云镜像；海外环境可按需改回官方源

### 6. 环境与 BuildConfig（见规范：环境配置管理）

- **当前占位**：`shared/.../core/network/ApiConfig.kt` 的 `BASE_URL`；`gradle.properties` 中有 `api.base.url` 注释占位
- **多环境**：按规范应区分 `dev` / `staging` / `prod`，API Base URL 通过 Gradle 注入，**禁止**在源码中硬编码敏感 Key。
- **建议**：引入 `gmazzo.buildconfig` 或 `BuildKonfig` 插件，在根 `build.gradle.kts` 和 `shared` 中配置：
  - 生成 `BuildConfig`（或等价）类，包含 `BASE_URL` 等；
  - 通过 `gradle.properties` 或命令行 `-P` 参数选择环境（如 `-Penv=dev`）。
- **首次可做**：将 `ApiConfig.BASE_URL` 改为从 BuildConfig 读取。

### 7. 依赖与版本

- **统一版本**：所有依赖版本只在根目录 `gradle/libs.versions.toml` 中维护，子模块禁止写死版本号。
- **检查**：打开 `libs.versions.toml`，确认 Ktor、Kotlin、Compose、Koin 等版本符合项目要求；如有新依赖，一律在此增加并在各模块通过 `libs.xxx` 引用。

### 8. 多语言 i18n（见规范：多语言与本地化）

- **shared**：已有 `core/i18n`（AppLanguage、AppStringId、StringsProvider、LanguageManager 等），新项目只需：
  - 按业务增删 `AppStringId` 枚举；
  - 不在此放具体文案，仅放「文案标识」与「语言枚举」。
- **Android**：
  - `res/values/strings.xml`、`res/values-zh-rCN/strings.xml` 中 key 与 `AppStringId` 对齐；
  - 所有面向用户的文案通过 i18n 获取，禁止硬编码。
- **iOS**：
  - `iosApp/iosApp/Resources/` 下的 `en.lproj/Localizable.strings`、`zh-Hans.lproj/Localizable.strings` 与 `AppStringId` 对应；
  - 通过 `StringsProvider` 映射到 `NSLocalizedString` 等。

### 9. 代码规范与格式

- **格式化**：按规范使用 `ktlint` 或 `ktlint + Spotless`，提交前必须通过格式检查。
- **首次可做**：在根目录配置好 ktlint/Spotless 并跑通一次 `./gradlew format` 或 `./gradlew ktlintCheck`。

### 10. 测试与质量（可选但建议）

- **Unit Test**：Domain / Repository 层要可测（Fake/Mock DataSource，不依赖真实网络与数据库）。
- **多平台测试**：`commonTest` 放通用测试；平台相关放在 `androidTest` / iOS 测试 target。
- 确认 `shared` 的测试能通过 `./gradlew :shared:allTests` 执行（覆盖所有平台 target）。

---

## 三、模板自带内容处理

### 11. 示例业务代码

模板内已有 **Login** 示例，涉及以下位置：

| 平台 | 路径 |
|------|------|
| shared（业务逻辑） | `shared/.../feature/login/` |
| Android（UI） | `androidApp/.../feature/login/` |
| Desktop（UI） | `desktopApp/.../feature/login/` |
| iOS（UI） | `iosApp/iosApp/feature/login/` |

**二选一**：
  - **保留作参考**：可暂时保留，后续再按业务改名或删减。
  - **删除做干净项目**：删除上述四处 `feature/login` 相关目录与文件，并在 `shared` 的 DI（如 Koin 的 `Koin.kt`）中移除 Login 的 module/依赖，同时从 Android 导航、Desktop `Main.kt` 和 iOS ContentView 中移除登录相关界面。

### 12. Git 与工程清理

- 若模板从其他仓库 clone：删除原有 `.git`，执行 `git init`，按团队规范做首次提交。
- 清理构建产物：
  - `./gradlew clean`
  - 可删除各模块下的 `build/` 目录，避免把模板的 build 误提交。
- 确认 `.gitignore` 已包含 `build/`、`.gradle/`、`local.properties`、`Pods/` 等。

### 13. 文档与规范

- 将 `AGENTS.md` 与 `.cursor/rules/kmp.mdc` 保留为项目开发规范，新成员入职或协作时统一阅读。
- **删除本文件**（`CHECKLIST-BEFORE-NEW-PROJECT.md`），它是模板专用的，新项目不再需要。
- 若团队有额外约定（分支策略、CI、Code Review），在 README 或 CONTRIBUTING 中说明。

---

## 四、建议顺序汇总

| 顺序 | 事项 | 说明 |
|------|------|------|
| 1 | 定包名、改 Gradle 与目录/package/import | 避免后续大量冲突 |
| 2 | 改 `rootProject.name`、应用名（strings.xml 等） | 项目与产品标识 |
| 3 | 修改版本号、检查 SDK 版本 | 符合发布要求 |
| 4 | 替换应用图标（Android + iOS） | 品牌标识 |
| 5 | 更新 CocoaPods / Desktop / 或移除不需要的端 | 平台决策 |
| 5b | 配置签名（keystore.properties）与主题色 | 发布与品牌 |
| 6 | 配置多环境 + BuildConfig（Base URL 等） | 规范要求，避免硬编码 |
| 7 | 检查/统一 `libs.versions.toml` | 依赖版本唯一来源 |
| 8 | 按业务调整 i18n（AppStringId + 各端 strings） | 见规范：多语言与本地化 |
| 9 | 配置 ktlint/Spotless 并跑通 | 代码风格 |
| 10 | 处理模板示例（保留或删除 Login） | 代码库干净 |
| 11 | Git 初始化、清理 build、补充 README | 可交付仓库 |

完成以上事项后，即可在「新包名 + 新应用名 + 多环境 + 规范」的基础上开始正常功能开发。
