# 掌上Agent v1.11.0

**中文** | [English](README.en.md)

> 会自己动手的安卓 AI 智能体 · 纯原生安卓（Java + 系统控件；WebView 只用于 HTML 预览和内置浏览器的网页内容）

像豆包 / WorkBuddy 一样对话，也能读写你授权的手机文件、生成 Word 与网页；屏幕边上的 **小肥鱼 / 大肥鱼** 悬浮助手配合无障碍服务，一句「打开抖音看 5 个视频」就能办。**每一次改动，都先经过你允许。**

## v1.11.0 更新（当前版本）

版本 `1.11.0`（versionCode 14），与 v1.0–v1.10.0 同签名，可直接覆盖升级、数据保留。

- **新增「查询可用模型」**：设置页「模型服务」的模型名称下方新增按钮与说明；填好 Base URL 与 API Key 后，一键从服务商 `/models` 接口拉取可用模型。
- **原生底部弹层选模型**：新增 `ModelPickerSheet.java`——标题 + 模型数量副标题 + 搜索框 + 白卡列表；显示模型 ID 与显示名 · 归属；搜索框实时过滤；当前模型描边加粗显示「使用中」；无匹配显示「没有匹配的模型」；点一下立即填入模型名称、保存并用于主页对话（冷启动保持）。
- **`NetClient.fetchModels()` 自动适配**：`GET {Base URL}/models`、`Authorization: Bearer {API Key}`；自动去尾斜杠、识别 `/chat/completions` 后缀并还原；只填域名时若 `/models` 404 自动回退 `/v1/models`；兼容 `{data:[...]}`、`{models:[...]}`、`{result:...}`、裸数组、字符串数组与多种字段名；同 ID 去重补齐信息，按 ID 不区分大小写排序。
- **错误说清楚**：401 Key 无效、403 无权限、404 地址不对、429 频率 / 额度、5xx 服务不可用；空列表、非 JSON、连接失败都有明确提示，查询中按钮禁用，失败后恢复可点，不会卡住。
- **中英双语补齐**：新增约 25 条词条与正则规则，按钮、说明、弹层、空状态、状态提示与 401 / 404 / 空列表 / 解析失败等错误均支持英文；v1.10.0 的语言入口仍在设置页底部，不在首页。
- **实测（Android 7.0 API 24 x86_64 模拟器，540×960、240dpi，TCG 无硬件加速，18 项通过）**：10 条测试模型去重为 9 条、搜索 `deepseek`、空状态、当前模型高亮、点选 `deepseek-r2` 落盘与冷启动保持、对话请求 `model=deepseek-r2`、只填域名回退 `/v1/models`、`/chat/completions/` 规范化、401 / 空列表 / 404 / Connection refused、必填校验、中英文弹层与状态全部验证；全程无本 App FATAL / ANR。
- **如实说明**：未连接真实第三方服务商线上接口实测（使用本地 Mock 覆盖 OpenAI 标准与变体返回、Bearer 鉴权与错误码）；未在 ARM 真机实测；v1.8.0–v1.10.0 已测的对话、思考过程、本地 GGUF、run_shell、app_control、内置浏览器 / 服务器、模型下载删除、无障碍与自动看视频等本轮未逐项重跑。

