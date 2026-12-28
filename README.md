# 掌上Agent v1.7.0

**中文** | [English](README.en.md)

> 会自己动手的安卓 AI 智能体 · 纯原生安卓（Java + 系统控件；WebView 只用于 HTML 预览和内置浏览器的网页内容）

像豆包 / WorkBuddy 一样对话，也能读写你授权的手机文件、生成 Word 与网页；屏幕边上的悬浮球配合无障碍服务，一句「打开抖音看 5 个视频」就能办。**每一次改动，都先经过你允许。**

- **纯原生安卓**：全部界面用 Java + Android 系统控件实现，不加载任何 HTML 套壳页面。WebView 只用于两处：工作区 `.html` 文件的渲染预览，以及 v1.7.0 新增的「浏览器」页（外壳的顶栏 / 地址栏 / 底部工具栏仍是原生控件）。
- **内置浏览器（v1.7.0 新增）**：底部第 5 个 Tab「浏览器」。原生起始页（内置服务器状态、常用网站、最近访问）、地址栏（网址 / 关键词必应搜索 / `localhost` 自动补 `http://` / 域名补 `https://`）、进度条、底部工具栏（后退 / 前进 / 主页 / 刷新）、网页 JS 与相对链接、网页下载（重定向、`.part`、重名 `(1)` 编号，存 `browser_downloads/`）、原生错误页、最近访问本地保存；工作区 HTML 预览可一键「浏览器打开」。
- **每次改动先问你**：写入、覆盖、删除、移动、新建文件夹、生成 Word 都会先弹审批卡与改动 Diff，必须点「允许执行」才落盘；拒绝则什么都不会发生。
- **随时可撤销**：每次修改前自动备份，对话工具卡和「文件 → 最近改动」都能一键撤销。
- **对话过程可见**：生成中思考框自动展开实时输出，底部状态行显示「正在请求模型 / 正在深度思考 / 正在生成回复… · 已用 N 秒」；结束后显示「已深度思考 · 用时 X 秒（点击展开）」，回复底部显示「模型 · 用时 · 输出 N tokens（共 M）· N 步操作」，工具卡带「第 N 步」序号。
- **内置 HTTP 服务器**：文件页顶部卡片一键启动（默认 `http://127.0.0.1:8080`，被占用自动换端口，可开局域网访问），支持目录浏览、`index.html` 优先、Range、中文文件名、防目录穿越，重启 App 自动恢复（v1.7.0 修复中文目录 302 跳转）。
- **HTML 渲染预览**：工作区里的 `.html` 文件点开即可在应用内渲染（支持 JS 交互），顶部「预览 / 源码」切换；v1.7.0 新增「浏览器打开」。
- **专家与 Skill**：8 位内置专家（通用 / 写作 / 编程 / 学习导师 / 文档整理 / 翻译 / 数据分析 / 生活规划）+ 7 个内置 Skill，可开关、查看步骤，也能新建自己的 Skill。
- **悬浮球 · 手机控制**：屏幕边缘常驻「掌」字悬浮球，点开是悬浮控制面板；配合无障碍服务，AI 可按审批后的指令打开应用、读屏、点击、滑动、返回、回桌面、自动上滑刷视频。
- **划掉后台也不停**：悬浮球跑在前台服务里（START_STICKY + `stopWithTask=false` + `onTaskRemoved` 兜底），无障碍服务同进程，看视频任务在独立线程执行。
- **模型库 + 本地模型接入对话主页**：App 内按分类浏览精选 62 个 GGUF 模型，或 Hugging Face 实时搜索、看文件列表、断点续传下载；内置 llama.cpp 推理引擎（x86_64 + arm64-v8a）。下载完点「在对话中使用」就能在主页离线聊，顶部「模型」药丸随时切回在线 API。
- **模型删得掉**：已下载卡片垃圾桶与模型详情弹层「已下载到手机 · 点击移除」两个入口都能弹出确认框并删干净；删除前释放正在加载的 llama 引擎、校验删除结果，删的是当前选用的本地模型时自动回退在线模型。
- **七牛云 AI 预设（v1.7.0 新增）**：设置页服务商新增「七牛云 AI」：`https://api.qnaigc.com/v1`（OpenAI 兼容），候选模型 `qiniu/conatus-free`、`deepseek-v3.1`、`qwen3-max`、`glm-4.5`。**不内置任何 API Key**。
- **隐私留在本机**：不申请任何存储权限，只能通过系统文件夹选择器访问你亲自授权的目录；对话、API Key、备份、模型与浏览器最近访问都只保存在手机本机；内置服务器默认只监听 127.0.0.1。

