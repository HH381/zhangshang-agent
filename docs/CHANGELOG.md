# 更新日志

## v1.9.0（2026-12-29）· 小肥鱼 / 大肥鱼悬浮助手 + 浅色悬浮面板重做 + 12 项修复

版本号 1.8.0 → 1.9.0（versionCode 10 → 11），同签名，可直接覆盖升级，数据保留。

### 新增

1. **小肥鱼 / 大肥鱼悬浮助手**：新增 `FatFishView.java`（原生 Canvas 原创绘制，不使用第三方美术素材）——60dp 白圆底（细描边 + 柔和阴影）里是圆润蓝色胖鱼：渐变身体、白肚皮、侧鳍、腮红、定时眨眼与微笑；**大肥鱼**（默认）头顶带喷水呆毛 + 2 个上浮气泡，**小肥鱼**（bodyScale 0.80，无呆毛无气泡）更紧凑干净。
2. **形态切换与持久化**：面板「悬浮形态」小肥鱼 / 大肥鱼 chip，点击立即重绘悬浮鱼与面板头像，并持久化到 `overlay_fish_style`（1=大肥鱼，0=小肥鱼，默认 1）；只重绘，不改窗口尺寸。
3. **拖动吸附与面板自适应**：悬浮鱼可拖到任意位置，松手吸附左 / 右边缘；面板根据小鱼所在侧自动摆到另一侧，并夹在可见区域内；`onConfigurationChanged` 后重新夹回。
4. **看视频进度环**：自动看视频时悬浮鱼外圈显示灰底 + 绿色进度弧（已完成 / 总数），摆动加快；停止或完成恢复。
5. **通知栏**：新增小鱼剪影矢量图标 `ic_fish`；通知标题「掌上Agent · 小肥鱼」，正文跟随形态（「大肥鱼 / 小肥鱼悬浮球已开启 · 点击打开控制面板」）；任务运行时多出「停止任务」动作。
6. **设置页与欢迎页**：设置 →「手机控制（小肥鱼悬浮窗 · 无障碍）」卡片加 38dp 鱼预览，标题改「小肥鱼大肥鱼悬浮球」；主页欢迎页顶部 54dp 鱼吉祥物，标题「掌上Agent，我帮你」+ 副标题「改文件、写文档、查资料，动手前先问你。」
7. **面板重设计（参考 DSH Go 的克制浅色卡片）**：252dp 白底圆角卡片，38dp 鱼头像 + 标题「掌上Agent」+ 副标题「小肥鱼大肥鱼 · 悬浮助手」+「收起」；状态卡（空闲 · 大肥鱼 / 小肥鱼在陪你、正在自动看视频 x/N、已完成 / 已停止 / 已中止）；无障碍未开琥珀提示；「悬浮形态」chip；回到对话 / 停止任务；看视频 ×3 / ×5；关闭悬浮球；底部操作说明。
8. **动画省电**：悬浮鱼不再用 `postOnAnimation` 60fps VSync 空转，改为 `Handler.postDelayed` 按帧间隔（空闲约 12fps、任务中约 20fps）；不可见时降为 2 秒检查一次，面板展开立即恢复。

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

验证：Android 9（API 28）x86_64 模拟器（720×1280，TCG 无硬件加速），最终包 `f64c9c8e…10713` 覆盖安装成功 + 数据保留；主页 54dp 鱼吉祥物、设置页鱼预览 /「小肥鱼大肥鱼悬浮球」/ 无障碍绿色、开启后右侧大肥鱼 + 通知标题与正文正确、大肥鱼面板状态「空闲 · 大肥鱼在陪你」、切小肥鱼（头像 / 文案 / 选中态 / 球体同步，无气泡无呆毛）并切回、收起重开复用同一面板、拖到左侧吸附且面板自动到右侧、无障碍设置页点「回到对话」切回主页、关闭后悬浮窗 0 / 通知 0 / 服务消失 / 设置卡片回「开启」、重新开启后最近任务划掉 App 悬浮窗仍在（`onTaskRemoved: keep floating service alive`）。**未完成**：自动看视频 ×3 整段 UI 回归——TCG 下 `dispatchGesture` 被系统拒绝「系统未接受这次滑动手势」，App 按设计中止并显示「启动失败：第 1 个视频上滑失败…（已完成 0 个）」，随后模拟器 `system_server` 因 `SurfaceControl.finalize() timed out after 10 seconds` 被自身 Watchdog 重启（非本 App 崩溃）；`PhoneBridge` 看视频循环本轮未改动（沿用 v1.4.1 实测），进度环 / 面板进行中状态仅静态审查与编译。v1.8 已测的对话、思考过程、本地 GGUF、run_shell、app_control、浏览器 / 服务器、模型下载删除等未在本轮重跑（未改相关代码）。未在 ARM 真机实测。

