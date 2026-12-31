# 更新日志

## v1.11.0（2026-12-31）· 输入 API 后查询可用模型并选择

版本号 1.10.0 → 1.11.0（versionCode 13 → 14），同签名，可直接覆盖升级，数据保留。

### 新增

1. **设置页「查询可用模型」入口**：位于「模型服务」卡片模型名称输入框下方，带说明文字「填好 API 地址与 Key 后，从服务商 /models 接口获取可用模型并直接选择。」；常用模型 chips 保留，仍可手动填写。
2. **`NetClient.fetchModels()`**：后台线程 `GET {Base URL}/models`，`Authorization: Bearer {API Key}`，连接 15 秒 / 读取 30 秒超时；`modelsEndpoint()` 自动去尾 `/`、识别并还原 `/chat/completions` 后缀；只填域名时若 `/models` 返回 404，自动回退尝试 `/v1/models`。
3. **模型列表解析 `ModelInfo`**：兼容 `{data:[{id,...}]}`、`{models:[...]}`、`{result:...}`、`{data:{...}}`、裸数组与字符串数组；字段兼容 `id / model / model_name / name`、`display_name / name / title`、`owned_by / owner / provider / organization`；同 ID 去重补齐，按 ID 不区分大小写排序（最多 3000 条），解析前移除 UTF-8 BOM。
4. **原生底部弹层 `ModelPickerSheet.java`**：标题「选择可用模型」+ 副标题「从 API 获取到 N 个模型 · 点击即可使用」+ 右上关闭；搜索框按模型 ID / 显示名 / 归属实时过滤；每行白卡显示模型 ID 与显示名 · 归属，右侧「选择」；当前模型描边加粗 + 黑底白字「使用中」；无匹配显示「没有匹配的模型」；底部说明列表来自 `/models`。
5. **点选即用**：点击模型关闭弹层，模型名称立即更新且写入本机设置，chips 自动加入该模型，状态栏显示「✓ 已选择模型：xxx」；主页顶部「模型 · xxx」同步，冷启动保持，实测对话请求 `model` 字段与所选一致。
6. **错误处理与中英双语**：400 / 401 / 402 / 403 / 404 / 429 / 5xx、空列表、非 JSON、网络异常均有提示；新增约 25 条词条与正则规则，英文界面显示 Fetch available models / Choose an available model / Fetched N models from the API · tap to use / Select / In use / ✓ Selected model / ✗ Invalid API key or unauthorized (401) 等。

### 边界问题与实现期修复

1. Base URL 填到 `/chat/completions` 或带尾斜杠时直接拼 `/models` 会 404 → `modelsEndpoint()` 统一规范化；实测 `.../v1/chat/completions/` 正确请求 `/v1/models`。
2. 只填域名时实际路径可能是 `/v1/models` → 仅 404 时回退（实测 `GET /models 404` → `GET /v1/models 200`，其他错误不重复请求）。
3. 重复模型与字段差异 → `LinkedHashMap` 去重并合并显示名 / 归属（mock 10 条→9 条）。
4. `data: []` 空列表被当作成功 → 按失败提示「服务商返回了空模型列表，请检查 API 地址是否正确，或手动填写模型名称」。
5. 返回 200 但不是 JSON → 捕获解析异常提示「无法解析模型列表：…」；去除 BOM。
6. 网络失败 / 查询中状态 → 回调必回主线程复位 `fetchBusy` 并恢复按钮；查询中按钮显示「查询中…」且禁用。
7. 未填 Base URL / Key → 分别提示；选择后 `renderSettings()` 重建仍会写入新状态栏；无显示名 / 归属的模型行隐藏副标题；离开设置页的回调只复位状态不操作页面。

### 验证

- **Android 7.0（API 24）x86_64 模拟器，540×960、240dpi，TCG 无硬件加速**，最终构建 APK 覆盖安装成功；`aapt2 dump badging` 为 `versionCode=14 versionName=1.11.0`，minSdk 24 / targetSdk 34，签名证书 SHA-256 与历史版本一致。
- **18 项实测通过**：设置页入口；查询 mock `/v1/models` 返回 10 条去重为 9 条并正确显示字段与排序；搜索 `deepseek` 过滤 2 条、无匹配空状态、清空恢复；当前模型高亮「使用中」；点选 `deepseek-r2` 更新模型名 / chips / 状态并冷启动保持；主页发消息 mock 收到 `model=deepseek-r2` 并返回回复；只填域名回退 `/v1/models`；`/chat/completions/` 规范化；401、空列表、404、Connection refused；Base URL / Key 必填校验；English 设置页 / 弹层 / 错误 / 选择状态；切回中文与最终包复测；全程无本 App FATAL / ANR。
- **如实说明**：未连接真实第三方服务商线上接口实测（本地 Mock 覆盖 OpenAI 标准与变体返回、Bearer 鉴权与错误码）；未在 ARM 真机实测；v1.8.0–v1.10.0 已测功能本轮未逐项重跑。

