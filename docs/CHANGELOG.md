# 更新日志

## v1.15.0（2027-01-01）· 后台任务不中断 · 402 误报修正

版本号 1.14.0 → 1.15.0（versionCode 20 → 21），同签名，可直接覆盖升级，数据保留。回应「后台启动的时候会断掉，并且告诉我余额不够，但余额其实够」。

### 根因

1. **切后台任务断掉**：旧版 `MainActivity.onDestroy()` 无条件调用 `agent.abort()` / `localAgent.abort()` / `agent.detach()`，切后台、退出界面或系统回收 Activity 都会直接打断任务；对话任务没有独立前台保活服务。
2. **余额够却报余额不够**：旧版把所有 HTTP 402 固定翻译为「账户余额不足（402）」；同时七牛云 Conatus 免费模型活动已于 2026-12-31 23:59 结束（官方活动页），到期后继续调用 `qiniu/conatus-free` 会被拒绝（常见 402，即使有余额）；七牛账单 / 资源包 / 请求计量还有约 15 分钟延迟。

### 新增

- `AgentHub.java`：进程级会话中枢，持有 `chats / Agent / LocalAgent`；静态 `PROXY` Host 把流式回调转发给当前 Activity，Activity 不在时自动 `persist()`（后台流式每 2.5 秒落盘一次）；任务结束自动停止保活服务。
- `TaskKeepAliveService.java`：前台保活服务（通道 `zs_task_keepalive`，通知 ID `0x5A02`，动作 `com.zhangshang.agent.action.STOP_TASK`）。通知「掌上Agent · 后台任务 / AI 正在后台执行任务，点按回到对话」+「停止任务」；点击通知打开对话；**待审批时通知更新为「掌上Agent · 等待你的允许 / AI 申请执行操作，点按回到对话允许或拒绝」**。
- `test/mock_llm_v1150.py`：本地 mock（端口 8769）：`t12think / t12retry / t12err402 / t12free / t12bg / t12tool / t12phone` 与 `/v1/models`。

### 修改

- `MainActivity.java`：`onCreate` 用 `AgentHub.attach(this, fs)` 后取共享会话；内置服务器运行中则复用端口；`onDestroy` 只 `AgentHub.detach(this)`，不再 abort agent、不再停内置服务器；对话任务启动成功后 `TaskKeepAliveService.start(this)`。
- `Agent.java`：发请求前拦截任何模型名含 `conatus-free` 的配置并给出到期说明；`NET_MAX_RETRIES=2` 自动重试（最多 3 次请求，间隔 1.5s / 3.5s，可被停止打断，重试前清空临时内容避免重复拼接）；402 改通用说明，七牛另附 15 分钟延迟 / 资源包 / Key 限额提示；402 默认不重试。
- `NetClient.java`：`Listener` 新增带默认实现的 `onError(httpCode, message, retryable)`；新增 `ApiException`；`friendlyHttp(402)` 改为「服务商拒绝计费请求（402）」；429 区分额度不足 / 限频；HTTP 错误与 SSE / 非流式 error 统一结构化。
- `LocalAgent.java`：`host` 改为 `volatile` 并新增 `setHost()`。
- `Data.java`：七牛预设移除 `qiniu/conatus-free`，改为 `deepseek-v3.1 / qwen3-max / glm-4.5`。
- `Lang.java`：402 新文案、后台通知、等待允许、Conatus 到期说明等中英文案。
- `AndroidManifest.xml`：versionCode 21 / versionName 1.15.0；`MainActivity` 改 `singleTop`；注册 `TaskKeepAliveService`（exported=false、`foregroundServiceType="specialUse"`、`stopWithTask="false"`、special use property）。
- `build.sh`：默认输出 `掌上Agent-v1.15.0.apk`。

### 验证（最终包 · Android 7.0 API 24 x86_64 模拟器 540×960）