## v1.8.0（2026-12-29）· 本地模型修复（llama.cpp b6000）+ 在线思考过程 + 命令/脚本自控 + 9 项修复

版本号 1.7.0 → 1.8.0（versionCode 9 → 10），同签名，可直接覆盖升级。

### 新增

1. **本地 GGUF 模型加载修复**：llama.cpp 由 b4500 升级到 **b6000** 重新交叉编译 `libzsllama.so`（arm64-v8a + x86_64，arm64 ELF LOAD 0x4000 对齐，满足 16KB 页设备），`jni/zsllama.cpp` 适配 b6000 API，支持 Qwen3 / Gemma 3 等新架构；`LocalAgent` 失败提示补充 Qwen3 / Gemma 3；本地对话 `MAX_NEW` 提升到 768；本地流式输出接入 `ThinkSplitter` 与可折叠思考框。
2. **在线思考过程**：`NetClient.ThinkSplitter` 修复末尾标签判断；兼容 `reasoning_content / reasoning / reasoning_text / thinking / thinking_content / reasoning_details / thought`、数组 content、SSE 分块与 `finish()` 收尾；正文内 `<think>…</think>` 自动拆入思考框；设置页新增「思考过程（部分模型需要手动开启）」三档 自动 / 开启 / 关闭（`Data.Settings.thinkingMode` 持久化）；`Agent.applyThinkingOptions` 支持 `enable_thinking` / 智谱 `thinking`，自动档对自定义网关上的 Qwen3 等推理模型也会开启。
3. **`ShellBridge.java` + `run_shell` 工具**：App 沙盒内 `/system/bin/sh -c` 真实执行命令 / 脚本，默认 cwd `/工作区`（只允许工作区子目录），timeout 1–120 秒，输出上限 64KB；返回 JSON（ok / exit_code / timed_out / canceled / duration_ms / cwd / command / output / output_truncated / note）；`Agent.abort()` 时 `ShellBridge.cancelAll()`；修改类工具先弹审批卡（命令预览），结果卡片显示退出码、耗时与输出块；新增 `res/drawable/ic_terminal.xml`。
4. **`AppBridge.java` + `app_control` 工具**：`open_page`（chat / files / browser / models / settings）、`open_url`（仅 http/https，用内置浏览器打开）、`server_start`、`server_stop`；只读免审批；切页前自动收起键盘；卡片摘要显示实际结果。

### 修复（9 项，均已编译进最终 APK）

1. **下载的本地模型点使用全部加载失败**：旧 llama.cpp b4500 不支持 Qwen3 / Gemma 3 等新架构，且 arm64 原生库 4KB 对齐不满足 16KB 页设备 → 升级 b6000 重编并适配 JNI。
2. **`ThinkSplitter.partialSuffix` 标签拆分**：原来从 `from` 位置比较，标签跨 chunk 时可能误判 / 丢字 → 改为比较字符串末尾。
3. **「自动」思考模式不触发自定义网关 Qwen3 模型** → 修正为 `(force || reasoningName) && 非 openai/deepseek/kimi` 时发送 `enable_thinking: true`。
4. **`app_control` 卡片只显示「已完成」** → `doneSummary` 在 `app_control` 且有结果时直接返回结果文本。
5. **`open_page` / `open_url` 后软键盘盖住页面** → 切页前 `hideKeyboard()`。
6. **`app_control` 的 `new_chat` 永远失败**（工具执行期间 `Agent.isBusy()` 必为 true）→ 从 schema、系统提示词、处理器与错误文案中删除。
7. **点停止后 `run_shell` 命令继续跑满 30 / 120 秒**：Android 9 上 `Process.destroy()` 对 `sh` 不可靠，且 `waitFor()` 无限阻塞 → 取消 / 超时分支主动杀进程树，最多轮询 1.2 秒。
8. **Android 9 内核没有 `/proc/<pid>/task/<pid>/children`** → 增加扫描 `/proc/<pid>/stat` 第 4 列 PPID 的 BFS 兜底收集子孙进程。
9. **停止后子进程残留 / 杀进程顺序错误**：先杀子进程会让 `sh` 继续执行下一条命令 → 先收集子孙，先 SIGKILL `sh` 再 SIGKILL 子进程。

