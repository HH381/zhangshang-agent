# 更新日志

## v1.13.0（2027-01-01）· 官方 API 预设：豆包 · 火山方舟 / 腾讯云 Token Plan（WorkBuddy 同源）

版本号 1.12.0 → 1.13.0（versionCode 17 → 18），同签名，可直接覆盖升级，数据保留。在「设置 → 模型服务 → 服务商」新增两个合规的**官方 API 预设**：填自己的官方 API Key 即可在对话、深度思考与工具调用中使用同款模型。**这是官方 API 接入，不是登录个人豆包 / WorkBuddy 账号。**

### 新增

1. **服务商预设新增两项**（`Data.java`，位于 `openai` 与 `custom` 之间，`custom` 索引变为 9）：
   - **豆包 · 火山方舟**：Base URL `https://ark.cn-beijing.volces.com/api/v3`；候选模型 `doubao-seed-2-2-turbo-261215`、`doubao-seed-2-1-pro-260915`、`doubao-seed-2-1-lite-260915`、`doubao-seed-evolving`；控制台 `https://ark.volcengine.com/region:cn-beijing/apikey`。
   - **腾讯云 Token Plan（WorkBuddy 同源）**：Base URL `https://tokenhub.tencentmaas.com/plan/v3`；候选模型 `hy4`、`hy4-flash`、`minimax-m4`、`glm-5.4`、`kimi-k3.1-pro`、`deepseek/deepseek-flash`；控制台 `https://console.cloud.tencent.com/tokenhub/apikey`。
2. **预设卡片说明与官网控制台入口**（`MainActivity.java`）：选中官方预设时显示「官方 API 接入（不是账号登录）」说明与「去官网控制台获取 API Key →」链接，点击前先保存设置并切到内置浏览器打开官方 API Key 页；`Data.providerConsoleUrl()` / `isOfficialPreset()`。
3. **官方深度思考参数适配**（`Agent.java`）：豆包 / 腾讯云 Token Plan 统一使用 `thinking: {"type":"enabled"|"disabled"}`——自动不发送、开启 `enabled`、关闭 `disabled`，不再发送 `enable_thinking`。始终思考模型（GLM-5.4 / GLM-5.3 系列、Kimi K3 系列、Kimi K2.7 Code、MiniMax M4 系列等，`alwaysThinkingModel()`）三档均不发送 `thinking`，避免 400。
4. **思考链回传补齐**：
   - `NetClient.java` 流式 / 非流式均捕获 `encrypted_content`（新增 `encryptedField()`，仅接受字符串），流式多 chunk 拼接后在最终 message 返回；
   - `Data.Msg` 新增持久化字段 `encryptedContent`（JSON key `encryptedContent`）；
   - `Agent.shouldReplayReasoning()` / `buildApiMessages()`：火山方舟仅对 doubao/seed/coze/deepseek-v4 回填 `reasoning_content` 且回填 `encrypted_content`；腾讯云 Token Plan 仅对 hy4/hy3/hunyuan 回填 `reasoning_content`；GLM / DeepSeek / MiniMax 等官方要求不回写的模型不回传；
   - 豆包 / 腾讯云 Token Plan 加入 `stream_options.include_usage` 白名单，流式底部正常显示 tokens。
5. **中英文本地化**（`Lang.java`、`MainActivity.java`、`ChatModelSheet.java`、`SelfCheck.java`）：新增服务商名称、预设说明、控制台链接、切服务商提示与思考说明翻译；模型选择弹层与控制中心自检显示服务商名时统一经 `Lang.t()` 本地化。

### 本轮实测发现并修复

1. **模型选择弹层自动弹键盘 / 选完键盘残留**（v1.11.0 起存在，`ModelPickerSheet.java`）：改为打开时 `SOFT_INPUT_STATE_ALWAYS_HIDDEN` + `clearFocus()`，点选 / 关闭 / dismiss 时 `hideIme()`；验证打开不自动弹出、选完自动收起、点搜索框仍可弹出并过滤 `qwen`。
2. **切换服务商未清空旧 API Key**（`MainActivity.applyProvider`）：服务商 key 变化时清空 `settings.apiKey` 并 toast「已切换服务商，请填写对应的 API Key」，避免旧 Key 误发到新服务商；同服务商重复选择时保留 Key。
3. **始终思考模型在「开启」档仍发送 `thinking.type=enabled`**（`Agent.applyThinkingOptions`）：始终思考模型三档统一跳过 `thinking`；mock 验证 GLM-5.4 开启 / 关闭及 MiniMax-M4 开启请求均无 `thinking` 且对话正常。
4. **英文界面服务商名仍显示中文**：设置页当前服务商行、模型选择弹层、控制中心自检统一走 `Lang.t()`，英文界面不再混排中文服务商名。

### 验证