## 下载安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | 仓库的 Releases 页面：GitHub Actions 云端编译好的 APK 与完整源码包，点开即可下载 |
| ⬇️ **[掌上Agent-v1.7.0.apk](https://aka.doubaocdn.com/s/QhSkbU9CI2)** | 安装包（6.5 MB），Android 7.0+，下载后直接安装即可使用（备用直链） |
| [掌上Agent-v1.7.0-源码.zip](https://aka.doubaocdn.com/s/racc7XqtmU) | 完整源码 + 本地推理库 `libzsllama.so` + 资源 + 签名密钥（2.6 MB） |
| [网页下载页（掌上Agent-下载页.html）](https://aka.doubaocdn.com/s/zjTVJVIl0t) | 带截图与更新说明的下载页，二维码扫的就是它 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/hkGFJEchfY) | 全部功能、页面与配置细节 |
| [掌上Agent-v1.7.0-测试报告.md](https://aka.doubaocdn.com/s/mH8pz66nDg) | Android 9 模拟器实测记录、Bug 排查报告与未复测项说明 |

- 版本：`1.7.0`（versionCode 9）· 包名：`com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- 直链 APK 大小：6,856,200 字节 · SHA-256：`4aa2a1f8daccff57605d22ba0ebf1c1b5d1799e25607ad67ae9a4dd576080c2d`
- GitHub Actions 构建的 Release APK 同为 6,856,200 字节，解压后逐文件与直链包一致（同一签名证书），仅 ZIP 时间戳不同 → SHA-256 为 `90d315397044f07e9c8f50e1d792190849b279b80409136300a37900348c94ce`；用哪个链接下载都可以，校验时按对应值比对。
- 源码包大小：2,688,554 字节 · SHA-256：`c6e0bc58882b6f9c8279da2505aa3b44fa0e44e04ab6694286b47f484e9144a6`
- 与 v1.0–v1.6.x 同签名，可直接覆盖升级、数据保留。下载链接为 CDN 直链，如失效请提 Issue。

### 安装步骤

1. 点击上方链接下载 `掌上Agent-v1.7.0.apk`，在通知栏或文件管理器里点它安装；首次安装按提示允许「安装未知应用」。
2. 打开 App → 右下角「设置」→「模型服务」：选服务商（DeepSeek / 通义千问 / Kimi / 硅基流动 / 智谱 GLM / 七牛云 AI / OpenAI / 自定义），填 API Key 与模型名（如 `deepseek-chat`，七牛云为 `qiniu/conatus-free`），点「测试连接」→「保存设置」。
3. 想在主页离线聊天：到「模型」页下载一个 GGUF 对话模型（如 `qwen2.5-0.5b-instruct`），回到「对话」页点顶部「模型」药丸选它（或点已下载卡片的「在对话中使用」）。
4. 想用内置服务器 / 浏览器：到「文件」页顶部「内置服务器」卡片点「启动」，底部「浏览器」Tab 起始页会自动显示「内置服务器运行中」，点「打开」即可；工作区 `.html` 文件预览页可直接点「浏览器打开」。

### 开启手机控制（可选）

1. 设置页 →「手机控制（悬浮窗 · 无障碍）」→「悬浮球控制面板」点 **开启**，按系统提示授予「显示在其他应用上层」。
2. 「无障碍服务」点 **去开启** → 系统无障碍列表里打开「掌上Agent」。
3. 回到对话页直接说需求，例如「打开抖音看 5 个视频」；AI 调 `phone_*` 工具前会先弹审批卡，点「允许执行」后才真正操作手机。

## v1.7.0 新增与修复

### 新增

1. **内置浏览器 `BrowserPage.java`**（约 750 行）+ 4 个矢量图标（`ic_globe` / `ic_arrow_right` / `ic_refresh` / `ic_home`）：底部导航变 5 个 Tab（对话 / 文件 / 浏览器 / 模型 / 设置）。起始页纯原生（内置服务器状态卡片、常用网站 2×2、最近访问最多 8 条可清空）；地址栏归一（http(s) 直通、内网地址补 `http://`、域名补 `https://`、关键词必应搜索、拒绝 `javascript:` / `file:` / `content:` / `intent:` / `blob:`、触摸聚焦自动全选）；底部工具栏后退 / 前进 / 主页 / 刷新；WebView 关闭文件与 content 访问、禁地理定位与表单密码保存、SSL 错误取消并显示原生错误页；下载线程处理 301/302/303/307/308、`.part` 临时文件、重名 `name(1).ext`，保存到 `Android/data/com.zhangshang.agent/files/browser_downloads/`；最近访问存 `browser_hist`（最多 12 条）；系统返回键优先回退网页历史。
2. **文件预览「浏览器打开」**：打开工作区 `.html` 时预览弹层头部新增按钮：启动内置服务器 → 关闭预览 → 切到浏览器页加载 `http://127.0.0.1:8080/<相对路径>`；预览里的 http(s) 外链交给内置浏览器；文件页服务器卡片的「浏览器打开」也走内置浏览器。
3. **七牛云 AI 预设**：`Data.PROVIDER_*` 新增 qiniu（Base URL `https://api.qnaigc.com/v1`，模型 `qiniu/conatus-free`、`deepseek-v3.1`、`qwen3-max`、`glm-4.5`）。
4. **设置页关于文案**：说明 WebView 只用于 HTML 预览与内置浏览器；`Agent` 系统提示词补充内置浏览器。

### 修复（共 13 项，均已编译进最终 APK）

1. **文件移动自子目录校验失效**：`FsBridge.move()` 用 `from.root == to.root` 比较对象引用，每次 `loadRoots()` 都新建实例，结果恒为 false → 改为按 `root.name` 比较；`Tools.buildPreview move_file` 也补「目标在自己/子目录」拦截。
2. **写入 mode 空值**：`FsBridge.write()` 的 `mode` 为空或字面量 `"null"` 时归一为 `overwrite`。
3. **内置服务器中文目录 302 错误**：`LocalServer` 原 `encodePath(rawPath)` 二次编码且丢前导 `/` → 改为 `"/" + encodePath(decoded) + "/"`，404 文案也做 HTML 转义。
4. **SSE 单行超过 16KB 崩溃**：`NetClient` 原来用 `mark(16384)` + `reset()` 判断 SSE，超长行会 `Mark invalid` → 先读首行判断，是 SSE 时用 `SequenceInputStream` 拼回流。
5. **本地对话失败后连续两条 user**：`LocalChat` 失败/停止且无输出时未撤回尾部 user，下一条触发 Qwen 模板「角色必须交替」→ 现在会撤回。
6. **本地对话停止后仍启动推理**：加载完成回调检查弹层存活与停止标记；输入框加 TextWatcher 实时刷新发送键颜色。
7. **本地 Agent 历史不交替**：`LocalAgent` 构造历史时强制 user / assistant 交替（连续 user 只留最新、连续 assistant 丢后一条、去掉尾部 assistant）。
8. **模型下载任务并发**：`ModelHub.tasks` 改 `ConcurrentHashMap`；`finally` 中只有 `tasks.get(key) == task` 才移除。
9. **预览异步串台**：`MainActivity` 新增 `previewSeq`，4 处异步回调校验；`onDismiss` 自增；HTML 渲染失败隐藏切换条。
10. **局域网开关失败状态不一致**：切换失败时 `saveServerOn(false)` 并正确提示。
11. **悬浮球启动异常**：`startForegroundService` 包 try/catch。
12. **浏览器自测问题**：触摸聚焦地址栏不会全选 → `OnFocusChangeListener` + `post selectAll`；下载后地址栏被改成下载地址、进度条卡住 → 下载开始时还原地址栏 / `lastUrl` 并清进度。
13. **版本与文案**：`appVersionName()` 兜底改为 `1.7.0`；关于文案与系统提示词更新。

> 验证：Android 9（API 28）x86_64 模拟器实测（v1.7.0 最终包，覆盖安装 v1.6.0）：浏览器起始页 / 本地服务器页 / JS 执行 / 相对链接 / 前进后退 / 下载 `sample.zip` 与重名 `sample(1).zip` / 必应搜索 / 原生错误页 / 最近访问 / 硬件返回键 / 预览「浏览器打开」；对话写入审批 → 允许 → 撤销；历史 / 技能 / 专家弹层；模型库页；七牛云预设字段填充；强制停止重开后服务器自动恢复；logcat 无本 App 崩溃。未复测：完整 GGUF 下载加载链路、悬浮球与无障碍保活、ARM 真机、局域网第二设备访问、七牛云真实 Key 在 App 内对话（免费模型曾返回 429 全局限流）。完整记录见 [测试报告](https://aka.doubaocdn.com/s/mH8pz66nDg)。

## 仓库里有什么

- `README.md`（中文）/ `README.en.md`（English）：项目介绍 + 下载入口
- `.github/workflows/build-apk.yml`：GitHub Actions 工作流——云端下载并校验 v1.7.0 源码包 → 编译 APK → 上传构建产物 → 自动发布到 Releases（也可在 Actions 页手动运行 `workflow_dispatch`）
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
./build.sh            # 产物输出到 ../掌上Agent-v1.7.0.apk
```

- 本机推理库 `jniLibs/x86_64|arm64-v8a/libzsllama.so` 与启动图标已随源码包附带，只改 Java / 资源时不需要 NDK；
- 需要重编 llama.cpp 时见 `jni/build_native.sh`（NDK r26d + llama.cpp b4500 源码）；
- 本地联调：`python3 test/mock_llm.py 8765` 启动 Mock OpenAI 服务，App 设置页 API 地址填 `http://10.0.2.2:8765/v1`；
- 签名密钥仅用于同一作者覆盖升级，如你要二次分发或上架，请换成自己的 keystore，切勿公开你的签名密钥。

## 目录结构

```
zhangshang-agent/
├── AndroidManifest.xml
├── build.sh                 # 无 Gradle 手工构建：aapt2 → javac → d8 → zipalign → apksigner
├── jni/                     # JNI 封装与 llama.cpp 交叉编译脚本
├── jniLibs/                 # 预编译本地推理库（在完整源码包中）
├── res/                     # 矢量图标与主题（v1.7.0 新增 ic_globe / ic_arrow_right / ic_refresh / ic_home）
├── java/com/zhangshang/agent/
│   ├── MainActivity.java    # 主界面：对话 / 文件 / 浏览器 / 模型 / 设置、审批卡、Diff、历史、过程展示、服务器卡片、HTML 预览
│   ├── BrowserPage.java     # v1.7.0：内置浏览器（起始页 / 地址栏与搜索 / 进度条 / 底部工具栏 / WebView / 下载 / 最近访问 / 错误页）
│   ├── Agent.java           # Agent 循环：流式对话、工具调用、审批门控、取消（usage / finish_reason / stream_options）
│   ├── LocalServer.java     # 内置 HTTP 文件服务器（v1.7.0 修复中文目录 302）
│   ├── FsBridge.java / Tools.java / SafStore.java / DocxWriter.java  # 文件工具、备份撤销、docx（v1.7.0 修复 move 校验 / write mode）
│   ├── Skills.java / SkillsPanel.java      # 专家与 Skill 系统
│   ├── PhoneBridge.java / AgentAccessibilityService.java / OverlayService.java  # 手机控制与悬浮球
│   ├── ModelHub.java / ChatModelSheet.java / LocalEngine.java / LocalAgent.java / LocalChat.java / LocalLlama.java  # 模型库、对话模型选择与本地推理
│   └── NetClient.java / MarkdownView.java / Data.java / Ui.java …
├── test/mock_llm.py         # 本地 Mock OpenAI 服务（SSE + reasoning + tool_calls + usage）
└── keystore/                # 签名密钥（在完整源码包中，请勿公开）
```

## 已知限制

- 在线对话需要你自己提供支持 Function Calling 的模型 API Key；底部 tokens 统计依赖服务端返回 `usage`，未返回时只显示模型与用时。七牛云免费模型是否可用取决于服务端配额（实测遇到过 429 `free_campaign_global_limit`）。
- 主页本地模型只做纯文本聊天，不调用文件 / 手机控制工具；本地推理为纯 CPU，仅支持 GGUF 文本对话模型，上下文 2048、单轮最多 512 token、保留最近 10 条历史；模拟器 TCG 下极慢，未在 ARM 真机实测速度。
- 内置服务器为**明文 HTTP、无鉴权**，默认只监听 127.0.0.1；开启局域网后同一 Wi-Fi 下任何设备都能读取工作区文件，用完请关闭。只提供 GET / HEAD 静态文件，不支持上传 / WebDAV / HTTPS。
- 内置浏览器依赖系统 Android System WebView（旧系统请先在应用商店更新 WebView）；只支持 http(s) 单窗口，无多标签 / 无痕 / 广告拦截，不支持 `blob:` / `data:` 下载；网页下载保存在 App 专属 `browser_downloads/` 目录，卸载 App 会一并删除；不做沙盒隔离，不要用它登录不可信网站。
- HTML 预览使用系统 WebView，不是沙盒隔离，请不要预览来源不可信的 HTML；未启动内置服务器时用 `loadDataWithBaseURL` 渲染，页面内的相对路径资源不会加载。
- 自动看视频只做「按间隔上滑」，不识别视频内容、不点赞评论；需目标 App 在前台且亮屏；`count` 1–50、`seconds` 3–30。悬浮面板「看视频 ×3 / ×5」只在当前屏幕每 6 秒上滑一次，不切换 App、不经过模型。
- 悬浮窗与无障碍需手动开启；不同厂商 ROM（MIUI / HyperOS / 鸿蒙 / ColorOS 等）可能有额外后台限制，本包只在 Android 9（API 28）x86_64 模拟器上实测，未在各厂商真机 ROM 上实测。
- `phone_screen` 会把当前屏幕可见文字发送给你配置的在线模型 API，请勿在密码、支付、验证码等敏感界面使用；无障碍服务不监听按键、不采集输入内容、不联网。
- 更多说明见 [使用说明](https://aka.doubaocdn.com/s/hkGFJEchfY) 第九节「已知限制」。

## 隐私

对话记录、API Key、文件备份、模型下载记录与浏览器最近访问全部只保存在手机本地（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在你配置在线模型时向该模型接口发送对话内容）。
