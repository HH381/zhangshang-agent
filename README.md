# 掌上Agent v1.14.0

**中文** | [English](README.en.md)

> 一个会自己动手的纯原生安卓 AI 智能体（Java + 系统控件；WebView 只用于 HTML 预览与内置浏览器渲染网页）。

像豆包 / WorkBuddy 一样对话；可以读写你授权的手机文件、生成 Word 与网页、下载 GGUF 模型离线聊、用 `run_shell` 执行命令与脚本、用内置服务器预览 HTML；配合「小肥鱼 / 大肥鱼」悬浮球与无障碍服务，**经你点「允许执行」后真正点击控件、长按、输入文字、滑动、打开应用、切换最近任务与拉下通知栏**。**每一次改动，都先经过你允许。**

## v1.14.0 更新（当前版本）· 真实手机操控：点击 · 长按 · 输入 · 滑动 · 多任务

版本 `1.14.0`（versionCode 20），与 v1.0–v1.13.1 同签名，可直接覆盖升级，数据保留。回应「加入它能点击东西，并且能实现真正的操控」——AI 不再只是聊天、看屏幕或假装点击，而是**在用户批准后真正操作手机**，并在操作后读屏或等待验证。

### 新增与增强工具

- **读屏（只读，无需批准）**：`phone_screen` 输出当前 App、屏幕尺寸与最多 120 个可见节点（`#编号`、`[可点击][输入框][已勾选][已聚焦][已禁用][密码框][可长按]`、坐标与边距）；`phone_wait` 可按秒、按文字出现、按 App 到前台轮询等待，超时返回普通提示。
- **点击 `phone_tap`**：按 `text`（忽略大小写、空格、连字符、破折号、全半角差异）、`index` 或 `x+y` 点击；优先无障碍 `ACTION_CLICK`，不可点击时回退手势坐标点击。
- **长按 `phone_long_press`**：按 `index / text / x+y`，时长 300–3000ms（默认 650ms）。
- **输入文字 `phone_input`**：`value` 传内容，默认已聚焦/首个输入框，可用 `index` / `hint` 定位；`append=true` 追加、`submit=true` 提交（Android 11+ 用 `ACTION_IME_ENTER`，旧系统明确提示）；`ACTION_SET_TEXT` 失败用剪贴板粘贴兜底；自动拒绝密码框。
- **滑动 `phone_swipe`**：`direction` 上下左右或 `x1/y1/x2/y2` 精确滑动，`duration` 50–3000ms、`times` 1–10。
- **应用与导航**：`phone_open_app`（等目标 App 到前台）、`phone_back`、`phone_home`、`phone_recents`（最近任务）、`phone_notifications`（拉下通知栏）。
- **审批不缺席**：只读的 `phone_status / phone_screen / phone_wait` 不打扰；所有会改动屏幕或输入的操作都先弹审批，对话页、小肥鱼悬浮面板、通知栏三处入口任一允许/拒绝都生效。
- **无悬浮球也能用**：若 AI 刚读过别的 App、审批卡在对话页，点「允许执行」后自动把刚才的 App 切回前台并刷新节点再执行，不会误点聊天记录。
- **新增内置 Skill「手机操控」**（`sk_phone_control`），并更新自动看视频 Skill 与系统提示词。

### 本轮修掉的 bug

