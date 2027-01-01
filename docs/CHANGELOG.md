# 更新日志

## v1.16.0（2027-01-01）· 悬浮窗工作状态 · 真正手机控制

版本号 1.15.0 → 1.16.0（versionCode 21 → 22），同签名，可直接覆盖升级，数据保留。回应「在悬浮窗加入模型是否正在工作」与「它还是不能控制手机」。

### 新增 / 修复

- **悬浮窗工作状态中枢**：`AgentHub` 新增 `WorkListener / beginWork / workPhase / workTool / endWork / isWorking`，记录阶段、模型、步骤、开始/结束时间、耗时与摘要；`Agent` 每步上报 `request / thinking / writing / retry / preparing / approval / running_tool / tool_done`；`LocalAgent` 上报 `local_loading / local_thinking`。
- **小肥鱼/大肥鱼工作环**：`FatFishView` 新增 `working` 状态——蓝色旋转工作环、摆动加快、眨眼变勤、无障碍描述「AI 正在工作」；与看视频绿环、待审批橙色 `!` 区分。
- **面板与通知栏状态**：`OverlayService` 每秒刷新；面板「● AI 正在工作 · 阶段 / 模型 · 第 N 步 · 已用 N 秒」，通知「AI 正在工作：阶段 · 模型 · 已用 N 秒」；停止任务同时中止对话与看视频；结束后显示 `✓ 任务完成` / `■ 已停止` + 用时 8 秒后恢复空闲；新增中英双语工作状态。
- **手机控制链路**：`PhoneBridge` 记录 launcher activity 与 `lastTargetScreen`；`phone_open_app` 显式 Component + 优先无障碍服务上下文启动 + 等待最多 6 秒确认前台 + 超时真实报错；`guardOwnForeground` 防误点自家聊天页；`phone_tap` 的 `index` 在自家前台先试后台无障碍 `ACTION_CLICK`；手势前后悬浮窗加/去 `FLAG_NOT_TOUCHABLE`；`maybeRestoreTargetScreen` 从对话页批准后切回目标应用；`noteAfterAction` 记录每次手机工具后的前台包名；`selfTest()` 只读自检；`phone_status` 区分「已勾选但服务未连接」。
- **审批面板**：`OverlayService` 面板「允许执行」改为 `afterTouch 90ms → hidePanel() → ApprovalCenter.decide()`；通知栏审批允许同样先收起面板；无障碍提示可点击打开系统无障碍设置。
- **对话与设置**：`MainActivity` 设置页区分「未开启 / 已勾选但未连接 / 已开启」，新增「检测手机控制」；本地离线模型遇到手机控制指令直接提示切回在线模型；`Lang` 补齐 v1.16 工作状态、手机控制提示与说明的中英文案。
- **版本**：`AndroidManifest.xml` versionCode 22 / versionName 1.16.0；`build.sh` 默认输出 `掌上Agent-v1.16.0.apk`；新增 `test/mock_llm_v1160.py`（端口 8770：`t16work / t16quick / t16phone / t16badown`）。

### 验证（最终包 · Android 7.0 API 24 x86_64 模拟器 540×960 @240dpi + mock 8770）

| 测试项 | 结果 |
|---|---|
| 覆盖安装 / 启动 | 通过：`adb install -r 掌上Agent-v1.16.0.apk` Success；versionCode 22 / 1.16.0；设置与无障碍保留并自动重连 |
| 开启悬浮窗 | 通过：设置页点「开启」→ 大肥鱼悬浮球出现，前台服务通知出现 |
| 手机控制自检 | 通过：「无障碍已连接，读屏正常：当前 com.zhangshang.agent（掌上Agent），读到 29 个节点，可执行点击 / 长按 / 输入 / 滑动。」 |
| 工作状态（中文） | 通过：通知栏「AI 正在工作：正在生成回复… · mock-agent · 已用 16 秒」；面板蓝环 +「● AI 正在工作 · 正在生成回复… / 模型 mock-agent · 第 1 步 · 已用 35 秒」 |
| 停止任务与结束状态 | 通过：面板点「停止任务」→ 对话「已停止生成」，面板「■ 已停止 · 用时 28 秒 / 大肥鱼空闲中」，按钮置灰；完成后通知曾显示「✓ 任务完成 · 已用 1 秒」 |
| 审批显示在小浮窗 | 通过：`t16phone` 申请「打开应用 · 设置」时小鱼橙 `!`，面板「AI 请求你的允许 · 待确认」、包名 `com.android.settings`、拒绝 / 允许执行 |
| 真实手机控制 `t16phone` | 通过：允许后前台 `com.android.settings/.Settings`；自动弹出第二步「点击屏幕 · 文字 [Wi-Fi]」→ 允许 → 前台 `Settings$WifiSettingsActivity`；读屏 7 个节点（On/ON 开关）；`phone_wait` 0.3 秒命中 |
| 手势穿透 | 通过：面板部分遮挡 Wi-Fi 行时允许，面板先收起，无障碍点击命中并进入 Wi-Fi 设置页 |
| 英文工作状态（最终包） | 通过：通知栏「AI is working: Thinking… · mock-agent · Elapsed 3s」；面板「● AI is working · Generating reply… / Model mock-agent · Step 1 · Elapsed 28s」；停止后「■ Stopped · took 51s / Big Fat Fish is idle」 |

