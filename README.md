# 掌上Agent v1.16.0

**中文** | [English](README.en.md)

> 一个会自己动手的纯原生安卓 AI 智能体（Java + 系统控件；WebView 只用于 HTML 预览与内置浏览器渲染网页）。

像豆包 / WorkBuddy 一样对话；可以读写你授权的手机文件、生成 Word 与网页、下载 GGUF 模型离线聊、用 `run_shell` 执行命令与脚本、用内置服务器预览 HTML；配合「小肥鱼 / 大肥鱼」悬浮球与无障碍服务，**经你点「允许执行」后真正点击控件、长按、输入文字、滑动、打开应用、切换最近任务与拉下通知栏**。**每一次改动，都先经过你允许。**

## v1.16.0 更新（当前版本）· 悬浮窗工作状态 · 真正手机控制

版本 `1.16.0`（versionCode 22），与 v1.0–v1.15.0 同签名，可直接覆盖升级，数据保留。回应「在悬浮窗加入模型是否正在工作」与「它还是不能控制手机」。

### 1. 悬浮窗实时工作状态

- `AgentHub` 新增工作状态中枢（`beginWork / workPhase / workTool / endWork`）：记录阶段、模型、步骤、开始与结束时间、耗时、结束摘要；在线 `Agent` 与本地 `LocalAgent` 每步上报。
- `FatFishView` 新增 `working` 状态：小肥鱼/大肥鱼工作中外圈转起**蓝色工作环**（看视频为绿环、待审批为橙色 `!`），摆动加快、眨眼变勤。
- `OverlayService` 面板状态卡实时显示「● AI 正在工作 · 正在请求模型 / 思考中 / 正在生成回复 / 等待你的允许 / 正在执行操作… / 模型 xxx · 第 N 步 · 已用 N 秒」；通知栏同步「AI 正在工作：阶段 · 模型 · 已用 N 秒」。
- 面板「停止任务」可同时中止对话任务与自动看视频；停止后显示「■ 已停止 · 用时 N 秒 / 空闲中」并置灰按钮；完成后 8 秒内显示「✓ 任务完成」+ 用时，随后恢复空闲。
- 英文界面同步：`AI is working: Thinking… · mock-agent · Elapsed 3s`、`● AI is working · Generating reply… / Model mock-agent · Step 1 · Elapsed 28s`、`■ Stopped · took 51s / Big Fat Fish is idle`。

### 2. 重做手机控制链路

- `PhoneBridge` 记录目标应用的 launcher activity 与最近目标屏幕（`lastTargetScreen`）；`phone_open_app` 改为显式 Component + 兜底 Intent，优先从无障碍服务上下文 `startActivity`（应对 Android 10+ 后台启动限制），等待最多 6 秒确认目标到前台，超时明确报错不再假成功。
- `guardOwnForeground`：前台是掌上Agent 自己时禁止盲点聊天界面，并提示先 `phone_open_app / phone_screen`；`phone_tap` 的 `index` 在自身前台时先尝试后台无障碍 `ACTION_CLICK`。
- 手势执行前后给悬浮鱼与面板窗口临时加/去 `FLAG_NOT_TOUCHABLE`；面板「允许执行」改为 `afterTouch 90ms → hidePanel() → ApprovalCenter.decide()`，先收起面板再执行，避免面板或鱼吃掉点击。
- 无悬浮球时，从对话页批准会用 `maybeRestoreTargetScreen` 自动切回目标应用并等待前台后再执行。
- 设置页与 `phone_status` 区分「未开启 / 已勾选但服务未连接 / 已开启」；新增「检测手机控制」只读自检弹窗；本地离线模型遇到手机控制指令会直接提示切回在线模型。

### 3. 最终包实测（Android 7.0 API 24 x86_64 模拟器 540×960 @240dpi + mock 8770）

