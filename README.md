# 掌上Agent v1.4.1

**中文** | [English](README.en.md)

> 会自己动手的安卓 AI 智能体 · 纯原生安卓（Java + 系统控件，无 WebView）

像豆包 / WorkBuddy 一样对话，也能读写你授权的手机文件、生成 Word 与网页；屏幕边上的悬浮球配合无障碍服务，一句「打开抖音看 5 个视频」就能办。**每一次改动，都先经过你允许。**

- **纯原生安卓**：全部界面用 Java + Android 系统控件实现，不含 WebView、不加载任何 HTML 页面。
- **每次改动先问你**：写入、覆盖、删除、移动、新建文件夹、生成 Word 都会先弹审批卡与改动 Diff，必须点「允许执行」才落盘；拒绝则什么都不会发生。
- **随时可撤销**：每次修改前自动备份，对话工具卡和「文件 → 最近改动」都能一键撤销。
- **专家与 Skill**：8 位内置专家（通用 / 写作 / 编程 / 学习导师 / 文档整理 / 翻译 / 数据分析 / 生活规划）+ 7 个内置 Skill，可开关、查看步骤，也能新建自己的 Skill。
- **悬浮球 · 手机控制**：屏幕边缘常驻「掌」字悬浮球，点开是悬浮控制面板（回到对话 / 看视频 ×3 / ×5 / 停止任务 / 关闭悬浮球）；配合无障碍服务，AI 可按审批后的指令打开应用、读屏、点击、滑动、返回、回桌面、自动上滑刷视频。
- **划掉后台也不停**：悬浮球跑在前台服务里（START_STICKY + `stopWithTask=false` + `onTaskRemoved` 兜底），无障碍服务同进程，看视频任务在独立线程执行。
- **模型库 + 本地离线对话**：App 内浏览魔搭（ModelScope）/ Hugging Face / Ollama 的 GGUF 模型并断点续传下载；内置 llama.cpp 推理引擎（x86_64 + arm64-v8a），下载完即可在本机 CPU 上离线聊天。
- **隐私留在本机**：不申请任何存储权限，只能通过系统文件夹选择器访问你亲自授权的目录；对话、API Key、备份与模型都只保存在手机本机。