### 包体

- 安装包：`掌上Agent-v1.11.0.apk`，8,502,936 字节，SHA-256 `4bb534ebbe1daf4c39437afbf89939d448af9864fe72362bf0ee9173707d78b0`，versionCode 14 / versionName 11.11.0。
- 源码包：`掌上Agent-v1.11.0-源码.zip`，3,344,417 字节，SHA-256 `53bea04e9f80bf4d6f58f63b853177be5a3e822f73d023d43704531dc7c60da8`。
- 下载页：https://aka.doubaocdn.com/s/WwVy8K8GON · 测试报告：https://aka.doubaocdn.com/s/THtQwhJU6V · 使用说明：https://aka.doubaocdn.com/s/3biZzV7nlF

## v1.10.0（2026-12-29）· 中英界面语言 + 10 项界面问题自查修复

版本号 1.9.1 → 1.10.0（versionCode 12 → 13），同签名，可直接覆盖升级，数据保留。

### 新增

1. **中英界面语言**：设置页底部新增独立「语言 / Language」卡片，**仅此一处入口，首页不放**；选项为「简体中文」与「English」，默认简体中文；保存在本机 `SharedPreferences: zs_native_v1` → `app_lang`，切换立即生效，冷启动保持。
2. **`Lang.java` 轻量翻译层**：约 300 条精确词条 + 约 60 条正则规则；`Ui.tv()` / `Ui.toast()` 自动翻译，所有原始 `setText` / `setHint` / `AlertDialog` 显式走 `Lang.t()`；`attachBaseContext` 用 `Lang.wrap()` 应用 Locale，系统确认框的 CANCEL / CLEAR 按钮也变英文。
3. **切换后保持设置页原滚动位置**：`recreate()` 重建时由 `onSaveInstanceState` 保存并恢复当前页（`zs_page`）与设置页滚动位置（`zs_settings_scroll`）。
4. **悬浮窗与通知联动**：`OverlayService` 新增 `ACTION_REFRESH_LANG`；语言切换时移除旧面板、按新语言重建面板并刷新通知文案，不重启前台服务。

### 自查发现并修复（10 项界面问题）

1. 英文模式下设置页出现「当前专家：General assistant · 6 skills enabled」——通用规则先于专用规则匹配；专用规则前移并先翻译专家名。
2. 版本行 `v1.10.0 · 原生 Android` 未翻译——新增 `^v(.+) · 原生 Android$` 规则。
3. 设置页「自定义补充要求」输入框 hint 为中文——`makeInput()` 改为 `Lang.t(this, hint)`。
4. 服务商选择对话框列表为中文——逐项 `Lang.t()` 并翻译取消按钮。
5. 悬浮窗通知 / 面板文案未随语言切换——新增 `ACTION_REFRESH_LANG`，通知与面板相关文案全部走 `Lang.t()`。
6. 模型库按钮、下载状态、删除确认、搜索失败等动态文案为中文——包上 `Lang.t()` 并补动态规则。
7. 本地对话状态 / 思考标签为中文——状态与标签接入 `Lang.t()` 并新增 15 条状态规则。
8. 技能步骤 / 专家提示词弹窗标题与 Skill 编辑框 hint 为中文——标题与 hint 显式翻译。
9. 测试连接状态、技能删除确认等动态文本为中文——补 `Lang.t()` 与规则。
10. 切换语言后设置页跳回顶部——`onSaveInstanceState` 保存 / 恢复页面与滚动位置。

开发期另出现一处内部类 `Lang.t(this, …)` 的 Context 类型编译错误，改用外层 `act` / `MainActivity.this` / `dlgCtx` 后编译通过，不进入发布包。

### 验证

