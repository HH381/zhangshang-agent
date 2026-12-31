# 更新日志

## v1.11.1（2026-12-31）· 其他功能全量复查与稳定性修复

版本号 1.11.0 → 1.11.1（versionCode 14 → 15），同签名，可直接覆盖升级，数据保留。

### 修复（12 组真实问题 + 1 处加固）

1. **`ShellBridge.run()` stdin 未关闭**：启动 `/system/bin/sh -c` 后立即 `p.getOutputStream().close()`，`cat` 等读标准输入的命令不再卡到超时。实测 `cat; echo AFTER_EOF` 265 毫秒结束、退出码 0、`timed_out=false`、输出 `AFTER_EOF`。
2. **空回复被「测试连接」误判成功**：新增 `Agent.hasReplyPayload()` 检查 `message.content` / `reasoning_content` / `tool_calls`；HTTP 200 但没有任何内容时失败并提示「模型返回了空响应（HTTP 200 但没有任何内容），请检查模型名称是否正确或更换模型」，中英文均有翻译。
3. **删模型误删另一仓库同名文件**：`deleteDlFiles()` 对 `savedName` 非空的记录只删该文件名（及 `.part`）；只有旧版 `savedName=""` 才按 `title` / `file` basename 兜底，且兜底名被其他记录 `savedName` 占用时跳过（`savedNameTaken()`）。实测新格式（`orgB_Tiny__Tiny.gguf`）与旧格式（`savedName=""`、`file="Tiny.gguf"`）删 B 后 `Tiny.gguf` 与记录 A 均保留。
4. **`uniqueSavedName()` 重名二次冲突**：加仓库前缀后仍冲突时继续追加 `2_`、`3_` 序号直到唯一。
5. **重复启动下载**：`startDownload()` 开头增加 `tasks.containsKey(key)` 拦截。
6. **下载中删除竞态**：`DlTask.deleted`；确认删除时标记并断开连接；下载线程在响应后 / 打开文件后 / 成功收尾前检查 `deleted`，走删 `.part`、不回写记录、不保存模型列表的分支。
7. **技能弹层内确认框被遮挡**：`SkillsPanel.showText()` / `confirmDelete()` 改为接收弹层 `Dialog host`，用 `host.getContext()` 创建 `AlertDialog`；「查看步骤」「专家提示词」「删除自定义 Skill」实测显示在弹层上方并生效。
8. **历史对话删除确认框被遮挡**：`MainActivity.confirmDeleteChat()` 优先用 `owner.getContext()` 创建确认框；实测显示在历史弹层上方，确认后移除对应对话。
9. **API Key 显示/隐藏只能显示不能藏回**：改用 `TYPE_MASK_VARIATION == TYPE_TEXT_VARIATION_VISIBLE_PASSWORD` 判断；实测掩码 → 明文 `test-key-ok` +「隐藏」→ 再点恢复掩码 +「显示」。
10. **语言切换丢未保存设置 / 任务中重建 Activity**：语言 chip 点击先 `isBusy()` 拦截并提示「正在处理中，请稍候再切换语言」，否则先 `collectSettings()` + `Data.saveSettings()` 再 `Lang.setLanguage` + `recreate()`；实测未保存的 `deepseek-r2-tmp` 切 English 后保留，等待审批时切语言被拦截。
11. **`MainActivity.onDestroy()` 未中止在线 Agent**：销毁时先 `if (agent != null) agent.abort();` 再处理本地 Agent。
12. **文件备份失败残留 / 撤销吞异常**：`FsBridge.discardBackup(id)` 在 `write` / `docx` / `move` 失败路径调用；`undo(move)` 中 `deleteTree(to)` 不再吞异常，删不掉即撤销失败、可重试。
13. **浏览器下载成功后未断开连接**：`BrowserPage` 成功读完并关闭流后 `conn.disconnect(); conn = null;` 再重命名 `.part`。
14. **（顺带加固）移除悬浮窗的按钮延后到触摸事件结束**：新增 `OverlayService.afterTouch()`，禁用按钮并延迟 90 ms 执行「回到对话 / 关闭悬浮球」的隐藏面板与停止服务动作；实测关闭悬浮球后服务销毁、前台仍为掌上Agent，未误开系统无障碍页。

