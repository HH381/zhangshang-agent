# 更新日志

## v1.13.1（2027-01-01）· 更新功能专项检测：修复官方 API 预设 8 个问题

版本号 1.13.0 → 1.13.1（versionCode 18 → 19），同签名，可直接覆盖升级，数据保留。针对 v1.13.0 新增的官方 API 预设、思考参数、思考链回传、模型列表、键盘与本地化逐项复查；先在 v1.13.0 原版复现问题，再覆盖 v1.13.1 实测。**共定位并修复 8 个问题，另 1 项复核确认既有实现正确。**

### 修复（高优先级：会直接报错或影响核心能力）

1. **火山方舟始终思考模型 ID 写法不匹配**（`Agent.alwaysThinkingModel`）：官方实际 ID 是 `glm-5-4-261123`、`glm-5-3-flash-260828`（连字符），旧版按 `glm-5.3-flash` 点号判断且漏了 `glm-5-4`，选「关闭」仍发 `thinking.type=disabled`，官方会 400。现统一把 `.` / `_` 归一化为 `-`；方舟匹配 `glm-5-4`、`glm-5-3-flash`、`kimi-k3`、`kimi-k2-8`；Token Plan 匹配 `glm-5-4`、`glm-5-3`、`kimi-k3`、`kimi-k2-8`、`kimi-k2-7-code`、`minimax-m4`、`minimax-m3-1-flash`。v1.13.0 复现 `thinking=disabled`，v1.13.1 两模型均 `thinking=none`。
2. **Token Plan 始终思考保护遗漏**：补上 `kimi-k2.8-preview`、`minimax-m3.1-flash`；`glm-5.4` / `glm-5.3` 系列按前缀匹配。实测 `minimax-m3.1-flash` 关闭、`kimi-k3.1-pro` 关闭、`glm-5.4` 开启请求均无 `thinking`。
3. **思考链回传缺失**（`Agent.shouldReplayReasoning`）：Token Plan 的 Kimi 系列（含预设 `kimi-k3.1-pro`）补回 `reasoning_content`（`kimi-*`），GLM / MiniMax / DeepSeek 保持不回填；方舟补上 `glm-5-`、`kimi-`（含 `glm-5-2-260617`）；Kimi 官方接口补 K3 / K2.8 / K2.7 / K2.6 回填。实测 `KIMI_HISTORY_OK` / `GLM52_HISTORY_OK`。
4. **Kimi K3 测试连接发错输出上限字段**（`Agent.testConnection`）：TokenHub / Kimi 官方接口要求 `max_completion_tokens`，旧版统一发 `max_tokens: 16`。现在仅 Token Plan / Kimi 官方接口的 Kimi K3 系列发 `max_completion_tokens: 16`，方舟与其他模型仍发 `max_tokens: 16`。正式包 `kimi-k3.1-pro` 测试连接成功，请求日志 `max_completion_tokens=16`、`max_tokens=None`、`thinking=False`。

### 修复（中、低优先级）

5. **方舟 `/models` 混入非对话模型**（`NetClient.collectModels`）：按 `domain`（ImageGeneration / VideoGeneration / 3DGeneration / Audio / Embedding）与 `output_modalities`（存在但不含 `text`）过滤；无元数据的 OpenAI 兼容旧接口不受影响。mock 返回 6 条只显示 4 个对话模型。
6. **慢请求返回后串到新服务商**（`MainActivity.applyProvider` / `doFetchModels` / `doTestConnection`）：切换服务商时作废在途回调；回调校验请求序号 + 服务商 / Base URL / Key（测试连接再加模型）快照，不一致则丢弃并提示「配置已更改，已忽略上一次…」，按钮立即恢复。25 秒慢 Key 实测查询与测试连接均不串台、不卡按钮。
7. **细节健壮性**：非法 `thinkingMode` 归一到 `auto`；TokenHub 识别补 `tokenhub-intl.tencentmaas.com` / `.cn` 备用域名；方舟控制台链接改为官方 `https://ark.volcengine.com/region:cn-beijing/apiKey`；`testConnection` 复制 `thinkingMode`。
8. **复核通过（无改动）**：非流式 JSON 回退里的 `encrypted_content` 可保存并下一轮回传（`NONSTREAM_HISTORY_OK encrypted=yes reasoning=yes`）；`encrypted_content` 返回数组时被忽略、不崩溃（`BAD_ENC_IGNORED_OK`）。

