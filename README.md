# 掌上Agent v1.18.0

**中文** | [English](README.en.md)

> 纯原生安卓 AI 智能体（Java + 系统控件；WebView 只用于 HTML 预览与内置浏览器渲染网页）。像豆包 / WorkBuddy 一样对话，陪你改文件、写文档、查资料；经你允许后能控制手机、截屏、点击、输入文字，也能下载 GGUF 模型离线聊。**每一次改动，都先经过你允许。**

## v1.18.0 更新 · 对话长期记忆 · 删除对话同步删除记忆

版本 `1.18.0`（versionCode 26），与 v1.0–v1.17.0 同签名，可直接覆盖升级。

- **按对话隔离的长期记忆**：每条对话拥有自己的长期记忆（`id / text / ts`），随对话 JSON 持久化；最多 30 条、每条最多 400 字；不会带入其他对话。
- **AI 记忆工具**：`save_memory`（需允许，重复内容跳过）、`forget_memory`（需允许，按编号或关键词）、`list_memories`（只读免审批）；每轮系统提示词自动注入当前对话记忆（在线与本地离线模型都生效）。
- **顶栏「记忆」入口**：常驻显示「记忆 · 未启用 / 记忆 · N 条」；弹窗支持查看、手动添加、逐条删除（二次确认）与空状态说明。
- **删除对话 = 删除记忆**：历史副标题显示「· 记忆 N 条」；删除确认框明确提示「这条对话的 N 条长期记忆也会一并删除。」；删除后不影响其他对话；清空全部对话同步清空所有记忆。
- **中英文界面**：记忆入口、弹窗、历史副标题与提示全部适配 English。
- **并入原 v1.17.1 输入修复**：Android 7 剪贴板主线程 Looper 修复、旧系统读回全选 4096、粘贴兜底校验修正等；保留截屏进相册、真实触屏输入、产物清理、清理缓存与全部既有能力。

### 实测（Android 7.0 API 24 模拟器 + 本地 mock，测试 Key 非真实 Key）

| 测试项 | 结果 |
| --- | --- |
| `save_memory` 审批写入 | 通过：允许后 `ok=true, count=1`，prefs 当前对话写入记忆，另一对话为空 |
| 系统提示词注入 | 通过：下一轮 `sys_has_memory=true`，提示词含【当前对话的长期记忆】 |
| `list_memories` / `forget_memory` | 通过：只读返回 1 条；批准忘记后 `removed=1, count=0` |
| 删除对话同步删记忆 | 通过：确认框提示「1 条长期记忆也会一并删除」，确认后记忆文本检索为 0，另一对话保留 |
| 手动添加/删除/重启持久化 | 通过：chip 与列表刷新正确，强杀重启后仍为「记忆 · 1 条」 |
| 清空全部对话 / English UI | 通过：仅剩默认对话且记忆为空；`Memory · off`、`Memory in this chat` 等英文正常 |

> 如实说明：本地离线模型记忆注入、30 条 / 400 字上限、重复 noop、`forget_memory` 无匹配与悬浮面板记忆审批预览为代码走查；`UnreadableEdit` 最后一处旧系统读回修复已并入本版但未单独重跑；仅 Android 7.0 模拟器测试，无 Android 11+/12 与 vivo 真机。

## 下载与安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | GitHub Actions 云端自动构建的 v1.18.0 APK 与完整源码包 |
| ⬇️ **[掌上Agent-v1.18.0.apk](https://aka.doubaocdn.com/s/YPLxcislN3)** | 安装包（8,625,816 字节 ≈ 8.6 MB），Android 7.0+ 直接安装 |
| [掌上Agent-v1.18.0-源码.zip](https://aka.doubaocdn.com/s/YOcqLgb1Ky) | 完整源码 + b6000 本地推理库 + 资源 + 签名密钥 + mock（3,530,648 字节） |
| [下载页（HTML 中文）](https://4kd36qa6nxf5f.doubao.link/app/app_17n0h14cnav) | v1.18.0 更新说明 + 实测截图；二维码指向这里 |
| [完整使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/bRuhbCKiFs) | 全部功能、页面与配置细节（含第二十九章 v1.18.0） |
| [测试报告 · 掌上Agent-v1.18.0-测试报告.md](https://aka.doubaocdn.com/s/PuMzLujmjs) | 18 项记忆功能实测、证据、限制与截图清单 |

- 版本 `1.18.0`（versionCode 26）· 包名 `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK SHA-256：`4894920efa777f30ece8fc9c3d4b6a6d597a26564b2401dc7360c7d531d87cf5`
- 源码包 SHA-256：`0b7c76e2e48dce030ed8032e2919d764703951c6014be61e14016af8cf633a3d`
- GitHub Actions 用同一份源码包与同一签名证书云端构建，因 ZIP 时间戳不同 SHA-256 可能不同，以实际下载文件为准。

### 安装步骤

1. 下载 `掌上Agent-v1.18.0.apk` 安装；已装旧版可直接覆盖升级并保留对话、记忆与 API 配置。
2. 在「设置」配置在线 API 或到「模型」页下载 GGUF 本地模型；设置 →「语言」可切换 English。
3. 需要控制手机：设置 → 手机控制 → 开启「小肥鱼大肥鱼悬浮球」，再到系统无障碍打开「掌上Agent」并点「检测手机控制」。
4. 回到对话：说「记住我喜欢简短回答」让 AI 申请保存本对话记忆；点顶栏「记忆」查看/添加/删除；删除对话时该对话记忆会一并删除。

## 主要功能

- **对话长期记忆（v1.18.0）**：按对话隔离的 `MemoryStore`、`save_memory` / `forget_memory` / `list_memories`、系统提示词注入、顶栏记忆弹窗、删除/清空对话同步清记忆、中英文界面。
- **真实截屏与输入（v1.17.0）**：`phone_screenshot` 同时保存工作区与系统相册；`phone_tap` / `phone_input` 聚焦、写入并读回校验、粘贴兜底；删除对话联动清理该对话产物；文件页清理缓存 / 清理产物。
- **手机控制**：读屏、点击、长按、滑动、输入、打开应用、返回/桌面/最近任务，全部先经允许；悬浮小肥鱼实时显示 AI 工作状态。
- **专家与 Skill**：内置专家角色与技能包，支持自定义 Skill；设置页可切换。
- **模型与 API**：OpenAI 兼容接口、查询并选择可用模型、深度思考过程展示、本地 GGUF 引擎（llama.cpp b6000）。
- **内置服务器与浏览器**：文件页预览 HTML、内置 HTTP 服务器、浏览器标签页。
- **后台任务保活**：离开 App 后任务继续执行，通知栏可停止或处理审批。
- **100% 原生 Android**：Java + 系统控件，无 HTML 套壳。

## 源码构建

```bash
bash scripts/get_source.sh
cd zhangshang-agent
# 修改 build.sh 顶部 JAVA_HOME / SDK 路径后：
bash build.sh
```

## 更新日志

见 [docs/CHANGELOG.md](docs/CHANGELOG.md) 与 GitHub Releases。

## 说明

- 所有自动化测试由本地 mock 与测试 Key 驱动，未使用真实 API Key。
- 详细更新与限制见 Release 说明和 `掌上Agent-v1.18.0-测试报告.md`。
