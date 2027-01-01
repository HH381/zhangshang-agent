# 掌上Agent v1.15.0

**中文** | [English](README.en.md)

> 一个会自己动手的纯原生安卓 AI 智能体（Java + 系统控件；WebView 只用于 HTML 预览与内置浏览器渲染网页）。

像豆包 / WorkBuddy 一样对话；可以读写你授权的手机文件、生成 Word 与网页、下载 GGUF 模型离线聊、用 `run_shell` 执行命令与脚本、用内置服务器预览 HTML；配合「小肥鱼 / 大肥鱼」悬浮球与无障碍服务，**经你点「允许执行」后真正点击控件、长按、输入文字、滑动、打开应用、切换最近任务与拉下通知栏**。**每一次改动，都先经过你允许。**

## v1.15.0 更新（当前版本）· 后台任务不中断 · 402 误报修正

版本 `1.15.0`（versionCode 21），与 v1.0–v1.14.0 同签名，可直接覆盖升级，数据保留。回应「后台启动的时候会断掉，并且告诉我余额不够，但余额其实够」。

### 根因

1. **切后台 / 退出界面就断任务**：旧版 `MainActivity.onDestroy()` 无条件调用 `agent.abort()` / `localAgent.abort()` / `agent.detach()`，界面销毁直接打断正在进行的对话与工具任务；对话任务也没有独立前台保活服务。
2. **余额够却提示余额不够**：旧版把所有 HTTP 402 一律翻译成「账户余额不足（402）」，措辞过度确定；同时七牛云 Conatus 免费模型活动已于 **2026-12-31 23:59** 结束（官方活动页），到期后继续调用 `qiniu/conatus-free` 会被服务商拒绝（常见 HTTP 402，即使账户还有余额）；七牛账单 / 资源包 / 请求计量还有约 15 分钟延迟。

### 修复内容

- **`AgentHub.java`（新增）**：进程级会话中枢持有 `chats / Agent / LocalAgent`，Activity 销毁只 `detach` 不打断；流式回调转发给当前页面，页面不在时每 2.5 秒自动落盘；任务结束自动停止保活服务。
- **`TaskKeepAliveService.java`（新增）**：前台保活服务（`foregroundServiceType="specialUse"`、`stopWithTask="false"`）。通知「掌上Agent · 后台任务 / AI 正在后台执行任务，点按回到对话」+「停止任务」按钮；点击通知打开对话；**待审批时通知自动变为「掌上Agent · 等待你的允许」**，回到 App 可恢复待审批卡片。
- **`MainActivity.java`**：`onCreate` 用 `AgentHub.attach()` 取共享会话；内置服务器运行中则复用端口；`onDestroy` 只 `AgentHub.detach(this)`，不再停内置服务器；任务启动后启动前台保活服务。
- **`Agent.java` / `NetClient.java`**：发请求前拦截任何模型名含 `conatus-free` 的配置并给出到期说明；HTTP 402 改「服务商拒绝计费请求（402）」，说明 402 不一定代表账户没钱，七牛额外提示 15 分钟延迟 / 资源包 / Key 限额；402 默认不重试避免重复扣费；网络错误 / 429 / 5xx 自动重试最多 2 次（共 3 次请求，间隔 1.5s / 3.5s，可被停止打断）。
- **`Data.java`**：七牛预设移除 `qiniu/conatus-free`，改为 `deepseek-v3.1 / qwen3-max / glm-4.5`。
- **`Lang.java`**：补齐 402 新文案、后台通知、等待允许、Conatus 到期说明等中英文案。
- **`test/mock_llm_v1150.py`（新增）**：本地 mock（端口 8769）：`t12think / t12retry / t12err402 / t12free / t12bg / t12tool / t12phone` 与 `/v1/models`。

### 最终包实测（Android 7.0 API 24 x86_64 模拟器 540×960）

