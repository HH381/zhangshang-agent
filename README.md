# 掌上Agent v1.9.1

**中文** | [English](README.en.md)

> 会自己动手的安卓 AI 智能体 · 纯原生安卓（Java + 系统控件；WebView 只用于 HTML 预览和内置浏览器的网页内容）

像豆包 / WorkBuddy 一样对话，也能读写你授权的手机文件、生成 Word 与网页；屏幕边上的 **小肥鱼 / 大肥鱼** 悬浮助手配合无障碍服务，一句「打开抖音看 5 个视频」就能办。**每一次改动，都先经过你允许。**

## v1.9.1 更新（当前版本）

版本 `1.9.1`（versionCode 12），与 v1.0–v1.9.0 同签名，可直接覆盖升级、数据保留。

- **修复：悬浮面板吃掉上滑手势（严重、静默失败）**：v1.9.0 从面板点「看视频 ×3 / ×5」后面板不收起，378×~458px 的面板窗口盖住屏幕中央上滑起点 `(270, 710)`；触摸被面板消费、底层 App 没动，但 `dispatchGesture` 仍回调完成，日志显示 `swipe up ok`、进度 +1（假计数）。修复：`OverlayService.quickWatch()` 启动成功后立即 `hidePanel()`；`OverlayService.onPhoneTask()` 在任务进行中自动收起面板；`PhoneBridge.runWatch()` 每次上滑前通知主线程并等 200ms，三重兜底。
- **修复：看视频途中点开小鱼面板会再次挡住下一次上滑**：下一次上滑前面板自动收起，不打断任务；面板打开期间仍可点「停止任务」。
- **修复：Android 7.0 首次启动自动弹软键盘挡住欢迎页**：`MainActivity` 增加 `windowSoftInputMode="stateHidden|adjustResize"`。
- **诊断改进**：`PhoneBridge.dispatchOnMain()` 等待上限 4 秒 → 6 秒，并区分记录 `gesture rejected by system` / `gesture cancelled by system` / `gesture callback timeout`。
- **实测（Android 7.0 API 24 x86_64 模拟器，540×960，TCG 无硬件加速）**：v1.9.0 复现「面板不收起、Settings 不动但日志计数 1/3」；v1.9.1 看视频 ×3 完整完成、Settings 从 Suggestions 真实滚动到 Device/Display、鱼身 1/3 绿色进度环、完成后「已完成（共 3 个）」、×5 运行中面板显示「正在自动看视频 1/5」、4/5 时停止显示「已停止（完成 4/5）」、面板自动收起全部通过；最终包冷启动无键盘、复位 Settings 后再跑 ×3 正常滚动；全程无本 App FATAL。
- **如实说明**：Android 9（API 28）720×1280 老 AVD 在 TCG 下仍有系统级输入注入超时 / Watchdog 重启（非本 App 崩溃），本轮完整看视频回归改在更轻量的 Android 7.0 AVD（最低支持版本）完成；v1.8.0 / v1.9.0 已测的对话、思考过程、本地 GGUF、run_shell、app_control、内置浏览器 / 服务器、模型下载删除、专家 / Skill 等未重跑；未在 ARM 真机实测。

