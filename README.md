# 掌上Agent v1.17.0

**中文** | [English](README.en.md)

> 一个会自己动手的纯原生安卓 AI 智能体（Java + 系统控件；WebView 只用于 HTML 预览与内置浏览器渲染网页）。

像豆包 / WorkBuddy 一样对话；可以读写你授权的手机文件、生成 Word 与网页、下载 GGUF 模型离线聊、用 `run_shell` 执行命令与脚本、用内置服务器预览 HTML；配合「小肥鱼 / 大肥鱼」悬浮球与无障碍服务，**经你点「允许执行」后真正点击控件、长按、输入文字、滑动、打开应用、切换最近任务与拉下通知栏，还能真正截屏并同时保存到工作区与系统相册**。**每一次改动，都先经过你允许。**

## v1.17.0 更新（当前版本）· 真截屏进相册 · 真触屏输入 · 对话产物联动清理 · 清理缓存

版本 `1.17.0`（versionCode 24），与 v1.0–v1.16.1 同签名，可直接覆盖升级，数据保留。

### 新增

- **真正可用的截屏（`phone_screenshot` / 设置页「立即截屏」）**：同时保存两份：工作区 `/工作区/屏幕截图/screen_yyyyMMdd_HHmmss_SSS.png` 与系统相册 `Pictures/掌上Agent/同名.png`。Android 11+ 且无障碍已连接用 `AccessibilityService.takeScreenshot()` 免额外授权；Android 7–10 或无障碍未连接弹一次系统屏幕捕捉授权（透明 `ScreenCaptureActivity` → `ScreenCaptureService` 前台服务 + `MediaProjection` + `ImageReader` 单帧 PNG），45 秒超时并说明原因。API 29+ 用 MediaStore `RELATIVE_PATH=Pictures/掌上Agent` + `IS_PENDING` 保存，无需存储权限；Android 7–9 写公共相册并媒体扫描，设置页提供「授予相册权限」。失败给出明确中文原因（取消 / 不支持 / FLAG_SECURE / 相册失败但工作区已保存），结果说明路径、截屏方式与产物归属。
- **真正能点、能输**：`phone_tap`（index / 文字 / 坐标，优先无障碍点击、失败改手势，批准后自动切回目标 App 再执行）与 `phone_input`：定位输入框（已聚焦 / 首个可编辑 / index / hint / 屏幕位置 / 文字）→ 拒绝密码框 → 主动聚焦（`ACTION_FOCUS`，必要时手势点中心）→ `ACTION_SET_TEXT` 写入并读回校验 → 失败改用剪贴板全选粘贴 `ACTION_PASTE` 兜底 → 仍失败明确报错；支持 `append=true` 追加与清空，最多 10000 字符；返回 `method / verified / characters / text / readback / summary`；Android 11+ `submit=true` 支持 `ACTION_IME_ENTER`。
- **对话产物归属与删除对话联动清理（`ArtifactStore`）**：`Data.Artifact` / `Chat.artifacts` 记录类型（`workspace` / `gallery`）、路径、URI、文件名、大小、时间，兼容旧对话 JSON；自动登记 `write_file` / `create_docx` 新建文件、`move_file` 路径迁移、`run_shell` 执行前后快照差异的新建/变更文件、`phone_screenshot` / `phone_screen` 截屏（工作区 + 相册两条）；覆盖用户原有且非本对话新建的文件不抢占登记。删除对话前动态列出将清理的工作区文件 N 个（大小）、系统相册截图 N 张（大小）、改动备份 N 份（大小）与合计；共享产物保留；确认后同步删除工作区文件、相册截图（含 MediaStore 记录）与备份、修剪空目录，不影响其他对话；删除当前对话后自动新建空对话；历史列表与对话提示显示「产物 N 个（大小）」。
- **清理缓存 / 清理产物（`StorageManager` + `storage_stats` / `clean_storage` + 文件页「存储与缓存」卡片）**：卡片展示临时缓存（内部 + 外部 cache）、工作区全部文件（含截图张数）、改动备份份数/大小、相册截图张数/大小、已登记产物去重数量/大小、设备可用/总空间与占用说明。**清理缓存**只删内部/外部 cache 可再生成文件，不动对话、设置、API Key、工作区、备份、相册；**清理产物**删全部登记产物（工作区 + 相册）、清空 `屏幕截图` 目录剩余、兜底清理相册本应用截图、清空改动备份与所有对话产物清单并修剪空目录，保留未登记且不在截图目录中的其他工作区文件、对话记录、设置与 API Key；确认框列明将删/保留项；不可恢复。清理后若备份不存在，工具卡显示「改动备份已清理（清理产物时移除），无法撤销」而不显示无效撤销按钮。
- **实测发现并修复 2 个 Bug**：① Android 7–9 清理产物时 MediaStore 旧记录异步残留导致相册截图重复计数/释放空间虚高（实际 1 张 404 KB 却报 2 张、1.2 MB）→ `GallerySaver.delete` 删文件后同步按 `DATA` 删除媒体库记录，`deleteAllAppScreenshots` 在 API < 29 只统计仍真实存在的文件；回归结果「229 KB：工作区 1 个、相册 1 张」。② 清理产物后原工具卡仍显示「撤销这次改动」→ 新增 `FsBridge.hasBackup(id)` 检查备份 JSON，不存在则显示「改动备份已清理（清理产物时移除），无法撤销」。

