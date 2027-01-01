# 掌上Agent v1.13.0

**中文** | [English](README.en.md)

> 一个会自己动手的纯原生安卓 AI 智能体（Java + 系统控件；WebView 只用于 HTML 预览与内置浏览器渲染网页）。

像豆包 / WorkBuddy 一样对话；可以读写你授权的手机文件、生成 Word 与网页、下载 GGUF 模型离线聊、用 `run_shell` 执行命令与脚本、用内置服务器预览 HTML；配合「小肥鱼 / 大肥鱼」悬浮球与无障碍服务，还能一句话完成「打开抖音看 5 个视频」。**每一次改动，都先经过你允许。**

## v1.13.0 更新（当前版本）

版本 `1.13.0`（versionCode 18），与 v1.0–v1.12.0 同签名，可直接覆盖升级，数据保留。在「设置 → 模型服务 → 服务商」新增两个合规的**官方 API 预设**——**豆包 · 火山方舟**与**腾讯云 Token Plan（WorkBuddy 同源）**：填自己的官方 API Key 即可在对话、深度思考与工具调用中使用同款模型。**这是官方 API 接入，不是登录个人豆包 / WorkBuddy 账号。**

- **豆包 · 火山方舟**：Base URL `https://ark.cn-beijing.volces.com/api/v3`，候选模型 `doubao-seed-2-2-turbo-261215`、`doubao-seed-2-1-pro-260915`、`doubao-seed-2-1-lite-260915`、`doubao-seed-evolving`；控制台入口 `https://ark.volcengine.com/region:cn-beijing/apikey`。
- **腾讯云 Token Plan（WorkBuddy 同源）**：Base URL `https://tokenhub.tencentmaas.com/plan/v3`，候选模型 `hy4`、`hy4-flash`、`minimax-m4`、`glm-5.4`、`kimi-k3.1-pro`、`deepseek/deepseek-flash`；控制台入口 `https://console.cloud.tencent.com/tokenhub/apikey`。
- 两个预设卡片均标注「官方 API 接入（不是账号登录）」，提供「去官网控制台获取 API Key →」链接（点击用内置浏览器打开官方页面）；支持「查询可用模型」从 `/models` 拉取、测试连接、点选 chips 或手填模型 ID。
- **思考参数适配**：两家官方接口统一使用 `thinking: {"type":"enabled"|"disabled"}`——自动不发送、开启 `enabled`、关闭 `disabled`，不再发送 `enable_thinking`。GLM-5.4 / GLM-5.3 系列、Kimi K3 系列、MiniMax M4 系列等「始终思考 / 仅支持 adaptive」模型三档均不发送 `thinking`，避免 400。
- **思考链回传**：火山方舟新版深度思考模型的 `encrypted_content` 支持流式分片捕获、合并、写入本地对话记录，并在工具调用多轮、历史轮及强杀重启后与 `reasoning_content` 一起原样回传；腾讯云 Token Plan 的混元 Hy4 / Hy3 回传 `reasoning_content`，GLM / Kimi / MiniMax / DeepSeek 按官方要求不回写。两家均加入 `stream_options.include_usage` 白名单，底部正常显示 tokens。
- **本轮发现并修复**：① **模型选择弹层自动弹键盘 / 选完键盘残留**（v1.11.0 起存在）→ 打开时 `SOFT_INPUT_STATE_ALWAYS_HIDDEN` + `clearFocus()`，点选 / 关闭 / dismiss 时 `hideIme()`，点搜索框仍可正常输入过滤；② **切换服务商未清空旧 API Key** → 服务商变更时清空并 toast 提示，避免误发到新服务商；③ **始终思考模型在「开启」档可能收到不受支持的 `thinking.type=enabled`** → 三档统一跳过；④ **英文界面服务商名仍是中文** → 设置页、模型弹层、控制中心自检统一 `Lang.t()` 本地化。
- **实测（Android 7.0 API 24 x86_64 模拟器，540×960、240dpi，15 项通过）**：覆盖安装 / 元数据 / 签名；两个预设中文与英文；控制台链接；切服务商清 Key；豆包 mock 拉取 4 模型 / 选择 / 测试连接 / 思考三档 / 工具两轮回传 `encrypted_content`（分片合并）/ 跨轮与强杀重启后回传持久化；Token Plan mock 拉取 6 模型 / 测试连接 / `hy4` 思考三档 / 工具与历史回传 `reasoning_content`；GLM-5.4 与 MiniMax-M4 始终思考保护（含 GLM 不回写）；错误 Key 401 提示不崩溃；DeepSeek 旧 mock 回归（9 模型、搜索过滤、思考回复）；控制中心自检；全程无本 App FATAL / ANR。
- **如实说明**：未使用真实付费官方 API Key 在模拟器做线上生成；本轮用本地 mock 完整模拟 `/models`、SSE、思考字段、`encrypted_content` 分片、工具调用、`usage`、401，并从宿主机确认两个官方 `/models` 端点无 Key 返回 401（路由存在），参数与模型 ID 按官方文档核对；个人豆包 / WorkBuddy 账号没有官方开放的「登录后直接调用其模型」接口，WorkBuddy 开放平台 OAuth 仍需审核应用 + 服务端，本版未实现；模拟器沙箱代理导致内置浏览器访问任意外网 HTTPS（含百度）均报 SSL 证书错误，属环境原因，两个控制台链接地址栏目标已核对；未重新下载本地 GGUF 或重跑本地推理。