| 测试项 | 结果 |
|---|---|
| 覆盖安装与启动 | `adb install -r 掌上Agent-v1.16.0.apk` Success；versionCode 22 / versionName 1.16.0；设置与无障碍保留并自动重连 |
| 开启悬浮窗 | 设置页点「开启」→ 右下出现大肥鱼悬浮球，状态栏出现前台服务通知 |
| 手机控制自检 | 「无障碍已连接，读屏正常：当前 com.zhangshang.agent（掌上Agent），读到 29 个节点，可执行点击 / 长按 / 输入 / 滑动。」 |
| 工作状态（中文） | 通知栏「AI 正在工作：正在生成回复… · mock-agent · 已用 16 秒」；面板蓝环 +「● AI 正在工作 · 正在生成回复… / 模型 mock-agent · 第 1 步 · 已用 35 秒」 |
| 停止任务 | 面板点「停止任务」→ 对话「已停止生成」；面板「■ 已停止 · 用时 28 秒 / 大肥鱼空闲中」，按钮置灰；完成后通知曾显示「✓ 任务完成 · 已用 1 秒」 |
| 审批显示在小浮窗 | `t16phone` 申请「打开应用 · 设置」时小鱼亮橙色 `!`；面板「AI 请求你的允许 · 待确认」、包名 `com.android.settings`、拒绝 / 允许执行 |
| 真实手机控制 `t16phone` | 面板点允许 → 前台 `com.android.settings/.Settings`；自动弹出第二步「点击屏幕 · 文字 [Wi-Fi]」→ 点允许 → 前台 `Settings$WifiSettingsActivity`；读屏 7 个节点（On/ON 开关）；`phone_wait` 0.3 秒命中 |
| 手势穿透 | 面板部分遮挡 Wi-Fi 行时允许点击，面板先收起，无障碍点击命中并进入 Wi-Fi 设置页 |
| 英文工作状态 | 通知栏「AI is working: Thinking… · mock-agent · Elapsed 3s」；面板「● AI is working · Generating reply… / Model mock-agent · Step 1 · Elapsed 28s」；停止后「■ Stopped · took 51s / Big Fat Fish is idle」 |

### 如实说明 / 已知限制

- 真机厂商系统（HyperOS / ColorOS / OriginOS / HarmonyOS 等）未逐台验证；若系统限制后台弹出/启动，请在系统设置给掌上Agent 开启自启动、后台弹出界面、电池优化白名单与无障碍。
- `t16badown`（无悬浮球时在对话页批准后自动切回目标 App 再点击）本轮未单独复跑；该逻辑 v1.14 有同类通过记录，本轮已补齐代码。
- 本地 GGUF 模型本轮未下载复测；本地模型按设计只做纯文本对话，不能控制手机。
- 测试全部由本地 mock 与测试 Key `test-key-ok-123456` 驱动，未使用真实 API Key；真实在线模型工具调用能力取决于模型本身。

