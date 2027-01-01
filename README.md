# 掌上Agent v1.16.1

**中文** | [English](README.en.md)

> 一个会自己动手的纯原生安卓 AI 智能体（Java + 系统控件；WebView 只用于 HTML 预览与内置浏览器渲染网页）。

像豆包 / WorkBuddy 一样对话；可以读写你授权的手机文件、生成 Word 与网页、下载 GGUF 模型离线聊、用 `run_shell` 执行命令与脚本、用内置服务器预览 HTML；配合「小肥鱼 / 大肥鱼」悬浮球与无障碍服务，**经你点「允许执行」后真正点击控件、长按、输入文字、滑动、打开应用、切换最近任务与拉下通知栏**。**每一次改动，都先经过你允许。**

## v1.16.1 更新（当前版本）· vivo 微信空节点兼容 · 读屏诊断 · 自动截屏

版本 `1.16.1`（versionCode 23），与 v1.0–v1.16.0 同签名，可直接覆盖升级，数据保留。专项回应「vivo V1986A / Android 12 上微信在前台时 `phone_screen` 持续返回可见节点 0 个，桌面却能读 44/70 个节点，且 AI 无截屏能力」。

### 1. 根因

- 公开同类案例（droidrun/mobilerun-portal issue #142、GKD issue #1306）显示：vivo OriginOS 部分版本会对第三方无障碍服务隐藏微信节点，只返回空壳 root，系统自带 TalkBack 仍可读完整树。
- 旧代码只读 `getRootInActiveWindow()`、严格过滤 `isVisibleToUser`，无多窗口合并、无可见性兼容回退、无空树诊断、无截屏兜底；`phone_open_app` 只检查前台包名，所以仍报成功。

### 2. 改动

- **五层读取链**（`PhoneBridge.readScreenSnapshot`）：① 主窗口严格读取；② 主窗口兼容读取（忽略 `isVisibleToUser`，按屏幕范围校验）；③ `getWindows()` 枚举并合并同包应用窗口；④ 仅微信空树时临时请求 `FLAG_REQUEST_TOUCH_EXPLORATION_MODE` 探测 650ms，`finally` 立即恢复原 flags；⑤ 仍为空则输出诊断并自动截屏。深度上限 48，最多遍历 1800 节点。
- **完整空树诊断**：`phone_screen` 0 节点时输出主窗口包名/类名/子节点数/区域、遍历/标记可见/带文字数、可交互窗口数与窗口明细（类型、包名、layer、root 子节点、命中数）、微信/vivo 兼容提示、自动截屏路径或失败原因、坐标点击建议。
- **兼容读取接入动作**：`collectSmart()` 用于 `findByText`、跨窗口查找、输入框查找与动作前刷新；`phone_tap` 坐标点击在 0 节点下仍可用。
- **新增只读工具 `phone_screenshot`**：新增 `ScreenCapture.java`（独立类隔离 API 30 类）；Android 11+ 通过 `AccessibilityService.takeScreenshot()` 截屏，PNG 保存到 `/工作区/屏幕截图/screen_yyyyMMdd_HHmmss.png`；Android 11 以下明确返回不支持；失败返回错误码与防截屏提示。`phone_screen` 0 节点时自动截屏兜底。
- **无障碍配置**：`accessibility_config.xml` 增加 `canRequestTouchExplorationMode="true"`、`canTakeScreenshot="true"`，反馈类型改为 `feedbackSpoken|feedbackGeneric`（模拟器 `dumpsys accessibility` capabilities=35）。
- **系统提示与 Skill 更新**：0 节点最多重试 2 次，不编造屏幕内容；看诊断/截图后由用户告知位置，再用 `phone_tap x,y` 坐标点击；`phone_status` 可用操作列表加入 `phone_screenshot`。
- **版本**：`AndroidManifest.xml` versionCode 23 / versionName 1.16.1；`build.sh` 默认输出 `掌上Agent-v1.16.1.apk`；新增 `test/mock_llm_v1161.py`（端口 8770：`t161wechat / t161normal / t161shot`）。

