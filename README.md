# 掌上Agent v1.8.0

**中文** | [English](README.en.md)

> 会自己动手的安卓 AI 智能体 · 纯原生安卓（Java + 系统控件；WebView 只用于 HTML 预览和内置浏览器的网页内容）

像豆包 / WorkBuddy 一样对话，也能读写你授权的手机文件、生成 Word 与网页；屏幕边上的悬浮球配合无障碍服务，一句「打开抖音看 5 个视频」就能办。**每一次改动，都先经过你允许。**

- **纯原生安卓**：全部界面用 Java + Android 系统控件实现，不加载任何 HTML 套壳页面。WebView 只用于两处：工作区 `.html` 文件的渲染预览，以及「浏览器」页（外壳的顶栏 / 地址栏 / 底部工具栏仍是原生控件）。
- **本地 GGUF 模型加载修复（v1.8.0）**：llama.cpp 由 b4500 升级到 **b6000** 重编 x86_64 / arm64-v8a 原生库，支持 Qwen3 / Gemma 3 等新 GGUF 架构，arm64 ELF 按 16KB 页 0x4000 对齐；本地对话最大输出 768 token，接入流式思考过程与可折叠思考框。真实 Qwen3-0.6B Q2 模型已在 Android 9 模拟器加载成功并输出。
- **在线思考过程（v1.8.0）**：兼容 `reasoning_content / reasoning / reasoning_text / thinking / thinking_content / reasoning_details / thought`、content 数组、SSE 分块与正文 `<think>` 标签拆分；设置页新增「思考过程：自动 / 开启 / 关闭」，自动档对自定义网关上的 Qwen3 等推理模型也会发送 `enable_thinking`。
- **run_shell 命令 / 脚本执行（v1.8.0 新增）**：AI 可在 App 沙盒内用 `/system/bin/sh` 执行命令或脚本，默认工作目录 `/工作区`、只允许工作区子目录、timeout 1–120 秒、输出上限 64KB；修改类工具，先弹审批卡；停止或超时会清理 `sh` 与整个子进程树。
- **app_control App 自控（v1.8.0 新增）**：AI 可在对话中切换页面（对话 / 文件 / 浏览器 / 模型 / 设置）、用内置浏览器打开 http/https 网址、启停内置服务器；只读免审批，切页前自动收起键盘。
- **内置浏览器（v1.7.0 新增）**：底部第 5 个 Tab「浏览器」。原生起始页（内置服务器状态、常用网站、最近访问）、地址栏（网址 / 关键词必应搜索 / `localhost` 自动补 `http://` / 域名补 `https://`）、进度条、底部工具栏（后退 / 前进 / 主页 / 刷新）、网页 JS 与相对链接、网页下载（重定向、`.part`、重名 `(1)` 编号，存 `browser_downloads/`）、原生错误页、最近访问本地保存；工作区 HTML 预览可一键「浏览器打开」。
- **每次改动先问你**：写入、覆盖、删除、移动、新建文件夹、生成 Word 都会先弹审批卡与改动 Diff，必须点「允许执行」才落盘；拒绝则什么都不会发生。
- **随时可撤销**：每次修改前自动备份，对话工具卡和「文件 → 最近改动」都能一键撤销。
- **对话过程可见**：生成中思考框自动展开实时输出，底部状态行显示「正在请求模型 / 正在深度思考 / 正在生成回复… · 已用 N 秒」；结束后显示「已深度思考 · 用时 X 秒（点击展开）」，回复底部显示「模型 · 用时 · 输出 N tokens（共 M）· N 步操作」，工具卡带「第 N 步」序号。
- **内置 HTTP 服务器**：文件页顶部卡片一键启动（默认 `http://127.0.0.1:8080`，被占用自动换端口，可开局域网访问），支持目录浏览、`index.html` 优先、Range、中文文件名、防目录穿越，重启 App 自动恢复（v1.7.0 修复中文目录 302 跳转）。
- **HTML 渲染预览**：工作区里的 `.html` 文件点开即可在应用内渲染（支持 JS 交互），顶部「预览 / 源码」切换；v1.7.0 新增「浏览器打开」。
- **专家与 Skill**：8 位内置专家（通用 / 写作 / 编程 / 学习导师 / 文档整理 / 翻译 / 数据分析 / 生活规划）+ 7 个内置 Skill，可开关、查看步骤，也能新建自己的 Skill。
- **悬浮球 · 手机控制**：屏幕边缘常驻「掌」字悬浮球，点开是悬浮控制面板；配合无障碍服务，AI 可按审批后的指令打开应用、读屏、点击、滑动、返回、回桌面、自动上滑刷视频。
- **划掉后台也不停**：悬浮球跑在前台服务里（START_STICKY + `stopWithTask=false` + `onTaskRemoved` 兜底），无障碍服务同进程，看视频任务在独立线程执行。
- **模型库 + 本地模型接入对话主页**：App 内按分类浏览精选 62 个 GGUF 模型，或 Hugging Face 实时搜索、看文件列表、断点续传下载；内置 llama.cpp **b6000** 推理引擎（x86_64 + arm64-v8a，支持 Qwen3 / Gemma 3）。下载完点「在对话中使用」就能在主页离线聊，顶部「模型」药丸随时切回在线 API。
- **模型删得掉**：已下载卡片垃圾桶与模型详情弹层「已下载到手机 · 点击移除」两个入口都能弹出确认框并删干净；删除前释放正在加载的 llama 引擎、校验删除结果，删的是当前选用的本地模型时自动回退在线模型。
- **七牛云 AI 预设（v1.7.0 新增）**：设置页服务商新增「七牛云 AI」：`https://api.qnaigc.com/v1`（OpenAI 兼容），候选模型 `qiniu/conatus-free`、`deepseek-v3.1`、`qwen3-max`、`glm-4.5`。**不内置任何 API Key**。
- **隐私留在本机**：不申请任何存储权限，只能通过系统文件夹选择器访问你亲自授权的目录；对话、API Key、备份、模型与浏览器最近访问都只保存在手机本机；内置服务器默认只监听 127.0.0.1。

