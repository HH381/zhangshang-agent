# 更新日志

## v1.17.0（2027-01-01）· 真截屏进相册 · 真触屏输入 · 对话产物联动清理 · 清理缓存

版本号 1.16.1 → 1.17.0（versionCode 23 → 24），同签名，可直接覆盖升级，数据保留。回应「加入截图功能，要真正触屏、能点、能输入文字，保存相册与工作区产物，删除对话也删除遗留产物，并加入清理缓存、能清理产物释放空间并说明」。

### 新增

- **真正可用的截屏**：新增 `GallerySaver.java`、`ScreenCaptureBus.java`、`ScreenCaptureActivity.java`、`ScreenCaptureService.java`、`ScreenshotManager.java`。`phone_screenshot` 与设置页「立即截屏」同时保存到 `/工作区/屏幕截图/screen_yyyyMMdd_HHmmss_SSS.png` 与系统相册 `Pictures/掌上Agent`；Android 11+ 无障碍 `AccessibilityService.takeScreenshot()` 免授权；Android 7–10 或无障碍未连接走透明 Activity 申请一次屏幕捕捉授权 → 前台服务 `MediaProjection` + `ImageReader` 单帧 PNG，45 秒超时说明原因；API 29+ MediaStore `RELATIVE_PATH=Pictures/掌上Agent` + `IS_PENDING` 免权限，旧系统写公共相册并扫描，设置页新增「授予相册权限」；失败返回明确中文原因（取消 / 不支持 / FLAG_SECURE / 相册失败但工作区已保存）；结果说明路径、截屏方式与产物归属。
- **真实触屏、点击、输入**：`PhoneBridge` 的 `phone_tap`（index / 文字 / x,y 坐标，无障碍点击失败改手势，对话页批准后自动切回目标 App 再执行）、`phone_input` 重写：定位输入框（已聚焦 / 首个可编辑 / index / hint / 屏幕位置 / 文字）→ 拒绝密码框 → 主动聚焦（`ACTION_FOCUS`，必要时手势点中心）→ `ACTION_SET_TEXT` 写入并读回校验 → 失败用剪贴板全选 `ACTION_PASTE` 兜底 → 仍失败报明确错误；支持 append、清空，最多 10000 字符；返回 `method / verified / characters / text / readback / summary`；Android 11+ `submit=true` 用 `ACTION_IME_ENTER`。
- **对话产物归属**：`Data.Artifact` / `Chat.artifacts`，新增 `ArtifactStore.java`；自动登记 `write_file` / `create_docx` 新建文件、`move_file` 路径迁移、`run_shell` 前后快照差异的新建/变更文件、`phone_screenshot` / `phone_screen` 截屏（工作区 + 相册两条）；覆盖用户原有且非本对话新建的文件不登记；旧对话 JSON 兼容。删除对话前确认框动态列出将清理的工作区文件、相册截图、改动备份数量与大小及合计；共享产物保留；确认后同步删除工作区文件、相册截图（含 MediaStore 记录）与备份、修剪空目录，不影响其他对话；删除当前对话后自动新建空对话；历史列表与对话提示显示「产物 N 个（大小）」。
- **存储与缓存**：新增 `StorageManager.java`；文件页「存储与缓存」卡片显示临时缓存、工作区文件（含截图张数）、改动备份、相册截图、已登记产物、可用/总空间与占用说明；「清理缓存」只删内部/外部缓存（可再生成），不动对话/设置/API Key/工作区/备份/相册；「清理产物」删全部登记产物（工作区 + 相册）、清空 `屏幕截图` 目录剩余、兜底清理相册本应用截图、清空备份、清空所有对话产物清单并修剪空目录，保留未登记且不在截图目录中的工作区文件、对话记录、设置与 API Key；确认框列明将删/保留项。
- **Agent 工具**：新增只读 `storage_stats` 与修改类 `clean_storage`（`scope=cache|artifacts`，审批预览 `kind=clean` 说明释放预期与风险）；`run_shell` 快照接入产物登记。
- **Manifest / 兼容**：`FOREGROUND_SERVICE_MEDIA_PROJECTION`、`maxSdkVersion=28` 读写存储、透明 `ScreenCaptureActivity`、`mediaProjection` 前台服务；Android 7 首次进入清理/截屏自动申请旧系统相册权限（请求码 1004）。

### 修复（本轮实测发现）

1. **Android 7–9 清理产物相册截图重复计数 / 释放空间虚高**：实际 1 张 404 KB 却显示 2 张、1.2 MB。根因：`GallerySaver.delete` 删文件后依赖 MediaScanner 异步更新 MediaStore，紧接着 `deleteAllAppScreenshots` 兜底扫描读到旧记录重复计入。修复：`GallerySaver` 新增 `deleteMediaStoreEntryByData`，旧系统文件删除成功后同步按 `DATA=?` 删除媒体库记录；`deleteAllAppScreenshots` 增加 `DATA` 列，API < 29 只统计仍真实存在的文件，旧记录静默清理。回归结果为「已释放 229 KB：工作区文件 1 个；相册截图 1 张」。
2. **清理产物后仍显示「撤销这次改动」**：新增 `FsBridge.hasBackup(id)` 检查备份 JSON 是否存在；`MainActivity` 工具卡在备份被清理后显示「改动备份已清理（清理产物时移除），无法撤销」而不显示无效按钮。

