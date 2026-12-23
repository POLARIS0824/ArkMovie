# ArkMovie

华中科技大学移动终端软件开发小作业。ArkMovie 是基于 HarmonyOS 的电影搜索与浏览应用，采用 MVVM 架构，接入 OMDb API，支持电影检索、分页加载、详情查看和本地浏览记录。

## 功能特性

- 按英文片名搜索电影，并分页加载结果。相关代码在 `SearchPage` 和 `SearchViewModel`。
- 查看海报、评分、剧情和影片资料。相关代码在 `DetailPage` 和 `DetailViewModel`。
- 在本机保存浏览记录，应用重启后仍可读取。相关代码在 `HistoryPage`、`HistoryViewModel` 和 `HistoryStore`。
- 适配手机和鸿蒙电脑。窗口宽度低于 840 vp 时显示底部标签栏和单列列表，达到 840 vp 时显示左侧导航、双列搜索结果和双栏详情。相关代码在 `Index` 和 `Layout`。
- 列表海报与详情海报之间使用共享元素转场，在手机和鸿蒙电脑窗口下都从被点击的卡片平滑过渡到详情位置。相关代码在 `Index`、`DetailPage` 和 `MovieCard`。
- 跟随系统深色模式。主题定义在 `MovieTheme`，深色资源在 `resources/dark`。
- 提供本地单元测试、仪器测试和 Node.js 测试脚本。

## 界面预览

以下画面截自 HarmonyOS 电脑。手机比例截图通过将 ArkMovie 窗口调整为 400×800 vp 获得，界面与手机竖屏布局一致。

演示视频约 12 秒，展示两项界面特色：列表与详情之间的 shared element 海报转场，以及窗口缩窄时从左侧导航、双栏内容切换到底部标签栏、单列内容的大屏适配。

[![操作演示视频：shared element 转场与大屏适配](docs/screenshots/demo-poster.jpg)](docs/screenshots/demo.mp4)

点击封面打开演示视频 `docs/screenshots/demo.mp4`。

### 电脑端

| 首页 | 搜索结果 | 搜索结果下滑 |
| --- | --- | --- |
| ![首页](docs/screenshots/desktop/01-home.jpg) | ![搜索结果](docs/screenshots/desktop/02-search.jpg) | ![搜索结果下滑](docs/screenshots/desktop/05-search-scrolled.jpg) |

| 详情 | 详情下滑 | 浏览记录 |
| --- | --- | --- |
| ![详情](docs/screenshots/desktop/03-detail.jpg) | ![详情下滑](docs/screenshots/desktop/04-detail-scrolled.jpg) | ![浏览记录](docs/screenshots/desktop/06-history.jpg) |

### 手机端

| 首页 | 搜索结果 | 搜索结果下滑 |
| --- | --- | --- |
| ![首页](docs/screenshots/phone/01-home.jpg) | ![搜索结果](docs/screenshots/phone/02-search.jpg) | ![搜索结果下滑](docs/screenshots/phone/05-search-scrolled.jpg) |

| 详情 | 详情下滑 | 浏览记录 |
| --- | --- | --- |
| ![详情](docs/screenshots/phone/03-detail.jpg) | ![详情下滑](docs/screenshots/phone/04-detail-scrolled.jpg) | ![浏览记录](docs/screenshots/phone/06-history.jpg) |

## 项目结构