| 测试项 | 结果 |
|---|---|
| 覆盖安装 / 启动 / 设置保留 | 通过：`adb install -r` Success，进程存活 |
| 查询可用模型 | 通过：GET `/v1/models` 200，弹层列出 4 个模型并可搜索选择 |
| 思考过程 `t12think` | 通过：仅 1 次请求；「已深度思考 · 用时 2.9 秒（点击展开）」，展开显示 reasoning 原文 |
| 503 自动重试 `t12retry` | 通过：前两次 503、第 3 次成功（counts=3）；UI 显示重试成功，用时 7.3 秒，无错误卡 |
| 402 说明 `t12err402` | 通过：仅 1 次请求；「服务商拒绝计费请求（402）」+「402 不一定代表账户没钱」；七牛服务商附 15 分钟延迟 / 资源包 / Key 限额提示 |
| Conatus 到期拦截 `t12free` | 通过：mock 收到 0 次请求；显示活动已于 2026-12-31 23:59 结束、常见 402（即使有余额），并指引到设置查询可用模型改选付费模型或换服务商 |
| 切后台续跑 `t12bg` | 通过：按两次 BACK 退出 Activity（destroy），Launcher 在前台、PID 存活、`TaskKeepAliveService isForeground=true`；中途 prefs `streaming=True len=440`；最终 `len=960 / error=None / finishReason=stop`；重开显示完整回复 |
| 后台审批恢复 `t12tool` | 通过：退后台后 `toolCall=write_file pending`；重开显示「覆盖已有文件 · 79 B → 105 B」，允许后 mock 记录 `ok:true action:overwritten bytes:105` |
| 后台待审批通知 | 通过：通知栏显示「掌上Agent · 等待你的允许 / AI 申请执行操作，点按回到对话允许或拒绝」，保留「停止任务」 |
| 通知栏「停止任务」 | 通过：流式期间触发 `STOP_TASK`：服务停止、无 done 日志；prefs `stopped=True len=180 finish=stop err=None` |
| 内置服务器 | 通过：监听 `127.0.0.1:8080`；退出 Activity 后 PID 存活、GET `/` 仍 200 / 2269B；GET 工作区文件 200 |
| 内置浏览器 / HTML 预览 | 通过：打开 `v115-preview.html` 渲染成功；点页面按钮后 JS 生效，文字变为「按钮点击成功」 |
| 文件页 / 最近改动 | 通过：服务器运行中、文件列表、最近改动 2 条并带撤销按钮 |
| 手机控制 `t12phone` | 通过（重启模拟器恢复无障碍绑定后）：`phone_status` 已连接 / 前台应用 / 540×888 / 操作列表完整；`phone_screen` 读出 28 个可见节点 |

- 如实说明：首次 `t12phone` 时模拟器无障碍绑定为 `DEAD`（系统设置页显示 On、`dumpsys accessibility` 的 services 为空、本 App 无 crash），判断为多次覆盖安装 / 强停后的 Android 7.0 模拟器系统状态；`adb reboot` 后无障碍自动重连并通过。
- v1.14.0 的 9 个完整操控场景本轮未全部重跑（`PhoneBridge.java / Tools.java / AgentAccessibilityService.java` 未改动）；本地 GGUF 推理本轮未重跑（多次重置后模拟器模型目录为空，本地推理代码未改）。
- 所有测试由本地 mock 与测试 Key `test-key-ok` 驱动，未使用真实付费 Key；未在真机品牌系统逐台验证。
- 七牛 Conatus 截止时间依据官方活动页（2026-12-31 23:59），如服务商后续调整以官方页面为准。

### 包体

- 安装包：`掌上Agent-v1.15.0.apk`，8,560,280 字节，SHA-256 `6816d2d03117c5a85c5d6b77c2e19c3957468dbaa013ee9575e7a147108c7231`，versionCode 21 / versionName 1.15.0。
- 源码包：`掌上Agent-v1.15.0-源码.zip`，3,437,416 字节，SHA-256 `e7c708a2498d8805edf68eef247b9286a5c8ee4d82bc0e5b138040a763538de6`（含 keystore）。
- 下载页：https://aka.doubaocdn.com/s/3bhHbVGLvW · APK 直链：https://aka.doubaocdn.com/s/TDVUDbCveg · 源码直链：https://aka.doubaocdn.com/s/iMWTjLrM3N · 测试报告：https://aka.doubaocdn.com/s/DOFJ2TVJUy · 使用说明：https://aka.doubaocdn.com/s/OtdhpwJUyM

## v1.14.0（2027-01-01）· 真实手机操控：点击 · 长按 · 输入 · 滑动 · 多任务

版本号 1.13.1 → 1.14.0（versionCode 19 → 20），同签名，可直接覆盖升级，数据保留。回应「加入它能点击东西，并且能实现真正的操控」：AI 不再只是聊天、看屏幕或假装点击，而是**经用户点「允许执行」后真实操作手机**，并在操作后读屏或等待验证。