### 验证

- **Android 7.0（API 24）x86_64 模拟器，540×960、240dpi，TCG 无硬件加速**，`adb install -r` 覆盖安装成功；`aapt2 dump badging` 为 `versionCode=15 versionName=1.11.1`，minSdk 24 / targetSdk 34，签名证书 SHA-256 与历史版本一致。
- **14 项实测通过**：元数据与签名；API Key 显示切换；未保存模型名切语言保留；`/v1emptyreply` 空响应提示；新对话 `stdin_test` 审批 → `cat; echo AFTER_EOF` 退出码 0（265 ms）；技能「查看步骤」弹窗；自定义技能删除确认；历史对话删除确认；同名模型删除新/旧格式；`timeout_test` 等待审批时切语言被拦截；内置服务器启动（8080）+ 刷新列出 `demo.html` + 预览渲染 `HELLO_V1111` + 浏览器打开 `http://127.0.0.1:8080/demo.html`；小肥鱼显示 / 面板 / 关闭；保存落盘 `baseUrl=http://10.0.2.2:8765/v1`、`model=deepseek-r2`；全程无本 App FATAL / ANR。
- **如实说明**：`FsBridge` 失败清理、下载竞态、浏览器下载 `disconnect`、`onDestroy()` 中止 Agent 为代码级核对 + 编译验证，未做 UI 故障注入；未连接真实第三方线上 API（Mock 只用 `test-key-ok`）；未在 ARM 真机实测；v1.11.0 模型查询 18 项未全部重跑，仅回归设置保存、模型名持久化与对话正常。

### 包体

- 安装包：`掌上Agent-v1.11.1.apk`，8,507,032 字节，SHA-256 `ece3d46793eb3ab2fcbf5212fbb92d7007ad61999f67ef691604e979308c72f6`，versionCode 15 / versionName 1.11.1。
- 源码包：`掌上Agent-v1.11.1-源码.zip`，3,358,210 字节，SHA-256 `9d8c3f47bc77a2fafa672f20b5d7330b8e9517b81f2f6c99f2ba6c1ec55a2fca`。
- 下载页：https://aka.doubaocdn.com/s/vZeQnGzezT · 测试报告：https://aka.doubaocdn.com/s/NePn8JdEEO · 使用说明：https://aka.doubaocdn.com/s/BzMv2UsScS

## v1.11.0（2026-12-31）· 输入 API 后查询可用模型并选择

版本号 1.10.0 → 1.11.0（versionCode 13 → 14），同签名覆盖升级。

- 设置页「模型服务」模型名称下方新增「查询可用模型」按钮与说明；未填 Base URL / Key 分别提示，查询中按钮显示「查询中…」并禁用。
- 新增 `NetClient.fetchModels()`：`GET {Base URL}/models`、Bearer 鉴权；自动去尾斜杠、识别并还原 `/chat/completions` 后缀；只填域名时 `/models` 404 自动回退 `/v1/models`。
- 兼容 `{data:[...]}`、`{models:[...]}`、`{result:...}`、`{data:{...}}`、裸数组、字符串数组与多种字段名；同 ID 去重补齐信息，按 ID 不区分大小写排序（最多 3000 条），解析前移除 BOM。
- 新增原生底部弹层 `ModelPickerSheet.java`：标题 + 数量副标题 + 搜索框实时过滤；每行显示模型 ID、显示名 · 归属；当前模型描边加粗 +「使用中」；无匹配显示「没有匹配的模型」；点选填入模型名称、保存并用于主页对话（冷启动保持）。
- 错误处理：400/401/402/403/404/429/5xx、空列表、非 JSON、连接失败都有提示，按钮不卡住；约 25 条词条与规则补齐中英双语。
- 实测 18 项通过（Android 7.0 API 24 x86_64 模拟器，540×960、240dpi，TCG）：mock 10 条去重为 9 条、搜索、空状态、当前模型高亮、点选落盘、冷启动保持、对话 `model=deepseek-r2`、`/v1/models` 回退、`/chat/completions/` 规范化、401/空列表/404/Connection refused、必填校验、中英弹层与状态；无 FATAL / ANR。未连接真实第三方服务商；未在 ARM 真机实测。
- 包体：APK 8,502,936 字节 SHA-256 `4bb534ebbe1daf4c39437afbf89939d448af9864fe72362bf0ee9173707d78b0`；源码包 3,344,417 字节 SHA-256 `53bea04e9f80bf4d6f58f63b853177be5a3e822f73d023d43704531dc7c60da8`。