### 实测（Android 7.0 API 24 x86_64 模拟器 1080×1920 + 真实测试 App + 本地 mock 8790）

| 测试项 | 结果 |
|---|---|
| `phone_screenshot`（API 24） | 通过：取消授权返回明确原因；批准后保存工作区 119,890 B 与相册 `Pictures/掌上Agent` 同名 PNG，MediaStore `_id=11`，自动登记 workspace + gallery 产物 |
| 设置页「立即截屏」 | 通过：413,608 B 截图保存工作区与相册，弹窗「截屏已保存」列出路径与方式 |
| 真实触屏（`phone_open_app` / 文字 `phone_tap`） | 通过：批准后前台 `com.example.inputtest`；自动切回目标 App；`method=accessibility`，输入框获焦 |
| 真实输入（`phone_input`） | 通过：`method=set_text, verified=true, characters=14, readback=掌上Agent 测试 123`，测试 App 输入框真实显示文字 |
| 点击「提交」与坐标 (540,980) | 通过：提交 `method=accessibility`（已提交、提交 1 次）；坐标 `method=gesture`（按钮2 1 次） |
| 写文件 / 覆盖备份 / 多对话隔离 | 通过：新建 24 B → 覆盖 34 B（备份 2 份，产物大小更新 34）；对话 B 独立登记，历史列表显示各自产物数 |
| 删除非当前对话 A | 通过：确认弹窗「工作区 2 个 117 KB · 相册 1 张 117 KB · 备份 2 份 360 B」；确认后 A 产物、相册目录/MediaStore、2 份备份全清；对话 B 文件与备份保留 |
| 清理缓存 UI / 工具 | 通过：30 KB 1 个文件 → 「缓存已清理 已释放 30 KB：临时缓存 1 个文件」；`clean_storage(cache)` freedBytes=20480；其他数据不变 |
| 清理产物（修复后） | 通过：117,394 B 截图两副本 → 「已释放 229 KB：工作区文件 1 个；相册截图 1 张；改动备份 0 份；已清空 1 条对话的产物记录」；未登记 `用户文件.txt`、对话、设置/API Key 保留 |
| 删除当前对话 / 无崩溃 | 通过：自动新建空对话，设置与未登记文件保留；logcat 无 FATAL EXCEPTION |

### 如实说明 / 已知限制

- 测试机只有 Android 7.0（API 24）模拟器，无 Android 11+/12 真机与 vivo 真机：Android 11+ 无障碍 `takeScreenshot()` 免授权截屏、Android 10+ MediaStore scoped storage 保存/清理、Android 11+ `ACTION_IME_ENTER` 提交仅完成编译与代码走查；
- `phone_input` 剪贴板粘贴兜底（`ACTION_PASTE`）本次未触发（API 24 `ACTION_SET_TEXT` 一次成功并读回一致），仅代码走查；未构造 `FLAG_SECURE` 防截屏页面；v1.16.1 的 vivo 微信空节点兼容分支本次未回归（相关代码未改动）；
- 全部自动化测试由本地 mock 与测试 Key 驱动，未使用真实 API Key。