### 验证（Android 7.0 API 24 x86_64 模拟器 1080×1920 + 真实测试 App com.example.inputtest + 本地 mock 8790，测试 Key 非真实 Key）

| 测试项 | 结果 |
|---|---|
| `phone_screenshot`（API 24） | 通过：取消授权返回明确原因；批准后保存工作区 119,890 B 与相册同名 PNG，MediaStore `_id=11`，自动登记 workspace + gallery |
| 设置页「立即截屏」 | 通过：保存 413,608 B 截图工作区 + 相册，弹窗「截屏已保存」列出两条路径 |
| 真实触屏（`phone_open_app` / 文字 tap） | 通过：前台 `com.example.inputtest`，自动切回目标 App，`method=accessibility`，输入框获焦 |
| 真实输入（`phone_input`） | 通过：`method=set_text, verified=true, characters=14, readback=掌上Agent 测试 123`，测试 App 输入框真实显示 |
| 点击「提交」/ 坐标 (540,980) | 通过：提交 `method=accessibility`（提交 1 次）；坐标 `method=gesture`（按钮2 1 次） |
| 写文件 / 覆盖备份 / 多对话 | 通过：新建 24 B → 覆盖 34 B（2 份备份）；对话 B 独立登记；历史列表显示各自产物数与大小 |
| 删除非当前对话 A | 通过：确认框「工作区 2 个 117 KB · 相册 1 张 117 KB · 备份 2 份 360 B」；确认后 A 的工作区文件、相册目录/MediaStore、2 份备份全清；对话 B 文件、备份与登记保留 |
| 清理缓存 UI / 工具 | 通过：30 KB 1 个文件 → 「缓存已清理 已释放 30 KB：临时缓存 1 个文件」；`clean_storage(cache)` freedBytes=20480；其余数据不变 |
| 清理产物（修复后） | 通过：117,394 B 截图两副本 → 「已释放 229 KB：工作区文件 1 个；相册截图 1 张；改动备份 0 份；已清空 1 条对话的产物记录」；未登记 `用户文件.txt` 37 B、对话记录、设置/API Key 保留 |
| 删除当前对话 / 无崩溃 | 通过：自动新建空对话；设置与未登记文件保留；全流程 logcat 无 FATAL EXCEPTION |

- 如实说明：仅 Android 7.0 API 24 模拟器，无 Android 11+/12 真机与 vivo 真机；Android 11+ 无障碍 `takeScreenshot()` 免授权截屏、Android 10+ MediaStore `RELATIVE_PATH/IS_PENDING` 保存/清理、Android 11+ `ACTION_IME_ENTER` 提交仅编译与代码走查；`phone_input` 剪贴板 `ACTION_PASTE` 兜底本次未触发（`ACTION_SET_TEXT` 一次成功并读回一致）；未构造 `FLAG_SECURE` 页面；v1.16.1 vivo 微信空节点分支本次未回归；全部测试由本地 mock 与测试 Key 驱动。

### 包体

- 安装包：`掌上Agent-v1.17.0.apk`，8,605,336 字节，SHA-256 `5d34c4f170ec780980c24ad330f60ec4195607d5103bfa6b9b046d3802e3f842`，versionCode 24 / versionName 1.17.0。
- 源码包：`掌上Agent-v1.17.0-源码.zip`，3,506,553 字节，SHA-256 `2ed00cda7b1566599da707541aa04eb79ceac14a183608d93b158d7ca172ec1c`（含 keystore 与 `test/mock_llm_v1170.py`）。
- 下载页：https://aka.doubaocdn.com/s/yfuNVsbYV8 · APK 直链：https://aka.doubaocdn.com/s/TuQrIQV3M0 · 源码直链：https://aka.doubaocdn.com/s/3e99YvHyXl · 测试报告：https://aka.doubaocdn.com/s/W4K4rGgTmF · 使用说明：https://aka.doubaocdn.com/s/HIP6AsVlxl

## v1.16.1（2027-01-01）· vivo 微信空节点兼容 · 读屏诊断 · 自动截屏

版本号 1.16.0 → 1.16.1（versionCode 22 → 23），同签名。专项回应「vivo V1986A / Android 12 微信前台 `phone_screen` 可见节点 0 个，桌面可读 44/70 个节点，AI 无截屏能力」。

