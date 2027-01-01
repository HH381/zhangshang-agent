# 掌上Agent v1.13.1

**中文** | [English](README.en.md)

> 一个会自己动手的纯原生安卓 AI 智能体（Java + 系统控件；WebView 只用于 HTML 预览与内置浏览器渲染网页）。

像豆包 / WorkBuddy 一样对话；可以读写你授权的手机文件、生成 Word 与网页、下载 GGUF 模型离线聊、用 `run_shell` 执行命令与脚本、用内置服务器预览 HTML；配合「小肥鱼 / 大肥鱼」悬浮球与无障碍服务，还能一句话完成「打开抖音看 5 个视频」。**每一次改动，都先经过你允许。**

## v1.13.1 更新（当前版本）· 更新功能专项检测与修复

版本 `1.13.1`（versionCode 19），与 v1.0–v1.13.0 同签名，可直接覆盖升级，数据保留。本版专门复查 v1.13.0 新增的官方 API 预设（豆包 · 火山方舟 / 腾讯云 Token Plan · WorkBuddy 同源），先用 v1.13.0 原版复现问题再覆盖实测；**共定位并修复 8 个问题，另 1 项复核确认既有实现正确**。

- **高优先级修复**
  1. **火山方舟始终思考模型 ID 写法不匹配**：官方实际 ID 为连字符写法 `glm-5-4-261123`、`glm-5-3-flash-260828`，旧版选「关闭」仍发送 `thinking.type=disabled` 会 400。现统一把 `.` / `_` 归一化为 `-`，方舟匹配 `glm-5-4`、`glm-5-3-flash`、`kimi-k3`、`kimi-k2-8`；三档均跳过始终思考模型的 `thinking`。实测：v1.13.0 复现 `thinking=disabled`，v1.13.1 两模型均为 `thinking=none`。
  2. **Token Plan 补齐始终思考保护**：`kimi-k2.8-preview`、`minimax-m3.1-flash` 加入名单；`glm-5.4` / `glm-5.3` 系列按前缀匹配。实测 `minimax-m3.1-flash` 关闭、`kimi-k3.1-pro` 关闭、`glm-5.4` 开启请求均无 `thinking` 字段。
  3. **补全思考链回传**：Token Plan 的 Kimi 系列（含预设 `kimi-k3.1-pro`）以前完全没回填 `reasoning_content`，现在 `kimi-*` 按官方要求回填，GLM / MiniMax / DeepSeek 保持不回填；方舟补上 `glm-5-` 与 `kimi-`（含 `glm-5-2-260617`）。实测分别返回 `KIMI_HISTORY_OK` 与 `GLM52_HISTORY_OK`。
  4. **Kimi K3 测试连接**：Kimi K3 系列在 TokenHub / Kimi 官方接口要求 `max_completion_tokens`；现在仅 Token Plan / Kimi 官方接口改发 `max_completion_tokens: 16`，方舟及其他模型仍用 `max_tokens: 16`。实测测试连接成功。
- **中优先级修复**
  5. **方舟 `/models` 过滤非对话模型**：按 `domain` / `output_modalities` 过滤生图、视频、3D、音频、向量模型；mock 返回 6 条只显示 4 个对话模型，无这些字段的 OpenAI 兼容旧接口不受影响。
  6. **慢请求切换服务商串台**：切换服务商时作废在途查询 / 测试连接回调，并校验服务商 / Base URL / Key（测试连接再加模型）快照，不一致则丢弃并提示。用 25 秒慢 Key 实测：无旧模型弹层、无旧「连接成功」、按钮不卡、Key 清空。
