# 更新日志

## v1.16.1（2027-01-01）· vivo 微信空节点兼容 · 读屏诊断 · 自动截屏

版本号 1.16.0 → 1.16.1（versionCode 22 → 23），同签名，可直接覆盖升级，数据保留。专项回应「vivo V1986A / Android 12 微信在前台时 `phone_screen` 持续返回可见节点 0 个，桌面能读 44/70 个节点，且 AI 无截屏能力」。

### 根因

1. 公开同类案例（droidrun/mobilerun-portal issue #142、GKD issue #1306）显示：vivo OriginOS 部分版本会对第三方无障碍服务隐藏微信节点，只返回空壳 root，系统自带 TalkBack 仍可读完整树。
2. 旧代码只读 `getRootInActiveWindow()`、严格过滤 `isVisibleToUser`，无多窗口合并、无可见性兼容回退、无空树诊断、无截屏兜底；`phone_open_app` 只检查前台包名，所以仍报成功。

### 新增 / 修复

- **五层读取链**（`PhoneBridge.readScreenSnapshot`）：① 主窗口严格读取；② 主窗口兼容读取（忽略 `isVisibleToUser`，按屏幕范围校验）；③ `getWindows()` 枚举并合并同包应用窗口；④ 仅微信空树时临时请求 `FLAG_REQUEST_TOUCH_EXPLORATION_MODE` 探测 650ms，`finally` 立即恢复原 flags；⑤ 仍为空则输出诊断并自动截屏。深度上限 48，最多遍历 1800 节点，输出上限 120 节点。
- **完整空树诊断**：`phone_screen` 0 节点时输出主窗口包名/类名/子节点数/区域、遍历/标记可见/带文字数、可交互窗口数与窗口明细（类型、包名、layer、root 子节点、命中数）、微信/vivo 兼容提示、自动截屏路径或失败原因、坐标点击建议；非 0 节点兼容读取/多窗口时标注读取模式。
- **兼容读取接入动作**：`collectSmart()` 用于 `findByText`、跨窗口查找、输入框查找与动作前刷新；0 节点下 `phone_tap x,y` 坐标点击仍可用。
- **新增只读工具 `phone_screenshot`**：新增 `ScreenCapture.java`（独立类隔离 API 30 类）；Android 11+ 通过 `AccessibilityService.takeScreenshot()` 截屏，PNG 保存到 `/工作区/屏幕截图/screen_yyyyMMdd_HHmmss.png`；Android 11 以下明确返回不支持；失败返回错误码与防截屏提示。`phone_screen` 0 节点时自动截屏兜底。
- **无障碍配置**：`accessibility_config.xml` 增加 `canRequestTouchExplorationMode="true"`、`canTakeScreenshot="true"`，反馈类型改为 `feedbackSpoken|feedbackGeneric`（模拟器 capabilities=35）。
- **提示与 Skill**：`Agent.java` / `Skills.java` 更新：0 节点最多重试 2 次，不编造屏幕内容；看诊断/截图后由用户告知位置，再用 `phone_tap x,y`；`phone_status` 可用操作列表加入 `phone_screenshot`。
- **版本**：`AndroidManifest.xml` versionCode 23 / versionName 1.16.1；`build.sh` 默认输出 `掌上Agent-v1.16.1.apk`；新增 `test/mock_llm_v1161.py`（端口 8770：`t161wechat / t161normal / t161shot`）。

### 验证（Android 7.0 API 24 x86_64 模拟器 540×960 @240dpi + 仿微信空节点测试应用 + mock 8770）

| 测试项 | 结果 |
|---|---|
| 覆盖安装 / 启动 | 通过：`adb install -r 掌上Agent-v1.16.1.apk` Success；versionCode 23 / 1.16.1；启动无 FATAL，无障碍自动连接 |
| 仿微信空节点 `com.tencent.mm` | 通过：`phone_open_app` 成功前台 `com.tencent.mm`；`phone_screen` 返回「可见节点 0 个」并启动兼容探测 |
| 空树诊断 | 通过：主窗口 `com.tencent.mm` / `FrameLayout` / 子节点 3 / 区域 540×960 / 遍历 6 / 标记可见 4 / 带文字 0 / 可交互窗口 3；窗口明细 `#2 应用 com.tencent.mm layer=21035 root子=3 命中=0`；Android 7 提示截屏需 Android 11+ |
| 触摸探索自动恢复 | 通过：`touchExplorationEnabled=false`，`touch_exploration_enabled=0`，服务保持连接 |
| 0 节点坐标点击 | 通过：悬浮面板批准 `phone_tap x=270 y=480` → `method=gesture`；仿微信画面由绿变蓝并显示「已收到点击 x=270 y=444」；第二次 `phone_screen` 仍带完整诊断 |
| 设置回归 `t161normal` | 通过：读屏 40 节点 → 点击 Wi‑Fi（无障碍点击）→ `phone_wait` 0.1 秒命中 → 进入 `WifiSettingsActivity`，读到 18 节点 |
| 设置页自检 | 通过：无障碍已连接，读屏正常，读到 26 个节点 |
| `phone_screenshot` 旧系统兜底 | 通过：Android 7.0 返回「当前系统 Android 7.0 不支持无障碍截屏（需 Android 11 及以上）」 |

- 如实说明：无 vivo V1986A 真机，无法确认临时触摸探索探测对 vivo/微信是否真的开放节点树；Android 12 真机截屏路径未在模拟器实跑；兼容读取/多窗口合并路径在仿微信空节点测试中没有文字节点可读；全部测试由本地 mock 与测试 Key `test-key-ok-123456` 驱动，未使用真实 API Key。

### 包体

- 安装包：`掌上Agent-v1.16.1.apk`，8,580,760 字节，SHA-256 `c3abd4093536a6744fbac0eb17e5de5107e2d79d141d4722a3f53925d25313fa`，versionCode 23 / versionName 1.16.1。
- 源码包：`掌上Agent-v1.16.1-源码.zip`，3,470,802 字节，SHA-256 `e6efb5d9bc3945b715d8a48313af7ebc9528ca11a7525ad2b70351c05307b8cf`（含 keystore）。
- 下载页：https://aka.doubaocdn.com/s/BT75KBzVMp · APK 直链：https://aka.doubaocdn.com/s/wBj8DNS57e · 源码直链：https://aka.doubaocdn.com/s/Zq0A29mtnI · 测试报告：https://aka.doubaocdn.com/s/S6fv4rYx5n · 使用说明：https://aka.doubaocdn.com/s/jegrTmByAv