## 下载安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | 仓库的 Releases 页面：GitHub Actions 云端编译好的 APK 与完整源码包，点开即可下载 |
| ⬇️ **[掌上Agent-v1.4.1.apk](https://aka.doubaocdn.com/s/AUQ5sjoCiR)** | 安装包（6.5 MB），Android 7.0+，下载后直接安装即可使用（备用直链） |
| [掌上Agent-v1.4.1-源码.zip](https://aka.doubaocdn.com/s/lSWfUX8M30) | 完整源码 + 本地推理库 `libzsllama.so` + 资源 + 签名密钥（2.5 MB） |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/INJKFx2872) | 全部功能、页面与配置细节 |
| [掌上Agent-测试报告.md](https://aka.doubaocdn.com/s/PpsiqTlWoJ) | Android 9 模拟器实测记录与 12 处修复清单 |

- 版本：`1.4.1`（versionCode 6）· 包名：`com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK 大小：6,814,949 字节 · SHA-256：`ce4c74ccad692064e84391b5c4ead27aab3a8f41a99c5bc8a94abdf4ba17bdc3`
- 与 v1.4.0 同签名，可直接覆盖升级、数据保留。下载链接为 CDN 直链，如失效请提 Issue。

### 安装步骤

1. 点击上方链接下载 `掌上Agent-v1.4.1.apk`，在通知栏或文件管理器里点它安装；首次安装按提示允许「安装未知应用」。
2. 打开 App → 右下角「设置」→「模型服务」：选服务商，填 API Key 与模型名（如 `deepseek-chat`），点「测试连接」→「保存设置」。
3. 也可以直接在「模型」页下载 GGUF 模型，在「本地对话」里离线聊天（不联网、不需要 API Key）。

### 开启手机控制（可选）

1. 设置页 →「手机控制（悬浮窗 · 无障碍）」→「悬浮球控制面板」点 **开启**，按系统提示授予「显示在其他应用上层」。
2. 「无障碍服务」点 **去开启** → 系统无障碍列表里打开「掌上Agent」。
3. 回到对话页直接说需求，例如「打开抖音看 5 个视频」；AI 调 `phone_*` 工具前会先弹审批卡，点「允许执行」后才真正操作手机。

## v1.4.1 修复了什么（12 处）

1. **悬浮球关闭后通知立刻消失**：`onDestroy` 里 `stopForeground(true)` + `NotificationManager.cancel(1001)`。
2. **看视频中断不再谎报「已完成」**：途中无障碍被关或上滑失败会如实停下并显示「已中止：…（已完成 N 个）」。
3. **通知栏只在看视频时出现「停止任务」**：空闲时只剩「关闭悬浮球」。
4. **设置页即时刷新、不再跳回顶部**：切专家、开关悬浮球、无障碍连接/断开，卡片立刻跟着变并保留滚动位置。
5. **看视频连点只跑一个任务**：在调用线程同步占位，第二次点击会提示已有任务在运行。
6. **应用名不再张冠李戴**：「QQ 音乐」「微信读书」「抖音极速版」不再被误判为 QQ / 微信 / 抖音；审批卡标题改用解析后的应用名。
7. 其余 6 处：悬浮窗被系统拦截时不再误显示「已开启」、看视频失败后不残留旧计数、重开悬浮球面板不残留上次结果、`openApp` 失败状态清理等；逐条见 [测试报告](https://aka.doubaocdn.com/s/PpsiqTlWoJ)。

## 仓库里有什么

- `README.md`（中文）/ `README.en.md`（English）：项目介绍 + 下载入口
- `.github/workflows/build-apk.yml`：GitHub Actions 工作流——云端下载并校验 v1.4.1 源码包 → 编译 APK → 上传构建产物 → 自动发布到 Releases（也可在 Actions 页手动运行 `workflow_dispatch`）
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
./build.sh            # 产物输出到 ../掌上Agent-v1.4.1.apk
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
├── res/                     # 矢量图标与主题
├── java/com/zhangshang/agent/
│   ├── MainActivity.java    # 主界面：对话 / 文件 / 模型 / 设置、审批卡、Diff、历史
│   ├── Agent.java           # Agent 循环：流式对话、工具调用、审批门控、取消
│   ├── Tools.java / FsBridge.java / SafStore.java / DocxWriter.java
│   ├── Skills.java / SkillsPanel.java      # 专家与 Skill 系统
│   ├── PhoneBridge.java / AgentAccessibilityService.java / OverlayService.java  # 手机控制与悬浮球
│   ├── ModelHub.java / LocalChat.java / LocalLlama.java  # 模型库与本地离线推理
│   └── NetClient.java / MarkdownView.java / Data.java / Ui.java …
├── test/mock_llm.py         # 本地 Mock OpenAI 服务（SSE + reasoning + tool_calls）
└── keystore/                # 签名密钥（在完整源码包中，请勿公开）
```

## 已知限制

- 在线对话需要你自己提供支持 Function Calling 的模型 API Key；模型不支持工具调用时会提示。
- 本地对话只做纯文本聊天，不调用文件工具；本地推理为纯 CPU，仅支持 GGUF 文本对话模型，上下文 2048、单轮最多 256 token、只保留最近 4 轮；模拟器 TCG 下极慢，未在 ARM 真机实测速度。
- 自动看视频只做「按间隔上滑」，不识别视频内容、不点赞评论；需目标 App 在前台且亮屏；`count` 1–50、`seconds` 3–30。
- 悬浮面板「看视频 ×3 / ×5」只在当前屏幕每 6 秒上滑一次，不切换 App、不经过模型。
- 悬浮窗与无障碍需手动开启；不同厂商 ROM（MIUI / HyperOS / 鸿蒙 / ColorOS 等）可能有额外后台限制，本包只在 Android 9（API 28）x86_64 模拟器上实测，未在各厂商真机 ROM 上实测。
- `phone_screen` 会把当前屏幕可见文字发送给你配置的在线模型 API，请勿在密码、支付、验证码等敏感界面使用；无障碍服务不监听按键、不采集输入内容、不联网。
- 更多说明见 [使用说明](https://aka.doubaocdn.com/s/INJKFx2872) 第九节「已知限制」。

## 隐私

对话记录、API Key、文件备份与模型下载记录全部只保存在手机本地（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在你配置在线模型时向该模型接口发送对话内容）。