### 验证

- **Android 7.0（API 24）x86_64 模拟器，16 项记录**：v1.13.0 原版复现 `glm-5-4-261123` 关闭模式 `thinking=disabled` → v1.13.1 `thinking=none`；`glm-5-3-flash-260828` 关闭 `none`；`glm-5-2-260617` 历史回填 `GLM52_HISTORY_OK`；`kimi-k3.1-pro` 关闭 `none`、测试连接成功、`KIMI_HISTORY_OK`；`minimax-m3.1-flash` 关闭 `none`；`glm-5.4` 开启 `none`；方舟 `/models` 6 条过滤为 4 条；非流式回退与异常字段容错通过；25 秒慢 Key 查询 / 测试连接切换服务商竞态通过；English 预设 / 控制台链接 / 弹层文案正常；正式包版本 `1.13.1` / versionCode 19、签名证书 SHA-256 `262a70ee…60bbf` 与旧版一致、设置页 `v1.13.1 · 原生 Android`、`hy4` 冒烟 `THINK_OK|thinking=disabled`。
- **如实说明**：官方接口实测使用本地 mock 与 `test-key-ok` / `test-key-slow`，未使用真实付费官方 Key；上述型号的始终思考 / 回填结论来自官方文档与代码核对，并在 mock 中验证 App 发出的字段；本轮聚焦 v1.13.0 更新路径，未完整重跑上一版 15 项旧回归（见 [v1.13.0 测试报告](https://aka.doubaocdn.com/s/SmrzVeH2ZN)）；模拟器沙箱代理导致内置浏览器访问任意外网 HTTPS 报 SSL 证书错误属环境原因。

### 包体

- 安装包：`掌上Agent-v1.13.1.apk`，8,543,896 字节，SHA-256 `a620efa47fe0366fd4531d2471e443a9096234610bf576731a558a6756875359`，versionCode 19 / versionName 1.13.1。
- 源码包：`掌上Agent-v1.13.1-源码.zip`，3,400,202 字节，SHA-256 `baa059bbc3e5a05d383b563dbe7da13b542e44bc071d7c1cf7f9c44173ab07a4`。
- 下载页：https://aka.doubaocdn.com/s/VIBjJZvRW4 · APK 直链：https://aka.doubaocdn.com/s/3X3XOBWILH · 源码直链：https://aka.doubaocdn.com/s/XRVvuauH9X · 测试报告：https://aka.doubaocdn.com/s/svIwr0FqaA · 使用说明：https://aka.doubaocdn.com/s/Tb6lJ8mmDB

## v1.13.0（2027-01-01）· 官方 API 预设：豆包 · 火山方舟 / 腾讯云 Token Plan（WorkBuddy 同源）

版本号 1.12.0 → 1.13.0（versionCode 17 → 18）。新增两个合规官方 API 预设（豆包 · 火山方舟 `https://ark.cn-beijing.volces.com/api/v3`；腾讯云 Token Plan `https://tokenhub.tencentmaas.com/plan/v3`），预设卡片标注「官方 API 接入（不是账号登录）」并提供官方控制台入口；实现 `thinking.type` 三档、始终思考模型保护、`encrypted_content` 流式 / 非流式捕获与持久化、`reasoning_content` 回传、`stream_options.include_usage`；修复模型弹层键盘残留、切服务商清空旧 Key、始终思考模型开启档误发 `thinking`、英文服务商名本地化。15 项实测通过，完整记录见 https://aka.doubaocdn.com/s/SmrzVeH2ZN 。

## 更早版本（摘要）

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