### 新增工具

- `phone_screen`（只读）：当前应用、屏幕尺寸、最多 120 个节点；节点带 `[可点击][输入框][已勾选][已聚焦][已禁用][密码框][可长按]`、文字/描述/提示、中心坐标、边距与 `#编号`。
- `phone_wait`（只读）：按 `seconds` 等待，或按 `text` / `app` + `timeout` 轮询等待文字出现 / App 到前台；超时返回普通提示。
- `phone_open_app`：按应用名打开，等目标包到前台后返回 `foreground`。
- `phone_tap`：按文字（NFKC + 去空格/连字符/破折号/下划线归一化）、`index` 或 `x+y` 点击；优先无障碍 `ACTION_CLICK`，不可点击时回退手势坐标；先在目标 App / 上次节点 / 其他无障碍窗口找目标。
- `phone_long_press`：按 `index / text / x+y` 长按，`duration` 300–3000ms（默认 650ms）。
- `phone_input`：`value` 为内容；默认已聚焦/首个输入框，可用 `index / hint` 定位；`append=true` 追加、`submit=true` 提交（Android 11+ 用 `ACTION_IME_ENTER`，旧系统明确提示）；`ACTION_SET_TEXT` 失败用剪贴板 `ACTION_PASTE` 兜底；拒绝密码框。
- `phone_swipe`：支持 `direction` 上下左右（`times` 1–10）或 `x1/y1/x2/y2` 精确滑动 + `duration`（50–3000ms）。
- `phone_recents` / `phone_notifications`：打开最近任务 / 拉下通知栏。
- 新增内置 Skill「手机操控」（`sk_phone_control`），更新系统提示词与自动看视频 Skill。

### 审批与恢复

- 只有 `phone_status / phone_screen / phone_wait` 为只读无需批准；所有会改动屏幕或输入的操作先弹审批，对话页 / 小肥鱼悬浮面板 / 通知栏任一允许或拒绝均同步生效。
- `prepareForAction()` + `maybeRestoreTargetScreen()`：若无悬浮球且审批卡在对话页，用户点允许后自动把上次读屏的 App 切回前台并刷新节点再执行，避免在聊天记录上误点。
- 无障碍配置开启 `flagRetrieveInteractiveWindows`；`AgentAccessibilityService` 记录 `TYPE_WINDOW_STATE_CHANGED` 的包名到 `PhoneBridge.noteForeground`。

### 修复

1. **系统设置里点不到 `Wi-Fi`（高）**：系统文字是 `Wi‑Fi`（U+2011 非断行连字符），请求是 ASCII 连字符；新增 `normKey()` NFKC + 去空格/连字符/破折号/下划线后匹配。实测成功打开 Wi‑Fi 设置页。
2. **无悬浮球时在对话页允许后仍点不到上方 App 的控件（高）**：审批后 App 回到前台，无障碍根节点变成聊天界面；现在恢复目标 App 到前台、刷新节点，并在目标 App / 上次节点 / 其他窗口查找，支持后台 `ACTION_CLICK`。最终包关闭悬浮球实测通过。
3. **新审批卡被输入栏挡住，看不到「允许执行」（中）**：`scrollToBottom()` 增加 `OnGlobalLayoutListener` + 120ms 延迟补滚，等新卡片布局完成后再滚到底。最终包实测无需手动滚动即可看到完整卡片与允许按钮。
4. **输入文字 / 追加 / 提交兼容性（中）**：`ACTION_SET_TEXT` + 剪贴板兜底、自动聚焦、输入框定位、密码框检查、`append` / `submit`。实测输入 `bluetooth` 再追加 ` x` 显示 `bluetooth x`。
5. **新工具中英文与设置页说明缺失（低）**：`Lang.java` 新增 `长按屏幕 / 输入文字 / 最近任务 / 通知栏 / 等待屏幕响应 / 手机操控` 与两段说明翻译；设置页更新无障碍副标题并新增「真实操控」说明段。

### 验证