## 下载安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | GitHub Actions 云端编译好的 v1.11.0 APK 与完整源码包 |
| ⬇️ **[掌上Agent-v1.11.0.apk](https://aka.doubaocdn.com/s/IMhTjo68Hw)** | 安装包（8,502,936 字节 ≈ 8.1 MB），Android 7.0+，下载后直接安装（备用直链） |
| [掌上Agent-v1.11.0-源码.zip](https://aka.doubaocdn.com/s/ZLKxKD45G7) | 完整源码 + b6000 本地推理库 + 资源 + 签名密钥 + mock（3,344,417 字节 ≈ 3.2 MB） |
| [网页下载页](https://aka.doubaocdn.com/s/WwVy8K8GON) | 带 v1.11.0 实机截图与更新说明的下载页，二维码扫的就是它 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/3biZzV7nlF) | 全部功能、页面与配置细节（含「十八、v1.11.0 更新与实测」） |
| [掌上Agent-v1.11.0-测试报告.md](https://aka.doubaocdn.com/s/THtQwhJU6V) | Android 7.0 实测 18 项、16 项边界问题排查与未重跑项说明 |

- 版本：`1.11.0`（versionCode 14）· 包名：`com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- 直链 APK 大小：8,502,936 字节 · SHA-256：`4bb534ebbe1daf4c39437afbf89939d448af9864fe72362bf0ee9173707d78b0`
- 源码包大小：3,344,417 字节 · SHA-256：`53bea04e9f80bf4d6f58f63b853177be5a3e822f73d023d43704531dc7c60da8`
- GitHub Actions 构建的 Release APK 来自同一份 v1.11.0 源码包与同一签名证书；因 ZIP 时间戳不同，SHA-256 以实际下载文件为准。
- 与 v1.0–v1.10.0 同签名，可直接覆盖升级、数据保留。下载链接为 CDN 直链，如失效请提 Issue。

### 安装步骤

1. 下载 `掌上Agent-v1.11.0.apk`，在通知栏或文件管理器里点它安装；首次安装按提示允许「安装未知应用」。
2. 打开 App → 「设置」→「模型服务」：选服务商（DeepSeek / 通义千问 / Kimi / 硅基流动 / 智谱 GLM / 七牛云 AI / OpenAI / 自定义），填 API 地址与 API Key → 点 **「查询可用模型」** → 搜索并点选模型 → 点「保存设置」。也可以手动填写模型名，或到「模型」页下载 GGUF 对话模型离线聊。
3. 想在主页离线聊天：到「模型」页下载一个 GGUF 对话模型，回「对话」页点顶部「模型」药丸选它。
4. 想要英文界面：设置滑到底部 →「语言 / Language」→ 点 `English`，立即生效并保持原滚动位置。

### 开启手机控制（可选）

1. 设置页 →「手机控制（小肥鱼悬浮窗 · 无障碍）」→「悬浮球控制面板」点 **开启**，授予「显示在其他应用上层」。
2. 「无障碍服务」点 **去开启** → 系统无障碍列表里打开「掌上Agent」。
3. 回到对话页说需求，例如「打开抖音看 5 个视频」；AI 调 `phone_*` 工具前会先弹审批卡，点「允许执行」后才操作手机。
4. 屏幕边缘出现小肥鱼 / 大肥鱼：点它打开面板，可切换形态、回到对话、停止任务、看视频 ×3 / ×5、关闭悬浮球；拖动松手吸附左右边缘。

## 主要功能

- **查询可用模型并选用（v1.11.0）**：从服务商 `/models` 接口拉取列表，原生底部弹层搜索、当前模型高亮「使用中」、点击选用并保存；Base URL 写法容错与错误提示齐全。
- **中英双语界面（v1.10.0）**：设置页「语言 / Language」卡片切换简体中文 / English；覆盖底栏与顶栏、欢迎页、模式药丸、专家面板、技能面板、对话模型弹层、设置页全部卡片、服务商列表、清空确认框、历史空状态、文件页、浏览器起始页、模型库 62 个模型简介与量化信息、本地对话状态、悬浮鱼面板与前台通知。
- **小肥鱼 / 大肥鱼悬浮助手**：`FatFishView.java` 用原生 Canvas 原创绘制，60dp 白圆底 + 蓝色胖鱼；面板参考 DSH Go 的克制浅色卡片，可一键切换形态、拖动吸附、看视频时鱼身显示绿色进度环，关闭自动任务 / 关闭悬浮球；语言切换时面板与通知即时跟随。
- **手机控制 + 划掉后台也不停**：悬浮球跑在前台服务里（START_STICKY + `stopWithTask=false` + `onTaskRemoved` 兜底），无障碍服务同进程；AI 可按审批后的指令打开应用、读屏、点击、滑动、返回、回桌面、自动上滑刷视频。
- **每次改动先问你 / 随时可撤销**：写入、覆盖、删除、移动、新建文件夹、生成 Word 都先弹审批卡与 Diff，自动备份可一键撤销。
- **纯原生安卓**：全部界面用 Java + 系统控件；WebView 只用于工作区 `.html` 预览和「浏览器」页网页内容。
- **专家与 Skill**：8 位内置专家 + 7 个内置 Skill，可新建自己的 Skill 并持久化。
- **本地 GGUF 模型库 + 主页离线对话**：内置 llama.cpp b6000（x86_64 + arm64-v8a），精选 62 个 GGUF 模型 + Hugging Face 搜索 + 断点续传下载；下载完「在对话中使用」即可离线聊，模型删得掉（先释放引擎、校验删除结果）。
- **内置浏览器**：原生起始页 / 地址栏搜索 / 进度条 / 底部工具栏 / 下载到 `browser_downloads/` / 错误页 / 最近访问；工作区 HTML 可一键「浏览器打开」。
- **内置 HTTP 服务器 + HTML 预览**：默认 `http://127.0.0.1:8080`，支持目录浏览、Range、中文文件名、防目录穿越，重启自动恢复；HTML 预览支持 JS 交互与「预览 / 源码」切换。
- **run_shell 与 app_control（v1.8.0）**：App 沙盒内执行命令 / 脚本（工作区 cwd、1–120 秒超时、输出 64KB、进程树清理）；切换页面、内置浏览器打开网址、启停服务器；`run_shell` 每次需审批。
- **在线模型完整思考过程（v1.8.0）**：兼容 7 种 reasoning 字段、content 数组、SSE 分块、`<think>` 标签拆分；思考三档 自动 / 开启 / 关闭。
- **七牛云 AI 预设**：`https://api.qnaigc.com/v1`（OpenAI 兼容），模型 `qiniu/conatus-free`、`deepseek-v3.1`、`qwen3-max`、`glm-4.5`；不内置任何 API Key。

## 仓库里有什么

- `README.md`（中文）/ `README.en.md`（English）：项目介绍 + 下载入口
- `.github/workflows/build-apk.yml`：云端下载并校验 v1.11.0 源码包 → 编译 APK → 发布到 Releases
- `docs/CHANGELOG.md`：版本更新记录
- `scripts/get_source.sh`：一键下载、校验并解压完整源码包
- `.gitignore`：构建产物忽略规则

> 说明：当前 GitHub 连接器只能写入文本内容，无法推送二进制文件（APK、`libzsllama.so`、启动图标 PNG、keystore），所以构建手机安装包交给 GitHub Actions 在云端完成，成品发布在仓库 Releases 页面。

## 从源码构建

需要 JDK 17、Android SDK（android-34、build-tools 34.0.0）与 `curl` / `unzip`，无需 Gradle：

```bash
# 1. 一键获取完整源码包（自动校验 SHA-256 并解压到 ./zhangshang-agent/）
bash scripts/get_source.sh
# 2. 按你的环境修改 build.sh 顶部的 JAVA_HOME、SDK 路径，以及签名 keystore 路径 / 密码
cd zhangshang-agent
./build.sh            # 产物输出到 ../掌上Agent-v1.11.0.apk
```

- 本地推理库与启动图标已随源码包附带，只改 Java / 资源时不需要 NDK；重编 llama.cpp 见 `jni/build_native.sh`（NDK r26d + llama.cpp b6000 源码）。
- 本地联调：`python3 test/mock_llm.py 8765` 或 `python3 test/mock_llm_v18.py 8765`；v1.11.0 的 mock 提供 `/v1/models`（Bearer `test-key-ok`）、`/v1empty/models`、`/v404/models`、`/vbad/models`；App 设置页 API 地址填 `http://10.0.2.2:8765/v1`。
- 签名密钥仅用于同一作者覆盖升级；二次分发或上架请换成自己的 keystore，切勿公开你的签名密钥。

## 目录结构

```
zhangshang-agent/
├── AndroidManifest.xml
├── build.sh                 # 无 Gradle 手工构建：aapt2 → javac → d8 → zipalign → apksigner
├── jni/                     # JNI 封装与 llama.cpp 交叉编译脚本
├── jniLibs/                 # 预编译本地推理库（在完整源码包中）
├── res/                     # 矢量图标与主题
├── java/com/zhangshang/agent/
│   ├── MainActivity.java    # 主界面：对话 / 文件 / 浏览器 / 模型 / 设置、审批卡、Diff、过程展示
│   ├── ModelPickerSheet.java # 「选择可用模型」底部弹层（v1.11.0）
│   ├── NetClient.java       # 对话 SSE + fetchModels 查询 /models（v1.11.0）
│   ├── Lang.java            # 中英界面翻译与持久化（v1.10.0，v1.11.0 补充模型查询词条）
│   ├── FatFishView.java     # 小肥鱼 / 大肥鱼原创 Canvas 绘制、眨眼 / 摆动 / 进度环
│   ├── OverlayService.java  # 悬浮鱼窗口、252dp 面板、形态切换、通知、自动收起、保活、语言刷新
│   ├── PhoneBridge.java     # 手机操作桥、自动看视频循环、手势诊断日志
│   ├── AgentAccessibilityService.java  # 无障碍服务
│   ├── BrowserPage.java     # 内置浏览器
│   ├── ShellBridge.java / AppBridge.java  # run_shell 与 app_control
│   ├── Agent.java / Tools.java / FsBridge.java / LocalServer.java
│   ├── ModelHub.java / LocalEngine.java / LocalAgent.java / LocalChat.java / LocalLlama.java
│   └── Skills.java / SkillsPanel.java / Data.java / Ui.java …
├── test/mock_llm.py / mock_llm_v18.py
└── keystore/                # 签名密钥（完整源码包内，请勿公开）
```

## 已知限制

- 查询可用模型依赖服务商提供 OpenAI 兼容的 `GET /models` 接口；极少数只支持私有协议或需要额外签名的服务商可能返回 401 / 404，此时仍可手动填写模型名称。
- 在线对话需要你自己提供支持 Function Calling 的模型 API Key；底部 tokens 统计依赖服务端返回 `usage`。
- 界面支持中 / 英切换，但内置专家 / Skill 的提示词正文仍为中文（发送给模型的实际内容）；模型回复语言由模型本身决定。
- 主页本地模型只做纯文本聊天，不调用文件 / 手机控制工具；本地推理为纯 CPU，支持 GGUF 文本对话模型（llama.cpp b6000，支持 Qwen3 / Gemma 3 等），上下文 2048、单轮最多 768 token、保留最近 10 条历史；TCG 模拟器上很慢，真机速度以实际设备为准。
- `run_shell` 以 App 自身沙盒 UID 运行，不能 root 或读其他 App 私有目录；只允许工作区子目录；超时 1–120 秒、输出最多 64KB；每次需审批。
- 内置服务器为明文 HTTP、无鉴权，默认只监听 127.0.0.1；开启局域网后同一 Wi-Fi 下任何设备都能读取工作区文件，用完请关闭。
- 内置浏览器依赖系统 Android System WebView，单窗口 http(s)，无多标签 / 无痕 / 广告拦截，不支持 `blob:` / `data:` 下载；下载保存在 App 专属 `browser_downloads/`。
- 自动看视频只做固定间隔上滑（面板「看视频 ×3 / ×5」为每 6 秒上滑一次），不识别视频内容、不切换 App、不经过模型；目标 App 需在前台且亮屏。
- 悬浮窗与无障碍需手动开启；不同厂商 ROM 可能有额外后台限制，v1.11.0 未在厂商真机 ROM 上实测。
- `phone_screen` 会把当前屏幕可见文字发送给你配置的在线模型 API，请勿在密码、支付、验证码界面使用。
- 更多说明见 [使用说明](https://aka.doubaocdn.com/s/3biZzV7nlF)，实测记录见 [v1.11.0 测试报告](https://aka.doubaocdn.com/s/THtQwhJU6V)。

## 隐私

对话记录、API Key、文件备份、模型下载记录、浏览器最近访问与界面语言设置全部只保存在手机本地（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在你配置在线模型时向该模型接口发送对话内容）。