```text
ArkMovie/
├── .github/
│   └── workflows/ci.yml               # GitHub Actions 单元测试流程
├── AppScope/                          # 应用全局配置与资源
├── entry/                             # 主模块（Entry HAP）
│   └── src/
│       ├── main/
│       │   ├── ets/
│       │   │   ├── common/            # 主题、布局常量和窗口边距
│       │   │   ├── components/        # 通用组件（MovieCard、StatePanel）
│       │   │   ├── data/              # 数据层（ApiConfig、OmdbClient、HistoryStore）
│       │   │   ├── entryability/      # 应用入口 Ability 和桌面窗口设置
│       │   │   ├── entrybackupability/# 数据备份恢复 Ability
│       │   │   ├── model/             # 数据模型和状态定义（MovieModels、SearchState）
│       │   │   ├── pages/             # 页面视图（Index、SearchPage、DetailPage、HistoryPage）
│       │   │   └── viewmodel/         # 视图模型（SearchViewModel、DetailViewModel、HistoryViewModel）
│       │   ├── resources/             # 基础资源与深色模式资源
│       │   └── module.json5           # 模块配置，声明 phone 和 2in1 设备类型
│       ├── test/                      # 本地单元测试（LocalUnit.test.ets）
│       └── ohosTest/                  # 仪器化测试（Ability.test.ets）
├── docs/
│   └── screenshots/                   # README 用的界面截图、演示视频和视频封面
│       ├── desktop/                   # 电脑比例截图
│       └── phone/                     # 手机比例截图
├── tests/
│   └── run-tests.cjs                  # 自动化测试运行脚本
├── build-profile.json5                # 工程构建配置
├── code-linter.json5                  # 代码规范检查配置
└── oh-package.json5                   # 依赖管理配置
```

## 安装 Release 版本

Release 只提供未签名安装包 `ArkMovie-<version>-unsigned.hap`。请到 [GitHub Releases](https://github.com/POLARIS0824/ArkMovie/releases) 下载。安装包已经内置仓库提供的 OMDb API Key，安装后可以直接搜索，不需要再配置。

按以下步骤使用小白调试助手侧载：

1. 在鸿蒙设备上开启开发者模式和 USB 调试，并用数据线连接电脑。
2. 在电脑上打开小白调试助手，登录你的华为账号。
3. 选择下载的 HAP，按提示完成签名和安装。

小白调试助手会为当前设备生成调试 Profile 并完成签名。

## 开始使用

### 1. 使用 OMDb API Key

Release 安装包已经内置仓库提供的 OMDb API Key，安装后可以直接搜索。

如果想从源码构建，复制 `entry/build-profile.example.json5` 为 `entry/build-profile.json5`。示例文件已填入仓库提供的 Key，可以直接构建；如果想用自己的 Key，到 [OMDb API](https://www.omdbapi.com/apikey.aspx) 申请后，把 `entry/build-profile.json5` 中 `buildOption.arkOptions.buildProfileFields.OMDB_API_KEY` 的值换成自己的 Key，再重新构建。

`entry/build-profile.json5` 已被 `.gitignore` 忽略。不要把它提交到仓库，也不要公开自己的 API Key。

### 2. 安装依赖并构建

用 DevEco Studio 打开项目根目录，等待 ohpm 自动同步依赖。也可以在命令行执行：

```bash
ohpm install
hvigorw assembleHap
```

### 3. 运行应用

在 DevEco Studio 中连接 HarmonyOS 模拟器或真机，点击 Run 部署 `entry` 模块。应用在鸿蒙电脑上以自由窗口启动。把窗口拉窄到 840 vp 以下时，界面会切换为底部标签栏布局。

## 测试与验证

本地单元测试位于 `entry/src/test/LocalUnit.test.ets`。可以在 DevEco Studio 中运行，也可以执行：

```bash
node tests/run-tests.cjs
```

仪器化测试位于 `entry/src/ohosTest/ets/test/Ability.test.ets`。推送到 GitHub 后，`.github/workflows/ci.yml` 会在 GitHub Actions 上自动运行 `node tests/run-tests.cjs`。

推送 `v*` tag 或手动运行 `Release` workflow 时，自托管的 Windows runner 会执行测试、构建未签名 HAP，并把 `ArkMovie-<version>-unsigned.hap` 发布到 GitHub Release。发布前，`AppScope/app.json5` 中的 `versionName` 必须与 tag 一致，例如 `versionName: 1.1.1` 对应 tag `v1.1.1`。

## 开源协议

本项目采用 [MIT](LICENSE) 协议。