| 测试项 | 结果 |
|---|---|
| 安装 / 启动 / 设置保留 | 覆盖安装 `掌上Agent-v1.15.0.apk` 成功，进程存活 |
| 思考过程 `t12think` | 仅 1 次请求；「已深度思考 · 用时 2.9 秒（点击展开）」，展开显示 reasoning 原文 |
| 503 自动重试 `t12retry` | 前两次 503、第 3 次成功（counts=3）；UI 显示重试成功，用时 7.3 秒，无错误卡 |
| 402 说明 `t12err402` | 仅 1 次请求；错误卡「服务商拒绝计费请求（402）」+「402 不一定代表账户没钱」；七牛服务商附 15 分钟延迟 / 资源包 / Key 限额提示 |
| Conatus 到期拦截 `t12free` | **mock 收到 0 次请求**；直接显示活动已于 2026-12-31 23:59 结束、常见 402（即使有余额），并指引到设置查询可用模型改选付费模型或换服务商 |
| 切后台续跑 `t12bg` | 按两次 BACK 退出 Activity（destroy），Launcher 在前台、PID 存活、`TaskKeepAliveService isForeground=true`；中途 prefs `streaming=True len=440`；最终 `len=960 / error=None / finishReason=stop`；重开显示完整回复 |
| 后台审批恢复 `t12tool` | 退后台后 prefs `toolCall=write_file pending`；重开显示「覆盖已有文件 · 79 B → 105 B」，允许后 mock 记录 `ok:true action:overwritten bytes:105` |
| 后台待审批通知 | 通知栏显示「掌上Agent · 等待你的允许 / AI 申请执行操作，点按回到对话允许或拒绝」，保留「停止任务」 |
| 通知栏「停止任务」 | 流式期间触发 `STOP_TASK`：服务停止、无 done 日志；prefs `stopped=True len=180 finish=stop err=None` |
| 内置服务器 | 监听 `127.0.0.1:8080`；退出 Activity 后 PID 存活、GET `/` 仍 200 / 2269B；GET 工作区文件 200 |
| 内置浏览器 / HTML 预览 | 打开 `v115-preview.html` 渲染成功；点页面按钮后 JS 生效，文字变为「按钮点击成功」 |
| 文件页 / 最近改动 | 服务器运行中、文件列表、最近改动 2 条并带撤销按钮 |
| 查询可用模型 | GET `/v1/models` 200，弹层列出 4 个模型并可搜索选择 |
| 手机控制 `t12phone` | **重启模拟器恢复无障碍绑定后通过**：`phone_status` 已连接 / 前台应用 / 540×888 / 操作列表完整；`phone_screen` 读出 28 个可见节点 |

### 如实说明 / 已知限制

- 首次运行 `t12phone` 时模拟器无障碍绑定为 `DEAD`（系统设置页显示 On、`dumpsys accessibility` 的 services 为空、本 App 无 crash）；判断为多次覆盖安装 / 强停后的 Android 7.0 模拟器系统状态。`adb reboot` 后无障碍自动重连，最终包 `t12phone` 通过。
- v1.14.0 的 9 个完整操控场景本轮未全部重跑（`PhoneBridge.java / Tools.java / AgentAccessibilityService.java` 本轮未改动）；记录保留在 v1.14.0 测试报告。
- 本地 GGUF 推理本轮未重跑（多次重置后模拟器模型目录为空，本地推理代码本轮未改动）。
- 真实在线 API 未消耗：全部场景由本地 mock 与测试 Key `test-key-ok` 驱动，未使用真实付费 Key。
- Conatus 活动截止时间依据七牛官方活动页（2026-12-31 23:59 结束）；若七牛后续延期或调整，以服务商官方页面为准。
- 未在真实品牌手机（MIUI / HyperOS / 鸿蒙等）逐台验证；厂商系统可能对后台弹出、前台服务、无障碍、电池优化有额外限制。