- **Android 7.0（API 24）x86_64 模拟器，540×960、240dpi，TCG 无硬件加速**，从 v1.12.0 `adb install -r` 覆盖安装；`aapt2 dump badging` 为 `versionCode=18 versionName=1.13.0`，minSdk 24 / targetSdk 34；`apksigner verify` 通过，证书 SHA-256 `262a70ee…9760bbf` 与 v1.0–v1.12.0 一致；数据保留。
- **15 项实测通过**：覆盖安装 / 元数据 / 签名；两个预设中文与英文；控制台链接；切服务商清 Key；豆包 mock `GET /ark/v3/models` 拉取 4 模型 / 选择 / 测试连接 / 思考三档 / `ark_tool_test` 两轮工具调用回传合并后的 `encrypted_content` 与 `reasoning_content`（`ARK_TOOL_REPLAY_OK`）/ `ark_history_probe` 跨轮及强杀重启后回传持久化（`ARK_HISTORY_OK`）；Token Plan mock `GET /plan/v3/models` 拉取 6 模型 / 测试连接 / `hy4` 思考三档 / `plan_tool_test`（`PLAN_REPLAY_OK`）/ `plan_history_probe`（`PLAN_HISTORY_OK`）；GLM-5.4 与 MiniMax-M4 始终思考保护及 `glm_no_replay_test`（`GLM_NO_REPLAY_OK`）；错误 Key 401 提示不崩溃；DeepSeek 旧 mock 回归（9 模型、搜索 `qwen` 过滤并选择、键盘收起、`deepseek-r2` `think_test`）；控制中心自检；全程无本 App FATAL / ANR。
- **如实说明**：未使用真实付费官方 API Key 做线上生成；本轮用本地 mock 完整模拟 `/models`、SSE、思考字段、`encrypted_content` 分片、工具调用、`usage`、401，并从宿主机 curl 确认两个官方 `/models` 端点无 Key 返回 401（路由存在），参数与模型 ID 按官方文档核对；个人豆包 / WorkBuddy 账号没有官方开放的模型调用接口，WorkBuddy 开放平台 OAuth 需审核应用 + 服务端，本版未实现；模拟器沙箱代理导致内置浏览器访问任意外网 HTTPS（含百度）均报 SSL 证书错误，属环境问题；未重新下载本地 GGUF 模型或重跑本地推理。

### 包体

- 安装包：`掌上Agent-v1.13.0.apk`，8,539,800 字节，SHA-256 `a95230ab50c46b238bc443d4352adc238d9c6fb0fbeda34255ae30166c888d9d`，versionCode 18 / versionName 1.13.0。
- 源码包：`掌上Agent-v1.13.0-源码.zip`，3,394,177 字节，SHA-256 `3427b9cb4bfb9d38e6436f2a873bdaabc655cbb878a3171caebb32c3347a8037`。
- 下载页：https://aka.doubaocdn.com/s/yUDA77lkh6 · APK 直链：https://aka.doubaocdn.com/s/WE6CgL11BM · 源码直链：https://aka.doubaocdn.com/s/JiGugJ5Z3M · 测试报告：https://aka.doubaocdn.com/s/SmrzVeH2ZN · 使用说明：https://aka.doubaocdn.com/s/znVHsTs4NA

## v1.12.0（2027-01-01）· 控制中心：状态自检 · 快照回滚 · 预设与规则

版本号 1.11.2 → 1.12.0（versionCode 16 → 17），同签名，可直接覆盖升级，数据保留。借鉴开源项目 dsh-purge 的工程化设计，**不接入**其绕过安全限制的「破甲 / 去宿主指纹」部分。

### 新增

1. **设置页新增「运行控制（自检 · 快照 · 预设）」→ 控制中心**（`ControlPanel.java`）：原生底部弹层，0.9 高度，无渐变 / 无紫色，分段「状态自检 / 快照回滚 / 预设与规则」。
2. **状态自检（`SelfCheck.java`）**：8 层检查——工作区实际写探针、在线模型 / API Key、本地模型引擎（`libzsllama.so` + 已下载模型数量）、内置服务器、小肥鱼悬浮窗、无障碍服务、通知、最近快照；总览「全部正常 / 有 N 项需要处理」；「复制诊断」生成脱敏诊断文本，**绝不含 API Key**，中英文均本地化。
3. **快照中心（`SnapshotCenter.java`）**：`zs_control_v1` 存快照列表与最近 40 条审计事件；目录 `filesDir/snapshots/<id>/`；配置快照包含 settings、专家 / 技能开关 / 自定义技能、自定义预设、悬浮鱼样式、对话本地模型；手动完整快照额外复制工作区（上限 25 MB / 600 文件 / 深度 32，跳过符号链接）；最多保留 20 份；保存设置、切换专家、开关技能、保存自定义技能、保存 / 删除预设、保存规则、应用预设、恢复快照前自动建对应快照；恢复前自动建「恢复前自动快照」；工作区恢复采用复制到临时目录 → 删除旧目录 → rename；清理上限时用 `protectId` 保护正在恢复的目标；支持删除快照。
4. **预设与规则（`PresetStore.java`）**：5 个内置预设（日常助手 / 编程开发 / 文档办公 / 学习辅导 / 手机自动化）；「把当前配置存为预设」同名覆盖自定义预设、可删除、「使用中」徽标；应用前自动建快照；自定义规则保存在本机并注入系统提示词。
5. **中英完善（`Lang.java`）**：控制中心全部文案与事件日志中英双语；递归 `Lang.tEvent()`；英文单数规则；对话页底栏统计、阶段提示与思考标题接入英文。
6. **设置页入口**：打开控制中心前收起键盘并落盘未保存设置；返回后 `reloadFromControlStore()` 重载；设置卡副标题显示最近快照时间与份数。