- Android 7.0（API 24）x86_64 模拟器 540×960，本地 mock `test/mock_llm_v1140.py 8768` 驱动 9 个场景全部通过（`t11tap / t11index / t11coord / t11input / t11long / t11swipe / t11recents / t11wait / t11bad`）。
- 覆盖安装 v1.13.1 → v1.14.0 保留设置与聊天记录；versionCode 20 / versionName 1.14.0；签名证书 SHA-256 `262a70ee…60bbf` 与旧版一致。
- 如实说明：操控只在 Android 7.0 API 24 x86_64 模拟器验证，未在真实品牌手机逐台测试；测试由 mock LLM 驱动，未使用真实 API Key；`submit` 在 Android 7–10 返回明确提示；密码框 / 验证码输入被拒绝。

### 包体

- 安装包：`掌上Agent-v1.14.0.apk`，8,556,184 字节，SHA-256 `6756234a527668b97344fbbcd17125dcb3e6bc2049bf413736f52be0982d6a96`，versionCode 20 / versionName 1.14.0。
- 源码包：`掌上Agent-v1.14.0-源码.zip`，3,421,853 字节，SHA-256 `aa1794fc704e619bcd6a49100ccab8af0bfc60ffe61466fdd91e3448b7402083`。
- 下载页：https://aka.doubaocdn.com/s/WHKcUMSgKY · APK 直链：https://aka.doubaocdn.com/s/Dlg9Uoplhp · 源码直链：https://aka.doubaocdn.com/s/czO9mAUgvE · 测试报告：https://aka.doubaocdn.com/s/kwQA2fprxF · 使用说明：https://aka.doubaocdn.com/s/sUwneB1C7p

## v1.13.1（2027-01-01）· 更新功能专项检测：修复官方 API 预设 8 个问题

- 方舟始终思考模型 ID 连字符归一化（`glm-5-4-261123`、`glm-5-3-flash-260828`）；Token Plan 补 `kimi-k2.8-preview`、`minimax-m3.1-flash` 保护；Token Plan Kimi / 方舟 GLM-5.2 与 Kimi 补 `reasoning_content` 回填；Kimi K3 测试连接改发 `max_completion_tokens`；方舟 `/models` 过滤生图 / 视频 / 3D / 音频 / 向量模型；查询模型 / 测试连接切换服务商作废在途回调；非法 `thinkingMode` 归一到 `auto`；TokenHub 备用域名与控制台链接修正。16 项实测通过，见 v1.13.1 测试报告 `https://aka.doubaocdn.com/s/svIwr0FqaA`。

## 更早版本（摘要）

- **v1.13.0**：官方 API 预设——豆包 · 火山方舟 / 腾讯云 Token Plan（WorkBuddy 同源）；思考三档、`encrypted_content` 捕获与持久化、`reasoning_content` 回传、`stream_options.include_usage`；模型弹层键盘与 Key 清空修复。
- **v1.12.0**：控制中心——8 层状态自检、完整 / 配置快照、20 份上限与恢复保护、5 个内置预设、自定义预设与规则、最近动作审计、中英完善。
- **v1.11.2**：AI 请求允许全入口——小肥鱼悬浮面板审批卡、可操作通知、橙色「!」角标、自动弹出与同步清除。
- **v1.11.1**：全量复查修复 12 组问题（`run_shell` stdin、空响应、删除模型、重名保存、下载竞态、弹层遮挡、Key 显示、切语言丢设置等）。
- **v1.11.0**：设置页「查询可用模型」拉取 `/models`，原生底部弹层搜索、选择、当前模型高亮。
- **v1.10.0**：中英界面语言切换（设置 → 语言），约 300 词条 + 规则；修复 10 项界面问题。
- **v1.9.x**：小肥鱼 / 大肥鱼原创悬浮助手、看视频进度环；修复悬浮面板吃手势与 Android 7 首次弹键盘。
- **v1.8.0**：llama.cpp b6000、本地模型加载修复、完整在线思考过程、`run_shell`、`app_control`。
- **v1.7.0**：内置浏览器 Tab、七牛云 AI 预设、修复 13 项。
- **v1.6.0**：修复模型删除确认框被遮挡、思考框自动展开与 tokens / 用时统计、内置 HTTP 服务器与 HTML 预览。
- **v1.5.0**：主页「模型」药丸接入本地 GGUF 离线推理。
- **v1.4.x – v1.0.0**：专家与 Skill、小肥鱼悬浮窗与无障碍手机控制、保活；模型库与 GGUF 下载；纯原生 UI 重写；首个对话 + 工具调用版本。