- **Android 7.0（API 24）x86_64 模拟器，540×960、240dpi，TCG 无硬件加速**：`adb install -r` 从 v1.9.1 覆盖安装成功；`aapt2 dump badging` 为 `versionCode=13 versionName=1.10.0`，minSdk 24 / targetSdk 34，签名证书指纹与历史版本一致。
- **中文默认**：设置页底部可见独立「语言」卡片（「界面语言」+ 说明 + 简体中文选中 + English）；首页无任何语言入口。
- **切换与持久化**：点 English 后仍停原滚动位置、界面立即英文、冷启动仍英文；切回简体中文并冷启动后恢复中文。
- **逐屏核对英文**：设置页上中下、服务商对话框、对话页、历史空状态、专家 / 技能面板、对话模型弹层、模型库与详情、已下载空状态、文件页、浏览器起始页、清空确认框均为英文。
- **悬浮窗联动**：开启悬浮球后通知与面板英文；悬浮球保持开启时切回简体中文，通知立即变中文、面板重建为中文。
- **稳定性**：多次中↔英切换、冷启动、打开各弹层与悬浮面板全程无本 App FATAL。
- **如实说明**：内置专家 / Skill 提示词正文仍保持中文；未做「看视频任务运行中切换语言」并发实测；未在 ARM 真机实测；v1.8.0 / v1.9.1 已测的对话、思考过程、本地 GGUF、run_shell、app_control、内置浏览器 / 服务器、模型下载删除等本轮未重跑。

### 包体

- 安装包：`掌上Agent-v1.10.0.apk`，8,494,744 字节，SHA-256 `64fe2cbcc2b2808e072586b4c2c9e3e9a175e8477ad5eb63867dfcad60599412`，versionCode 13 / versionName 1.10.0。
- 源码包：`掌上Agent-v1.10.0-源码.zip`，3,336,627 字节，SHA-256 `65d2b6bcd6c36f1077402b09484d5764cde0cb2d1089b8c19a6bf0056b016803`。
- 下载页：https://aka.doubaocdn.com/s/5MrqaBV25D · 测试报告：https://aka.doubaocdn.com/s/BKeg2bkd3c · 使用说明：https://aka.doubaocdn.com/s/q8EuxxjTuK

## v1.9.1（2026-12-29）· 自动看视频全链路修复与实测（3 项修复 + 1 项诊断改进）

版本号 1.9.0 → 1.9.1（versionCode 11 → 12），同签名，可直接覆盖升级，数据保留。

### 修复

1. **自动看视频被自己的悬浮面板吃掉手势（严重、静默失败）**：v1.9.0 从面板点「看视频 ×3 / ×5」后面板不收起，378×~458px 的面板窗口覆盖屏幕中央上滑起点 `(270, 710)`（540×960）；`dispatchGesture` 仍回调完成，日志显示 `swipe up ok`、进度 +1，但触摸被面板窗口消费、底层 App 完全没滚动——假计数，真机同样会中。修复：`OverlayService.quickWatch()` 启动成功后立即 `hidePanel()`；`OverlayService.onPhoneTask()` 在 `active && panelShown` 时自动收起；`PhoneBridge.runWatch()` 每次上滑前 `notifyState()` + `waitOrStop(200)`，确保收起后再派发手势。
2. **看视频途中点开小鱼面板会再次挡住下一次上滑**：`onPhoneTask` 自动收起 + 上滑前通知，使下一次上滑前面板自动收起、任务不中断；面板打开期间「停止任务」仍可正常点击。
3. **Android 7.0 首次启动自动弹软键盘挡住欢迎页**：`MainActivity` 增加 `windowSoftInputMode="stateHidden|adjustResize"`。

### 改进

- `PhoneBridge.dispatchOnMain()` 等待上限 4 秒 → 6 秒，并区分记录 `gesture rejected by system (dispatchGesture=false)`、`gesture cancelled by system`、`gesture callback timeout (dispatched=…)`。

### 验证