## 下载与安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | GitHub Actions 云端自动构建的 v1.17.0 APK 与完整源码包 |
| ⬇️ **[掌上Agent-v1.17.0.apk](https://aka.doubaocdn.com/s/TuQrIQV3M0)** | 安装包（8,605,336 字节 ≈ 8.6 MB），Android 7.0+ 直接安装（CDN 直链） |
| [掌上Agent-v1.17.0-源码.zip](https://aka.doubaocdn.com/s/3e99YvHyXl) | 完整源码 + b6000 本地推理库 + 资源 + 签名密钥 + mock（3,506,553 字节 ≈ 3.5 MB） |
| [下载页（HTML 中文）](https://aka.doubaocdn.com/s/yfuNVsbYV8) | v1.17.0 真截屏/真实触屏输入/产物清理/清理缓存 + 实测截图；二维码指向这里 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/HIP6AsVlxl) | 全部功能、页面与配置细节（含第二十八章 v1.17.0） |
| [测试报告 · 掌上Agent-v1.17.0-测试报告.md](https://aka.doubaocdn.com/s/W4K4rGgTmF) | 20 项实测、2 个 Bug 修复、限制与证据 |

- 版本 `1.17.0`（versionCode 24）· 包名 `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK：8,605,336 字节 · SHA-256 `5d34c4f170ec780980c24ad330f60ec4195607d5103bfa6b9b046d3802e3f842`
- 源码包：3,506,553 字节 · SHA-256 `2ed00cda7b1566599da707541aa04eb79ceac14a183608d93b158d7ca172ec1c`
- GitHub Actions 用同一份 v1.17.0 源码包与同一签名证书云端构建，因 ZIP 时间戳不同 SHA-256 可能不同，以实际下载文件为准；与 v1.0–v1.16.1 同签名，可直接覆盖升级并保留数据。

### 安装步骤

1. 下载 `掌上Agent-v1.17.0.apk` 安装；已装旧版可直接覆盖升级。
2. 打开 App 配置在线 API（豆包 · 火山方舟、腾讯云 Token Plan、DeepSeek、通义千问、Kimi、硅基流动、智谱、七牛云、OpenAI、自定义）或到「模型」页下载 GGUF 本地模型；设置 →「语言」可切换 English；Android 7–9 建议到设置 → 手机控制 → 「授予相册权限」。
3. 要到手机控制：设置 → 手机控制 → 开启「小肥鱼大肥鱼悬浮球」，再到系统无障碍打开「掌上Agent」，点「检测手机控制」确认连接与读屏正常。
4. 回到对话，直接说「帮我截屏」「打开设置看看屏幕上有什么」或「点输入框输入文字」；每次改屏操作都会先弹出「AI 请求你的允许」，点「允许执行」才动作。文件页可查看存储占用并清理缓存/产物。

## 主要功能

- **真截屏 + 相册 + 清理（v1.17.0）**：`phone_screenshot` 双保存（工作区 + 相册）、MediaProjection 系统授权/Android 11+ 免授权、对话产物归属、删除对话联动清理、存储与缓存卡片、清理缓存/清理产物、`storage_stats` / `clean_storage` 工具。
- **真实触屏与输入（v1.17.0）**：点击/长按/滑动/打开应用/输入文字，输入框聚焦 + 读回校验 + 剪贴板粘贴兜底，批准后自动切回目标 App。
- **vivo 微信空节点兼容与读屏诊断（v1.16.1）**：五层读屏链、完整空树诊断、临时触摸探索探测（finally 自动恢复）、坐标点击兜底与中英提示。
- **悬浮窗工作状态（v1.16.0）**：蓝环 + 面板/通知栏实时阶段、模型、步数、用时；停止任务随时中止；结束显示 ✓ 完成 / ■ 已停止；中英双语。
- **后台任务不中断（v1.15.0）**：`AgentHub` + `TaskKeepAliveService`；切后台 / 退出界面 / Activity 销毁后任务继续，通知栏可停止，待审批提醒。
- **402 误报修正与自动重试（v1.15.0）**：402 改「服务商拒绝计费请求」并给出排查项；七牛 15 分钟延迟提示；网络错误 / 429 / 5xx 自动重试最多 2 次。
- **AI 请求允许全入口（v1.11.2）**：对话卡 / 小肥鱼悬浮面板 / 通知栏统一审批；其他 App 时自动弹面板或自动切回目标 App。
- **小肥鱼 / 大肥鱼悬浮助手（v1.9.x）**：`FatFishView.java` 原生 Canvas 原创蓝色胖鱼；浅色面板支持形态切换、拖动吸边、看视频绿色进度环、审批卡与关闭。
- **官方 API 预设（v1.13.x）**：豆包 · 火山方舟与腾讯云 Token Plan（WorkBuddy 同源），支持查询可用模型、测试连接、思考三档、`reasoning_content` / `encrypted_content` 回传。
- **控制中心（v1.12.0）**、**中英双语界面**、**改文件先审批 / 可撤销**、**纯原生 Android**、**专家与 Skill**、**本地 GGUF 模型库 + 主页离线对话**（llama.cpp b6000，x86_64 + arm64-v8a）。

## 仓库内容与从源码构建

- `README.md`（中文）/ `README.en.md`（英文）· `.github/workflows/build-apk.yml`（下载并校验 v1.17.0 源码包 → 构建 APK → 发布 GitHub Release）· `docs/CHANGELOG.md` · `scripts/get_source.sh` · `.gitignore`
- GitHub 连接器只能写入文本文件，不能上传二进制；因此 APK 由 GitHub Actions 云端构建并发布到 Releases 页面。

需要 JDK 17、Android SDK（android-34、build-tools 34.0.0）、`curl` / `unzip`；不需要 Gradle：

```bash
# 1. 获取完整源码包（校验 SHA-256 并解压到 ./zhangshang-agent/）
bash scripts/get_source.sh
# 2. 修改 build.sh 顶部的 JAVA_HOME、SDK 路径与签名 keystore 路径 / 密码
cd zhangshang-agent
./build.sh            # 输出 ../掌上Agent-v1.17.0.apk
```

- 本地推理库与启动图标已包含在源码包内；只改 Java / 资源无需 NDK。重编 llama.cpp：`jni/build_native.sh`（NDK r26d + llama.cpp b6000 源码）。
- 本地 Mock：`python3 test/mock_llm_v1170.py`（端口 8790，Key 用 `test-key-123456`；App 设置 Base URL 填 `http://10.0.2.2:8790/v1`、模型 `mock-agent`）。
- 签名密钥仅用于同作者覆盖升级；二次分发或上架请换自己的 keystore，不要公开签名密钥。

## 已知限制与隐私

- 本轮在 Android 7.0 API 24 x86_64 模拟器验证（1080×1920），没有 Android 11+/12 真机与 vivo V1986A 真机；未在 ARM 真机、Android 8–15 真机回归。Android 11+ 无障碍截屏、Android 10+ MediaStore 路径、`ACTION_IME_ENTER` 自动提交未在真机运行；`phone_input` 剪贴板粘贴兜底与 FLAG_SECURE 页面未触发。
- 测试由本地 mock LLM 与测试 Key 驱动，未使用真实 API Key；本地 GGUF 推理本轮未用真实模型复测；官方预设是 API Key 接入，**不是账号登录**。更多细节见[使用说明](https://aka.doubaocdn.com/s/HIP6AsVlxl)；测试记录见 [v1.17.0 测试报告](https://aka.doubaocdn.com/s/W4K4rGgTmF)。
- 对话记录、API Key、文件备份、快照、模型下载记录、浏览器最近访问与界面语言只保存在本机，不会上传到其他服务器（仅使用在线对话时发送给你配置的模型接口）。手机操控仅读取当前屏幕节点，所有改动类操作先经你同意后执行；删除对话 / 清理产物只按上述口径清理本应用登记或保存的内容。