## 下载与安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | GitHub Actions 云端自动构建的 v1.13.0 APK 与完整源码包 |
| ⬇️ **[掌上Agent-v1.13.0.apk](https://aka.doubaocdn.com/s/WE6CgL11BM)** | 安装包（8,539,800 字节 ≈ 8.1 MB），Android 7.0+ 直接安装（CDN 直链） |
| [掌上Agent-v1.13.0-源码.zip](https://aka.doubaocdn.com/s/JiGugJ5Z3M) | 完整源码 + b6000 本地推理库 + 资源 + 签名密钥 + mock（3,394,177 字节 ≈ 3.2 MB） |
| [下载页（HTML 中文）](https://aka.doubaocdn.com/s/yUDA77lkh6) | 实机截图 + 更新内容页面；二维码指向这里 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/znVHsTs4NA) | 全部功能、页面与配置细节（含第二十二章 v1.13.0） |
| [测试报告 · 掌上Agent-v1.13.0-测试报告.md](https://aka.doubaocdn.com/s/SmrzVeH2ZN) | Android 7.0 实测 15 项、4 个修复、401 与限制说明 |

- 版本 `1.13.0`（versionCode 18）· 包名 `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK：8,539,800 字节 · SHA-256 `a95230ab50c46b238bc443d4352adc238d9c6fb0fbeda34255ae30166c888d9d`
- 源码包：3,394,177 字节 · SHA-256 `3427b9cb4bfb9d38e6436f2a873bdaabc655cbb878a3171caebb32c3347a8037`
- GitHub Actions 用同一份 v1.13.0 源码包与同一签名证书云端构建，因 ZIP 时间戳不同 SHA-256 可能不同，以实际下载文件为准。
- 与 v1.0–v1.12.0 同签名，可直接覆盖升级并保留数据。下载链接为 CDN 直链；失效请到 Releases 下载或提 Issue。

### 安装步骤

1. 下载 `掌上Agent-v1.13.0.apk`，在通知栏或文件管理器点击安装；首次安装按提示允许「安装未知应用」。已装旧版可直接覆盖。
2. 打开 App →「设置」→「模型服务」：服务商可选 **豆包 · 火山方舟** 或 **腾讯云 Token Plan（WorkBuddy 同源）**，点卡片里的「去官网控制台获取 API Key →」在官方控制台申请 Key 并填回；也可继续用 DeepSeek / 通义千问 / Kimi / 硅基流动 / 智谱 / 七牛云 / OpenAI / 自定义。
3. 点 **「测试连接」** → 点 **「查询可用模型」** 从 `/models` 列表搜索并点选，或直接点候选 chips / 手填模型 ID →「保存设置」。
4. 回对话页即可体验深度思考（自动 / 开启 / 关闭）与工具调用；设置滑到底部「语言」可切换 English。

### 开启手机控制（可选）

1. 设置 →「手机控制（小肥鱼悬浮窗 · 无障碍）」→ 点悬浮球右侧「开启」，首次需允许「显示在其他应用上层」。
2. 点「无障碍服务」右侧「去开启」→ 在系统无障碍列表打开「掌上Agent」。
3. 回到对话页直接说需求，例如「打开抖音看 5 个视频」；任何 `phone_*` 工具调用都会先请求允许，点「允许执行」后才会动作；对话卡 / 小肥鱼面板 / 通知栏都可审批。
4. 屏幕边缘会出现小肥鱼 / 大肥鱼：点开面板可切换形态、回到对话、停止任务、看视频 ×3 / ×5、关闭悬浮球，并处理 AI 发来的审批请求；拖动松手会吸附到左右边缘。

## 主要功能

- **官方 API 预设（v1.13.0）**：豆包 · 火山方舟与腾讯云 Token Plan（WorkBuddy 同源），支持查询可用模型、测试连接、思考三档、始终思考保护与 `reasoning_content` / `encrypted_content` 回传；官方控制台入口；切服务商自动清空旧 Key。
- **控制中心（v1.12.0）**：8 层状态自检、脱敏诊断、完整 / 配置快照、改前自动快照、一键恢复与撤回、5 个内置预设、自定义预设与规则、最近动作审计；最多 20 份快照。
- **AI 请求允许全入口（v1.11.2）**：对话卡 / 小肥鱼悬浮面板 / 通知栏统一审批；其他 App 时自动弹面板；橙色「!」角标、允许执行 / 拒绝、处理中状态与停止清理；审批前自动建快照。
- **查询可用模型并选用（v1.11.0，v1.13.0 修复键盘）**：设置页从服务商 `/models` 拉取列表，原生底部弹层实时搜索，当前模型高亮「使用中」，点选即用并保存；Base URL 写法容错与错误提示齐全。
- **中英双语界面（v1.10.0，v1.13.0 完善）**：设置底部「语言」切换；覆盖顶部 / 底部栏、欢迎页、药丸按钮、专家 / 技能面板、对话模型弹层、设置页、服务商列表与预设说明、清空确认、历史空态、文件页、浏览器起始页、模型库、本地对话状态、悬浮面板、通知、审批卡、控制中心、对话统计与思考标题。
- **小肥鱼 / 大肥鱼悬浮助手**：`FatFishView.java` 原生 Canvas 原创绘制 60dp 蓝色胖鱼；浅色面板支持形态切换、拖动吸边、看视频绿色进度环、审批卡与关闭。
- **手机控制 + 划掉后台继续**：前台服务（START_STICKY + `stopWithTask=false` + `onTaskRemoved` 兜底）与无障碍服务同进程；审批后支持打开应用、读屏、点击、滑动、返回、桌面、自动上滑看视频。
- **改文件先审批 / 可撤销**：写入、删除、移动、新建文件夹、生成 Word 都弹审批卡与 Diff；自动备份可一键撤销。
- **纯原生 Android**：Java + Android 系统控件；WebView 只用于工作区 `.html` 预览与内置浏览器网页渲染。
- **专家与 Skill**：8 位内置专家 + Skill 包，支持新建 / 编辑 / 删除 / 开关自定义 Skill，启用内容写入系统提示词。
- **本地 GGUF 模型库 + 主页离线对话**：llama.cpp b6000（x86_64 + arm64-v8a），精选模型 + Hugging Face 搜索 + 断点续传；「在对话中使用」把主页切换到离线推理；删除前释放引擎并校验，不误删同名文件。
- **内置浏览器**：原生起始页、智能地址栏、进度条、底部工具栏、下载到 `browser_downloads/`、原生错误页、最近访问；工作区 HTML 可「浏览器打开」。
- **内置 HTTP 服务器 + HTML 预览**：默认 `http://127.0.0.1:8080`，目录索引、Range、中文文件名、防目录穿越、重启自动恢复；HTML 预览支持 JS 交互与预览 / 源码切换。
- **run_shell 与 app_control（v1.8.0）**：App 沙盒 shell 命令 / 脚本（工作区 cwd、1–120 秒超时、64KB 输出、进程树清理）；切页、内置浏览器打开网址、启停服务器；`run_shell` 每次都需审批。
- **完整在线思考过程（v1.8.0）**：兼容多种 reasoning 字段、content 数组、SSE 分块与 `<think>` 标签拆分；自动 / 开启 / 关闭三档（v1.13.0 适配两家官方 `thinking.type` 规则）。

## 仓库内容

- `README.md`（中文）/ `README.en.md`（英文）：简介与下载；完整手册见 [README-掌上Agent.md](https://aka.doubaocdn.com/s/znVHsTs4NA)
- `.github/workflows/build-apk.yml`：下载并校验 v1.13.0 源码包 → 构建 APK → 发布 GitHub Release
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
./build.sh            # 输出 ../掌上Agent-v1.13.0.apk
```

- 本地推理库与启动图标已包含在源码包内；只改 Java / 资源无需 NDK。重编 llama.cpp：`jni/build_native.sh`（NDK r26d + llama.cpp b6000 源码）。
- 本地 Mock：`python3 test/mock_llm_v1130.py 8765`（v1.13.0 主用：`GET /ark/v3/models`、`GET /plan/v3/models`、两家 SSE 对话、`encrypted_content` 分片与 `reasoning_content` 回传校验、`ark_tool_test`、`ark_history_probe`、`plan_tool_test`、`glm_no_replay_test`、`plan_history_probe`，Key 用 `test-key-ok`）；旧回归用 `python3 test/mock_llm_v1112.py 8766`（`/v1` 9 个模型、`think_test` 等）。App 设置 Base URL 填 `http://10.0.2.2:8765/ark/v3` 或 `.../plan/v3`（或旧 mock `http://10.0.2.2:8766/v1`）。
- 签名密钥仅用于同作者覆盖升级；二次分发或上架请换自己的 keystore，不要公开签名密钥。

## 已知限制

- v1.13.0 只在 Android 7.0 API 24 x86_64 模拟器验证，未在 ARM 真机、Android 8–15 真机回归；官方 API 只用本地 mock 与 `test-key-ok` 验证并核对官方文档，未使用真实付费官方 Key 做线上生成；本轮未重新下载本地 GGUF 模型或重跑本地推理。
- 官方预设是 API Key 接入，**不是账号登录**；个人豆包 / WorkBuddy 账号没有官方开放的模型调用接口，WorkBuddy 开放平台 OAuth 需要审核应用 + 服务端，未实现。
- 模拟器沙箱代理导致内置浏览器访问任意外网 HTTPS（含百度）均报 SSL 证书错误，属测试环境问题；两个官方控制台链接地址栏目标已核对，真机不受影响。
- 火山方舟 `/models` 实际返回取决于账号已开通模型，预设 chips 可点选或手填模型 ID。
- 快照保存在 App 私有目录 `filesDir/snapshots/`，卸载会清除，不做云同步；最多 20 份、事件 40 条；工作区超 25 MB / 600 文件 / 深度 32 时只保存配置并写 warning。
- 英文仍是轻量词典 + 规则方案；旧动态文案在英文模式下仍可能回退中文。
- 查询可用模型依赖服务商提供 OpenAI 兼容的 `GET /models`；少数私有协议 / 额外签名服务商可能返回 401 / 404，此时可手动填写模型名。
- 在线对话需要自备支持函数调用的模型 API Key；tokens 统计取决于服务端返回的 `usage`。
- 界面支持中英双语，但内置专家 / Skill 提示词正文仍为中文（实际发给模型的内容），回复语言由模型决定。
- 主页本地模型只做纯文本对话，不调用文件 / 手机控制工具；仅 CPU、GGUF 文本模型（llama.cpp b6000），2048 上下文、每轮最多 768 token、最近 10 条历史；TCG 模拟器下较慢。
- `run_shell` 以 App 沙盒 UID 运行，不能 root 或读取其他应用私有数据；仅限工作区子目录；1–120 秒超时、64KB 输出上限；每次执行都需审批。
- 内置服务器为无鉴权明文 HTTP，默认只监听 127.0.0.1；开启局域网后同一 Wi-Fi 下任何设备都能读取工作区文件，用完请关闭。
- 内置浏览器依赖 Android System WebView；单窗口 http(s)，无多标签 / 无痕 / 广告拦截，不支持 `blob:` / `data:` 下载；下载保存在 App 私有 `browser_downloads/`。
- 自动看视频只按固定间隔上滑（面板 ×3 / ×5，在当前屏幕每 6 秒一次），不理解视频内容、不切换 App、不调用模型；目标 App 需在前台且亮屏。
- 悬浮窗与无障碍需手动开启；部分厂商 ROM 可能额外限制后台，v1.13.0 未在厂商真机实测。
- `phone_screen` 会把屏幕上可见文字发给配置的在线模型 API；请勿在密码、支付、验证码页面使用。
- 按用户确认，借鉴 dsh-purge 只采用工程化机制（自检、快照、回滚、预设 / 规则、审计），未实现其「破甲 / 绕过内容限制 / 去宿主指纹」部分。
- 更多细节见[使用说明](https://aka.doubaocdn.com/s/znVHsTs4NA)（中文）；测试记录见 [v1.13.0 测试报告](https://aka.doubaocdn.com/s/SmrzVeH2ZN)（中文）。

## 隐私

对话记录（含加密思考字段）、API Key、文件备份、快照（配置与工作区副本）、模型下载记录、浏览器最近访问与界面语言只保存在本机（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在使用在线对话时发送给你配置的模型接口）。
