# 掌上Agent v1.11.1

**中文** | [English](README.en.md)

> 一个会自己动手的纯原生安卓 AI 智能体（Java + 系统控件；WebView 只用于 HTML 预览与内置浏览器渲染网页）。

像豆包 / WorkBuddy 一样对话；可以读写你授权的手机文件、生成 Word 与网页、下载 GGUF 模型离线聊、用 `run_shell` 执行命令与脚本、用内置服务器预览 HTML；配合「小肥鱼 / 大肥鱼」悬浮球与无障碍服务，还能一句话完成「打开抖音看 5 个视频」。**每一次改动，都先经过你允许。**

## v1.11.1 更新（当前版本）

版本 `1.11.1`（versionCode 15），与 v1.0–v1.11.0 同签名，可直接覆盖升级，数据保留。本轮专门复查「查询可用模型并选择」以外的功能，修复 **12 组真实问题**，并顺带对悬浮窗移除时机做 1 处加固，全部在 Android 7.0 模拟器实测。

- **Shell stdin 修复**：`ShellBridge.run()` 启动 `/system/bin/sh -c` 后立即关闭子进程 stdin，`cat` 等命令不再卡到超时。实测 `cat; echo AFTER_EOF` 265 毫秒结束、退出码 0、`timed_out=false`。
- **空回复不再误判连接成功**：`Agent.hasReplyPayload()` 检查 `message.content` / `reasoning_content` / `tool_calls`；HTTP 200 但没有任何内容时提示「模型返回了空响应（HTTP 200 但没有任何内容），请检查模型名称是否正确或更换模型」，中英双语。
- **删除模型不误删同名文件**：`deleteDlFiles()` 只删记录自己的 `savedName`（及 `.part`）；仅旧版 `savedName=""` 才按 `title` / 文件名兜底，且兜底名被其他记录占用时跳过。实测新格式（带仓库前缀）与旧格式两种场景，删 B 后 `Tiny.gguf` 与记录 A 均保留。
- **模型库下载加固**：重名保存继续追加 `2_`、`3_`；`startDownload()` 拦截重复启动；`DlTask.deleted` 防止下载中删除后线程回写记录或残留 `.part`。
- **底部弹层里的确认框可见**：技能「查看步骤 / 专家提示词 / 删除自定义 Skill」与历史对话「删除」确认框改用弹层自己的 Context，显示在弹层上方；实测均可正常确认。
- **API Key 显示/隐藏 & 切语言**：修复 `VISIBLE_PASSWORD` 判断（掩码 → 明文 → 掩码）；切语言前先收集并保存设置，任务运行中弹出「正在处理中，请稍候再切换语言」并阻止重建，未保存的模型名不再丢。
- **其他清理**：`MainActivity.onDestroy()` 中止在线 Agent；`FsBridge` 写入 / 文档 / 移动失败时丢弃备份元数据，移动撤销不再吞删除异常；`BrowserPage` 下载成功后 `disconnect()`；`OverlayService.afterTouch()` 把会移除悬浮窗的按钮延后到触摸事件结束执行。
- **实测（Android 7.0 API 24 x86_64 模拟器，540×960、240dpi，TCG 无硬件加速，14 项通过）**：元数据 / 签名、API Key 显示切换、未保存输入切语言、空响应测试连接、`stdin_test` 命令、技能「查看步骤」弹窗、自定义技能删除确认、历史对话删除确认、同名模型删除（新 / 旧格式）、等待审批时切语言拦截、内置服务器启动（8080）+ 预览渲染 + 浏览器打开、小肥鱼显示 / 面板 / 关闭、稳定性与落盘；全程无本 App FATAL / ANR。
- **如实说明**：`FsBridge` 失败清理、下载竞态、浏览器下载 `disconnect`、`onDestroy()` 中止 Agent 为代码级核对 + 编译验证，未做 UI 故障注入；未连接真实第三方 API（Mock 只用 `test-key-ok`）；未在 ARM 真机实测；v1.11.0 模型查询 18 项未全部重跑（仅回归保存、持久化与对话）。