## 下载安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | GitHub Actions 云端编译好的 v1.9.1 APK 与完整源码包 |
| ⬇️ **[掌上Agent-v1.9.1.apk](https://aka.doubaocdn.com/s/CvxWPjH16U)** | 安装包（8,478,360 字节 ≈ 8.1 MB），Android 7.0+，下载后直接安装（备用直链） |
| [掌上Agent-v1.9.1-源码.zip](https://aka.doubaocdn.com/s/Ts2Uhsk99I) | 完整源码 + b6000 本地推理库 + 资源 + 签名密钥 + mock（3,315,757 字节 ≈ 3.2 MB） |
| [网页下载页](https://aka.doubaocdn.com/s/Jjhm5dPY5i) | 带截图与更新说明的下载页，二维码扫的就是它 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/XTLeIiB59y) | 全部功能、页面与配置细节 |
| [掌上Agent-v1.9.1-测试报告.md](https://aka.doubaocdn.com/s/6EwcVdXWwz) | Android 7.0 实测记录、3 项修复 + 1 项诊断改进与未重跑项说明 |

- 版本：`1.9.1`（versionCode 12）· 包名：`com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- 直链 APK 大小：8,478,360 字节 · SHA-256：`36c4e27245452cd5135dd6a5f7e3112af3746d68985c15fbfb83764a2bd46fe2`
- 源码包大小：3,315,757 字节 · SHA-256：`2e3892b5f62851e83fc4db7192f51b1e39598aad0939e95789e67f9ebb66eacc`
- GitHub Actions 构建的 Release APK 来自同一份 v1.9.1 源码包与同一签名证书；因 ZIP 时间戳不同，SHA-256 以实际下载文件为准（本地构建与直链包一致）。
- 与 v1.0–v1.9.0 同签名，可直接覆盖升级、数据保留。下载链接为 CDN 直链，如失效请提 Issue。

### 安装步骤

1. 下载 `掌上Agent-v1.9.1.apk`，在通知栏或文件管理器里点它安装；首次安装按提示允许「安装未知应用」。
2. 打开 App → 「设置」→「模型服务」：选服务商（DeepSeek / 通义千问 / Kimi / 硅基流动 / 智谱 GLM / 七牛云 AI / OpenAI / 自定义），填 API Key 与模型名，点「测试连接」→「保存设置」。
3. 想在主页离线聊天：到「模型」页下载一个 GGUF 对话模型，回「对话」页点顶部「模型」药丸选它。
4. 想用内置服务器 / 浏览器：到「文件」页顶部「内置服务器」卡片点「启动」，底部「浏览器」Tab 起始页会自动显示「内置服务器运行中」。

### 开启手机控制（可选）

1. 设置页 →「手机控制（小肥鱼悬浮窗 · 无障碍）」→「悬浮球控制面板」点 **开启**，授予「显示在其他应用上层」。
2. 「无障碍服务」点 **去开启** → 系统无障碍列表里打开「掌上Agent」。
3. 回到对话页说需求，例如「打开抖音看 5 个视频」；AI 调 `phone_*` 工具前会先弹审批卡，点「允许执行」后才操作手机。
4. 屏幕边缘出现小肥鱼 / 大肥鱼：点它打开面板，可切换形态、回到对话、停止任务、看视频 ×3 / ×5、关闭悬浮球；拖动松手吸附左右边缘。

## 主要功能

- **小肥鱼 / 大肥鱼悬浮助手**：`FatFishView.java` 用原生 Canvas 原创绘制，60dp 白圆底 + 蓝色胖鱼；面板参考 DSH Go 的克制浅色卡片，可一键切换形态、拖动吸附、看视频时鱼身显示绿色进度环，关闭自动任务/关闭悬浮球。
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
- `.github/workflows/build-apk.yml`：云端下载并校验 v1.9.1 源码包 → 编译 APK → 发布到 Releases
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
./build.sh            # 产物输出到 ../掌上Agent-v1.9.1.apk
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
│   ├── FatFishView.java     # 小肥鱼 / 大肥鱼原创 Canvas 绘制、眨眼 / 摆动 / 进度环
│   ├── OverlayService.java  # 悬浮鱼窗口、252dp 面板、形态切换、通知、自动收起、保活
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
- 主页本地模型只做纯文本聊天，不调用文件 / 手机控制工具；本地推理为纯 CPU，支持 GGUF 文本对话模型（llama.cpp b6000，支持 Qwen3 / Gemma 3 等），上下文 2048、单轮最多 768 token、保留最近 10 条历史；TCG 模拟器上很慢，真机速度以实际设备为准。
- `run_shell` 以 App 自身沙盒 UID 运行，不能 root 或读其他 App 私有目录；只允许工作区子目录；超时 1–120 秒、输出最多 64KB；每次需审批。
- 内置服务器为明文 HTTP、无鉴权，默认只监听 127.0.0.1；开启局域网后同一 Wi-Fi 下任何设备都能读取工作区文件，用完请关闭。
- 内置浏览器依赖系统 Android System WebView，单窗口 http(s)，无多标签 / 无痕 / 广告拦截，不支持 `blob:` / `data:` 下载；下载保存在 App 专属 `browser_downloads/`。
- 自动看视频只做固定间隔上滑（面板「看视频 ×3 / ×5」为每 6 秒上滑一次），不识别视频内容、不切换 App、不经过模型；目标 App 需在前台且亮屏；v1.9.1 在 Android 7.0（API 24）x86_64 模拟器实测通过 ×3 完成、进度环、×5 中途停止，未在 ARM 真机实测。
- 悬浮窗与无障碍需手动开启；不同厂商 ROM 可能有额外后台限制，v1.9.1 未在厂商真机 ROM 上实测。
- `phone_screen` 会把当前屏幕可见文字发送给你配置的在线模型 API，请勿在密码、支付、验证码界面使用。
- 更多说明见 [使用说明](https://aka.doubaocdn.com/s/XTLeIiB59y)，实测记录见 [v1.9.1 测试报告](https://aka.doubaocdn.com/s/6EwcVdXWwz)。

## 隐私

对话记录、API Key、文件备份、模型下载记录与浏览器最近访问全部只保存在手机本地（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在你配置在线模型时向该模型接口发送对话内容）。