- 如实说明：真机厂商系统（HyperOS / ColorOS / OriginOS / HarmonyOS 等）未逐台验证；`t16badown`（无悬浮球时对话页批准后自动切回目标 App 再点击）本轮未单独复跑；本地 GGUF 模型本轮未下载复测；全部测试由本地 mock 与测试 Key `test-key-ok-123456` 驱动，未使用真实 API Key。

### 包体

- 安装包：`掌上Agent-v1.16.0.apk`，8,572,568 字节，SHA-256 `f1b42cbd649e85186817c72345ec95dfc7ccb17f190295a173adf14abe9aecb4`，versionCode 22 / versionName 1.16.0。
- 源码包：`掌上Agent-v1.16.0-源码.zip`，3,455,618 字节，SHA-256 `b5458c5d90874ca7440bf89b8c61254d25e2fe7214ec3c767f350a7bd6b4a6d3`（含 keystore）。
- 下载页：https://aka.doubaocdn.com/s/DB6wUdaz6j · APK 直链：https://aka.doubaocdn.com/s/lzLvKH6kIJ · 源码直链：https://aka.doubaocdn.com/s/dmKgShJCdk · 测试报告：https://aka.doubaocdn.com/s/Nc2KdumuLa · 使用说明：https://aka.doubaocdn.com/s/7OmxxP5TF5

## v1.15.0（2027-01-01）· 后台任务不中断 · 402 误报修正

版本号 1.14.0 → 1.15.0（versionCode 20 → 21），同签名，可直接覆盖升级，数据保留。回应「后台启动的时候会断掉，并且告诉我余额不够，但余额其实够」。

### 根因

1. **切后台任务断掉**：旧版 `MainActivity.onDestroy()` 无条件调用 `agent.abort()` / `localAgent.abort()` / `agent.detach()`，切后台、退出界面或系统回收 Activity 都会直接打断任务；对话任务没有独立前台保活服务。
2. **余额够却报余额不够**：旧版把所有 HTTP 402 固定翻译为「账户余额不足（402）」；同时七牛云 Conatus 免费模型活动已于 2026-12-31 23:59 结束（官方活动页），到期后继续调用 `qiniu/conatus-free` 会被拒绝（常见 402，即使有余额）；七牛账单 / 资源包 / 请求计量还有约 15 分钟延迟。

### 新增

- `AgentHub.java`：进程级会话中枢，持有 `chats / Agent / LocalAgent`；Activity 不在时自动 `persist()`（后台流式每 2.5 秒落盘一次）；任务结束自动停止保活服务。
- `TaskKeepAliveService.java`：前台保活服务（通道 `zs_task_keepalive`，通知 ID `0x5A02`，动作 `STOP_TASK`）。通知「掌上Agent · 后台任务 / AI 正在后台执行任务，点按回到对话」+「停止任务」；待审批时通知更新为「掌上Agent · 等待你的允许」。
- `test/mock_llm_v1150.py`：本地 mock（端口 8769）：`t12think / t12retry / t12err402 / t12free / t12bg / t12tool / t12phone` 与 `/v1/models`。

### 修改