## 下载与安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | GitHub Actions 云端自动构建的 v1.11.1 APK 与完整源码包 |
| ⬇️ **[掌上Agent-v1.11.1.apk](https://aka.doubaocdn.com/s/tG1FHg4JG8)** | 安装包（8,507,032 字节 ≈ 8.1 MB），Android 7.0+ 直接安装（备用 CDN 直链） |
| [掌上Agent-v1.11.1-源码.zip](https://aka.doubaocdn.com/s/Dhrjbeb4E9) | 完整源码 + b6000 本地推理库 + 资源 + 签名密钥 + mock（3,358,210 字节 ≈ 3.2 MB） |
| [下载页（HTML 中文）](https://aka.doubaocdn.com/s/vZeQnGzezT) | 实机截图 + 修复清单页面；二维码指向这里 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/BzMv2UsScS) | 全部功能、页面与配置细节（含第十九章 v1.11.1） |
| [测试报告 · 掌上Agent-v1.11.1-测试报告.md](https://aka.doubaocdn.com/s/NePn8JdEEO) | Android 7.0 实测 14 项与 13 条 bug 排查记录 |

- 版本 `1.11.1`（versionCode 15）· 包名 `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- 直链 APK：8,507,032 字节 · SHA-256 `ece3d46793eb3ab2fcbf5212fbb92d7007ad61999f67ef691604e979308c72f6`
- 源码包：3,358,210 字节 · SHA-256 `9d8c3f47bc77a2fafa672f20b5d7330b8e9517b81f2f6c99f2ba6c1ec55a2fca`
- GitHub Actions 用同一份 v1.11.1 源码包与同一签名证书云端构建，因 ZIP 时间戳不同 SHA-256 可能不同，以实际下载文件为准。
- 与 v1.0–v1.11.0 同签名，可直接覆盖升级并保留数据。下载链接为 CDN 直链；失效请到 Releases 下载或提 Issue。

### 安装步骤

1. 下载 `掌上Agent-v1.11.1.apk`，在通知栏或文件管理器点击安装；首次安装按提示允许「安装未知应用」。已装旧版可直接覆盖。
2. 打开 App →「设置」→「模型服务」：选服务商，填 API 地址与 Key → 点 **「查询可用模型」** → 搜索并点选模型 →「保存设置」。也可以手动填写模型名，或到「模型」页下载本地 GGUF 模型。
3. 试试本轮修复：设置页「测试连接」；对话里让 AI 执行带 `cat` 的 `run_shell` 命令；在「专家与技能 → 管理」里查看步骤、删除自定义 Skill；到模型库删除一条已下载模型，确认另一个仓库的同名文件仍在。
4. 需要英文界面？设置滑到底部 →「语言」→ 点 `English`，立即生效并保持滚动位置。

### 开启手机控制（可选）

1. 设置 →「手机控制（小肥鱼悬浮窗 · 无障碍）」→ 点悬浮球右侧「开启」，首次需允许「显示在其他应用上层」。
2. 点「无障碍服务」右侧「去开启」→ 在系统无障碍列表打开「掌上Agent」。
3. 回到对话页直接说需求，例如「打开抖音看 5 个视频」；任何 `phone_*` 工具调用都会先弹出审批卡，点「允许执行」后才会动作。
4. 屏幕边缘会出现小肥鱼 / 大肥鱼：点开面板可切换形态、回到对话、停止任务、看视频 ×3 / ×5、关闭悬浮球；拖动松手会吸附到左右边缘。

## 主要功能

- **全功能复查与修复（v1.11.1）**：Shell stdin EOF、空回复检测、同名模型文件删除保护、底部弹层确认框可见、API Key 显示切换、切语言保留输入、备份失败清理、浏览器下载断开、Activity 销毁中止 Agent。
- **查询可用模型并选用（v1.11.0）**：设置页从服务商 `/models` 拉取列表，原生底部弹层实时搜索，当前模型高亮「使用中」，点选即用并保存；Base URL 写法容错与错误提示齐全。
- **中英双语界面（v1.10.0）**：设置底部「语言」切换；覆盖顶部 / 底部栏、欢迎页、药丸按钮、专家 / 技能面板、对话模型弹层、设置页、服务商列表、清空确认、历史空态、文件页、浏览器起始页、模型库、本地对话状态、悬浮面板与前台通知。
- **小肥鱼 / 大肥鱼悬浮助手**：`FatFishView.java` 原生 Canvas 原创绘制 60dp 蓝色胖鱼；浅色面板支持形态切换、拖动吸边、看视频绿色进度环与关闭。
- **手机控制 + 划掉后台继续**：前台服务（START_STICKY + `stopWithTask=false` + `onTaskRemoved` 兜底）与无障碍服务同进程；审批后支持打开应用、读屏、点击、滑动、返回、桌面、自动上滑看视频。
- **改文件先审批 / 可撤销**：写入、删除、移动、新建文件夹、生成 Word 都弹审批卡与 Diff；自动备份可一键撤销。
- **纯原生 Android**：Java + Android 系统控件；WebView 只用于工作区 `.html` 预览与内置浏览器网页渲染。
- **专家与 Skill**：8 位内置专家 + 7 个内置 Skill，支持新建 / 编辑 / 删除 / 开关自定义 Skill，启用内容写入系统提示词。
- **本地 GGUF 模型库 + 主页离线对话**：llama.cpp b6000（x86_64 + arm64-v8a），62 个精选模型 + Hugging Face 搜索 + 断点续传；「在对话中使用」把主页切换到离线推理；删除前释放引擎并校验。
- **内置浏览器**：原生起始页、智能地址栏、进度条、底部工具栏、下载到 `browser_downloads/`、原生错误页、最近访问；工作区 HTML 可「浏览器打开」。
- **内置 HTTP 服务器 + HTML 预览**：默认 `http://127.0.0.1:8080`，目录索引、Range、中文文件名、防目录穿越、重启自动恢复；HTML 预览支持 JS 交互与预览 / 源码切换。
- **run_shell 与 app_control（v1.8.0）**：App 沙盒 shell 命令 / 脚本（工作区 cwd、1–120 秒超时、64KB 输出、进程树清理）；切页、内置浏览器打开网址、启停服务器；`run_shell` 每次都需审批。
- **完整在线思考过程（v1.8.0）**：兼容 7 种 reasoning 字段、content 数组、SSE 分块与 `<think>` 标签拆分；自动 / 开启 / 关闭三档。
- **七牛云 AI 预设**：`https://api.qnaigc.com/v1`（OpenAI 兼容），模型 `qiniu/conatus-free`、`deepseek-v3.1`、`qwen3-max`、`glm-4.5`；不内置 Key。

## 仓库内容

- `README.md`（中文）/ `README.en.md`（英文）：简介与下载；完整 158KB 手册见 [README-掌上Agent.md](https://aka.doubaocdn.com/s/BzMv2UsScS)
- `.github/workflows/build-apk.yml`：下载并校验 v1.11.1 源码包 → 构建 APK → 发布 GitHub Release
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
./build.sh            # 输出 ../掌上Agent-v1.11.1.apk
```

- 本地推理库与启动图标已包含在源码包内；只改 Java / 资源无需 NDK。重编 llama.cpp：`jni/build_native.sh`（NDK r26d + llama.cpp b6000 源码）。
- 本地 Mock：`python3 test/mock_llm.py 8765`、`python3 test/mock_llm_v18.py 8765`（新增 `/v1/models` 等端点）、`python3 test/mock_llm_v111.py 8765`（新增 `/v1emptyreply` 空响应端点与 `stdin_test` 命令链路）；App 设置 Base URL 填 `http://10.0.2.2:8765/v1`，Key 用 `test-key-ok`。
- 签名密钥仅用于同作者覆盖升级；二次分发或上架请换自己的 keystore，不要公开签名密钥。

## 已知限制

- v1.11.1 的 `FsBridge` 失败清理、下载竞态、浏览器下载断开、`onDestroy()` 中止 Agent 为代码核对 + 编译验证，未做 UI 故障注入。
- 查询可用模型依赖服务商提供 OpenAI 兼容的 `GET /models`；少数私有协议 / 额外签名服务商可能返回 401 / 404，此时可手动填写模型名。
- 在线对话需要自备支持函数调用的模型 API Key；tokens 统计取决于服务端返回的 `usage`。
- 界面支持中英双语，但内置专家 / Skill 提示词正文仍为中文（实际发给模型的内容），回复语言由模型决定。
- 主页本地模型只做纯文本对话，不调用文件 / 手机控制工具；仅 CPU、GGUF 文本模型（llama.cpp b6000，支持 Qwen3 / Gemma 3），2048 上下文、每轮最多 768 token、最近 10 条历史；TCG 模拟器下较慢。
- `run_shell` 以 App 沙盒 UID 运行，不能 root 或读取其他应用私有数据；仅限工作区子目录；1–120 秒超时、64KB 输出上限；每次执行都需审批。
- 内置服务器为无鉴权明文 HTTP，默认只监听 127.0.0.1；开启局域网后同一 Wi-Fi 下任何设备都能读取工作区文件，用完请关闭。
- 内置浏览器依赖 Android System WebView；单窗口 http(s)，无多标签 / 无痕 / 广告拦截，不支持 `blob:` / `data:` 下载；下载保存在 App 私有 `browser_downloads/`。
- 自动看视频只按固定间隔上滑（面板 ×3 / ×5，在当前屏幕每 6 秒一次），不理解视频内容、不切换 App、不调用模型；目标 App 需在前台且亮屏。
- 悬浮窗与无障碍需手动开启；部分厂商 ROM 可能额外限制后台，v1.11.1 未在厂商真机实测。
- `phone_screen` 会把屏幕上可见文字发给配置的在线模型 API；请勿在密码、支付、验证码页面使用。
- 更多细节见[使用说明](https://aka.doubaocdn.com/s/BzMv2UsScS)（中文）；测试记录见 [v1.11.1 测试报告](https://aka.doubaocdn.com/s/NePn8JdEEO)（中文）。

## 隐私

对话记录、API Key、文件备份、模型下载记录、浏览器最近访问与界面语言只保存在本机（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在使用在线对话时发送给你配置的模型接口）。