验证：Android 9（API 28）x86_64 模拟器（v1.8.0 最终包）：真实 `Qwen3-0.6B-UD-Q2_K_XL.gguf`（301,727,424 B）加载成功（40.468 秒，上下文 2048，1 线程），流式输出思考「正在思考… 5 字」+ 正文「用户您好」，停止后状态正确（TCG 极慢，未等完整答案）；mock 验证思考三档参数（on / off / auto 均符合预期）、`<think>` 标签拆分、run_shell 单命令 / 两步脚本 / 停止 / 超时无残留、app_control 四项动作与卡片摘要、内置浏览器打开本机服务器、删除模型清空记录；logcat 无本 App 崩溃。未在 ARM 真机实测；`https://example.com/` 在模拟器旧 WebView 报 SSL 证书错误（环境问题）。

## v1.7.0（2026-12-28）· 内置浏览器 + 13 项 bug 修复 + 七牛云 AI 预设

版本号 1.6.0 → 1.7.0（versionCode 8 → 9），同签名，可直接覆盖升级。

### 新增

1. **内置浏览器 `BrowserPage.java`**（约 750 行）+ 4 个矢量图标（`ic_globe` / `ic_arrow_right` / `ic_refresh` / `ic_home`）：底部导航变 5 个 Tab（对话 / 文件 / 浏览器 / 模型 / 设置）。
2. **起始页 / 地址栏 / 底部工具栏**：纯原生起始页（内置服务器状态卡片、常用网站 2×2、最近访问最多 8 条可清空）；地址栏归一（http(s) 直通、内网地址补 `http://`、带点域名补 `https://`、关键词必应搜索 `https://cn.bing.com/search?q=`、拒绝 `javascript:` / `file:` / `content:` / `intent:` / `blob:`、触摸聚焦自动全选）；2.5dp 进度条；底部工具栏后退 / 前进 / 主页 / 刷新（不可用 alpha 0.3）。
3. **WebView 与安全**：开启 JS / DOM Storage / 宽视口 / 缩放；关闭文件访问与 content 访问；禁地理定位与表单密码保存；混合内容兼容；SSL 错误取消并显示原生错误页；http(s) / about / data 留在应用内，其它 scheme 交系统；主框架 `onReceivedError` 显示「无法打开该网页 + 原因 + URL + 重新加载」。
4. **网页下载**：独立线程，手动处理 301/302/303/307/308（最多 10 次），UA、15s/30s 超时、`.part` 临时文件、重名 `name(1).ext`，保存到 `getExternalFilesDir("browser_downloads")`；toast 开始 / 完成 / 失败；下载完成后地址栏还原为当前页面并清进度条；`blob:` / `data:` 提示不支持。
5. **最近访问**：`onPageFinished` 且非错误时记录（标题优先，空则 host），`Data.loadBrowserHistory/saveBrowserHistory` 存 prefs `browser_hist`（JSONArray，最多 12 条），起始页展示 8 条，可清空。
6. **文件预览「浏览器打开」**：工作区 `.html` 预览头部新增按钮：启动内置服务器 → 关闭预览 → 内置浏览器打开 `http://127.0.0.1:8080/<相对路径>`；预览内 http(s) 外链与服务器卡片「浏览器打开」也走内置浏览器。
7. **七牛云 AI 预设**：`Data.PROVIDER_KEYS / NAMES / BASES / MODELS` 增加 qiniu：`https://api.qnaigc.com/v1`，模型 `qiniu/conatus-free`、`deepseek-v3.1`、`qwen3-max`、`glm-4.5`。不内置任何 Key。
8. **系统提示词与关于文案**：`Agent` 提示词补充内置浏览器；设置页关于文案改为 WebView 仅用于 HTML 预览与内置浏览器；`appVersionName()` 兜底 `1.7.0`。

### 修复（13 项）