- **根因**：公开案例（droidrun/mobilerun-portal #142、GKD #1306）显示 vivo OriginOS 部分版本对第三方无障碍隐藏微信节点只返回空壳 root；旧代码只读主窗口并严格过滤 `isVisibleToUser`。
- **改动**：五层读取链（严格主窗口 → 忽略可见性兼容读取 → `getWindows()` 同包窗口合并 → 仅微信空树临时触摸探索探测 650ms 并在 finally 恢复 → 完整诊断 + 自动截屏）；0 节点诊断输出主窗口包名/类/子节点/区域、遍历/可见/文字数、窗口明细、vivo/微信提示、截图路径与坐标点击建议；`phone_tap x,y` 0 节点仍可用；新增 `phone_screenshot`（Android 11+ `AccessibilityService.takeScreenshot()`）；无障碍配置增加 `canRequestTouchExplorationMode` / `canTakeScreenshot`；中英提示与 Skill 更新；新增 `test/mock_llm_v1161.py`。
- **实测**：仿微信空节点 `com.tencent.mm` 返回 0 节点 + 完整诊断，触摸探索自动恢复 `false`，悬浮面板批准坐标点击 `method=gesture` 生效；设置回归读屏 40 节点 → 点击 Wi‑Fi → `WifiSettingsActivity` 18 节点；自检 26 节点；Android 7 调用 `phone_screenshot` 明确返回不支持。
- **限制**：无 vivo 真机；Android 12 截屏路径未在模拟器实跑；兼容读取/多窗口合并路径无真实文字节点验证；测试由本地 mock 与测试 Key `test-key-ok-123456` 驱动。
- **包体**：APK 8,580,760 字节 SHA-256 `c3abd4093536a6744fbac0eb17e5de5107e2d79d141d4722a3f53925d25313fa`；源码包 3,470,802 字节 SHA-256 `e6efb5d9bc3945b715d8a48313af7ebc9528ca11a7525ad2b70351c05307b8cf`；下载页 https://aka.doubaocdn.com/s/BT75KBzVMp 。

## v1.16.0 及更早版本（摘要）

- **v1.16.0（2027-01-01）**：悬浮窗工作状态中枢（工作阶段 / 模型 / 步数 / 用时，小肥鱼蓝环、面板与通知栏实时状态、停止任务）；手机控制链路修复（显式启动 + 6 秒前台确认、目标应用记录与自动切回、手势穿透悬浮窗、自家页面防误点、连接状态区分与自检）；审批先收起面板再执行。APK 8,572,568 字节 SHA-256 `f1b42cbd649e85186817c72345ec95dfc7ccb17f190295a173adf14abe9aecb4`。
- **v1.15.0（2027-01-01）**：`AgentHub` + `TaskKeepAliveService` 前台保活，切后台/退出界面后任务继续，通知栏可停止与待审批提醒；HTTP 402 改「服务商拒绝计费请求（402）」并附排查提示，七牛 15 分钟延迟说明，`conatus-free` 到期前拦截；网络错误 / 429 / 5xx 自动重试最多 2 次。APK 8,560,280 字节 SHA-256 `6816d2d03117c5a85c5d6b77c2e19c3957468dbaa013ee9575e7a147108c7231`。
- **v1.14.0**：真实手机操控——`phone_screen / phone_wait / phone_open_app / phone_tap / phone_long_press / phone_input / phone_swipe / phone_recents / phone_notifications` 经允许后真实操作；9 个场景通过。
- **v1.13.1**：官方 API 预设专项修复 8 个问题（模型 ID 归一化、Token Plan 保护模型、思考内容回填、模型过滤、非法 thinkingMode 归一、TokenHub 域名修正）。
- **v1.13.0**：官方 API 预设——豆包 · 火山方舟 / 腾讯云 Token Plan（WorkBuddy 同源）；思考三档、`encrypted_content` 捕获与持久化、`reasoning_content` 回传、`stream_options.include_usage`。
- **v1.12.0**：控制中心——8 层状态自检、完整/配置快照、20 份上限与恢复保护、5 个内置预设、自定义预设与规则、最近动作审计、中英完善。
- **v1.11.2**：AI 请求允许全入口——小肥鱼悬浮面板审批卡、可操作通知、橙色「!」角标、自动弹出与同步清除。
- **v1.11.1**：全量复查修复 12 组问题（`run_shell` stdin、空响应、删除模型、重名保存、下载竞态、弹层遮挡、Key 显示、切语言丢设置等）。
- **v1.11.0**：设置页「查询可用模型」拉取 `/models`，原生底部弹层搜索、选择、当前模型高亮。
- **v1.10.0**：中英界面语言切换（设置 → 语言），约 300 词条 + 规则；修复 10 项界面问题。
- **v1.9.x**：小肥鱼 / 大肥鱼原创悬浮助手、自动看视频全链路与绿色进度环；修复悬浮面板吃手势与 Android 7 首次弹键盘。
- **v1.8.0**：llama.cpp b6000、本地模型加载修复、完整在线思考过程、`run_shell`、`app_control`。
- **v1.7.0**：内置浏览器 Tab、七牛云 AI 预设、修复 13 项。
- **v1.6.0**：修复模型删除确认框被遮挡、思考框自动展开与 tokens / 用时统计、内置 HTTP 服务器与 HTML 预览。
- **v1.5.0**：主页「模型」药丸接入本地 GGUF 离线推理。
- **v1.4.x – v1.0.0**：专家与 Skill、小肥鱼悬浮窗与无障碍手机控制、保活；模型库与 GGUF 下载；纯原生 UI 重写；首个对话 + 工具调用版本。