- **v1.9.0 复现**（Android 7.0 API 24 x86_64 模拟器，540×960、240dpi，TCG 无硬件加速）：Settings 停在顶部 → 点大肥鱼打开面板 → 点「看视频 ×3」→ 面板仍展开；logcat `swipe up ok`、`watch 1/3`，但上滑前后截图 Settings 完全没动。
- **v1.9.1 修复后**：覆盖安装 Success；点「看视频 ×3」面板立即收起，Settings 从 `Suggestions (2) / Screen lock …` 真实滚动到 `Device / Display …`，logcat `watch 1/3 → 2/3 → 3/3 → watch finished: 自动看视频完成…3 个`，鱼身出现 1/3 绿色进度环；完成后点开面板显示「已完成（共 3 个）」，停止按钮置灰。
- **×5 + 中途停止**：运行到 1/5 时点开面板显示「正在自动看视频 1/5（当前屏幕）/ 正在看第 1/5 个视频」；保持面板打开，第二次上滑前面板自动收起，logcat `watch 2/5` 正常；4/5 时点「停止任务」→ `stopWatch requested` → `watch finished: 已停止自动看视频：完成 4/5 个`，面板「已停止（完成 4/5）」。
- **最终包回归**：重新安装最终包（SHA-256 `36c4e272…46fe2`）后首次启动无软键盘；Settings 复位到顶部再点「看视频 ×3」，4.2 秒后已真实滚动、1/3 绿环正常、logcat `watch 1/3`；全程无本 App FATAL。
- **环境说明**：Android 9（API 28）720×1280 老 AVD 在 TCG 下仍出现系统级 `Input event injection timed out` / `system_server` Watchdog 重启（非本 App 崩溃），完整回归改在更轻量的 Android 7.0 AVD（即 minSdk 最低版本）完成。v1.8.0 / v1.9.0 已测的对话、思考过程、本地 GGUF、run_shell、app_control、内置浏览器 / 浏览器、模型下载删除、专家 / Skill 等未重跑；未在 ARM 真机实测。

### 包体

- 安装包：`掌上Agent-v1.9.1.apk`，8,478,360 字节，SHA-256 `36c4e27245452cd5135dd6a5f7e3112af3746d68985c15fbfb83764a2bd46fe2`，versionCode 12 / versionName 1.9.1。
- 源码包：`掌上Agent-v1.9.1-源码.zip`，3,315,757 字节，SHA-256 `2e3892b5f62851e83fc4db7192f51b1e39598aad0939e95789e67f9ebb66eacc`。
- 下载页：https://aka.doubaocdn.com/s/Jjhm5dPY5i · 测试报告：https://aka.doubaocdn.com/s/6EwcVdXWwz · 使用说明：https://aka.doubaocdn.com/s/XTLeIiB59y

## v1.9.0（2026-12-29）· 小肥鱼 / 大肥鱼悬浮助手 + 浅色悬浮面板重做 + 12 项修复

版本号 1.8.0 → 1.9.0（versionCode 10 → 11），同签名覆盖升级。

- **新增**：`FatFishView.java` 原生 Canvas 原创绘制小肥鱼 / 大肥鱼（60dp 白圆底、渐变蓝身、白肚皮、侧鳍、腮红、眨眼微笑；大肥鱼带喷水呆毛 + 气泡，小肥鱼更紧凑）；252dp 浅色面板（鱼头像、状态卡、形态 chip、回到对话 / 停止任务 / 看视频 ×3 ×5 / 关闭悬浮球）；形态持久化、拖动吸边、面板自适应侧边；看视频鱼身绿色进度环；通知小鱼图标 `ic_fish`、设置页鱼预览、欢迎页鱼吉祥物；动画改为按帧定时省电。
- **修复 12 项**：开启提示早于 `addBall()`、`onDestroy` 后通知回贴、旋转后悬浮鱼出屏 / 面板溢出、连点看视频未检查占位结果、无障碍未开时面板压住设置页、`onTaskRemoved` 与通知动作按钮 Android 12+ 后台启动不稳、切换形态 / 重建窗口触发 SurfaceControl 超时、状态文案不随形态、面板「回到对话」不切页（新增 `onNewIntent`）、首次通知文案不随形态、动画 60fps VSync 空转。
- **验证**：Android 9 x86_64 模拟器覆盖安装及悬浮鱼 / 面板 / 关闭清理 / 划掉后台保活通过；自动看视频 ×3 未完成整段 UI 回归（TCG 手势被拒 + system_server Watchdog 重启），已在 v1.9.1 补齐并修复面板挡手势问题。

## v1.8.0（2026-12-29）· 本地模型修复（llama.cpp b6000）+ 在线思考过程 + 命令/脚本自控 + 9 项修复

版本号 1.7.0 → 1.8.0（versionCode 9 → 10），同签名覆盖升级。

- 本地 GGUF 改用 llama.cpp **b6000** 重编 x86_64 / arm64-v8a（支持 Qwen3 / Gemma 3、arm64 16KB 页对齐），本地对话最大输出 768 token 并接入流式思考过程；修复「下载的本地模型点使用全部加载失败」。
- 在线思考过程兼容 7 种 reasoning 字段、content 数组、SSE 分块与 `<think>` 标签拆分；设置页新增「思考过程：自动 / 开启 / 关闭」。
- 新增 `ShellBridge.java` + `run_shell`（App 沙盒内 `/system/bin/sh`、工作区 cwd、超时 1–120 秒、输出 64KB、审批卡、停止 / 超时清理进程树）与 `AppBridge.java` + `app_control`（切页 / 内置浏览器打开网址 / 启停服务器）。
- 修复 9 项：ThinkSplitter 跨 chunk 标签拆分、自动思考模式对自定义网关 Qwen3 不生效、app_control 卡片只显示「已完成」、切页后键盘遮挡、删除无效的 `new_chat`、停止后 shell 继续跑满超时、Android 9 无 `children` 文件改扫 PPID、杀进程顺序错误导致子进程残留。