1. **文件移动自子目录校验失效**：`FsBridge.move()` 用 `from.root == to.root` 比较对象引用（`loadRoots()` 每次新建实例，恒为 false）→ 改为按 `root.name` 比较；`Tools.buildPreview move_file` 补「目标在自己 / 子目录」拦截。
2. **写入 mode 空值**：`FsBridge.write()` 对空字符串或字面量 `"null"` 归一为 overwrite。
3. **内置服务器中文目录 302 错误**：`LocalServer` 的 `encodePath(rawPath)` 二次编码且丢前导 `/` → `"/" + encodePath(decoded) + "/"`；404 文案用 `esc(decoded)`。
4. **SSE 长行崩溃**：`NetClient` 改用首行判断 SSE，是则用 `SequenceInputStream` 拼回流，不再受 `mark(16384)` / `Mark invalid` 限制。
5. **本地对话失败后连续 user**：`LocalChat` 失败或停止且无输出时撤回尾部 user 消息（避免 Qwen 模板「角色必须交替」报错）。
6. **本地对话停止后仍启动推理**：加载完成回调检查弹层存活与停止标记；输入框加 TextWatcher 实时刷新发送键颜色。
7. **LocalAgent 历史不交替**：构造历史时强制 user / assistant 交替（连续 user 保留最新、连续 assistant 丢后一条、去掉尾部 assistant）。
8. **ModelHub 下载任务并发**：`tasks` 改 `ConcurrentHashMap`；`finally` 仅当 `tasks.get(key) == task` 才 remove。
9. **预览异步串台**：`MainActivity` 新增 `previewSeq`（4 处异步回调校验，`onDismiss` 自增）；HTML 渲染失败隐藏 htmlBar。
10. **局域网开关失败状态不一致**：切换失败时 `saveServerOn(false)` 并正确 toast。
11. **悬浮球启动异常**：`startForegroundService` 包 try/catch。
12. **浏览器自测问题**：触摸聚焦地址栏不全选 → `OnFocusChangeListener` + `post selectAll`；下载后地址栏变成下载地址、进度条卡住 → 下载开始时还原地址栏 / `lastUrl` 并清进度。
13. **版本与文案**：`appVersionName()` 兜底 `1.7.0`；关于文案、系统提示词更新。

验证：Android 9（API 28）x86_64 模拟器，覆盖安装 v1.6.0 → v1.7.0 数据保留；浏览器 13 项交互、对话审批与撤销、历史 / 技能 / 专家弹层、模型库页、七牛云预设字段填充、强制停止重开后服务器自动恢复；logcat 无本 App 崩溃。未复测：完整 GGUF 下载加载对话、悬浮球与无障碍保活、ARM 真机、局域网第二设备访问、七牛云真实 Key 在 App 内对话（免费模型曾返回 429 `free_campaign_global_limit`）。

## v1.6.0（2026-12-28）· 修复模型删除 + 对话过程可见 + 内置服务器 + HTML 预览

版本号 1.5.0 → 1.6.0（versionCode 7 → 8），同签名，可直接覆盖升级。

### 修复

1. **模型详情弹层里「删不掉」**：`ModelHub.confirmDeleteDl()` 原来用 Activity Context 建 `AlertDialog`，被底部详情弹层整层盖住 → 新增 `confirmDeleteDl(r, Dialog host)`，用弹层自己的 `host.getContext()` 创建确认框，显示在最上层。
2. **删除前不释放已加载的模型**：`LocalEngine` 新增 `closeIfLoaded(File)` / `isFileLoaded(File)`，`ModelHub.deleteDlFiles()` 在删 `.gguf` / `.part` 前先释放对应 llama 句柄。
3. **删除失败仍提示「已删除」并删记录**：现在校验 `File.delete()` 后文件是否仍存在，失败 toast「删除失败：模型文件仍被占用，请先停止对话生成后重试」并保留记录。
4. **删掉当前选用的本地模型后对话页不刷新**：`ModelHub.Listener` 新增 `onLocalSelectionCleared()`，`MainActivity` 清 `localModelKey`、刷新顶部药丸，空闲时重绘对话页回退在线模型。
5. **暂停任务删除后 `.part` 残留**：同一 `deleteDlFiles()` 同时删文件与 `.part` 并校验。
6. **对话没有过程**：思考框生成中自动展开并实时输出、结束后收起为「已深度思考 · 用时 X 秒」并记住手动展开状态；新增阶段状态行（每秒刷新）、底部「模型 · 用时 · 输出 N tokens（共 M）· 操作步数」统计、工具卡「第 N 步」序号。
7. **OpenAI 接入不标准**：解析流式 `usage`（含 `choices: []` 尾块）与 `finish_reason`，兼容 `content` 数组；按服务商白名单（DeepSeek / 通义千问 / Kimi / 硅基流动 / OpenAI）发送 `stream_options.include_usage`。
8. **HTML 只能看源码**：`openPreview()` 的 HTML 分支接入系统 WebView，新增「预览 / 源码」切换，支持 JS 交互，关闭弹层 / Activity 销毁时停止加载并销毁 WebView。

### 新增

