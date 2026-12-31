# 更新日志

## v1.11.0（2026-12-31）· 输入 API 后查询可用模型并选择

版本号 1.10.0 → 1.11.0（versionCode 13 → 14），同签名，可直接覆盖升级，数据保留。

### 新增

1. **设置页「查询可用模型」入口**：位于「模型服务」卡片模型名称输入框下方，带说明文字「填好 API 地址与 Key 后，从服务商 /models 接口获取可用模型并直接选择。」；常用模型 chips 保留，仍可手动填写。
2. **`NetClient.fetchModels()`**：后台线程 `GET {Base URL}/models`，`Authorization: Bearer {API Key}`，连接 15 秒 / 读取 30 秒超时；`modelsEndpoint()` 自动去尾 `/`、识别并还原 `/chat/completions` 后缀；只填域名时若 `/models` 返回 404，自动回退尝试 `/v1/models`。
3. **模型列表解析 `ModelInfo`**：兼容 `{data:[{id,...}]}`、`{models:[...]}`、`{result:...}`、`{data:{...}}`、裸数组与字符串数组；字段兼容 `id / model / model_name / name`、`display_name / name / title`、`owned_by / owner / provider / organization`；同 ID 去重补齐，按 ID 不区分大小写排序（最多 3000 条），解析前移除 UTF-8 BOM。
4. **原生底部弹层 `ModelPickerSheet.java`**：标题「选择可用模型」+ 副标题「从 API 获取到 N 个模型 · 点击即可使用」+ 右上关闭；搜索框按模型 ID / 显示名 / 归属实时过滤；每行白卡显示模型 ID 与显示名 · 归属，右侧「选择」；当前模型描边加粗 + 黑底白字「使用中」；无匹配显示「没有匹配的模型」；底部说明列表来自 `/models`。
5. **点选即用**：点击模型关闭弹层，模型名称立即更新且写入本机设置，chips 自动加入该模型，状态栏显示「✓ 已选择模型：xxx」；主页顶部「模型 · xxx」同步，冷启动保持，实测对话请求 `model` 字段与所选一致。
6. **错误处理与中英双语**：400 / 401 / 402 / 403 / 404 / 429 / 5xx、空列表、非 JSON、网络异常均有提示；新增约 25 条词条与正则规则，英文界面显示 Fetch available models / Choose an available model / Fetched N models from the API · tap to use / Select / In use / ✓ Selected model / ✗ Invalid API key or unauthorized (401) 等。

### 边界问题与实现期修复

1. Base URL 填到 `/chat/completions` 或带尾斜杠时直接拼 `/models` 会 404 → `modelsEndpoint()` 统一规范化；实测 `.../v1/chat/completions/` 正确请求 `/v1/models`。
2. 只填域名时实际路径可能是 `/v1/models` → 仅 404 时回退（实测 `GET /models 404` → `GET /v1/models 200`，其他错误不重复请求）。
3. 重复模型与字段差异 → `LinkedHashMap` 去重并合并显示名 / 归属（mock 10 条→9 条）。
4. `data: []` 空列表被当作成功 → 按失败提示「服务商返回了空模型列表，请检查 API 地址是否正确，或手动填写模型名称」。
5. 返回 200 但不是 JSON → 捕获解析异常提示「无法解析模型列表：…」；去除 BOM。
6. 网络失败 / 查询中状态 → 回调必回主线程复位 `fetchBusy` 并恢复按钮；查询中按钮显示「查询中…」且禁用。
7. 未填 Base URL / Key → 分别提示；选择后 `renderSettings()` 重建仍会写入新状态栏；无显示名 / 归属的模型行隐藏副标题；离开设置页的回调只复位状态不操作页面。

### 验证

- **Android 7.0（API 24）x86_64 模拟器，540×960、240dpi，TCG 无硬件加速**，最终构建 APK 覆盖安装成功；`aapt2 dump badging` 为 `versionCode=14 versionName=1.11.0`，minSdk 24 / targetSdk 34，签名证书 SHA-256 与历史版本一致。
- **18 项实测通过**：设置页入口；查询 mock `/v1/models` 返回 10 条去重为 9 条并正确显示字段与排序；搜索 `deepseek` 过滤 2 条、无匹配空状态、清空恢复；当前模型高亮「使用中」；点选 `deepseek-r2` 更新模型名 / chips / 状态并冷启动保持；主页发消息 mock 收到 `model=deepseek-r2` 并返回回复；只填域名回退 `/v1/models`；`/chat/completions/` 规范化；401、空列表、404、Connection refused；Base URL / Key 必填校验；English 设置页 / 弹层 / 错误 / 选择状态；切回中文与最终包复测；全程无本 App FATAL / ANR。
- **如实说明**：未连接真实第三方服务商线上接口实测（本地 Mock 覆盖 OpenAI 标准与变体返回、Bearer 鉴权与错误码）；未在 ARM 真机实测；v1.8.0–v1.10.0 已测功能本轮未逐项重跑。

### 包体

- 安装包：`掌上Agent-v1.11.0.apk`，8,502,936 字节，SHA-256 `4bb534ebbe1daf4c39437afbf89939d448af9864fe72362bf0ee9173707d78b0`，versionCode 14 / versionName 1.11.0。
- 源码包：`掌上Agent-v1.11.0-源码.zip`，3,344,358 字节，SHA-256 `53bea04e9f80bf4d6f58f63b853177be5a3e822f73d023d43704531dc7c60da8`。
- 下载页：https://aka.doubaocdn.com/s/WwVy8K8GON · 测试报告：https://aka.doubaocdn.com/s/THtQwhJU6V · 使用说明：https://aka.doubaocdn.com/s/3biZzV7nlF