## v1.7.0（2026-12-28）· 内置浏览器 + 13 项 bug 修复 + 七牛云 AI 预设

- 新增 `BrowserPage.java`（起始页 / 地址栏与必应搜索 / 进度条 / 后退前进主页刷新 / WebView / 网页下载到 `browser_downloads/` / 原生错误页 / 最近访问）与文件预览「浏览器打开」。
- 设置页新增「七牛云 AI」预设：`https://api.qnaigc.com/v1`，模型 `qiniu/conatus-free`、`deepseek-v3.1`、`qwen3-max`、`glm-4.5`；不内置 Key。
- 修复 13 项：文件移动按 root 名比较、write mode 归一、内置服务器中文目录 302、SSE 长行限制、本地对话连续 user / 停止后仍推理 / 历史不交替、模型下载任务并发、预览异步串台、局域网开关失败状态、悬浮球启动异常、地址栏聚焦全选 / 下载后进度卡住、版本兜底。

## v1.6.0（2026-12-28）· 修复模型删除 + 对话过程可见 + 内置服务器 + HTML 预览

- 修复模型详情删除确认框被底部弹层盖住、删除前释放 llama 引擎并校验删除结果、删除当前模型回退在线、`.part` 残留；删除失败不再误报成功。
- 对话过程：思考框自动展开实时输出、阶段状态行、tokens / 用时 / 步数统计、工具卡步序号；OpenAI 流式 `usage` 与 `finish_reason` 兼容。
- 新增纯 Java 内置 HTTP 服务器 `LocalServer.java`（默认 127.0.0.1:8080、支持 Range / 目录浏览 / 中文文件名 / 防目录穿越、重启自动恢复）与 HTML 渲染预览（预览 / 源码切换、JS 交互）。

## v1.5.0（2026-12-27）· 对话主页接入本地模型

- 对话页顶部「模型」药丸可在在线 API 与已下载本地 GGUF 一键切换；主页直接发消息走 llama.cpp 离线流式推理并写入会话；模型页「在对话中使用」入口。
- 新增 `LocalEngine` / `LocalAgent` / `ChatModelSheet`；修复流式中断重开空白回复、模型短名过长挤掉技能药丸、关闭离线弹层误停主页任务。

## v1.4.1（2026-12-27）· Bug 修复

- 关闭悬浮球后撤销通知、空闲时不显示停止按钮、专家切换刷新卡片、设置页保持滚动位置、无障碍状态自动刷新、悬浮窗被拒时不提示已开启、重开面板重置旧任务状态、看视频途中关无障碍如实中止、连点看视频不并发、应用别名误判、审批卡标题用解析后应用名、`openApp` 失败清理状态。

## v1.4.0（2026-12-27）· 专家、Skill、悬浮球与手机控制

- 8 位内置专家 + 7 个内置 Skill（支持自定义新建 / 编辑 / 删除 / 开启），启用内容注入系统提示词。
- 悬浮球 + 悬浮控制面板 + 前台服务通知；无障碍服务 + `phone_*` 工具（打开应用 / 读屏 / 点击 / 滑动 / 返回 / 桌面 / 自动看视频，修改类工具先审批）；`stopWithTask=false` + `onTaskRemoved` 兜底保活。

## v1.3.0 · 本地 GGUF 离线推理

- 内置 llama.cpp（b4500）JNI 推理库（x86_64 + arm64-v8a），模型页 + 本地对话底部弹层，支持加载、生成、停止与多轮上下文。

## v1.2.0 · 模型库与下载

- 精选模型目录、分类浏览、Hugging Face 搜索、仓库文件列表与 GGUF 校验、断点续传下载与删除。

## v1.1.0 · 纯原生 UI 重写

- 全部界面改为 Java + Android 系统控件，移除 WebView 套壳与 HTML 页面，中性近黑 / 浅灰视觉。

## v1.0.0 · 首个版本

- 「掌上Agent」雏形：对话 + 工具调用 + 文件审批与撤销。
