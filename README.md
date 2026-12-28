# 掌上Agent v1.6.0

**中文** | [English](README.en.md)

> 会自己动手的安卓 AI 智能体 · 纯原生安卓（Java + 系统控件；仅 HTML 文件预览使用系统 WebView）

像豆包 / WorkBuddy 一样对话，也能读写你授权的手机文件、生成 Word 与网页；屏幕边上的悬浮球配合无障碍服务，一句「打开抖音看 5 个视频」就能办。**每一次改动，都先经过你允许。**

- **纯原生安卓**：全部界面用 Java + Android 系统控件实现，不加载任何 HTML 套壳页面（v1.0.0 的 WebView 套壳版已被完全替换）。唯一的 WebView 用在 v1.6.0 的 HTML 渲染预览：点开工作区里的 `.html` 文件时用系统 WebView 渲染该网页。
- **每次改动先问你**：写入、覆盖、删除、移动、新建文件夹、生成 Word 都会先弹审批卡与改动 Diff，必须点「允许执行」才落盘；拒绝则什么都不会发生。
- **随时可撤销**：每次修改前自动备份，对话工具卡和「文件 → 最近改动」都能一键撤销。
- **对话过程可见（v1.6.0）**：生成中思考框自动展开实时输出，底部状态行显示「正在请求模型 / 正在深度思考 / 正在生成回复… · 已用 N 秒」；结束后思考框显示「已深度思考 · 用时 X 秒（点击展开）」，回复底部显示「模型 · 用时 · 输出 N tokens（共 M）· N 步操作」，工具卡带「第 N 步」序号。
- **内置 HTTP 服务器（v1.6.0）**：文件页顶部卡片一键启动（默认 `http://127.0.0.1:8080`，被占用自动换端口，可开局域网访问），浏览器打开 / 下载工作区文件；支持目录浏览、`index.html` 优先、Range、中文文件名、防目录穿越，重启 App 自动恢复。
- **HTML 渲染预览（v1.6.0）**：工作区里的 `.html` 文件点开即可在应用内渲染（支持 JS 交互），弹层顶部「预览 / 源码」随时切换。
- **专家与 Skill**：8 位内置专家（通用 / 写作 / 编程 / 学习导师 / 文档整理 / 翻译 / 数据分析 / 生活规划）+ 7 个内置 Skill，可开关、查看步骤，也能新建自己的 Skill。
- **悬浮球 · 手机控制**：屏幕边缘常驻「掌」字悬浮球，点开是悬浮控制面板；配合无障碍服务，AI 可按审批后的指令打开应用、读屏、点击、滑动、返回、回桌面、自动上滑刷视频。
- **划掉后台也不停**：悬浮球跑在前台服务里（START_STICKY + `stopWithTask=false` + `onTaskRemoved` 兜底），无障碍服务同进程，看视频任务在独立线程执行。
- **模型库 + 本地模型接入对话主页**：App 内按分类浏览精选 GGUF 模型，或 Hugging Face 实时搜索、看文件列表、断点续传下载；内置 llama.cpp 推理引擎（x86_64 + arm64-v8a）。下载完点「在对话中使用」就能在主页离线聊，顶部「模型」药丸随时切回在线 API。
- **模型删得掉（v1.6.0 修复）**：已下载卡片垃圾桶与模型详情弹层「已下载到手机 · 点击移除」两个入口都能弹出确认框并删干净；删除前释放正在加载的 llama 引擎、校验删除结果（失败如实提示并保留记录），删的是当前选用的本地模型时自动回退在线模型。
- **隐私留在本机**：不申请任何存储权限，只能通过系统文件夹选择器访问你亲自授权的目录；对话、API Key、备份与模型都只保存在手机本机；内置服务器默认只监听 127.0.0.1。