## 下载与安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | GitHub Actions 云端自动构建的 v1.16.0 APK 与完整源码包 |
| ⬇️ **[掌上Agent-v1.16.0.apk](https://aka.doubaocdn.com/s/lzLvKH6kIJ)** | 安装包（8,572,568 字节 ≈ 8.2 MB），Android 7.0+ 直接安装（CDN 直链） |
| [掌上Agent-v1.16.0-源码.zip](https://aka.doubaocdn.com/s/dmKgShJCdk) | 完整源码 + b6000 本地推理库 + 资源 + 签名密钥 + mock（3,455,618 字节 ≈ 3.3 MB） |
| [下载页（HTML 中文）](https://aka.doubaocdn.com/s/DB6wUdaz6j) | 工作状态 + 手机控制实测 + 截图；二维码指向这里 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/7OmxxP5TF5) | 全部功能、页面与配置细节（含第二十六章 v1.16.0） |
| [测试报告 · 掌上Agent-v1.16.0-测试报告.md](https://aka.doubaocdn.com/s/Nc2KdumuLa) | 10 项实测、根因、代码改动与限制说明 |

- 版本 `1.16.0`（versionCode 22）· 包名 `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK：8,572,568 字节 · SHA-256 `f1b42cbd649e85186817c72345ec95dfc7ccb17f190295a173adf14abe9aecb4`
- 源码包：3,455,618 字节 · SHA-256 `b5458c5d90874ca7440bf89b8c61254d25e2fe7214ec3c767f350a7bd6b4a6d3`
- GitHub Actions 用同一份 v1.16.0 源码包与同一签名证书云端构建，因 ZIP 时间戳不同 SHA-256 可能不同，以实际下载文件为准。
- 与 v1.0–v1.15.0 同签名，可直接覆盖升级并保留数据。下载链接为 CDN 直链；失效请到 Releases 下载或提 Issue。

### 安装步骤

1. 下载 `掌上Agent-v1.16.0.apk` 安装；已装旧版可直接覆盖升级。
2. 打开 App 配置在线 API（豆包 · 火山方舟、腾讯云 Token Plan、DeepSeek、通义千问、Kimi、硅基流动、智谱、七牛云、OpenAI、自定义）或到「模型」页下载 GGUF 本地模型；设置 →「语言」可切换 English。
3. 要到手机控制：设置 → 手机控制 → 开启「小肥鱼大肥鱼悬浮球」，再到系统无障碍打开「掌上Agent」，点「检测手机控制」确认连接与读屏正常。
4. 回到对话，直接说「打开设置看看屏幕上有什么」或「打开抖音看 5 个视频」；每一次改屏操作都会先弹出「AI 请求你的允许」，点「允许执行」才动作。

## 主要功能

- **悬浮窗工作状态（v1.16.0）**：蓝环 + 面板/通知栏实时阶段、模型、步数、用时；停止任务随时中止；结束显示 ✓ 完成 / ■ 已停止；中英双语。
- **真实手机操控（v1.16.0 修复链路）**：显式启动 + 6 秒前台确认；目标应用记录与自动切回；手势穿透悬浮窗；自家页面防误点；连接状态区分与一键自检。
- **后台任务不中断（v1.15.0）**：`AgentHub` + `TaskKeepAliveService`；切后台 / 退出界面 / Activity 销毁后任务继续，通知栏可停止，待审批提醒，回来继续。
- **402 误报修正与自动重试（v1.15.0）**：402 改「服务商拒绝计费请求」并给出排查项；七牛 15 分钟延迟提示；Conatus 到期前拦截；网络错误 / 429 / 5xx 自动重试最多 2 次。
- **AI 请求允许全入口（v1.11.2）**：对话卡 / 小肥鱼悬浮面板 / 通知栏统一审批；其他 App 时自动弹面板或自动切回目标 App。
- **小肥鱼 / 大肥鱼悬浮助手（v1.9.x）**：`FatFishView.java` 原生 Canvas 原创蓝色胖鱼；浅色面板支持形态切换、拖动吸边、看视频绿色进度环、审批卡与关闭。
- **官方 API 预设（v1.13.x）**：豆包 · 火山方舟与腾讯云 Token Plan（WorkBuddy 同源），支持查询可用模型、测试连接、思考三档、始终思考保护、`reasoning_content` / `encrypted_content` 回传。
- **控制中心（v1.12.0）**：8 层状态自检、脱敏诊断、完整 / 配置快照、改前自动快照、一键恢复、5 个内置预设、自定义预设与规则、最近动作审计。
- **中英双语界面**：设置底部「语言」切换；v1.16.0 补齐工作状态与手机控制文案。
- **改文件先审批 / 可撤销**：写入、删除、移动、新建文件夹、生成 Word 都弹审批卡与 Diff；自动备份可一键撤销；`run_shell` 命令 / 脚本同样先审批。
- **纯原生 Android**：Java + Android 系统控件；WebView 只用于工作区 `.html` 预览与内置浏览器网页渲染。
- **专家与 Skill**：8 位内置专家 + Skill 包（含「手机操控」「自动看视频」），支持新建 / 编辑 / 删除 / 开关自定义 Skill。
- **本地 GGUF 模型库 + 主页离线对话**：llama.cpp b6000（x86_64 + arm64-v8a），精选模型 + Hugging Face 搜索 + 断点续传。

## 仓库内容

- `README.md`（中文）/ `README.en.md`（英文）：简介与下载；完整手册见 [README-掌上Agent.md](https://aka.doubaocdn.com/s/7OmxxP5TF5)
- `.github/workflows/build-apk.yml`：下载并校验 v1.16.0 源码包 → 构建 APK → 发布 GitHub Release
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
./build.sh            # 输出 ../掌上Agent-v1.16.0.apk
```

- 本地推理库与启动图标已包含在源码包内；只改 Java / 资源无需 NDK。重编 llama.cpp：`jni/build_native.sh`（NDK r26d + llama.cpp b6000 源码）。
- 本地 Mock：`python3 test/mock_llm_v1160.py 8770`（v1.16.0 回归 mock：`t16work / t16quick / t16phone / t16badown` 等；Key 用 `test-key-ok-123456`）。App 设置 Base URL 填 `http://10.0.2.2:8770/v1`、模型 `mock-agent`。
- 签名密钥仅用于同作者覆盖升级；二次分发或上架请换自己的 keystore，不要公开签名密钥。

## 已知限制

- 本轮在 Android 7.0 API 24 x86_64 模拟器验证（540×960 @240dpi），未在 ARM 真机、Android 8–15 真机回归；未逐台验证 MIUI / HyperOS / 鸿蒙等厂商对后台弹出、前台服务、无障碍、电池优化的限制。
- 测试由本地 mock LLM 与测试 Key 驱动，未使用真实 API Key；真实模型工具调用能力仍取决于模型本身。
- 本地 GGUF 推理本轮未用真实模型复测；`t16badown` 未单独复跑。
- 官方预设是 API Key 接入，**不是账号登录**；个人豆包 / WorkBuddy 账号没有官方开放的模型调用接口。
- 更多细节见[使用说明](https://aka.doubaocdn.com/s/7OmxxP5TF5)（中文）；测试记录见 [v1.16.0 测试报告](https://aka.doubaocdn.com/s/Nc2KdumuLa)（中文）。

## 隐私

对话记录（含加密思考字段）、API Key、文件备份、快照（配置与工作区副本）、模型下载记录、浏览器最近访问与界面语言只保存在本机（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在使用在线对话时发送给你配置的模型接口）。手机操控仅读取当前屏幕可见节点，所有改动类操作先经你同意后执行。