1. **内置 HTTP 服务器 `LocalServer.java`**：纯 Java `ServerSocket`，默认 `127.0.0.1:8080` 起（被占用自动换到 8099），可选局域网绑定 `0.0.0.0`；只允许 GET / HEAD，支持 `index.html` 优先、中文卡片式目录浏览、Range 206/416、302 补斜杠、404/405/403、MIME、中文与空格文件名，`getCanonicalPath` 校验防目录穿越；`srv_on` / `srv_port` / `srv_lan` 持久化，重开 App 自动恢复。
2. **文件页「内置服务器」卡片**：启动 / 停止、状态徽标「● 运行中 · 端口 N」、本机地址与复制、浏览器打开、允许局域网访问开关与橙色安全提示。
3. **HTML 渲染预览**：服务器运行时 `loadUrl(本机地址 + 编码路径)`，未启动时 `loadDataWithBaseURL`。
4. **`Data.Msg` 过程字段**：`startedAt / endedAt / promptTokens / completionTokens / totalTokens / hasUsage / finishReason / model` 并持久化（兼容旧记录）。
5. **mock_llm.py**：新增 `慢思考` / `deepthink` 慢思考分支，按 `stream_options.include_usage` 在流末尾返回 usage 块。

验证：Android 9（API 28）x86_64 模拟器实测：模型删除 3 个入口（已下载卡片删当前选用 / 删暂停任务 / 详情弹层删已下载模型）、思考框自动展开与统计、3 步工具逐次审批、内置服务器 14 项 curl 行为、HTML 渲染与 JS 交互、重启自动恢复、Markdown 预览与最近改动回归。未复测：删除正被 llama 引擎加载的模型、局域网第二设备访问、真实大文件重新下载、ARM 真机。

## v1.5.0（2026-12-27）· 对话主页接入本地模型

版本号 1.4.1 → 1.5.0（versionCode 6 → 7），同签名，可直接覆盖升级。

新增：

1. 「对话」页顶部新增「模型」药丸（与「专家」「技能」并排，可横向滑动）：在线显示「模型 · deepseek-chat」，本地显示加粗深描边的「本地 · qwen2.5-0.5b」；点开「选择对话模型」弹层即可在已下载的本地 GGUF 模型与在线 API 之间一键切换（向量 / 嵌入模型自动过滤，空态有「去模型库下载 →」）。
2. 主页本地模型对话：选中本地模型后，欢迎页提示「本地模型离线对话，不联网也能聊」并换成 4 条本地文本建议；发送消息直接用手机 CPU 跑 llama.cpp 流式生成（约 80ms 节流），写入会话历史并落盘，可随时点 ■ 停止；生成中不允许切换模型 / 新建 / 切换 / 删除对话。
3. 模型页入口：「已下载」卡片新增黑底「在对话中使用」+ 绿色「已完成」+ 描边「本地对话」；模型详情弹层完成态按钮改为「在对话中使用（离线）」；删除当前选中的本地模型会自动清空选择并回退在线模型。
4. 新增 `LocalEngine`（全 App 共享的单线程本地推理队列 + 单模型缓存）、`LocalAgent`（主页本地运行器：system 提示词含专家角色并过滤工具类提示行、最近 10 条历史、最多 512 新 token）、`ChatModelSheet`（选择对话模型弹层）；`LocalChat` 重构为共享 `LocalEngine` 并保留 `inNative` 防误停保护。

修复：

1. `Data.Msg.toJson()` 漏存 `streaming` 字段：生成中被系统杀掉 / 强退后重开是一条空白回复 → 现在重开显示「回复被中断（应用已重启），可点击重试。」+ 重试按钮；中断前已有部分内容则保留并标记为已停止。
2. 本地模型短名过长把第三颗「技能」药丸挤出屏幕 → `localChipName()` 在 `-instruct` 处截断成 `qwen2.5-0.5b`。
3. 离线弹层与主页共用引擎后，关闭弹层可能误停主页正在生成 / 排队的本地任务 → `inNative` 标记只在自身推理时调用引擎停止。

验证：Android 9（API 28）x86_64 模拟器：覆盖安装数据保留、主页本地完整回复 OK、飞行模式下离线回复 YES、生成中 kill -9 后显示中断重试卡、重试后点停止（空回复移除）、切回在线 API（mock）回复「连接成功」、离线弹层回归。未复测：详情弹层「在对话中使用（离线）」（模拟器拉取魔搭文件列表证书报错）、删除当前模型回退在线（仅代码走查）。

