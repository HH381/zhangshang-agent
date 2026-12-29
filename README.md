# 掌上Agent v1.10.0

**中文** | [English](README.en.md)

> 会自己动手的安卓 AI 智能体 · 纯原生安卓（Java + 系统控件；WebView 只用于 HTML 预览和内置浏览器的网页内容）

像豆包 / WorkBuddy 一样对话，也能读写你授权的手机文件、生成 Word 与网页；屏幕边上的 **小肥鱼 / 大肥鱼** 悬浮助手配合无障碍服务，一句「打开抖音看 5 个视频」就能办。**每一次改动，都先经过你允许。**

## v1.10.0 更新（当前版本）

版本 `1.10.0`（versionCode 13），与 v1.0–v1.9.1 同签名，可直接覆盖升级、数据保留。

- **新增中英界面语言**：设置页底部新增独立「语言 / Language」卡片（**仅此一处入口，首页不放**），提供「简体中文」与「English」；默认简体中文，切换后立即生效并保存在本机（`SharedPreferences: zs_native_v1` → `app_lang`），冷启动保持。
- **`Lang.java` 轻量翻译层**：约 300 条精确词条 + 约 60 条正则规则；`Ui.tv()` / `Ui.toast()` 自动翻译，所有原始 `setText` / `setHint` / `AlertDialog` 显式走 `Lang.t()`；`attachBaseContext` 用 `Lang.wrap()` 应用 Locale（系统确认框的 CANCEL / CLEAR 按钮也变英文）。
- **切换后不丢位置**：`recreate()` 重建后借助 `onSaveInstanceState` 恢复当前页与设置页滚动位置，仍停在设置页原处。
- **悬浮窗与通知联动**：`OverlayService` 新增 `ACTION_REFRESH_LANG`；切语言时移除旧面板、重建为新语言并刷新通知文案，不重启服务。
- **本轮自查修复 10 项界面问题**：①「当前专家：…」只翻一半；②`v1.10.0 · 原生 Android` 后缀未翻；③自定义补充要求输入框 hint 未翻；④服务商选择列表未翻；⑤悬浮窗通知 / 面板未随语言刷新；⑥模型库按钮、下载状态、删除确认、搜索失败等动态文案未翻；⑦本地对话状态与思考标签未翻；⑧技能步骤 / 专家提示词弹窗标题与 Skill 编辑框 hint 未翻；⑨测试连接状态、技能删除确认等动态文本未翻；⑩切换语言后设置页跳回顶部。
- **实测（Android 7.0 API 24 x86_64 模拟器，540×960，TCG 无硬件加速）**：v1.9.1 → v1.10.0 覆盖安装成功；设置页中文默认、首页无语言入口；点 English 后仍停原滚动位置且界面立即英文、冷启动仍英文；逐屏核对设置页上中下、服务商对话框、对话页、历史空状态、专家 / 技能面板、模型弹层、模型库与详情、已下载空状态、文件页、浏览器起始页、清空确认框均为英文；开启悬浮球后通知与面板英文；悬浮球运行中切回简体中文后通知立即变中文、面板重建为中文；全程无本 App FATAL。
- **如实说明**：内置专家 / Skill 的提示词正文（模型实际收到的内容）仍保持中文，仅界面与标题翻译；本次未在「看视频任务运行中」切换语言的并发场景下实测；未在 ARM 真机实测；v1.8.0 / v1.9.1 已测的对话、思考过程、本地 GGUF、run_shell、app_control、内置浏览器 / 服务器、模型下载删除等本轮未逐项重跑。