### 本轮实测发现并修复

1. **关键：20 份上限下恢复最旧快照失败**——`restore()` 先创建恢复前自动快照，总数变为 21，按上限清理时把正在恢复的目标自己删掉；`createInternal` 增加 `protectId` 跳过该 id。实测：注入 11 份归档快照凑满 20 份，从界面恢复最旧一份 → 工作区仅剩 `target.txt=OLDEST-TARGET-CONTENT`、目标保留、次旧被裁掉、总数仍为 20。
2. 应用预设前自动建的快照被标成「手动」→ 新增 `SnapshotCenter.createAuto` 并改用。
3. 英文界面单复数错误（`1 items`）与快照详情 / 最近动作中英混排 → 单数规则 + 递归 `Lang.tEvent()`。
4. 打开控制中心可能覆盖设置页未保存输入 / 文件页残留旧列表 → 打开前保存设置；重载时清 `fbEntries`。
5. 异步快照按钮连点可能重复执行 → `ControlPanel.WORKING` 防重入。
6. 英文对话页底栏 / 思考标题仍为中文 → `fmtSec` / `fmtDuration` 按语言输出。
7. 初版 `ControlPanel` 编译错误（final 变量重复赋值）→ 改为普通变量 + 回调前拷贝为 final。

### 验证

- **Android 7.0（API 24）x86_64 模拟器，540×960、240dpi，TCG 无硬件加速**，从 v1.11.2 `adb install -r` 覆盖安装；`versionCode=17 versionName=1.12.0`；`apksigner verify` 通过，证书 SHA-256 `262a70ee…9760bbf`。
- **11 项实测通过**：元数据与签名；控制中心入口与 8 层自检（中文 / 英文）；手动完整快照创建与工作区恢复；20 份上限恢复最旧边界；快照删除 UI；应用「编程开发」预设与恢复配置快照；规则保存与自定义预设保存 / 删除；英文 / 中文控制中心与复制诊断 toast；Mock 在线模型拉取 9 个并选用 `deepseek-r2`，`hell` / `think_test` 对话回归；中英切换回归；稳定性（无本 App FATAL / ANR）。
- **如实说明**：只在 Android 7.0 API 24 x86_64 模拟器验证；在线模型只用本地 Mock 与 `test-key-ok`；未重新下载本地 GGUF 或重跑本地推理；快照在 App 私有目录，卸载会清除，不做云同步；英文旧动态文案可能仍回退中文。

### 包体

- 安装包：`掌上Agent-v1.12.0.apk`，8,539,800 字节，SHA-256 `2965432c1a7917b31825deacaf05387d233ae76843ad64a1eeb102d6fbc036e6`，versionCode 17 / versionName 1.12.0。
- 源码包：`掌上Agent-v1.12.0-源码.zip`，3,390,660 字节，SHA-256 `a87658c43f2b8ce4c97839bf97b6f0dc4f8476ea979364378d4febd936255868`。
- 下载页：https://aka.doubaocdn.com/s/o3sPO4QEGK · APK 直链：https://aka.doubaocdn.com/s/lsstAuUgHt · 源码直链：https://aka.doubaocdn.com/s/muJwwRvul7 · 测试报告：https://aka.doubaocdn.com/s/BD5Qy6J4Ln · 使用说明：https://aka.doubaocdn.com/s/VtpqcrTduV

## v1.11.2（2026-12-31）· AI 请求允许：小肥鱼悬浮面板与通知栏直接审批

