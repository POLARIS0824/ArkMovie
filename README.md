# ArkMovie

华中科技大学移动终端软件开发小作业。  
基于 HarmonyOS 开发的电影搜索与浏览应用，采用 MVVM 架构，接入 OMDb API 实现电影检索、分页加载、详情查看及本地浏览/搜索历史持久化功能。

---

## ✨ 功能特性

- **电影搜索与分页**：支持关键词搜索电影列表及分页加载（`SearchPage` / `SearchViewModel`）。
- **电影详情展示**：查看电影海报、评分、简介等详细信息（`DetailPage` / `DetailViewModel`）。
- **历史记录持久化**：本地存储历史记录，支持应用重启后的数据恢复（`HistoryPage` / `HistoryViewModel` / `HistoryStore`）。
- **主题与深色模式适配**：内置 `MovieTheme` 主题配置及 `resources/dark` 深色模式资源，包含海报占位图与自定义 SVG 图标。
- **自动化测试与验证**：提供本地单元测试、ohosTest 仪器测试和 Node.js 测试脚本。

---

## 📸 界面预览

以下画面截自模拟器

![操作演示](docs/screenshots/demo.gif)

| 首页 | 搜索结果 | 搜索结果下滑 |
| --- | --- | --- |
| ![首页](docs/screenshots/01-home.jpg) | ![搜索结果](docs/screenshots/02-search.jpg) | ![搜索结果下滑](docs/screenshots/05-search-scrolled.jpg) |

| 详情 | 详情下滑 | 浏览记录 |
| --- | --- | --- |
| ![详情](docs/screenshots/03-detail.jpg) | ![详情下滑](docs/screenshots/04-detail-scrolled.jpg) | ![浏览记录](docs/screenshots/06-history.jpg) |

---

## 🏗️ 项目结构

```text
ArkMovie/
├── AppScope/                          # 应用全局配置与资源
├── entry/                             # 主模块（Entry HAP）
│   └── src/
│       ├── main/
│       │   ├── ets/
│       │   │   ├── common/            # 主题样式（MovieTheme.ets）
│       │   │   ├── components/        # 通用组件（MovieCard.ets、StatePanel.ets）
│       │   │   ├── data/              # 数据层（ApiConfig.ets、OmdbClient.ets、HistoryStore.ets）
│       │   │   ├── entryability/      # 应用入口 Ability
│       │   │   ├── entrybackupability/# 数据备份恢复 Ability
│       │   │   ├── model/             # 数据模型与状态定义（MovieModels.ets、SearchState.ets）
│       │   │   ├── pages/             # 页面视图（Index、SearchPage、DetailPage、HistoryPage）
│       │   │   └── viewmodel/         # 视图模型（SearchViewModel、DetailViewModel、HistoryViewModel）
│       │   ├── resources/             # 基础资源与深色模式资源（base / dark）
│       │   └── module.json5           # 模块配置
│       ├── test/                      # 本地单元测试（LocalUnit.test.ets）
│       └── ohosTest/                  # 仪器化测试（Ability.test.ets）
├── docs/
│   └── screenshots/                   # README 用的界面截图与演示 GIF
├── tests/
│   └── run-tests.cjs                  # 自动化测试运行脚本
├── build-profile.json5                # 工程构建配置
├── code-linter.json5                  # 代码规范检查配置
└── oh-package.json5                   # 依赖管理配置
```

---

## 📦 Release 安装说明

> [!IMPORTANT]
> **当前 Release 安装包未签名，仅支持在模拟器上运行。**
>
> 受 HarmonyOS 应用签名机制限制，真机安装必须绑定目标设备的 UDID 并使用华为开发者证书签名，因此仓库 Releases 中提供的 `entry-default-unsigned.hap` 无法直接安装到真机。

- **模拟器安装**：启动 HarmonyOS 模拟器后，在终端执行：
  ```bash
  hdc install entry-default-unsigned.hap
  ```

---

## 🚀 快速开始

### 1. 配置 OMDb API Key

复制 `entry/build-profile.example.json5` 为 `entry/build-profile.json5`（后者已被 `.gitignore` 忽略），在 `buildOption.arkOptions.buildProfileFields.OMDB_API_KEY` 中填入你的 [OMDb API](https://www.omdbapi.com/) 密钥，构建时注入 `BuildProfile`。

### 2. 安装依赖与构建

使用 DevEco Studio 打开项目根目录，等待 `ohpm` 自动同步依赖，或通过命令行执行：

```bash
ohpm install
hvigorw assembleHap
```

### 3. 运行应用

在 DevEco Studio 中连接 HarmonyOS 模拟器或真机，点击 **Run** 部署 `entry` 模块即可启动应用。

---

## 🧪 测试与验证

- **本地单元测试**：在 DevEco Studio 中运行 `entry/src/test/LocalUnit.test.ets`，或执行：
  ```bash
  node tests/run-tests.cjs
  ```
- **仪器化测试**：运行 `entry/src/ohosTest/ets/test/Ability.test.ets`。

---

## 📄 开源协议

本项目采用 [MIT](LICENSE) 协议。