## v1.10.0（2026-12-29）· 中英界面语言 + 10 项界面问题自查修复

- 设置页底部新增独立「语言 / Language」卡片（首页不放），简体中文 / English，保存本机，切换立即生效并保持滚动位置；`Lang.java` 约 300 条词条 + 约 60 条正则规则，覆盖各页面、弹层、通知与悬浮面板；`OverlayService` 新增 `ACTION_REFRESH_LANG`。
- 自查修复 10 项：专家计数文本、版本行「原生 Android」、设置输入框 hint、服务商列表、悬浮窗通知 / 面板、模型库按钮 / 状态 / 删除确认、本地对话状态 / 思考标签、技能步骤 / 提示词标题与 Skill 编辑框 hint、测试连接状态 / 技能删除确认、切语言后设置页跳回顶部。
- 实测：Android 7.0 API 24 x86_64 模拟器覆盖安装成功，中英文逐屏核对、持久化、悬浮窗联动、多次切换无 FATAL；未在 ARM 真机实测；v1.8.0 / v1.9.1 功能本轮未重跑。

## 更早版本（摘要）

- **v1.9.1（2026-12-29）**：修复自动看视频被悬浮面板吃掉手势（假计数）、看视频途中打开面板再次遮挡上滑、Android 7 首次启动自动弹软键盘；`PhoneBridge` 手势日志改进。实测 ×3 真实滚动、×5 面板自动收起、中途停止 4/5。
- **v1.9.0（2026-12-29）**：新增 `FatFishView.java` 原生 Canvas 小肥鱼 / 大肥鱼悬浮助手、252dp 浅色面板、拖动吸边、看视频绿色进度环、通知小鱼图标；修复 12 项悬浮窗 / 通知 / 旋转 / 连点等问题。
- **v1.8.0（2026-12-29）**：本地 GGUF 换 llama.cpp b6000（x86_64 + arm64-v8a），修复「下载的本地模型点使用全部加载失败」；在线思考过程兼容 7 种字段与 `<think>` 拆分，三档可调；新增 `ShellBridge.java` + `run_shell` 与 `AppBridge.java` + `app_control`；修复 9 项。
- **v1.7.0（2026-12-28）**：新增内置浏览器 `BrowserPage.java`（起始页 / 地址栏 / 下载 / 错误页 / 最近访问）；设置页新增七牛云 AI 预设（不内置 Key）；修复 13 项。
- **v1.6.0（2026-12-28）**：修复模型详情删除确认框被遮挡、释放 llama 引擎并校验删除结果；新增对话思考框自动展开、tokens / 用时 / 步数统计；新增内置 HTTP 服务器 `LocalServer.java` 与 HTML 预览 / 源码切换。
- **v1.5.0（2026-12-27）**：主页「模型」药丸接入本地 GGUF，离线流式推理；新增 `LocalEngine` / `LocalAgent` / `ChatModelSheet`；修复流式中断重开空白、短名过长挤掉技能药丸等。
- **v1.4.1（2026-12-27）**：悬浮球通知撤销、空闲不显示停止按钮、专家切换刷新、设置滚动保持、无障碍状态自动刷新、看视频并发等修复。
- **v1.4.0（2026-12-27）**：8 位内置专家 + 7 个内置 Skill（支持自定义）、悬浮球 / 悬浮面板 / 前台服务、无障碍服务 + `phone_*` 工具与自动看视频；`stopWithTask=false` + `onTaskRemoved` 保活。
- **v1.3.0**：内置 llama.cpp JNI 本地 GGUF 离线推理（x86_64 + arm64-v8a）。
- **v1.2.0**：模型库、Hugging Face 搜索、GGUF 校验、断点续传下载与删除。
- **v1.1.0**：纯原生 UI 重写，移除 WebView 套壳与 HTML 页面。
- **v1.0.0**：首个版本：对话 + 工具调用 + 文件审批与撤销。