版本号 1.11.1 → 1.11.2（versionCode 15 → 16），同签名覆盖升级。新增 `ApprovalCenter.java` 统一审批中心；小肥鱼橙色「!」角标；悬浮面板审批卡；高优先级可操作通知 `zs_approval`（拒绝 / 允许执行）；其他 App 时自动弹面板并在处理完后自动收起；对话卡 / 面板 / 通知栏同步清除、不会重复执行。修复「回到对话」按钮第二次点不动（`afterTouch()` 未恢复 clickable）；补齐英文审批工具名 / 预览详情翻译，英文标题改为 `AI asks for permission`。14 项实测通过。包体：APK 8,511,128 字节 SHA-256 `7581ce8516432f69ee001b0b183b50e054eeb95ac044b27ee57c930b46e898d4`；源码 3,363,399 字节 SHA-256 `254e10643088ee69aaf14a46a332e5bdd24c0f44a463ef272e0db28dc7e7f5b1`。

## v1.11.1（2026-12-31）· 其他功能全量复查与稳定性修复

修复 12 组问题（`run_shell` stdin 卡死、HTTP 200 空响应误判成功、删除模型误删同名文件、重名保存二次冲突、重复下载、下载中删除竞态、技能 / 历史确认框被遮挡、API Key 只能显示不能藏回、切语言丢未保存设置、Activity 销毁未中止在线 Agent、文件备份失败残留与撤销吞异常、浏览器下载未断开连接）并加固面板移除窗口的点击时机。14 项实测通过。

## v1.11.0（2026-12-31）· 输入 API 后查询可用模型并选择

设置页新增「查询可用模型」，`NetClient.fetchModels()` 拉取 OpenAI 兼容 `/models`，原生底部弹层 `ModelPickerSheet.java` 支持搜索、去重、当前模型「使用中」、点选即用，Base URL 容错与 401 / 404 / 429 / 空列表错误提示，中英双语。18 项实测通过。

## v1.10.0（2026-12-29）· 中英界面语言 + 10 项界面问题自查修复

设置页底部新增独立「语言 / Language」卡片（首页不放），简体中文 / English，保存本机、切换立即生效并保持滚动位置；`Lang.java` 约 300 条词条 + 约 60 条正则规则；修复专家计数、版本行、输入框 hint、服务商列表、悬浮窗通知 / 面板、模型库、本地对话、技能弹层、设置页跳顶等 10 项。

## 更早版本（摘要）

- **v1.9.1（2026-12-29）**：修复自动看视频被悬浮面板吃掉手势（假计数）、看视频途中打开面板再次遮挡上滑、Android 7 首次启动自动弹软键盘；实测 ×3 真实滚动、×5 面板自动收起、中途停止 4/5。
- **v1.9.0（2026-12-29）**：新增 `FatFishView.java` 原生 Canvas 小肥鱼 / 大肥鱼悬浮助手、252dp 浅色面板、拖动吸边、看视频绿色进度环、通知小鱼图标；修复 12 项悬浮窗 / 通知 / 旋转 / 连点等问题。
- **v1.8.0（2026-12-29）**：本地 GGUF 换 llama.cpp b6000（x86_64 + arm64-v8a），修复「下载的本地模型点使用全部加载失败」；在线思考过程兼容 7 种字段与 `<think>` 拆分，三档可调；新增 `ShellBridge.java` + `run_shell` 与 `AppBridge.java` + `app_control`；修复 9 项。
- **v1.7.0（2026-12-28）**：新增内置浏览器 `BrowserPage.java`（起始页 / 地址栏 / 下载 / 错误页 / 最近访问）；设置页新增七牛云 AI 预设（不内置 Key）；修复 13 项。
- **v1.6.0（2026-12-28）**：修复模型详情删除确认框被遮挡、释放 llama 引擎并校验删除结果；新增对话思考框自动展开、tokens / 用时 / 步数统计；新增内置 HTTP 服务器 `LocalServer.java` 与 HTML 预览 / 源码切换。
- **v1.5.0（2026-12-27）**：主页「模型」药丸接入本地 GGUF，离线流式推理；新增 `LocalEngine` / `LocalAgent` / `ChatModelSheet`。
- **v1.4.1（2026-12-27）**：悬浮球通知撤销、空闲不显示停止按钮、专家切换刷新、设置滚动保持、无障碍状态自动刷新、看视频并发等修复。
- **v1.4.0（2026-12-27）**：8 位内置专家 + 7 个内置 Skill（支持自定义）、悬浮球 / 悬浮面板 / 前台服务、无障碍服务 + `phone_*` 工具与自动看视频；`stopWithTask=false` + `onTaskRemoved` 保活。
- **v1.3.0**：内置 llama.cpp JNI 本地 GGUF 离线推理（x86_64 + arm64-v8a）。
- **v1.2.0**：模型库、Hugging Face 搜索、GGUF 校验、断点续传下载与删除。
- **v1.1.0**：纯原生 UI 重写，移除 WebView 套壳与 HTML 页面。
- **v1.0.0**：首个版本：对话 + 工具调用 + 文件审批与撤销。
