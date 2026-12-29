# 掌上Agent v1.9.0

**中文** | [English](README.en.md)

> 会自己动手的安卓 AI 智能体 · 纯原生安卓（Java + 系统控件；WebView 只用于 HTML 预览和内置浏览器的网页内容）

像豆包 / WorkBuddy 一样对话，也能读写你授权的手机文件、生成 Word 与网页；屏幕边上的 **小肥鱼 / 大肥鱼** 悬浮助手配合无障碍服务，一句「打开抖音看 5 个视频」就能办。**每一次改动，都先经过你允许。**

- **小肥鱼 / 大肥鱼悬浮助手（v1.9.0 新增）**：`FatFishView.java` 用原生 Canvas 原创绘制，不使用第三方美术素材——60dp 白圆底（细描边 + 柔和阴影）里是一只圆润的蓝色胖鱼：渐变身体、白肚皮、侧鳍、腮红、定时眨眼与微笑。**大肥鱼**（默认）头顶带喷水呆毛 + 2 个上浮气泡；**小肥鱼**更紧凑干净（无呆毛无气泡）。面板里一键切换形态并持久化，拖动吸附左右边缘，面板自动摆到小鱼另一侧；看视频时鱼身显示绿色进度环。
- **悬浮面板重做（v1.9.0）**：参考 DSH Go 的克制浅色卡片风格，252dp 白底圆角卡片：38dp 鱼头像、标题 / 副标题、状态卡（空闲 / 正在自动看视频 x/N / 已完成 / 已停止 / 已中止）、无障碍未开琥珀提示、「悬浮形态」小肥鱼 / 大肥鱼 chip、回到对话 / 停止任务、看视频 ×3 / ×5、关闭悬浮球、底部操作说明。
- **通知与设置页同步（v1.9.0）**：通知图标换为小鱼剪影 `ic_fish`，标题「掌上Agent · 小肥鱼」，正文跟随当前形态；设置页卡片加 38dp 鱼预览与「小肥鱼大肥鱼悬浮球」标题；主页欢迎页新增 54dp 鱼吉祥物。
- **纯原生安卓**：全部界面用 Java + Android 系统控件实现，不加载任何 HTML 套壳页面。WebView 只用于两处：工作区 `.html` 文件的渲染预览，以及「浏览器」页（外壳的顶栏 / 地址栏 / 底部工具栏仍是原生控件）。
- **run_shell 命令 / 脚本执行（v1.8.0）**：AI 可在 App 沙盒内用 `/system/bin/sh` 执行命令或脚本，默认工作目录 `/工作区`、只允许工作区子目录、timeout 1–120 秒、输出上限 64KB；修改类工具，先弹审批卡；停止或超时会清理 `sh` 与整个子进程树。
- **app_control App 自控（v1.8.0）**：AI 可在对话中切换页面（对话 / 文件 / 浏览器 / 模型 / 设置）、用内置浏览器打开 http/https 网址、启停内置服务器；只读免审批，切页前自动收起键盘。
- **在线思考过程（v1.8.0）**：兼容 `reasoning_content / reasoning / reasoning_text / thinking / thinking_content / reasoning_details / thought`、content 数组、SSE 分块与正文 `<think>` 标签拆分；设置页新增「思考过程：自动 / 开启 / 关闭」，自动档对自定义网关上的 Qwen3 等推理模型也会发送 `enable_thinking`。
- **本地 GGUF 模型加载修复（v1.8.0）**：llama.cpp 由 b4500 升级到 **b6000** 重编 x86_64 / arm64-v8a 原生库，支持 Qwen3 / Gemma 3 等新 GGUF 架构，arm64 ELF 按 16KB 页 0x4000 对齐；本地对话最大输出 768 token，接入流式思考过程与可折叠思考框。
- **内置浏览器（v1.7.0）**：底部第 5 个 Tab「浏览器」。原生起始页（内置服务器状态、常用网站、最近访问）、地址栏（网址 / 关键词必应搜索 / `localhost` 自动补 `http://` / 域名补 `https://`）、进度条、底部工具栏（后退 / 前进 / 主页 / 刷新）、网页 JS 与相对链接、网页下载（重定向、`.part`、重名 `(1)` 编号，存 `browser_downloads/`）、原生错误页、最近访问本地保存；工作区 HTML 预览可一键「浏览器打开」。
- **每次改动先问你**：写入、覆盖、删除、移动、新建文件夹、生成 Word 都会先弹审批卡与改动 Diff，必须点「允许执行」才落盘；拒绝则什么都不会发生。
- **随时可撤销**：每次修改前自动备份，对话工具卡和「文件 → 最近改动」都能一键撤销。
- **对话过程可见**：生成中思考框自动展开实时输出，底部状态行显示「正在请求模型 / 正在深度思考 / 正在生成回复… · 已用 N 秒」；结束后显示「已深度思考 · 用时 X 秒（点击展开）」，回复底部显示「模型 · 用时 · 输出 N tokens（共 M）· N 步操作」，工具卡带「第 N 步」序号。
- **内置 HTTP 服务器**：文件页顶部卡片一键启动（默认 `http://127.0.0.1:8080`，被占用自动换端口，可开局域网访问），支持目录浏览、`index.html` 优先、Range、中文文件名、防目录穿越，重启 App 自动恢复（v1.7.0 修复中文目录 302 跳转）。
- **HTML 渲染预览**：工作区里的 `.html` 文件点开即可在应用内渲染（支持 JS 交互），顶部「预览 / 源码」切换；v1.7.0 新增「浏览器打开」。
- **专家与 Skill**：8 位内置专家（通用 / 写作 / 编程 / 学习导师 / 文档整理 / 翻译 / 数据分析 / 生活规划）+ 7 个内置 Skill，可开关、查看步骤，也能新建自己的 Skill。
- **悬浮球 · 手机控制**：小肥鱼 / 大肥鱼悬浮球 + 无障碍服务，AI 可按审批后的指令打开应用、读屏、点击、滑动、返回、回桌面、自动上滑刷视频。
- **划掉后台也不停**：悬浮球跑在前台服务里（START_STICKY + `stopWithTask=false` + `onTaskRemoved` 兜底），无障碍服务同进程，看视频任务在独立线程执行。
- **模型库 + 本地模型接入对话主页**：App 内按分类浏览精选 62 个 GGUF 模型，或 Hugging Face 实时搜索、看文件列表、断点续传下载；内置 llama.cpp **b6000** 推理引擎（x86_64 + arm64-v8a，支持 Qwen3 / Gemma 3）。下载完点「在对话中使用」就能在主页离线聊，顶部「模型」药丸随时切回在线 API。
- **模型删得掉**：已下载卡片垃圾桶与模型详情弹层「已下载到手机 · 点击移除」两个入口都能弹出确认框并删干净；删除前释放正在加载的 llama 引擎、校验删除结果，删的是当前选用的本地模型时自动回退在线模型。
- **七牛云 AI 预设（v1.7.0）**：设置页服务商新增「七牛云 AI」：`https://api.qnaigc.com/v1`（OpenAI 兼容），候选模型 `qiniu/conatus-free`、`deepseek-v3.1`、`qwen3-max`、`glm-4.5`。**不内置任何 API Key**。
- **隐私留在本机**：不申请任何存储权限，只能通过系统文件夹选择器访问你亲自授权的目录；对话、API Key、备份、模型与浏览器最近访问都只保存在手机本机；内置服务器默认只监听 127.0.0.1。