| # | 问题 | 修复 | 实测 |
|---|---|---|---|
| 1 | 系统设置里点不到 `Wi-Fi`（系统文字是 `Wi‑Fi`，U+2011 非断行连字符） | 新增 `normKey()`：NFKC + 去空格/连字符/破折号/下划线 | `t11tap` 成功打开 Wi‑Fi 设置页 |
| 2 | 无悬浮球时在对话页允许后仍点不到上方 App 的控件 | `prepareForAction()` 把上次读屏的 App 切回前台并刷新节点；`locateByText` 优先在目标 App / 上次节点 / 其他无障碍窗口查找，支持后台 `ACTION_CLICK` | 最终包关闭悬浮球实测：点允许后自动切回 Settings 并成功打开 Wi‑Fi 设置页 |
| 3 | 新审批卡出现在屏幕底部时被输入栏遮挡，看不到「允许执行」 | `scrollToBottom()` 增加 `OnGlobalLayoutListener` + 120ms 延迟补滚，等新卡片布局完成后再滚到底 | 最终包实测：无需手动滚动即可看到完整审批卡与允许按钮 |
| 4 | 输入文字 / 追加 / 提交兼容性 | `ACTION_SET_TEXT` + 剪贴板 `ACTION_PASTE` 兜底，自动聚焦、输入框定位、密码框检查、`append` / `submit` | `t11input` 输入 `bluetooth` 再追加 ` x`，屏幕显示 `bluetooth x` |
| 5 | 新工具中英文与设置页说明缺失 | `Lang.java` 补新工具标签与说明翻译；设置页更新无障碍副标题并新增「真实操控」说明段 | 中文字符串与 Lang key 交叉核对一致；设置页截图确认 |

### 模拟器实测（Android 7.0 API 24 x86_64 · 540×960）