### 3. 实测（Android 7.0 API 24 x86_64 模拟器 540×960 @240dpi + 仿微信空节点测试应用 + mock 8770）

| 测试项 | 结果 |
|---|---|
| 覆盖安装与启动 | `adb install -r 掌上Agent-v1.16.1.apk` Success；versionCode 23 / versionName 1.16.1；启动无崩溃，无障碍自动连接 |
| 仿微信空节点 `com.tencent.mm`（Canvas 绘制无节点） | `phone_open_app` 成功前台 `com.tencent.mm`；`phone_screen` 返回「可见节点 0 个」并启动兼容探测 |
| 空树诊断 | 通过：`主窗口：包名=com.tencent.mm；类=android.widget.FrameLayout；子节点=3；区域=540×960；遍历=6；标记可见=4；带文字=0；可交互窗口=3（有root 3，命中 0）`；窗口明细 `#2 应用 com.tencent.mm layer=21035 root子=3 命中=0` |
| 触摸探索自动恢复 | 通过：`touchExplorationEnabled=false`，`touch_exploration_enabled=0`，服务保持连接 |
| 0 节点下坐标点击 | 通过：悬浮面板批准 `phone_tap x=270 y=480` → `method=gesture`；仿微信画面由绿变蓝并显示「已收到点击 x=270 y=444」；第二次 `phone_screen` 仍带完整诊断 |
| 设置回归 `t161normal` | 通过：读屏 40 节点 → 点击 Wi‑Fi（无障碍点击）→ `phone_wait` 0.1 秒命中 → 进入 `WifiSettingsActivity`，读到 18 节点 |
| 设置页「检测手机控制」自检 | 通过：无障碍已连接，读屏正常，读到 26 个节点 |
| `phone_screenshot` 旧系统兜底 | 通过：Android 7.0 返回「当前系统 Android 7.0 不支持无障碍截屏（需 Android 11 及以上）」 |

### 4. 如实说明 / 已知限制

- 没有 vivo V1986A 真机：无法确认 vivo 系统在临时触摸探索探测后是否真的开放微信节点树；若仍为空壳，本版会给出完整诊断并自动保存截图（Android 11+），请查看截图后告知目标位置，用 `phone_tap x,y` 坐标点击。
- Android 12 真机截屏路径未在模拟器实跑（模拟器仅 Android 7）；已按 API 30 编译并用版本判断隔离，`FLAG_SECURE` 页面会失败并提示错误码。
- 兼容读取（忽略 `isVisibleToUser`）与多窗口合并路径在仿微信空节点测试中没有文字节点可读，未在真机单独验证。
- 全部测试由本地 mock 与测试 Key `test-key-ok-123456` 驱动，未使用真实 API Key。