- `MainActivity.java`：`onDestroy` 只 `AgentHub.detach(this)`，不再 abort agent、不再停内置服务器；对话任务启动后 `TaskKeepAliveService.start(this)`。
- `Agent.java` / `NetClient.java`：发请求前拦截 `conatus-free` 并给出到期说明；HTTP 402 改「服务商拒绝计费请求（402）」并附七牛 15 分钟延迟 / 资源包 / Key 限额提示；402 默认不重试；网络错误 / 429 / 5xx 自动重试最多 2 次（共 3 次请求）。
- `Data.java`：七牛预设移除 `qiniu/conatus-free`，改为 `deepseek-v3.1 / qwen3-max / glm-4.5`。
- `Lang.java` / `AndroidManifest.xml` / `build.sh`：补齐中英文案；versionCode 21 / versionName 1.15.0；默认输出 `掌上Agent-v1.15.0.apk`。

### 验证（最终包 · Android 7.0 API 24 x86_64 模拟器 540×960）

| 测试项 | 结果 |
|---|---|
| 覆盖安装 / 启动 / 设置保留 | 通过：`adb install -r` Success，进程存活 |
| 查询可用模型 | 通过：GET `/v1/models` 200，弹层列出 4 个模型并可搜索选择 |
| 思考过程 `t12think` | 通过：仅 1 次请求；「已深度思考 · 用时 2.9 秒（点击展开）」 |
| 503 自动重试 `t12retry` | 通过：前两次 503、第 3 次成功（counts=3）；UI 显示重试成功，用时 7.3 秒 |
| 402 说明 `t12err402` | 通过：仅 1 次请求；「服务商拒绝计费请求（402）」+「402 不一定代表账户没钱」；七牛附 15 分钟延迟提示 |
| Conatus 到期拦截 `t12free` | 通过：mock 收到 0 次请求；直接提示活动已结束并指引改选付费模型或换服务商 |
| 切后台续跑 `t12bg` | 通过：退出 Activity 后 PID 存活、保活服务前台；最终 `len=960 / error=None / finishReason=stop`；重开显示完整回复 |
| 后台审批恢复 `t12tool` | 通过：退后台后 `toolCall=write_file pending`；重开允许后 mock 记录 `ok:true action:overwritten bytes:105` |
| 后台待审批通知 / 停止任务 | 通过：通知显示「等待你的允许」；流式期间触发 `STOP_TASK` 后 `stopped=True len=180` |
| 内置服务器 / 浏览器 / HTML 预览 | 通过：退出 Activity 后仍 200；HTML 按钮 JS 生效；文件页最近改动 2 条可撤销 |
| 手机控制 `t12phone` | 通过（重启模拟器恢复无障碍绑定后）：`phone_status` 已连接；`phone_screen` 读出 28 个可见节点 |

- 如实说明：首次 `t12phone` 遇到模拟器无障碍绑定 `DEAD`，`adb reboot` 后恢复并通过；v1.14.0 的 9 个完整操控场景本轮未全部重跑；本地 GGUF 推理本轮未重跑；所有测试由本地 mock 与测试 Key 驱动。

### 包体

- 安装包：`掌上Agent-v1.15.0.apk`，8,560,280 字节，SHA-256 `6816d2d03117c5a85c5d6b77c2e19c3957468dbaa013ee9575e7a147108c7231`，versionCode 21 / versionName 1.15.0。
- 源码包：`掌上Agent-v1.15.0-源码.zip`，3,437,416 字节，SHA-256 `e7c708a2498d8805edf68eef247b9286a5c8ee4d82bc0e5b138040a763538de6`（含 keystore）。
- 下载页：https://aka.doubaocdn.com/s/3bhHbVGLvW · APK 直链：https://aka.doubaocdn.com/s/TDVUDbCveg · 源码直链：https://aka.doubaocdn.com/s/iMWTjLrM3N · 测试报告：https://aka.doubaocdn.com/s/DOFJ2TVJUy · 使用说明：https://aka.doubaocdn.com/s/OtdhpwJUyM

## v1.14.0（2027-01-01）· 真实手机操控：点击 · 长按 · 输入 · 滑动 · 多任务

版本号 1.13.1 → 1.14.0（versionCode 19 → 20），同签名。回应「加入它能点击东西，并且能实现真正的操控」：`phone_screen / phone_wait / phone_open_app / phone_tap / phone_long_press / phone_input / phone_swipe / phone_recents / phone_notifications` 等工具经允许后真实操作，并修复 `Wi‑Fi` 非断行连字符匹配、审批卡被输入栏挡住、输入 / 追加 / 提交兼容性与中英文案。9 个场景全部通过（`t11tap / t11index / t11coord / t11input / t11long / t11swipe / t11recents / t11wait / t11bad`）。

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