## 下载与安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | GitHub Actions 云端自动构建的 v1.15.0 APK 与完整源码包 |
| ⬇️ **[掌上Agent-v1.15.0.apk](https://aka.doubaocdn.com/s/TDVUDbCveg)** | 安装包（8,560,280 字节 ≈ 8.2 MB），Android 7.0+ 直接安装（CDN 直链） |
| [掌上Agent-v1.15.0-源码.zip](https://aka.doubaocdn.com/s/iMWTjLrM3N) | 完整源码 + b6000 本地推理库 + 资源 + 签名密钥 + mock（3,437,416 字节 ≈ 3.3 MB） |
| [下载页（HTML 中文）](https://aka.doubaocdn.com/s/3bhHbVGLvW) | 后台保活 + 402 修正 + 实机截图；二维码指向这里 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/OtdhpwJUyM) | 全部功能、页面与配置细节（含第二十五章 v1.15.0） |
| [测试报告 · 掌上Agent-v1.15.0-测试报告.md](https://aka.doubaocdn.com/s/DOFJ2TVJUy) | 15 项回归、后台保活时间线、根因依据与限制说明 |

- 版本 `1.15.0`（versionCode 21）· 包名 `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK：8,560,280 字节 · SHA-256 `6816d2d03117c5a85c5d6b77c2e19c3957468dbaa013ee9575e7a147108c7231`
- 源码包：3,437,416 字节 · SHA-256 `e7c708a2498d8805edf68eef247b9286a5c8ee4d82bc0e5b138040a763538de6`
- GitHub Actions 用同一份 v1.15.0 源码包与同一签名证书云端构建，因 ZIP 时间戳不同 SHA-256 可能不同，以实际下载文件为准。
- 与 v1.0–v1.14.0 同签名，可直接覆盖升级并保留数据。下载链接为 CDN 直链；失效请到 Releases 下载或提 Issue。

### 安装步骤

1. 下载 `掌上Agent-v1.15.0.apk`，在通知栏或文件管理器点击安装；首次安装按提示允许「安装未知应用」。已装旧版可直接覆盖。
2. **七牛用户注意**：如果你之前用 `qiniu/conatus-free`，该免费活动已于 2026-12-31 23:59 结束。请到「设置 → 模型服务 → 查询可用模型」改选付费模型（如 `deepseek-v3.1 / qwen3-max / glm-4.5`）或切换其他服务商。余额充足仍报 402 时，按错误卡提示检查资源包、Key 限额或稍等 15 分钟计量同步。
3. 打开 App 照常配置在线 API（豆包 · 火山方舟、腾讯云 Token Plan、DeepSeek、通义千问、Kimi、硅基流动、智谱、七牛云、OpenAI、自定义）或到「模型」页下载 GGUF 本地模型；设置 →「语言」可切换 English。
4. 发送一个任务后按 Home 或退回桌面：通知栏出现「掌上Agent · 后台任务」，点通知回到对话，或点「停止任务」结束；AI 需要你允许时通知会变成「等待你的允许」。

## 主要功能

- **后台任务不中断（v1.15.0）**：`AgentHub` + `TaskKeepAliveService`；切后台 / 退出界面 / Activity 销毁后在线与本地任务继续，流式内容定期落盘；通知栏可停止任务，待审批时提醒「等待你的允许」。
- **402 误报修正与自动重试（v1.15.0）**：402 改「服务商拒绝计费请求」并给出排查项；七牛 15 分钟延迟提示；Conatus 到期前拦截；网络错误 / 429 / 5xx 自动重试最多 2 次；402 不重试。
- **真实手机操控（v1.14.0）**：读屏、点击文字 / 节点编号 / 坐标、长按、输入文字并追加 / 提交、滑动翻页、打开应用、返回 / 桌面 / 最近任务 / 通知栏；全部改动类动作先审批后执行。
- **AI 请求允许全入口（v1.11.2）**：对话卡 / 小肥鱼悬浮面板 / 通知栏统一审批；其他 App 时自动弹面板或自动切回目标 App。
- **小肥鱼 / 大肥鱼悬浮助手（v1.9.x）**：`FatFishView.java` 原生 Canvas 原创蓝色胖鱼；浅色面板支持形态切换、拖动吸边、看视频绿色进度环、审批卡与关闭；前台服务保活。
- **官方 API 预设（v1.13.x）**：豆包 · 火山方舟与腾讯云 Token Plan（WorkBuddy 同源），支持查询可用模型、测试连接、思考三档、始终思考保护、`reasoning_content` / `encrypted_content` 回传。
- **控制中心（v1.12.0）**：8 层状态自检、脱敏诊断、完整 / 配置快照、改前自动快照、一键恢复与撤回、5 个内置预设、自定义预设与规则、最近动作审计。
- **中英双语界面**：设置底部「语言」切换；本轮补新文案中英翻译。
- **改文件先审批 / 可撤销**：写入、删除、移动、新建文件夹、生成 Word 都弹审批卡与 Diff；自动备份可一键撤销；`run_shell` 命令 / 脚本同样先审批。
- **纯原生 Android**：Java + Android 系统控件；WebView 只用于工作区 `.html` 预览与内置浏览器网页渲染。
- **专家与 Skill**：8 位内置专家 + Skill 包（含「手机操控」「自动看视频」），支持新建 / 编辑 / 删除 / 开关自定义 Skill。
- **本地 GGUF 模型库 + 主页离线对话**：llama.cpp b6000（x86_64 + arm64-v8a），精选模型 + Hugging Face 搜索 + 断点续传；「在对话中使用」把主页切换到离线推理。

## 仓库内容

- `README.md`（中文）/ `README.en.md`（英文）：简介与下载；完整手册见 [README-掌上Agent.md](https://aka.doubaocdn.com/s/OtdhpwJUyM)
- `.github/workflows/build-apk.yml`：下载并校验 v1.15.0 源码包 → 构建 APK → 发布 GitHub Release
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
./build.sh            # 输出 ../掌上Agent-v1.15.0.apk
```

- 本地推理库与启动图标已包含在源码包内；只改 Java / 资源无需 NDK。重编 llama.cpp：`jni/build_native.sh`（NDK r26d + llama.cpp b6000 源码）。
- 本地 Mock：`python3 test/mock_llm_v1150.py 8769`（v1.15.0 回归 mock：`t12think / t12retry / t12err402 / t12free / t12bg / t12tool / t12phone` 等；Key 用 `test-key-ok`）。App 设置 Base URL 填 `http://10.0.2.2:8769/v1`、模型 `mock`。
- 签名密钥仅用于同作者覆盖升级；二次分发或上架请换自己的 keystore，不要公开签名密钥。

## 已知限制

- 本轮只在 Android 7.0 API 24 x86_64 模拟器验证，未在 ARM 真机、Android 8–15 真机回归；未逐台验证 MIUI / HyperOS / 鸿蒙等厂商对后台弹出、前台服务、无障碍、电池优化的限制。
- 测试由本地 mock LLM 驱动，未使用真实 API Key；真实模型工具调用能力仍取决于模型本身。
- 本地 GGUF 推理本轮未重跑；v1.14.0 的 9 个完整操控场景本轮未全部重跑（相关代码本轮未改动）。
- 七牛 Conatus 免费活动截止时间以官方页面为准；402 仍可能来自资源包不适用、免费额度到期、Key 限额或 15 分钟计量延迟。
- 官方预设是 API Key 接入，**不是账号登录**；个人豆包 / WorkBuddy 账号没有官方开放的模型调用接口。
- 更多细节见[使用说明](https://aka.doubaocdn.com/s/OtdhpwJUyM)（中文）；测试记录见 [v1.15.0 测试报告](https://aka.doubaocdn.com/s/DOFJ2TVJUy)（中文）。

## 隐私

对话记录（含加密思考字段）、API Key、文件备份、快照（配置与工作区副本）、模型下载记录、浏览器最近访问与界面语言只保存在本机（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在使用在线对话时发送给你配置的模型接口）。手机操控仅读取当前屏幕可见节点，所有改动类操作先经你同意后执行。