## 下载安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | 仓库的 Releases 页面：GitHub Actions 云端编译好的 APK 与完整源码包，点开即可下载 |
| ⬇️ **[掌上Agent-v1.6.0.apk](https://aka.doubaocdn.com/s/ABwelyOsqS)** | 安装包（6.5 MB），Android 7.0+，下载后直接安装即可使用（备用直链） |
| [掌上Agent-v1.6.0-源码.zip](https://aka.doubaocdn.com/s/SJ6tHxjwyD) | 完整源码 + 本地推理库 `libzsllama.so` + 资源 + 签名密钥（2.5 MB） |
| [网页下载页（掌上Agent-下载页.html）](https://aka.doubaocdn.com/s/nWUIcfIcP5) | 带截图与更新说明的下载页，二维码扫的就是它 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/KbqZqJf4tO) | 全部功能、页面与配置细节 |
| [掌上Agent-v1.6.0-测试报告.md](https://aka.doubaocdn.com/s/QI645Qi2X6) | Android 9 模拟器实测记录、Bug 排查报告与未复测项说明 |

- 版本：`1.6.0`（versionCode 8）· 包名：`com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK 大小：6,839,525 字节 · SHA-256：`90b996e97bc2486ccd5bb454081791dfa140ffc67969d18001cb6c94edf1dd80`
- 源码包大小：2,673,890 字节 · SHA-256：`4d9a644774f20d4c75cc56210a03d27f01fe3f85df1ce1d7f649c440e3dc3289`
- 与 v1.0–v1.5.x 同签名，可直接覆盖升级、数据保留。下载链接为 CDN 直链，如失效请提 Issue。

### 安装步骤

1. 点击上方链接下载 `掌上Agent-v1.6.0.apk`，在通知栏或文件管理器里点它安装；首次安装按提示允许「安装未知应用」。
2. 打开 App → 右下角「设置」→「模型服务」：选服务商，填 API Key 与模型名（如 `deepseek-chat`），点「测试连接」→「保存设置」。
3. 想在主页离线聊天：到「模型」页下载一个 GGUF 对话模型（如 `qwen2.5-0.5b-instruct`），回到「对话」页点顶部「模型」药丸选它（或点已下载卡片的「在对话中使用」），之后发消息就是手机本机推理，不联网、不需要 API Key。
4. 想用内置服务器：到「文件」页顶部「内置服务器」卡片点「启动」，用本机浏览器打开 `http://127.0.0.1:8080`；需要同一 Wi-Fi 下其他设备访问时再打开「允许局域网访问」（明文 HTTP、无鉴权，用完请关闭）。

### 开启手机控制（可选）

1. 设置页 →「手机控制（悬浮窗 · 无障碍）」→「悬浮球控制面板」点 **开启**，按系统提示授予「显示在其他应用上层」。
2. 「无障碍服务」点 **去开启** → 系统无障碍列表里打开「掌上Agent」。
3. 回到对话页直接说需求，例如「打开抖音看 5 个视频」；AI 调 `phone_*` 工具前会先弹审批卡，点「允许执行」后才真正操作手机。

## v1.6.0 新增与修复

### 修复

1. **模型详情弹层里「删不掉」**：`ModelHub.confirmDeleteDl()` 原来用 Activity Context 创建 `AlertDialog`，被底部详情弹层整层盖住 → 新增 `confirmDeleteDl(r, Dialog host)`，用弹层自己的 Context 创建确认框，显示在最上层。
2. **删除前不释放已加载的模型**：`LocalEngine.closeIfLoaded(File)` / `isFileLoaded(File)`，`ModelHub.deleteDlFiles()` 在删 `.gguf` / `.part` 前先释放对应 llama 句柄。
3. **删除失败仍提示「已删除」并删记录**：校验 `File.delete()` 后文件是否仍存在，失败时提示「删除失败：模型文件仍被占用，请先停止对话生成后重试」并保留记录。
4. **删掉当前选用的本地模型后对话页不刷新**：`ModelHub.Listener.onLocalSelectionCleared()` → `MainActivity` 清 `localModelKey`、刷新顶部药丸，回退在线模型。
5. **暂停任务删除后 `.part` 残留**：同一 `deleteDlFiles()` 同时删文件与 `.part` 并校验。
6. **对话没有过程**：思考框生成中自动展开、结束后收起为「已深度思考 · 用时 X 秒」并记住手动展开状态；阶段状态行每秒刷新；底部统计行；工具卡「第 N 步」。
7. **OpenAI 接入不标准**：解析流式 `usage`（含 `choices: []` 尾块）与 `finish_reason`，兼容 `content` 数组；按服务商白名单发送 `stream_options.include_usage`。
8. **HTML 只能看源码**：HTML 预览接入系统 WebView + 「预览 / 源码」切换，退出时销毁。

### 新增

1. **内置 HTTP 服务器 `LocalServer.java`**：纯 Java `ServerSocket`，默认 `127.0.0.1:8080` 起（自动避让到 8099），可选绑定 `0.0.0.0`；GET / HEAD、目录浏览页、`index.html` 优先、Range 206/416、302 补斜杠、404/405/403、MIME、中文与空格文件名、`getCanonicalPath` 防目录穿越；偏好持久化，重开 App 自动恢复。
2. **文件页「内置服务器」卡片**：启动 / 停止、状态徽标、本机地址与复制、浏览器打开、局域网开关与橙色提示。
3. **HTML 渲染预览**：服务器运行时 `loadUrl(本机地址 + 编码路径)`，未启动时 `loadDataWithBaseURL`。
4. **`Data.Msg` 过程字段**：`startedAt / endedAt / promptTokens / completionTokens / totalTokens / hasUsage / finishReason / model` 并持久化（兼容旧记录）。
5. **mock_llm.py**：新增 `慢思考` / `deepthink` 慢思考分支，按 `stream_options.include_usage` 在流末尾返回 usage 块。

> 模拟器实测（Android 9 API 28 x86_64，干净安装）：模型删除 3 个入口（已下载卡片删当前选用 / 删暂停任务 / 详情弹层删已下载模型）、思考框自动展开与 token 统计、3 步工具逐次审批、内置服务器 14 项 curl 行为、HTML 渲染与 JS 交互、重启自动恢复、Markdown 预览与最近改动回归。未复测：删除正被 llama 引擎加载的模型（仅代码走查）、局域网第二设备访问、数百 MB 真实下载、ARM 真机。完整记录与截图见 [测试报告](https://aka.doubaocdn.com/s/QI645Qi2X6)。

## 仓库里有什么

- `README.md`（中文）/ `README.en.md`（English）：项目介绍 + 下载入口
- `.github/workflows/build-apk.yml`：GitHub Actions 工作流——云端下载并校验 v1.6.0 源码包 → 编译 APK → 上传构建产物 → 自动发布到 Releases（也可在 Actions 页手动运行 `workflow_dispatch`）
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
./build.sh            # 产物输出到 ../掌上Agent-v1.6.0.apk
```

- 本机推理库 `jniLibs/x86_64|arm64-v8a/libzsllama.so` 与启动图标已随源码包附带，只改 Java / 资源时不需要 NDK；
- 需要重编 llama.cpp 时见 `jni/build_native.sh`（NDK r26d + llama.cpp b4500 源码）；
- 本地联调：`python3 test/mock_llm.py 8765` 启动 Mock OpenAI 服务，App 设置页 API 地址填 `http://10.0.2.2:8765/v1`；mock 关键词：`番茄钟`、`工作总结` / `weekly`、`待办` / `todo`、`多步` / `multi`、`思考` / `think`、`慢思考` / `deepthink`、`慢速` / `slow`、`只回复` / `replyonly`、`watchvideo` 等；
- 签名密钥仅用于同一作者覆盖升级，如你要二次分发或上架，请换成自己的 keystore，切勿公开你的签名密钥。

## 目录结构

```
zhangshang-agent/
├── AndroidManifest.xml
├── build.sh                 # 无 Gradle 手工构建：aapt2 → javac → d8 → zipalign → apksigner
├── jni/                     # JNI 封装与 llama.cpp 交叉编译脚本
├── jniLibs/                 # 预编译本地推理库（在完整源码包中）
├── res/                     # 矢量图标与主题
├── java/com/zhangshang/agent/
│   ├── MainActivity.java    # 主界面：对话 / 文件 / 模型 / 设置、审批卡、Diff、历史、过程展示、内置服务器卡片、HTML 预览
│   ├── Agent.java           # Agent 循环：流式对话、工具调用、审批门控、取消（v1.6.0：usage / finish_reason / stream_options）
│   ├── LocalServer.java     # v1.6.0：内置 HTTP 文件服务器（ServerSocket）
│   ├── Tools.java / FsBridge.java / SafStore.java / DocxWriter.java
│   ├── Skills.java / SkillsPanel.java      # 专家与 Skill 系统
│   ├── PhoneBridge.java / AgentAccessibilityService.java / OverlayService.java  # 手机控制与悬浮球
│   ├── ModelHub.java / ChatModelSheet.java / LocalEngine.java / LocalAgent.java / LocalChat.java / LocalLlama.java  # 模型库、对话模型选择与本地推理
│   └── NetClient.java / MarkdownView.java / Data.java / Ui.java …
├── test/mock_llm.py         # 本地 Mock OpenAI 服务（SSE + reasoning + tool_calls + usage）
└── keystore/                # 签名密钥（在完整源码包中，请勿公开）
```

## 已知限制

- 在线对话需要你自己提供支持 Function Calling 的模型 API Key；模型不支持工具调用时会提示。底部 tokens 统计依赖服务端返回 `usage`，未返回时只显示模型与用时。
- 主页本地模型只做纯文本聊天，不调用文件 / 手机控制工具；本地推理为纯 CPU，仅支持 GGUF 文本对话模型，上下文 2048、单轮最多 512 token、保留最近 10 条历史；模拟器 TCG 下极慢，未在 ARM 真机实测速度。
- 内置服务器为**明文 HTTP、无鉴权**，默认只监听 127.0.0.1；开启局域网后同一 Wi-Fi 下任何设备都能读取工作区文件，用完请关闭。只提供 GET / HEAD 静态文件，不支持上传 / WebDAV / HTTPS。
- HTML 预览使用系统 WebView，不是沙盒隔离，请不要预览来源不可信的 HTML；未启动内置服务器时用 `loadDataWithBaseURL` 渲染，页面内的相对路径资源不会加载。
- 自动看视频只做「按间隔上滑」，不识别视频内容、不点赞评论；需目标 App 在前台且亮屏；`count` 1–50、`seconds` 3–30。悬浮面板「看视频 ×3 / ×5」只在当前屏幕每 6 秒上滑一次，不切换 App、不经过模型。
- 悬浮窗与无障碍需手动开启；不同厂商 ROM（MIUI / HyperOS / 鸿蒙 / ColorOS 等）可能有额外后台限制，本包只在 Android 9（API 28）x86_64 模拟器上实测，未在各厂商真机 ROM 上实测。
- `phone_screen` 会把当前屏幕可见文字发送给你配置的在线模型 API，请勿在密码、支付、验证码等敏感界面使用；无障碍服务不监听按键、不采集输入内容、不联网。
- 更多说明见 [使用说明](https://aka.doubaocdn.com/s/KbqZqJf4tO) 第九节「已知限制」。

## 隐私

对话记录、API Key、文件备份与模型下载记录全部只保存在手机本地（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在你配置在线模型时向该模型接口发送对话内容）。