## 下载与安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | GitHub Actions 云端自动构建的 v1.16.1 APK 与完整源码包 |
| ⬇️ **[掌上Agent-v1.16.1.apk](https://aka.doubaocdn.com/s/wBj8DNS57e)** | 安装包（8,580,760 字节 ≈ 8.2 MB），Android 7.0+ 直接安装（CDN 直链） |
| [掌上Agent-v1.16.1-源码.zip](https://aka.doubaocdn.com/s/Zq0A29mtnI) | 完整源码 + b6000 本地推理库 + 资源 + 签名密钥 + mock（3,470,802 字节 ≈ 3.3 MB） |
| [下载页（HTML 中文）](https://aka.doubaocdn.com/s/BT75KBzVMp) | vivo 微信空节点兼容 + 五层读屏 + 实测截图；二维码指向这里 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/jegrTmByAv) | 全部功能、页面与配置细节（含第二十七章 v1.16.1） |
| [测试报告 · 掌上Agent-v1.16.1-测试报告.md](https://aka.doubaocdn.com/s/S6fv4rYx5n) | 8 项实测、根因、代码改动与限制说明 |

- 版本 `1.16.1`（versionCode 23）· 包名 `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK：8,580,760 字节 · SHA-256 `c3abd4093536a6744fbac0eb17e5de5107e2d79d141d4722a3f53925d25313fa`
- 源码包：3,470,802 字节 · SHA-256 `e6efb5d9bc3945b715d8a48313af7ebc9528ca11a7525ad2b70351c05307b8cf`
- GitHub Actions 用同一份 v1.16.1 源码包与同一签名证书云端构建，因 ZIP 时间戳不同 SHA-256 可能不同，以实际下载文件为准。
- 与 v1.0–v1.16.0 同签名，可直接覆盖升级并保留数据。下载链接为 CDN 直链；失效请到 Releases 下载或提 Issue。

### 安装步骤

1. 下载 `掌上Agent-v1.16.1.apk` 安装；已装旧版可直接覆盖升级。
2. 打开 App 配置在线 API（豆包 · 火山方舟、腾讯云 Token Plan、DeepSeek、通义千问、Kimi、硅基流动、智谱、七牛云、OpenAI、自定义）或到「模型」页下载 GGUF 本地模型；设置 →「语言」可切换 English。
3. 要到手机控制：设置 → 手机控制 → 开启「小肥鱼大肥鱼悬浮球」，再到系统无障碍打开「掌上Agent」，点「检测手机控制」确认连接与读屏正常。
4. 回到对话，直接说「打开设置看看屏幕上有什么」；每一次改屏操作都会先弹出「AI 请求你的允许」，点「允许执行」才动作。

## 主要功能

- **vivo 微信空节点兼容与读屏诊断（v1.16.1）**：五层读屏链、完整空树诊断、临时触摸探索探测（finally 自动恢复）、`phone_screenshot` 无障碍截屏（Android 11+）、坐标点击兜底与中英提示。
- **悬浮窗工作状态（v1.16.0）**：蓝环 + 面板/通知栏实时阶段、模型、步数、用时；停止任务随时中止；结束显示 ✓ 完成 / ■ 已停止；中英双语。
- **真实手机操控（v1.16.0 修复链路）**：显式启动 + 6 秒前台确认；目标应用记录与自动切回；手势穿透悬浮窗；自家页面防误点；连接状态区分与一键自检。
- **后台任务不中断（v1.15.0）**：`AgentHub` + `TaskKeepAliveService`；切后台 / 退出界面 / Activity 销毁后任务继续，通知栏可停止，待审批提醒，回来继续。
- **402 误报修正与自动重试（v1.15.0）**：402 改「服务商拒绝计费请求」并给出排查项；七牛 15 分钟延迟提示；Conatus 到期前拦截；网络错误 / 429 / 5xx 自动重试最多 2 次。
- **AI 请求允许全入口（v1.11.2）**：对话卡 / 小肥鱼悬浮面板 / 通知栏统一审批；其他 App 时自动弹面板或自动切回目标 App。
- **小肥鱼 / 大肥鱼悬浮助手（v1.9.x）**：`FatFishView.java` 原生 Canvas 原创蓝色胖鱼；浅色面板支持形态切换、拖动吸边、看视频绿色进度环、审批卡与关闭。
- **官方 API 预设（v1.13.x）**：豆包 · 火山方舟与腾讯云 Token Plan（WorkBuddy 同源），支持查询可用模型、测试连接、思考三档、始终思考保护、`reasoning_content` / `encrypted_content` 回传。
- **控制中心（v1.12.0）**：8 层状态自检、脱敏诊断、完整 / 配置快照、改前自动快照、一键恢复、5 个内置预设、自定义预设与规则、最近动作审计。
- **中英双语界面**：设置底部「语言」切换。
- **改文件先审批 / 可撤销**：写入、删除、移动、新建文件夹、生成 Word 都弹审批卡与 Diff；自动备份可一键撤销；`run_shell` 命令 / 脚本同样先审批。
- **纯原生 Android**：Java + Android 系统控件；WebView 只用于工作区 `.html` 预览与内置浏览器网页渲染。
- **专家与 Skill**：8 位内置专家 + Skill 包（含「手机操控」「自动看视频」），支持新建 / 编辑 / 删除 / 开关自定义 Skill。
- **本地 GGUF 模型库 + 主页离线对话**：llama.cpp b6000（x86_64 + arm64-v8a），精选模型 + Hugging Face 搜索 + 断点续传。

## 仓库内容

- `README.md`（中文）/ `README.en.md`（英文）：简介与下载；完整手册见 [README-掌上Agent.md](https://aka.doubaocdn.com/s/jegrTmByAv)
- `.github/workflows/build-apk.yml`：下载并校验 v1.16.1 源码包 → 构建 APK → 发布 GitHub Release
- `docs/CHANGELOG.md`：版本历史
- `scripts/get_source.sh`：一键下载、校验并解压完整源码包
- `.gitignore`：构建产物忽略规则

> 说明：GitHub 连接器只能写入文本文件，不能上传二进制；因此 APK 由 GitHub Actions 云端构建并发布到 Releases 页面。

## 从源码构建

需要 JDK 17、Android SDK（android-34、build-tools 34.0.0）、`curl` / `unzip`；不需要 Gradle：

```bash
# 1. 获取完整源码包（校验 SHA-256 并解压到 ./zhangshang-agent/）
bash scripts/get_source.sh
# 2. 修改 build.sh 顶部的 JAVA_HOME、SDK 路径与签名 keystore 路径 / 密码
cd zhangshang-agent
./build.sh            # 输出 ../掌上Agent-v1.16.1.apk
```

- 本地推理库与启动图标已包含在源码包内；只改 Java / 资源无需 NDK。重编 llama.cpp：`jni/build_native.sh`（NDK r26d + llama.cpp b6000 源码）。
- 本地 Mock：`python3 test/mock_llm_v1161.py 8770`（v1.16.1 mock：`t161wechat / t161normal / t161shot`；Key 用 `test-key-ok-123456`）。App 设置 Base URL 填 `http://10.0.2.2:8770/v1`、模型 `mock-agent`。
- 签名密钥仅用于同作者覆盖升级；二次分发或上架请换自己的 keystore，不要公开签名密钥。

## 已知限制

- 本轮在 Android 7.0 API 24 x86_64 模拟器验证（540×960 @240dpi），没有 vivo V1986A 真机；未在 ARM 真机、Android 8–15 真机回归，未逐台验证 vivo / 小米 / 鸿蒙等厂商对后台弹出、前台服务、无障碍、电池优化的限制。
- vivo 在临时触摸探索探测后是否真的开放微信节点树未知；Android 12 无障碍截屏路径未在模拟器实跑。
- 测试由本地 mock LLM 与测试 Key 驱动，未使用真实 API Key；真实模型工具调用能力仍取决于模型本身。
- 本地 GGUF 推理本轮未用真实模型复测；`t16badown` 等历史场景未全部重跑。
- 官方预设是 API Key 接入，**不是账号登录**；个人豆包 / WorkBuddy 账号没有官方开放的模型调用接口。
- 更多细节见[使用说明](https://aka.doubaocdn.com/s/jegrTmByAv)（中文）；测试记录见 [v1.16.1 测试报告](https://aka.doubaocdn.com/s/S6fv4rYx5n)（中文）。

## 隐私

对话记录（含加密思考字段）、API Key、文件备份、快照（配置与工作区副本）、模型下载记录、浏览器最近访问与界面语言只保存在本机（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在使用在线对话时发送给你配置的模型接口）。手机操控仅读取当前屏幕节点，所有改动类操作先经你同意后执行。