- `t11tap` 文字 `Wi-Fi` 点击 → 进入 `WifiSettingsActivity`；`t11index` 节点 #6 点击 → `method:"accessibility"` 打开 Wi‑Fi 设置；`t11coord` (134,254) 坐标点击 → `method:"gesture"`，读屏确认在 Wi‑Fi 设置。
- `t11input` 点搜索按钮 → 输入 `bluetooth` → 追加 ` x` → 输入框显示 `bluetooth x`（9→11 字符）。
- `t11long` 长按 `bluetooth` → `method:"accessibility"`，节点 3→14 个。
- `t11swipe` 上滑 + 坐标滑动 → Wi‑Fi 行 y 254→164，第二次后顶部为 Display，节点 15→31→33。
- `t11recents` 最近任务 ×2 → 回桌面 → 通知栏 → 读屏：全部 ok，读到 System UI 通知栏/快捷设置 66 个节点。
- `t11wait` 按秒 / 文字超时 / 打开设置 / 等待前台为设置 1.4 秒 / `phone_status`：通过，超时为普通提示而非报错。
- `t11bad` 点击不存在文字：返回明确 JSON 错误并提示先 `phone_screen`，无崩溃、无误点。
- 无悬浮球路径：最终包 `t11tap` 在对话页点「允许执行」→ 自动切回 Settings → 真正点开 Wi‑Fi 设置页；审批卡自动滚到底。
- 完整记录（13 项实测、5 个修复、限制说明）见 [v1.14.0 测试报告](https://aka.doubaocdn.com/s/kwQA2fprxF)。

### 如实说明 / 已知限制

- 本轮在 Android 7.0（API 24）x86_64 模拟器验证，未在真实品牌手机（MIUI / HyperOS / 鸿蒙等）逐台实测；厂商系统可能对后台弹出、无障碍、剪贴板有额外限制，首次开启请按系统提示授权。
- 操控测试使用本地 mock LLM 驱动每一步工具调用，未使用真实 API Key；真实模型是否能正确调用这些工具取决于模型能力。
- `phone_input` 的 `submit` 在 Android 11+ 用 `ACTION_IME_ENTER`，Android 7–10 返回明确提示；密码框 / 验证码输入会被拒绝。
- 长按与通知栏在 API 24 模拟器验证了动作成功与界面变化；不同 App / 厂商通知栏结构、长按菜单样式不同，节点数量会有差异。
- 旧版模型 / API / 文件 / 浏览器等功能这轮未全部重跑，沿用 v1.13.1 结论；真实在线 API 仍只用 mock 与测试 Key 验证，未使用真实付费 Key。

## 下载与安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | GitHub Actions 云端自动构建的 v1.14.0 APK 与完整源码包 |
| ⬇️ **[掌上Agent-v1.14.0.apk](https://aka.doubaocdn.com/s/Dlg9Uoplhp)** | 安装包（8,556,184 字节 ≈ 8.2 MB），Android 7.0+ 直接安装（CDN 直链） |
| [掌上Agent-v1.14.0-源码.zip](https://aka.doubaocdn.com/s/czO9mAUgvE) | 完整源码 + b6000 本地推理库 + 资源 + 签名密钥 + mock（3,421,853 字节 ≈ 3.3 MB） |
| [下载页（HTML 中文）](https://aka.doubaocdn.com/s/WHKcUMSgKY) | 真实操控说明 + 修复清单 + 实机截图；二维码指向这里 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/sUwneB1C7p) | 全部功能、页面与配置细节（含第二十四章 v1.14.0） |
| [测试报告 · 掌上Agent-v1.14.0-测试报告.md](https://aka.doubaocdn.com/s/kwQA2fprxF) | 9 个操控场景 + 最终包复测、5 个修复、限制说明 |

- 版本 `1.14.0`（versionCode 20）· 包名 `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK：8,556,184 字节 · SHA-256 `6756234a527668b97344fbbcd17125dcb3e6bc2049bf413736f52be0982d6a96`
- 源码包：3,421,853 字节 · SHA-256 `aa1794fc704e619bcd6a49100ccab8af0bfc60ffe61466fdd91e3448b7402083`
- GitHub Actions 用同一份 v1.14.0 源码包与同一签名证书云端构建，因 ZIP 时间戳不同 SHA-256 可能不同，以实际下载文件为准。
- 与 v1.0–v1.13.1 同签名，可直接覆盖升级并保留数据。下载链接为 CDN 直链；失效请到 Releases 下载或提 Issue。

### 安装步骤

1. 下载 `掌上Agent-v1.14.0.apk`，在通知栏或文件管理器点击安装；首次安装按提示允许「安装未知应用」。已装旧版可直接覆盖。
2. 打开 App →「设置」→「手机控制」：开启「小肥鱼大肥鱼悬浮球」（首次允许显示在其他应用上层）与「无障碍服务」（在系统无障碍列表找到「掌上Agent」开启）。不开启悬浮球也能在对话页审批，但推荐开启以获得目标 App 上方直接批准。
3. 回对话页说一句试试，例如「打开设置，找到 Wi‑Fi 并点开」「在设置搜索框输入 bluetooth 再追加 x」「打开抖音看 3 个视频」。AI 会先读屏、弹出确认卡，点「允许执行」后才真正动手，并自动读屏或等待验证结果。
4. 设置 →「模型服务」照常配置在线 API（支持豆包 · 火山方舟、腾讯云 Token Plan、DeepSeek、通义千问、Kimi、硅基流动、智谱、七牛云、OpenAI、自定义），或到「模型」页下载 GGUF 本地模型；「语言」可切换 English。

## 主要功能

- **真实手机操控（v1.14.0）**：读屏、点击文字 / 节点编号 / 坐标、长按、输入文字并追加 / 提交、滑动翻页、打开应用、返回 / 桌面 / 最近任务 / 通知栏；全部改动类动作先审批后执行。
- **AI 请求允许全入口（v1.11.2）**：对话卡 / 小肥鱼悬浮面板 / 通知栏统一审批；其他 App 时自动弹面板或自动切回目标 App；橙色「!」角标、允许执行 / 拒绝、处理中状态与停止清理。
- **小肥鱼 / 大肥鱼悬浮助手（v1.9.x）**：`FatFishView.java` 原生 Canvas 原创蓝色胖鱼；浅色面板支持形态切换、拖动吸边、看视频绿色进度环、审批卡与关闭；前台服务保活，划掉后台任务继续。
- **官方 API 预设（v1.13.x）**：豆包 · 火山方舟与腾讯云 Token Plan（WorkBuddy 同源），支持查询可用模型（过滤非对话模型）、测试连接、思考三档、始终思考保护、`reasoning_content` / `encrypted_content` 回传。
- **控制中心（v1.12.0）**：8 层状态自检、脱敏诊断、完整 / 配置快照、改前自动快照、一键恢复与撤回、5 个内置预设、自定义预设与规则、最近动作审计。
- **中英双语界面（v1.10.0 起）**：设置底部「语言」切换；v1.14.0 补新工具标签与说明翻译。
- **改文件先审批 / 可撤销**：写入、删除、移动、新建文件夹、生成 Word 都弹审批卡与 Diff；自动备份可一键撤销；`run_shell` 命令 / 脚本同样先审批。
- **纯原生 Android**：Java + Android 系统控件；WebView 只用于工作区 `.html` 预览与内置浏览器网页渲染。
- **专家与 Skill**：8 位内置专家 + Skill 包（含「手机操控」「自动看视频」），支持新建 / 编辑 / 删除 / 开关自定义 Skill。
- **本地 GGUF 模型库 + 主页离线对话**：llama.cpp b6000（x86_64 + arm64-v8a），精选模型 + Hugging Face 搜索 + 断点续传；「在对话中使用」把主页切换到离线推理。
- **内置浏览器 / 内置 HTTP 服务器 / HTML 预览 / app_control**：见完整使用说明。

## 仓库内容

- `README.md`（中文）/ `README.en.md`（英文）：简介与下载；完整手册见 [README-掌上Agent.md](https://aka.doubaocdn.com/s/sUwneB1C7p)
- `.github/workflows/build-apk.yml`：下载并校验 v1.14.0 源码包 → 构建 APK → 发布 GitHub Release
- `docs/CHANGELOG.md`：版本历史
- `scripts/get_source.sh`：一键下载、校验并解压完整源码包
- `.gitignore`：构建产物忽略规则

> 说明：GitHub 连接器只能写入文本文件，不能上传二进制；因此 APK 由 GitHub Actions 云端构建并发布到 Releases 页面。

## 从源码构建

需要 JDK 17、Android SDK（android-34、build-tools 34.0.0）、`curl` / `unzip`；不需要 Gradle：

```bash
# 1. 获取完整源码包（校验 SHA-256 并解压到 ./zhangshang-agent/）
bash scripts/get_source.sh
# 2. 修改 build.sh 顶部的 JAVA_HOME、SDK 路径与签名 keystore 路径 / 密码
cd zhangshang-agent
./build.sh            # 输出 ../掌上Agent-v1.14.0.apk
```

- 本地推理库与启动图标已包含在源码包内；只改 Java / 资源无需 NDK。重编 llama.cpp：`jni/build_native.sh`（NDK r26d + llama.cpp b6000 源码）。
- 本地 Mock：`python3 test/mock_llm_v1140.py 8768`（v1.14.0 手机操控 mock：`t11tap / t11index / t11coord / t11input / t11long / t11swipe / t11recents / t11wait / t11bad`；Key 用 `test-key-ok`）。App 设置 Base URL 填 `http://10.0.2.2:8768/v1`、模型 `mock`。
- 签名密钥仅用于同作者覆盖升级；二次分发或上架请换自己的 keystore，不要公开签名密钥。

## 已知限制

- v1.14.0 的操控只在 Android 7.0 API 24 x86_64 模拟器验证，未在 ARM 真机、Android 8–15 真机回归；未逐台验证 MIUI / HyperOS / 鸿蒙等厂商对后台弹出、无障碍、剪贴板的限制。
- 操控测试由本地 mock LLM 驱动工具调用，未使用真实 API Key；真实模型是否能正确调用新工具取决于模型能力。
- 密码框 / 验证码输入会被拒绝；`submit` 在 Android 7–10 返回明确提示；不同 App 长按菜单与不同厂商通知栏结构不同。
- 官方预设是 API Key 接入，**不是账号登录**；个人豆包 / WorkBuddy 账号没有官方开放的模型调用接口。
- 旧的 v1.13.x 模型 / API / 文件 / 浏览器等功能本轮未全部重跑，沿用 v1.13.1 结论；真实在线 API 仍只用 mock 与测试 Key 验证。
- 更多细节见[使用说明](https://aka.doubaocdn.com/s/sUwneB1C7p)（中文）；测试记录见 [v1.14.0 测试报告](https://aka.doubaocdn.com/s/kwQA2fprxF)（中文）。

## 隐私

对话记录（含加密思考字段）、API Key、文件备份、快照（配置与工作区副本）、模型下载记录、浏览器最近访问与界面语言只保存在本机（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在使用在线对话时发送给你配置的模型接口）。手机操控仅读取当前屏幕可见节点，所有改动类操作先经你同意后执行。