## 下载安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | GitHub Actions 云端编译好的 v1.10.0 APK 与完整源码包 |
| ⬇️ **[掌上Agent-v1.10.0.apk](https://aka.doubaocdn.com/s/H1YAX5me3w)** | 安装包（8,494,744 字节 ≈ 8.1 MB），Android 7.0+，下载后直接安装（备用直链） |
| [掌上Agent-v1.10.0-源码.zip](https://aka.doubaocdn.com/s/VhUElxUECD) | 完整源码 + b6000 本地推理库 + 资源 + 签名密钥 + mock（3,336,627 字节 ≈ 3.2 MB） |
| [网页下载页](https://aka.doubaocdn.com/s/5MrqaBV25D) | 带中英界面截图与更新说明的下载页，二维码扫的就是它 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/q8EuxxjTuK) | 全部功能、页面与配置细节 |
| [掌上Agent-v1.10.0-测试报告.md](https://aka.doubaocdn.com/s/BKeg2bkd3c) | Android 7.0 实测记录、10 项自查修复与未重跑项说明 |

- 版本：`1.10.0`（versionCode 13）· 包名：`com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- 直链 APK 大小：8,494,744 字节 · SHA-256：`64fe2cbcc2b2808e072586b4c2c9e3e9a175e8477ad5eb63867dfcad60599412`
- 源码包大小：3,336,627 字节 · SHA-256：`65d2b6bcd6c36f1077402b09484d5764cde0cb2d1089b8c19a6bf0056b016803`
- GitHub Actions 构建的 Release APK 来自同一份 v1.10.0 源码包与同一签名证书；因 ZIP 时间戳不同，SHA-256 以实际下载文件为准（本地构建与直链包一致）。
- 与 v1.0–v1.9.1 同签名，可直接覆盖升级、数据保留。下载链接为 CDN 直链，如失效请提 Issue。

### 安装步骤

1. 下载 `掌上Agent-v1.10.0.apk`，在通知栏或文件管理器里点它安装；首次安装按提示允许「安装未知应用」。
2. 打开 App → 「设置」→「模型服务」：选服务商（DeepSeek / 通义千问 / Kimi / 硅基流动 / 智谱 GLM / 七牛云 AI / OpenAI / 自定义），填 API Key 与模型名，点「测试连接」→「保存设置」。
3. 想在主页离线聊天：到「模型」页下载一个 GGUF 对话模型，回「对话」页点顶部「模型」药丸选它。
4. 想要英文界面：设置滑到底部 →「语言 / Language」→ 点 `English`，立即生效并保持原滚动位置。

### 开启手机控制（可选）

1. 设置页 →「手机控制（小肥鱼悬浮窗 · 无障碍）」→「悬浮球控制面板」点 **开启**，授予「显示在其他应用上层」。
2. 「无障碍服务」点 **去开启** → 系统无障碍列表里打开「掌上Agent」。
3. 回到对话页说需求，例如「打开抖音看 5 个视频」；AI 调 `phone_*` 工具前会先弹审批卡，点「允许执行」后才操作手机。
4. 屏幕边缘出现小肥鱼 / 大肥鱼：点它打开面板，可切换形态、回到对话、停止任务、看视频 ×3 / ×5、关闭悬浮球；拖动松手吸附左右边缘。

## 主要功能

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
- `.github/workflows/build-apk.yml`：云端下载并校验 v1.10.0 源码包 → 编译 APK → 发布到 Releases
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
./build.sh            # 产物输出到 ../掌上Agent-v1.10.0.apk
```

- 本地推理库与启动图标已随源码包附带，只改 Java / 资源时不需要 NDK；重编 llama.cpp 见 `jni/build_native.sh`（NDK r26d + llama.cpp b6000 源码）。
- 本地联调：`python3 test/mock_llm.py 8765` 或 `python3 test/mock_llm_v18.py 8765`；App 设置页 API 地址填 `http://10.0.2.2:8765/v1`。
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
│   ├── Lang.java            # 中英界面翻译与持久化（v1.10.0）
│   ├── FatFishView.java     # 小肥鱼 / 大肥鱼原创 Canvas 绘制、眨眼 / 摆动 / 进度环
│   ├── OverlayService.java  # 悬浮鱼窗口、252dp 面板、形态切换、通知、自动收起、保活、语言刷新
│   ├── PhoneBridge.java     # 手机操作桥、自动看视频循环、手势诊断日志
│   ├── AgentAccessibilityService.java  # 无障碍服务
│   ├── BrowserPage.java     # 内置浏览器
│   ├── ShellBridge.java / AppBridge.java  # run_shell 与 app_control
│   ├── Agent.java / Tools.java / FsBridge.java / NetClient.java / LocalServer.java
│   ├── ModelHub.java / LocalEngine.java / LocalAgent.java / LocalChat.java / LocalLlama.java
│   └── Skills.java / SkillsPanel.java / Data.java / Ui.java …
├── test/mock_llm.py / mock_llm_v18.py
└── keystore/                # 签名密钥（完整源码包内，请勿公开）
```

## 已知限制

- 在线对话需要你自己提供支持 Function Calling 的模型 API Key；底部 tokens 统计依赖服务端返回 `usage`。
- 界面支持中 / 英切换，但内置专家 / Skill 的提示词正文仍为中文（发送给模型的实际内容）；模型回复语言由模型本身决定。
- 主页本地模型只做纯文本聊天，不调用文件 / 手机控制工具；本地推理为纯 CPU，支持 GGUF 文本对话模型（llama.cpp b6000，支持 Qwen3 / Gemma 3 等），上下文 2048、单轮最多 768 token、保留最近 10 条历史；TCG 模拟器上很慢，真机速度以实际设备为准。
- `run_shell` 以 App 自身沙盒 UID 运行，不能 root 或读其他 App 私有目录；只允许工作区子目录；超时 1–120 秒、输出最多 64KB；每次需审批。
- 内置服务器为明文 HTTP、无鉴权，默认只监听 127.0.0.1；开启局域网后同一 Wi-Fi 下任何设备都能读取工作区文件，用完请关闭。
- 内置浏览器依赖系统 Android System WebView，单窗口 http(s)，无多标签 / 无痕 / 广告拦截，不支持 `blob:` / `data:` 下载；下载保存在 App 专属 `browser_downloads/`。
- 自动看视频只做固定间隔上滑（面板「看视频 ×3 / ×5」为每 6 秒上滑一次），不识别视频内容、不切换 App、不经过模型；目标 App 需在前台且亮屏。
- 悬浮窗与无障碍需手动开启；不同厂商 ROM 可能有额外后台限制，v1.10.0 未在厂商真机 ROM 上实测。
- `phone_screen` 会把当前屏幕可见文字发送给你配置的在线模型 API，请勿在密码、支付、验证码界面使用。
- 更多说明见 [使用说明](https://aka.doubaocdn.com/s/q8EuxxjTuK)，实测记录见 [v1.10.0 测试报告](https://aka.doubaocdn.com/s/BKeg2bkd3c)。

## 隐私

对话记录、API Key、文件备份、模型下载记录、浏览器最近访问与界面语言设置全部只保存在手机本地（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在你配置在线模型时向该模型接口发送对话内容）。
