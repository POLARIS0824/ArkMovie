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

以下画面截自 HarmonyOS 电脑。操作演示视频约 18 秒，记录电脑端的搜索、翻页、详情和浏览记录流程。手机比例截图通过将 ArkMovie 窗口调整为 400×800 vp 获得，界面与手机竖屏布局一致。

[![操作演示视频](docs/screenshots/demo-poster.jpg)](docs/screenshots/demo.mp4)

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

## Release 安装说明

Release 提供两个安装包：

- `ArkMovie-1.1.1-signed.hap`：使用开发者调试证书签名，证书绑定了开发设备的 UDID。连接这台已登记的设备后执行：

  ```bash
  hdc install ArkMovie-1.1.1-signed.hap
  ```

  其他设备无法直接安装这个包：鸿蒙会校验证书、包名和 Profile 中的设备 UDID，调试 Profile 只允许已登记设备安装。
- `ArkMovie-1.1.1-unsigned.hap`：未签名包，供其他设备自行签名安装。在 Windows 上连接设备并开启开发者模式和 USB 调试后，使用 DevEco Studio 或小白调试助手等工具登录自己的华为账号，工具会为该设备生成绑定 UDID 的调试 Profile 并完成签名安装。注意：签名私钥、`.p12` 和 Profile 不要上传到公开仓库。

如果想把应用分发给没有开发环境的用户，可以按场景选择：

| 场景 | 方式 | 用户安装方式 |
| --- | --- | --- |
| 少量同学/朋友设备（开发调试） | 把设备 UDID 加入自己的调试 Profile 后重新签名，或让用户用小白调试助手自签 | 通过 `hdc` 或调试助手安装 |
| 班级/团队内部测试（设备数有限） | 申请发布证书和“指定设备发布”Profile，把设备 UDID 加入白名单 | 通过开发者提供的下载链接/指定设备发布流程安装；版本有效期约 90 天 |
| 面向公众测试（最多 10000 人） | 在 AppGallery Connect 创建应用并申请发布证书、发布 Profile，使用邀请测试/公开测试 | 用户从华为应用市场测试专区或邀请链接直接安装 |
| 正式公开发布 | 上架华为应用市场（需要实名认证、应用审核，联网应用通常还需 APP 备案） | 用户在应用市场搜索下载 |

早期 v1.0.0 和 v1.0.1 中的 `entry-default-unsigned.hap` 未签名，仅支持在模拟器上运行。

## 开始使用

### 1. 配置 OMDb API Key

复制 `entry/build-profile.example.json5` 为 `entry/build-profile.json5`，后者已被 `.gitignore` 忽略。示例配置已填入项目使用的公共备用 OMDb key，可以直接构建；如果请求额度不足，可在 `buildOption.arkOptions.buildProfileFields.OMDB_API_KEY` 中换成自己的 [OMDb API](https://www.omdbapi.com/) 密钥。构建时会把密钥注入 `BuildProfile`。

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

CI 目前只运行单元测试，不会自动打包或签名。自动打包需要 HarmonyOS 命令行工具和 SDK，以及签名证书/Profile；可以把 DevEco 命令行工具和签名材料配置在自托管的 Windows runner 上，再在 GitHub Actions 中调用 `hvigorw assembleHap` 和签名工具。签名材料应放在 GitHub Secrets 或 runner 本机，不要提交到仓库。

## 开源协议

本项目采用 [MIT](LICENSE) 协议。