## v1.4.1（2026-12-27）· Bug 修复

只做排查与修复，不新增功能；版本号 1.4.0 → 1.4.1（versionCode 5 → 6），同签名，可直接覆盖升级。

1. 悬浮球关闭后，前台服务常驻通知没有撤销 → `onDestroy` 中 `stopForeground(true)` + `cancel(1001)`。
2. 空闲时通知栏也显示无意义的「停止任务」 → 仅看视频任务运行中才添加该动作。
3. 设置页「专家与技能 → 管理」切换专家后，底层卡片仍显示旧专家 → 回调改为同时刷新对话页与设置页。
4. 设置页每次刷新会把滚动位置弹回顶部 → 重建前记录 `scrollY`，重建后恢复。
5. 无障碍延迟连接 / 中途断开后设置页状态不更新 → 监听连接状态变化，在设置页时自动刷新。
6. 悬浮窗被系统拦截时仍显示悬浮球「已开启」 → `addBall()` 返回 boolean，失败不注册监听并立即停止服务。
7. 关闭再打开悬浮球，面板残留上次「已完成（共 N 个）」 → 新增 `resetWatchStateIfIdle()`，启动时若空闲即清零。
8. 看视频途中无障碍被关闭，仍把数量计完并显示「已完成」 → 每次上滑前检查服务、失败重试一次后抛错中止，状态显示「已中止：…（已完成 N 个）」。
9. 快速连点「看视频 ×3 / ×5」可能同时跑两个任务 → 新增 `claimWatch()` / `runWatch()`，在调用线程同步占位，`startQuickWatch()` 返回 boolean。
10. 「QQ 音乐」「微信读书」「抖音极速版」被别名误判成 QQ / 微信 / 抖音 → 匹配顺序改为包名精确 → 应用名精确 → 应用名包含 → 别名 → 包名包含，别名收窄为精确词。
11. 看视频审批卡标题用用户原始口语而非解析后的应用名 → 标题与摘要改用解析后的应用名与数量。
12. `openApp` 失败时自动任务状态残留旧的总数 / 标签 → 每次 `claimWatch()` 重置 done / total / label，区分「启动失败」与「已中止」。

验证：Android 9（API 28）x86_64 模拟器完整回归（专家切换即时刷新、悬浮球开关与通知增删、看视频 ×3 完成、×5 中途停止、看视频途中关无障碍如实报「已中止」、多步文件改动 3 次审批）。

## v1.4.0（2026-12-27）· 专家、Skill、悬浮球与手机控制

- 专家系统：8 位内置专家，各有专属系统提示词与建议提问，对话页顶部药丸随时切换。
- Skill 系统：7 个内置 Skill（周报 Word、番茄钟网页、待办清单、文件整理、精读总结、单文件网页、自动看视频）+ 自定义 Skill 新建 / 编辑 / 删除 / 开关；启用的 Skill 与当前专家会写入系统提示词。
- 悬浮球 + 悬浮控制面板：46dp「掌」字小球可拖动、吸边；面板含回到对话 / 停止任务 / 看视频 ×3 / ×5 / 关闭悬浮球；前台服务 + 常驻通知。
- 无障碍服务 + 手机控制工具：`phone_status`、`phone_screen`、`phone_open_app`、`phone_tap`、`phone_swipe`、`phone_back`、`phone_home`、`phone_watch_videos`（修改类工具必须先经审批卡允许）。
- 划掉后台任务不停：前台服务 + START_STICKY + `stopWithTask=false` + `onTaskRemoved` 定时兜底重启，无障碍服务同进程。
- 设置页新增「专家与技能」「手机控制（悬浮窗 · 无障碍）」两张卡片。

## v1.3.0 · 本地 GGUF 离线推理

- 内置 llama.cpp（b4500）JNI 推理库（x86_64 + arm64-v8a），支持本地 GGUF 文本对话模型流式生成。
- 「模型」页模型库 + 「本地对话」底部弹层；加载、生成、停止与多轮上下文。

## v1.2.0 · 模型库与下载

- 内置精选模型目录、分类浏览、Hugging Face 搜索、仓库文件列表与 GGUF 校验。
- 模型下载管理：断点续传、暂停、删除与下载记录。

## v1.1.0 · 纯原生 UI 重写

- 全部界面改为 Java + Android 系统控件，移除 WebView 套壳与 HTML 页面，中性近黑 / 浅灰视觉。

## v1.0.0 · 首个版本

- 「掌上Agent」雏形：对话 + 工具调用 + 文件审批与撤销。