## 下载安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | 仓库的 Releases 页面：GitHub Actions 云端编译好的 APK 与完整源码包，点开即可下载 |
| ⬇️ **[掌上Agent-v1.8.0.apk](https://aka.doubaocdn.com/s/BgUGwekKym)** | 安装包（8,470,098 字节 ≈ 8.1 MB），Android 7.0+，下载后直接安装即可使用（备用直链） |
| [掌上Agent-v1.8.0-源码.zip](https://aka.doubaocdn.com/s/6nN5P7Csam) | 完整源码 + b6000 本地推理库 `libzsllama.so` + 资源 + 签名密钥 + v1.8 mock（3,307,113 字节 ≈ 3.2 MB） |
| [网页下载页（掌上Agent-下载页.html）](https://aka.doubaocdn.com/s/EJBSdJvvz3) | 带截图与更新说明的下载页，二维码扫的就是它 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/caV4oaWrDa) | 全部功能、页面与配置细节 |
| [掌上Agent-v1.8.0-测试报告.md](https://aka.doubaocdn.com/s/LRJbljHCP1) | Android 9 模拟器实测记录、9 项 Bug 排查报告与未复测项说明 |

- 版本：`1.8.0`（versionCode 10）· 包名：`com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- 直链 APK 大小：8,470,098 字节 · SHA-256：`73d1e1bffd53e2244ca7696f501aabc1f2eb5b60e0ae8c70fc00d4cf0def4a66`
- 源码包大小：3,307,113 字节 · SHA-256：`2493f4c2d88e609e8e17d2e7c44befa0967e991ddd17f840220915104604742d`
- GitHub Actions 构建的 Release APK 来自同一份 v1.8.0 源码包与同一签名证书；因 ZIP 时间戳不同，SHA-256 以实际下载文件为准（本地构建与直链包一致）。
- 与 v1.0–v1.7.x 同签名，可直接覆盖升级、数据保留。下载链接为 CDN 直链，如失效请提 Issue。

### 安装步骤

1. 点击上方链接下载 `掌上Agent-v1.8.0.apk`，在通知栏或文件管理器里点它安装；首次安装按提示允许「安装未知应用」。
2. 打开 App → 右下角「设置」→「模型服务」：选服务商（DeepSeek / 通义千问 / Kimi / 硅基流动 / 智谱 GLM / 七牛云 AI / OpenAI / 自定义），填 API Key 与模型名（如 `deepseek-chat`，七牛云为 `qiniu/conatus-free`），点「测试连接」→「保存设置」。
3. 想在主页离线聊天：到「模型」页下载一个 GGUF 对话模型（如 `qwen2.5-0.5b-instruct`），回到「对话」页点顶部「模型」药丸选它（或点已下载卡片的「在对话中使用」）。
4. 想用内置服务器 / 浏览器：到「文件」页顶部「内置服务器」卡片点「启动」，底部「浏览器」Tab 起始页会自动显示「内置服务器运行中」，点「打开」即可；工作区 `.html` 文件预览页可直接点「浏览器打开」。

### 开启手机控制（可选）

1. 设置页 →「手机控制（悬浮窗 · 无障碍）」→「悬浮球控制面板」点 **开启**，按系统提示授予「显示在其他应用上层」。
2. 「无障碍服务」点 **去开启** → 系统无障碍列表里打开「掌上Agent」。
3. 回到对话页直接说需求，例如「打开抖音看 5 个视频」；AI 调 `phone_*` 工具前会先弹审批卡，点「允许执行」后才真正操作手机。

## v1.8.0 新增与修复

### 新增

1. **本地 GGUF 加载修复（llama.cpp b6000）**：重新交叉编译 `jniLibs/arm64-v8a/libzsllama.so` 与 `jniLibs/x86_64/libzsllama.so`，支持 Qwen3 / Gemma 3 等新架构，arm64 ELF LOAD 0x4000 对齐；`jni/zsllama.cpp` 适配 b6000 API；`LocalAgent` 失败提示补充 Qwen3 / Gemma 3，本地对话最大输出 768 token，流式输出接入 `ThinkSplitter` 与可折叠思考框。
2. **在线思考过程**：`NetClient.ThinkSplitter` 修复末尾标签判断；支持 7 种 reasoning 字段、数组 content、SSE 分块与正文 `<think>` 标签拆分；设置页新增「思考过程：自动 / 开启 / 关闭」并持久化；`Agent.applyThinkingOptions` 对自定义网关上的 Qwen3 等推理模型在自动档也发送 `enable_thinking: true`。
3. **`ShellBridge.java` + `run_shell` 工具**：App 沙盒内 `/system/bin/sh -c` 真实执行命令 / 脚本；默认 cwd `/工作区`、只允许工作区子目录、timeout 1–120 秒、输出上限 64KB；返回 JSON（ok / exit_code / timed_out / canceled / duration_ms / cwd / command / output / output_truncated）；`Agent.abort()` 时 `ShellBridge.cancelAll()`；审批卡含命令预览，结果卡显示退出码、耗时与输出；新增 `ic_terminal` 图标。
4. **`AppBridge.java` + `app_control` 工具**：`open_page`（chat / files / browser / models / settings）、`open_url`（http/https 走内置浏览器）、`server_start`、`server_stop`；只读免审批；切页前收起键盘。

### 修复（共 9 项，均已编译进最终 APK）

1. **本地模型全部加载失败**：旧 llama.cpp b4500 不兼容 Qwen3 / Gemma 3 等新架构 + arm64 原生库 4KB 对齐不满足 16KB 页设备 → 升级 b6000 重编并适配 JNI。
2. **跨 chunk 的 `<think>` 标签残留判断**：`partialSuffix` 原来从 `from` 位置比较，可能丢字 / 漏标签 → 改为比较字符串末尾。
3. **「自动」思考模式对自定义网关 Qwen3 不生效** → 修正为 `(force || reasoningName) && 非 openai/deepseek/kimi` 时发送 `enable_thinking: true`。
4. **`app_control` 结果卡片只显示「已完成」** → `doneSummary` 优先返回 `app_control` 的结果文本。
5. **`open_page` / `open_url` 切页后键盘挡住页面** → 切页前 `hideKeyboard()`。
6. **`app_control` 的 `new_chat` 永远失败**（工具执行期间 Agent 必为忙碌）→ 从工具 schema、系统提示词、处理器与错误文案中删除。
7. **停止 `run_shell` 后命令继续跑满 30 / 120 秒**：Android 9 上 `Process.destroy()` 对 `sh` 不可靠、`waitFor()` 无限阻塞 → 取消/超时分支主动杀进程树并最多轮询 1.2 秒。
8. **Android 9 没有 `/proc/<pid>/task/<pid>/children`** → 增加扫描 `/proc/<pid>/stat` 第 4 列 PPID 的 BFS 兜底。
9. **停止后子进程残留 / 顺序错误**：先杀子进程会让 `sh` 继续执行下一条命令 → 改为先收集子孙、先 SIGKILL `sh` 再 SIGKILL 子进程。

> 验证：Android 9（API 28）x86_64 模拟器（v1.8.0 最终包）：真实 `Qwen3-0.6B-UD-Q2_K_XL.gguf`（301,727,424 B）加载成功，显示「模型已就绪（40.468 秒）· 上下文 2048 · 1 线程」，流式输出思考 + 正文「用户您好」并可停止（TCG 极慢，未等完整答案）；mock 验证思考三档参数（on/off/auto 均含正确 `enable_thinking`）、`<think>` 标签拆分、run_shell 单命令 / 两步脚本 / 停止 / 超时无残留、app_control 四项动作与卡片摘要、内置浏览器打开本机服务器、删除模型清空记录；logcat 无本 App 崩溃。未在 ARM 真机实测；`https://example.com/` 在模拟器旧 WebView 报 SSL 证书错误（环境问题）。完整记录见 [测试报告](https://aka.doubaocdn.com/s/LRJbljHCP1)。

## 仓库里有什么

- `README.md`（中文）/ `README.en.md`（English）：项目介绍 + 下载入口
- `.github/workflows/build-apk.yml`：GitHub Actions 工作流——云端下载并校验 v1.8.0 源码包 → 编译 APK → 上传构建产物 → 自动发布到 Releases（也可在 Actions 页手动运行 `workflow_dispatch`）
- `docs/CHANGELOG.md`：版本更新记录
- `scripts/get_source.sh`：一键下载并校验、解压完整源码包（含本地推理库、资源与 keystore）
- `.gitignore`：构建产物忽略规则

> 说明：当前 GitHub 连接器只能写入文本内容，无法推送二进制文件（APK、`libzsllama.so`、启动图标 PNG、keystore），所以构建手机安装包交给 GitHub Actions 在云端完成，成品发布在仓库的 Releases 页面。

## 从源码构建

需要 JDK 17 与 Android SDK（android-34、build-tools 34.0.0）与 `curl` / `unzip`，无需 Gradle：

```bash
# 1. 一键获取完整源码包（自动校验 SHA-256 并解压到 ./zhangshang-agent/）
bash scripts/get_source.sh
# 2. 按你的环境修改 build.sh 顶部的 JAVA_HOME、SDK 路径，以及签名 keystore 路径 / 密码
cd zhangshang-agent
./build.sh            # 产物输出到 ../掌上Agent-v1.8.0.apk
```

- 本机推理库 `jniLibs/x86_64|arm64-v8a/libzsllama.so` 与启动图标已随源码包附带，只改 Java / 资源时不需要 NDK；
- 需要重编 llama.cpp 时见 `jni/build_native.sh`（NDK r26d + llama.cpp b6000 源码）；
- 本地联调：`python3 test/mock_llm.py 8765` 启动通用 Mock OpenAI 服务，或 `python3 test/mock_llm_v18.py 8765` 启动 v1.8 专用 Mock（think_test / tag_test / shell_test / script_test / stop_test / timeout_test / app_test），App 设置页 API 地址填 `http://10.0.2.2:8765/v1`；
- 签名密钥仅用于同一作者覆盖升级，如你要二次分发或上架，请换成自己的 keystore，切勿公开你的签名密钥。

## 目录结构

```
zhangshang-agent/
├── AndroidManifest.xml
├── build.sh                 # 无 Gradle 手工构建：aapt2 → javac → d8 → zipalign → apksigner
├── jni/                     # JNI 封装与 llama.cpp 交叉编译脚本
├── jniLibs/                 # 预编译本地推理库（在完整源码包中）
├── res/                     # 矢量图标与主题（v1.8.0 新增 ic_terminal；v1.7.0 新增 ic_globe / ic_arrow_right / ic_refresh / ic_home）
├── java/com/zhangshang/agent/
│   ├── MainActivity.java    # 主界面：对话 / 文件 / 浏览器 / 模型 / 设置、审批卡、Diff、历史、过程展示、服务器卡片、HTML 预览
│   ├── BrowserPage.java     # 内置浏览器（起始页 / 地址栏与搜索 / 进度条 / 底部工具栏 / WebView / 下载 / 最近访问 / 错误页）
│   ├── ShellBridge.java     # v1.8.0：App 沙盒命令 / 脚本执行、超时与进程树清理
│   ├── AppBridge.java       # v1.8.0：app_control 的 App 自控桥
│   ├── Agent.java           # Agent 循环：流式对话、工具调用、审批门控、取消（usage / finish_reason / stream_options）
│   ├── LocalServer.java     # 内置 HTTP 文件服务器（v1.7.0 修复中文目录 302）
│   ├── FsBridge.java / Tools.java / SafStore.java / DocxWriter.java  # 文件工具、备份撤销、docx（v1.7.0 修复 move 校验 / write mode）
│   ├── Skills.java / SkillsPanel.java      # 专家与 Skill 系统
│   ├── PhoneBridge.java / AgentAccessibilityService.java / OverlayService.java  # 手机控制与悬浮球
│   ├── ModelHub.java / ChatModelSheet.java / LocalEngine.java / LocalAgent.java / LocalChat.java / LocalLlama.java  # 模型库、对话模型选择与本地推理
│   └── NetClient.java / MarkdownView.java / Data.java / Ui.java …
├── test/mock_llm.py         # 通用 Mock OpenAI 服务（SSE + reasoning + tool_calls + usage）
├── test/mock_llm_v18.py     # v1.8.0 专用 Mock（思考 / 标签 / shell / 脚本 / 停止 / 超时 / app_control）
└── keystore/                # 签名密钥（在完整源码包中，请勿公开）
```

## 已知限制

- 在线对话需要你自己提供支持 Function Calling 的模型 API Key；底部 tokens 统计依赖服务端返回 `usage`，未返回时只显示模型与用时。七牛云免费模型是否可用取决于服务端配额（实测遇到过 429 `free_campaign_global_limit`）。
- 主页本地模型只做纯文本聊天，不调用文件 / 手机控制工具；本地推理为纯 CPU，仅支持 GGUF 文本对话模型（llama.cpp b6000，支持 Qwen3 / Gemma 3 等新架构），上下文 2048、单轮最多 768 token、保留最近 10 条历史；模拟器 TCG 下极慢（约每 5–10 秒 1 个中文字符），未在 ARM 真机实测速度。
- `run_shell` 只以 App 自身沙盒 UID 运行，不能 root、不能读其他 App 私有目录；默认工作目录为工作区，只允许工作区子目录；超时 1–120 秒、输出最多 64KB；每次调用都需审批。`app_control` 只读免审批，仅能切页、用内置浏览器打开 http/https、启停内置服务器。
- 内置服务器为**明文 HTTP、无鉴权**，默认只监听 127.0.0.1；开启局域网后同一 Wi-Fi 下任何设备都能读取工作区文件，用完请关闭。只提供 GET / HEAD 静态文件，不支持上传 / WebDAV / HTTPS。
- 内置浏览器依赖系统 Android System WebView（旧系统请先在应用商店更新 WebView）；只支持 http(s) 单窗口，无多标签 / 无痕 / 广告拦截，不支持 `blob:` / `data:` 下载；网页下载保存在 App 专属 `browser_downloads/` 目录，卸载 App 会一并删除；不做沙盒隔离，不要用它登录不可信网站。
- HTML 预览使用系统 WebView，不是沙盒隔离，请不要预览来源不可信的 HTML；未启动内置服务器时用 `loadDataWithBaseURL` 渲染，页面内的相对路径资源不会加载。
- 自动看视频只做「按间隔上滑」，不识别视频内容、不点赞评论；需目标 App 在前台且亮屏；`count` 1–50、`seconds` 3–30。悬浮面板「看视频 ×3 / ×5」只在当前屏幕每 6 秒上滑一次，不切换 App、不经过模型。
- 悬浮窗与无障碍需手动开启；不同厂商 ROM（MIUI / HyperOS / 鸿蒙 / ColorOS 等）可能有额外后台限制，本包只在 Android 9（API 28）x86_64 模拟器上实测，未在各厂商真机 ROM 上实测。
- `phone_screen` 会把当前屏幕可见文字发送给你配置的在线模型 API，请勿在密码、支付、验证码等敏感界面使用；无障碍服务不监听按键、不采集输入内容、不联网。
- 更多说明见 [使用说明](https://aka.doubaocdn.com/s/caV4oaWrDa)。

## 隐私

对话记录、API Key、文件备份、模型下载记录与浏览器最近访问全部只保存在手机本地（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在你配置在线模型时向该模型接口发送对话内容）。
