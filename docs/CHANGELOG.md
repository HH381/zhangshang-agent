# 更新日志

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

- Android 7.0（API 24）x86_64 模拟器 540×960，本地 mock `test/mock_llm_v1140.py 8768` 驱动 9 个场景全部通过：
  - `t11tap` 文字 `Wi-Fi` 点击成功进入 `WifiSettingsActivity`；`t11index` 节点 #6 点击返回 `method:"accessibility"`；`t11coord` 坐标点击返回 `method:"gesture"` 并读屏确认。
  - `t11input` 点搜索按钮 → 输入 `bluetooth` → 追加 ` x` → 输入框显示 `bluetooth x`（9→11 字符）。
  - `t11long` 长按 `bluetooth` → `method:"accessibility"`，节点 3→14 个。
  - `t11swipe` 上滑 + 坐标滑动 → Wi‑Fi 行 y 254→164，第二次后顶部为 Display，节点 15→31→33。
  - `t11recents` 最近任务 ×2 → 回桌面 → 通知栏 → 读屏：全部 ok，读到 System UI 通知栏 66 个节点。
  - `t11wait` 按秒 / 文字超时 / 打开设置 / 等前台 1.4 秒 / `phone_status`：通过，超时为普通提示。
  - `t11bad` 点击不存在文字：明确 JSON 错误并提示先 `phone_screen`，无崩溃无误点。
  - 无悬浮球路径：最终包 `t11tap` 在对话页点允许 → 自动切回 Settings → 真正打开 Wi‑Fi 设置页；审批卡自动滚到底。
- 覆盖安装 v1.13.1 → v1.14.0 保留设置与聊天记录；versionCode 20 / versionName 1.14.0；签名证书 SHA-256 `262a70ee…60bbf` 与旧版一致。
- 如实说明：操控只在 Android 7.0 API 24 x86_64 模拟器验证，未在真实品牌手机逐台测试；测试由 mock LLM 驱动，未使用真实 API Key；`submit` 在 Android 11+ 用 `ACTION_IME_ENTER`，旧系统返回明确提示；密码框 / 验证码输入被拒绝；长按菜单与厂商通知栏结构可能不同；旧版模型 / API / 文件 / 浏览器功能本轮未全部重跑。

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