- **细节健壮性**：非法 `thinkingMode` 归一到 `auto`；TokenHub 识别补 `.com/.cn` 与 `intl` 备用域名；方舟控制台链接修正为官方 `…/apiKey`；`testConnection` 补复制 `thinkingMode`。
- **复核通过（无改动）**：非流式 JSON 回退中的 `encrypted_content` 能保存并下一轮回传（`NONSTREAM_HISTORY_OK`）；`encrypted_content` 非字符串时被忽略且不崩溃（`BAD_ENC_IGNORED_OK`）。
- **实测**：Android 7.0 API 24 x86_64 模拟器，16 项记录，正式包冒烟通过（`hy4` 返回 `THINK_OK|thinking=disabled`，设置页显示 `v1.13.1 · 原生 Android`）。完整记录见 [v1.13.1 测试报告](https://aka.doubaocdn.com/s/svIwr0FqaA)。
- **如实说明**：官方接口实测使用本地 mock 与 `test-key-ok` / `test-key-slow`，未使用真实付费官方 Key；上述型号的始终思考 / 回填结论来自官方文档与代码核对，并在 mock 验证了 App 实际发出的字段；本轮聚焦 v1.13.0 更新路径，未完整重跑上一版 15 项旧回归；模拟器沙箱代理导致内置浏览器访问任意外网 HTTPS 报 SSL 证书错误属环境原因。**官方预设是 API Key 接入，不是登录个人豆包 / WorkBuddy 账号。**

## v1.13.0 回顾 · 官方 API 预设

- 新增两个合规**官方 API 预设**：**豆包 · 火山方舟**（`https://ark.cn-beijing.volces.com/api/v3`；候选 `doubao-seed-2-2-turbo-261215` / `doubao-seed-2-1-pro-260915` / `doubao-seed-2-1-lite-260915` / `doubao-seed-evolving`）与 **腾讯云 Token Plan（WorkBuddy 同源）**（`https://tokenhub.tencentmaas.com/plan/v3`；候选 `hy4` / `hy4-flash` / `minimax-m4` / `glm-5.4` / `kimi-k3.1-pro` / `deepseek/deepseek-flash`）。
- 预设卡片标注「官方 API 接入（不是账号登录）」，提供官方控制台链接；支持查询可用模型、测试连接、候选 chips / 手填、思考三档、`stream_options.include_usage` 与 `encrypted_content` / `reasoning_content` 回填。
- v1.13.1 已将方舟控制台链接修正为 `https://ark.volcengine.com/region:cn-beijing/apiKey`；腾讯云控制台为 `https://console.cloud.tencent.com/tokenhub/apikey`。

## 下载与安装

| 文件 | 说明 |
| --- | --- |
| ⬇️ **[GitHub Releases（推荐）](../../releases/latest)** | GitHub Actions 云端自动构建的 v1.13.1 APK 与完整源码包 |
| ⬇️ **[掌上Agent-v1.13.1.apk](https://aka.doubaocdn.com/s/3X3XOBWILH)** | 安装包（8,543,896 字节 ≈ 8.1 MB），Android 7.0+ 直接安装（CDN 直链） |
| [掌上Agent-v1.13.1-源码.zip](https://aka.doubaocdn.com/s/XRVvuauH9X) | 完整源码 + b6000 本地推理库 + 资源 + 签名密钥 + mock（3,400,202 字节 ≈ 3.2 MB） |
| [下载页（HTML 中文）](https://aka.doubaocdn.com/s/VIBjJZvRW4) | 检测与修复说明 + 实机界面截图；二维码指向这里 |
| [使用说明 README-掌上Agent.md](https://aka.doubaocdn.com/s/Tb6lJ8mmDB) | 全部功能、页面与配置细节（含第二十三章 v1.13.1） |
| [测试报告 · 掌上Agent-v1.13.1-测试报告.md](https://aka.doubaocdn.com/s/svIwr0FqaA) | 更新专项检测 16 项、8 个修复、修复前后对比与限制说明 |

- 版本 `1.13.1`（versionCode 19）· 包名 `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK：8,543,896 字节 · SHA-256 `a620efa47fe0366fd4531d2471e443a9096234610bf576731a558a6756875359`
- 源码包：3,400,202 字节 · SHA-256 `baa059bbc3e5a05d383b563dbe7da13b542e44bc071d7c1cf7f9c44173ab07a4`
- GitHub Actions 用同一份 v1.13.1 源码包与同一签名证书云端构建，因 ZIP 时间戳不同 SHA-256 可能不同，以实际下载文件为准。
- 与 v1.0–v1.13.0 同签名，可直接覆盖升级并保留数据。下载链接为 CDN 直链；失效请到 Releases 下载或提 Issue。

### 安装步骤

1. 下载 `掌上Agent-v1.13.1.apk`，在通知栏或文件管理器点击安装；首次安装按提示允许「安装未知应用」。已装旧版可直接覆盖。
2. 打开 App →「设置」→「模型服务」：服务商可选 **豆包 · 火山方舟** 或 **腾讯云 Token Plan（WorkBuddy 同源）**，点卡片里的「去官网控制台获取 API Key →」在官方控制台申请 Key 并填回；也可继续用 DeepSeek / 通义千问 / Kimi / 硅基流动 / 智谱 / 七牛云 / OpenAI / 自定义。
3. 点 **「测试连接」** → 点 **「查询可用模型」** 从 `/models` 列表搜索并点选（方舟的生图 / 向量等非对话模型会自动过滤），或直接点候选 chips / 手填模型 ID →「保存设置」。
4. 回对话页即可体验深度思考（自动 / 开启 / 关闭）与工具调用；设置滑到底部「语言」可切换 English。

## 主要功能

- **官方 API 预设（v1.13.0，v1.13.1 修复）**：豆包 · 火山方舟与腾讯云 Token Plan（WorkBuddy 同源），支持查询可用模型（过滤非对话模型）、测试连接、思考三档、始终思考保护、`reasoning_content` / `encrypted_content` 回传、官方控制台入口、切服务商清空旧 Key 与在途请求作废。
- **控制中心（v1.12.0）**：8 层状态自检、脱敏诊断、完整 / 配置快照、改前自动快照、一键恢复与撤回、5 个内置预设、自定义预设与规则、最近动作审计；最多 20 份快照。
- **AI 请求允许全入口（v1.11.2）**：对话卡 / 小肥鱼悬浮面板 / 通知栏统一审批；其他 App 时自动弹面板；橙色「!」角标、允许执行 / 拒绝、处理中状态与停止清理；审批前自动建快照。
- **查询可用模型并选用（v1.11.0，v1.13.0 修复键盘，v1.13.1 过滤非对话模型）**：设置页从服务商 `/models` 拉取列表，原生底部弹层实时搜索，当前模型高亮「使用中」，点选即用并保存；Base URL 写法容错与错误提示齐全。
- **中英双语界面（v1.10.0，v1.13.0 完善）**：设置底部「语言」切换；覆盖界面与弹层、预设说明、审批卡、控制中心、对话统计与思考标题等。
- **小肥鱼 / 大肥鱼悬浮助手**：`FatFishView.java` 原生 Canvas 原创绘制 60dp 蓝色胖鱼；浅色面板支持形态切换、拖动吸边、看视频绿色进度环、审批卡与关闭。
- **手机控制 + 划掉后台继续**：前台服务（START_STICKY + `stopWithTask=false` + `onTaskRemoved` 兜底）与无障碍服务同进程；审批后支持打开应用、读屏、点击、滑动、返回、桌面、自动上滑看视频。
- **改文件先审批 / 可撤销**：写入、删除、移动、新建文件夹、生成 Word 都弹审批卡与 Diff；自动备份可一键撤销。
- **纯原生 Android**：Java + Android 系统控件；WebView 只用于工作区 `.html` 预览与内置浏览器网页渲染。
- **专家与 Skill**：8 位内置专家 + Skill 包，支持新建 / 编辑 / 删除 / 开关自定义 Skill，启用内容写入系统提示词。
- **本地 GGUF 模型库 + 主页离线对话**：llama.cpp b6000（x86_64 + arm64-v8a），精选模型 + Hugging Face 搜索 + 断点续传；「在对话中使用」把主页切换到离线推理；删除前释放引擎并校验，不误删同名文件。
- **内置浏览器 / 内置 HTTP 服务器 / HTML 预览 / run_shell / app_control**：见完整使用说明。

## 仓库内容

- `README.md`（中文）/ `README.en.md`（英文）：简介与下载；完整手册见 [README-掌上Agent.md](https://aka.doubaocdn.com/s/Tb6lJ8mmDB)
- `.github/workflows/build-apk.yml`：下载并校验 v1.13.1 源码包 → 构建 APK → 发布 GitHub Release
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
./build.sh            # 输出 ../掌上Agent-v1.13.1.apk
```

- 本地推理库与启动图标已包含在源码包内；只改 Java / 资源无需 NDK。重编 llama.cpp：`jni/build_native.sh`（NDK r26d + llama.cpp b6000 源码）。
- 本地 Mock：`python3 test/mock_llm_v1131.py 8765`（v1.13.1 专项 mock：`/ark/v3`、`/plan/v3`、非流式回退、慢 Key `test-key-slow`、非对话模型过滤、GLM-5.2 / Kimi 回填探测；Key 用 `test-key-ok`）；上一版 mock `python3 test/mock_llm_v1130.py 8765` 与旧回归 `python3 test/mock_llm_v1112.py 8766` 仍保留。App 设置 Base URL 填 `http://10.0.2.2:8765/ark/v3` 或 `.../plan/v3`。
- 签名密钥仅用于同作者覆盖升级；二次分发或上架请换自己的 keystore，不要公开签名密钥。

## 已知限制

- v1.13.1 只在 Android 7.0 API 24 x86_64 模拟器验证，未在 ARM 真机、Android 8–15 真机回归；官方 API 只用本地 mock 与测试 Key 验证并核对官方文档，未使用真实付费官方 Key 做线上生成；本轮未重新下载本地 GGUF 模型或重跑本地推理。
- 官方预设是 API Key 接入，**不是账号登录**；个人豆包 / WorkBuddy 账号没有官方开放的模型调用接口，WorkBuddy 开放平台 OAuth 需要审核应用 + 服务端，未实现。
- 模拟器沙箱代理导致内置浏览器访问任意外网 HTTPS（含百度）均报 SSL 证书错误，属测试环境问题；两个官方控制台链接地址已核对，真机不受影响。
- 火山方舟 `/models` 实际返回取决于账号已开通模型，预设 chips 可点选或手填模型 ID。
- 本轮聚焦 v1.13.0 更新路径，未完整重跑 v1.13.0 的 15 项旧回归；其结论见 [v1.13.0 测试报告](https://aka.doubaocdn.com/s/SmrzVeH2ZN)。
- 快照保存在 App 私有目录 `filesDir/snapshots/`，卸载会清除，不做云同步；最多 20 份、事件 40 条；工作区超 25 MB / 600 文件 / 深度 32 时只保存配置并写 warning。
- 英文仍是轻量词典 + 规则方案；旧动态文案在英文模式下仍可能回退中文。
- 在线对话需要自备支持函数调用的模型 API Key；tokens 统计取决于服务端返回的 `usage`。
- 更多细节见[使用说明](https://aka.doubaocdn.com/s/Tb6lJ8mmDB)（中文）；测试记录见 [v1.13.1 测试报告](https://aka.doubaocdn.com/s/svIwr0FqaA)（中文）。

## 隐私

对话记录（含加密思考字段）、API Key、文件备份、快照（配置与工作区副本）、模型下载记录、浏览器最近访问与界面语言只保存在本机（App 私有存储 / SharedPreferences），不会上传到其他服务器（仅在使用在线对话时发送给你配置的模型接口）。