## 下载安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | 仓库的 Releases 页面：GitHub Actions 云端编译好的 APK 与完整源码包，点开即可下载 |
| ⬇️ **[掌上Agent-v1.9.0.apk](https://aka.doubaocdn.com/s/mUuUfpAwEP)** | 安装包（8,478,360 字节 ≈ 8.1 MB），Android 7.0+，下载后直接安装即可使用（备用直链） |
| [掌上Agent-v1.9.0-源码.zip](https://aka.doubaocdn.com/s/0Xen2blTHf) | 完整源码 + b6000 本地推理库 `libzsllama.so` + 资源 + 签名密钥 + mock（3,315,391 字节 ≈ 3.2 MB） |
| [网页下载页（掌上Agent-下载页.html）](https://aka.doubaocdn.com/s/aFDC2kL39L) | 带截图与更新说明的下载页，二维码扫的就是它 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/YVJfgVP30f) | 全部功能、页面与配置细节 |
| [掌上Agent-v1.9.0-测试报告.md](https://aka.doubaocdn.com/s/maByDxofgX) | Android 9 模拟器实测记录、12 项 Bug 排查报告与未复测项说明 |

- 版本：`1.9.0`（versionCode 11）· 包名：`com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- 直链 APK 大小：8,478,360 字节 · SHA-256：`f64c9c8e2f21788e683c398d201bdc4181a4b5b68520b76561711a2166910713`
- 源码包大小：3,315,391 字节 · SHA-256：`dad181b4de74f8b35843a760db641cce6ad1b7c7f556655d3c8a245c24cfc4ff`
- GitHub Actions 构建的 Release APK 来自同一份 v1.9.0 源码包与同一签名证书；因 ZIP 时间戳不同，SHA-256 以实际下载文件为准（本地构建与直链包一致）。
- 与 v1.0–v1.8.0 同签名，可直接覆盖升级、数据保留。下载链接为 CDN 直链，如失效请提 Issue。

### 安装步骤

1. 点击上方链接下载 `掌上Agent-v1.9.0.apk`，在通知栏或文件管理器里点它安装；首次安装按提示允许「安装未知应用」。
2. 打开 App → 右下角「设置」→「模型服务」：选服务商（DeepSeek / 通义千问 / Kimi / 硅基流动 / 智谱 GLM / 七牛云 AI / OpenAI / 自定义），填 API Key 与模型名（如 `deepseek-chat`，七牛云为 `qiniu/conatus-free`），点「测试连接」→「保存设置」。
3. 想在主页离线聊天：到「模型」页下载一个 GGUF 对话模型（如 `qwen2.5-0.5b-instruct`），回到「对话」页点顶部「模型」药丸选它（或点已下载卡片的「在对话中使用」）。
4. 想用内置服务器 / 浏览器：到「文件」页顶部「内置服务器」卡片点「启动」，底部「浏览器」Tab 起始页会自动显示「内置服务器运行中」，点「打开」即可；工作区 `.html` 文件预览页可直接点「浏览器打开」。

### 开启手机控制（可选）

1. 设置页 →「手机控制（小肥鱼悬浮窗 · 无障碍）」→「悬浮球控制面板」点 **开启**，按系统提示授予「显示在其他应用上层」。
2. 「无障碍服务」点 **去开启** → 系统无障碍列表里打开「掌上Agent」。
3. 回到对话页直接说需求，例如「打开抖音看 5 个视频」；AI 调 `phone_*` 工具前会先弹审批卡，点「允许执行」后才真正操作手机。
4. 屏幕边缘出现小肥鱼 / 大肥鱼：点它打开面板，可切换形态、回到对话、停止任务、看视频 ×3 / ×5、关闭悬浮球；拖动松手自动吸附左右边缘。

## v1.9.0 更新与修复

### 新增

1. **小肥鱼 / 大肥鱼悬浮助手**：新增 `FatFishView.java` 原生 Canvas 原创绘制（蓝色渐变胖鱼、白肚皮、侧鳍、腮红、眨眼、微笑；大肥鱼 60dp 带喷水呆毛 + 2 气泡，小肥鱼 bodyScale 0.80 无呆毛无气泡）；固定 60dp 白圆底窗口 + 细描边 + 柔和阴影。
2. **面板重做**：252dp 浅色卡片——38dp 鱼头像、标题「掌上Agent」、副标题「小肥鱼大肥鱼 · 悬浮助手」、「收起」、状态卡、「悬浮形态」小肥鱼 / 大肥鱼 chip、无障碍琥珀提示、回到对话 / 停止任务、看视频 ×3 / ×5、关闭悬浮球、底部说明。
3. **形态切换与持久化**：`Data.loadOverlayFishStyle/saveOverlayFishStyle`（key `overlay_fish_style`，1=大肥鱼，0=小肥鱼，默认 1）；切换只重绘不改窗口尺寸。
4. **拖动吸附与面板自适应**：悬浮鱼可拖到任意位置，松手吸附左 / 右边缘；面板按小鱼所在侧自动摆到另一侧并夹在屏内；`onConfigurationChanged` 重新夹回。
5. **看视频进度环**：任务运行时悬浮鱼外圈显示灰色底环 + 绿色进度弧（已完成 / 总数），摆动加快；停止 / 完成恢复。
6. **通知 / 设置页 / 欢迎页**：通知小鱼图标 `ic_fish`、标题「掌上Agent · 小肥鱼」、正文跟随形态；设置页 38dp 鱼预览 +「小肥鱼大肥鱼悬浮球」；主页 54dp 鱼吉祥物；动画改为 `Handler.postDelayed` 按帧定时（空闲约 12fps、任务中约 20fps，不可见时 2 秒一次）。

### 修复（12 项，均已编译进最终 APK）

1. 悬浮球开启成功提示早于真实 `addBall()` 结果（权限被拒仍提示已开启）→ 设置页延迟 400ms 检查 `OverlayService.running` 后再提示。
2. `onDestroy` 后迟到回调仍 `nm.notify()` 把已清掉的通知贴回 → `updateNotification()` 加 `running` 守卫。
3. 横竖屏 / 分辨率变化后悬浮鱼可能出屏、面板按固定 340dp 估算溢出 → `onConfigurationChanged` 重新夹回；面板用实测高度夹到屏内。
4. 连点「看视频 ×3 / ×5」未检查 `startQuickWatch()` 返回值 → 返回 false 时提示已有任务。
5. 无障碍未开启时点看视频，面板仍压住系统无障碍设置页 → 先 `hidePanel()` 再跳设置。
6. `onTaskRemoved` 重启服务用 `PendingIntent.getService`，Android 12+ 后台启动限制下不稳定 → API 26+ 改用 `getForegroundService`。
7. 通知栏「停止任务 / 关闭悬浮球」动作按钮同样用 `getService` → 统一 `servicePendingIntent()`。
8. 切换形态改窗口尺寸 / 反复 add-remove 面板在 TCG 模拟器触发 `system_server` `SurfaceControl.finalize() timed out after 10 seconds` → 固定 60dp 窗口只重绘形态 + 面板只创建一次、收起 / 展开切 VISIBLE / GONE。
9. 面板状态文案固定「小肥鱼在陪你」→ 按当前形态显示「大肥鱼在陪你 / 小肥鱼在陪你」。
10. 面板「回到对话」在 App 已在前台但停在设置 / 文件页时只收面板不切页 → 新增 `zs_action=open_chat` 与 `MainActivity.onNewIntent()` 真正切回对话页。
11. 首次启动前台通知文案固定「小肥鱼悬浮球已开启」→ 改用 `overlayOnText()` 跟随形态。
12. 悬浮鱼动画 60fps VSync 空转、面板收起也跑（费电）→ 按帧定时 + 不可见时 2 秒低频检查。

> 验证：Android 9（API 28）x86_64 模拟器（720×1280，TCG 无硬件加速），最终包 `f64c9c8e…10713` 覆盖安装成功 + 数据保留；主页 54dp 鱼吉祥物、设置页鱼预览 /「小肥鱼大肥鱼悬浮球」/ 无障碍绿色、开启后右侧大肥鱼 + 通知标题与正文正确、大肥鱼面板「空闲 · 大肥鱼在陪你」、切小肥鱼（头像 / 文案 / 选中态 / 球体同步，无气泡无呆毛）并切回、收起重开复用同一面板、拖到左侧吸附且面板自动到右侧、无障碍设置页点「回到对话」切回主页、关闭后悬浮窗 0 / 通知 0 / 服务消失 / 设置卡片回「开启」、重新开启后最近任务划掉 App 悬浮窗仍在（`onTaskRemoved: keep floating service alive`）。**未完成**：自动看视频 ×3 整段 UI 回归——TCG 下 `dispatchGesture` 被系统拒绝「系统未接受这次滑动手势」，App 按设计中止并显示「启动失败：第 1 个视频上滑失败…（已完成 0 个）」，随后模拟器 `system_server` 因 `SurfaceControl.finalize() timed out after 10 seconds` 被自身 Watchdog 重启（非本 App 崩溃）；`PhoneBridge` 看视频循环本轮未改动（沿用 v1.4.1 实测），进度环 / 面板进行中状态仅静态审查与编译。v1.8 已测的对话、思考过程、本地 GGUF、run_shell、app_control、浏览器 / 服务器、模型下载删除等未在本轮重跑（未改相关代码）。未在 ARM 真机实测。完整记录见 [测试报告](https://aka.doubaocdn.com/s/maByDxofgX)。

## 仓库里有什么

- `README.md`（中文）/ `README.en.md`（English）：项目介绍 + 下载入口
- `.github/workflows/build-apk.yml`：GitHub Actions 工作流——云端下载并校验 v1.9.0 源码包 → 编译 APK → 上传构建产物 → 自动发布到 Releases（也可在 Actions 页手动运行 `workflow_dispatch`）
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
./build.sh            # 产物输出到 ../掌上Agent-v1.9.0.apk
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
├── res/                     # 矢量图标与主题（v1.9.0 新增 ic_fish、v1.8.0 新增 ic_terminal；v1.7.0 新增 ic_globe / ic_arrow_right / ic_refresh / ic_home）
├── java/com/zhangshang/agent/
│   ├── MainActivity.java    # 主界面：对话 / 文件 / 浏览器 / 模型 / 设置、审批卡、Diff、历史、过程展示、服务器卡片、HTML 预览
│   ├── FatFishView.java     # v1.9.0：原创 Canvas 小肥鱼 / 大肥鱼绘制、眨眼 / 摆动 / 进度环
│   ├── OverlayService.java  # v1.9.0：悬浮鱼窗口、252dp 面板、形态切换、通知、旋转适配、保活
│   ├── BrowserPage.java     # 内置浏览器（起始页 / 地址栏与搜索 / 进度条 / 底部工具栏 / WebView / 下载 / 最近访问 / 错误页）
│   ├── ShellBridge.java     # v1.8.0：App 沙盒命令 / 脚本执行、超时与进程树清理
│   ├── AppBridge.java       # v1.8.0：app_control 的 App 自控桥
│   ├── Agent.java           # Agent 循环：流式对话、工具调用、审批门控、取消（usage / finish_reason / stream_options）
│   ├── LocalServer.java     # 内置 HTTP 文件服务器（v1.7.0 修复中文目录 302）
│   ├── FsBridge.java / Tools.java / SafStore.java / DocxWriter.java  # 文件工具、备份撤销、docx（v1.7.0 修复 move 校验 / write mode）
│   ├── Skills.java / SkillsPanel.java      # 专家与 Skill 系统
│   ├── PhoneBridge.java / AgentAccessibilityService.java  # 手机控制与无障碍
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
- 自动看视频只做「按间隔上滑」，不识别视频内容、不点赞评论；需目标 App 在前台且亮屏；`count` 1–50、`seconds` 3–30。悬浮面板「看视频 ×3 / ×5」只在当前屏幕每 6 秒上滑一次，不切换 App、不经过模型。**v1.9.0 的自动看视频 ×3 整段 UI 回归未在 TCG 模拟器完成（模拟器系统手势被拒 + system_server Watchdog 重启），真机请实际试一次。**
- 悬浮窗与无障碍需手动开启；不同厂商 ROM（MIUI / HyperOS / 鸿蒙 / ColorOS 等）可能有额外后台限制，本包只在 Android 9（API 28）x86_64 模拟器上实测，未在各厂商真机 ROM 上实测。
- `phone_screen` 会把当前屏幕可见文字发送给你配置的在线模型 API，请勿在密码、支付、验证码等敏感界面使用；无障碍服务不监听按键、不采集输入内容、不联网。
- 更多说明见 [使用说明](https://aka.doubaocdn.com/s/YVJfgVP30f)。

## 隐私

对话记录、API Key、文件备份、模型下载记录与浏览器最近访问全部只保存在手机本地（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在你配置在线模型时向该模型接口发送对话内容）。
