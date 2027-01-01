# 更新日志

## v1.18.0（2027-01-02）· 对话长期记忆 · 删除对话同步删除记忆

版本号 1.17.0 → 1.18.0（versionCode 24 → 26），同签名，可直接覆盖升级，数据保留。

### 新增

- **对话长期记忆**：新增 `MemoryStore.java`；`Data.java` 新增 `Data.Memory{id,text,ts}` 与 `Chat.memories`（旧数据兼容，跳过空文本）；上限 30 条、单条最多 400 字。
- **AI 记忆工具**：`save_memory(text)`（需审批，重复内容 noop）、`forget_memory(id/query)`（需审批，无匹配报错）、`list_memories()`（只读免审批）；`ApprovalCenter` 新增 `memory` kind。
- **提示词注入**：在线与本地离线模型的系统提示词都追加当前对话记忆块。
- **顶栏「记忆」入口**：常驻「记忆 · 未启用 / 记忆 · N 条」，弹窗查看、手动添加、逐条删除（二次确认）与空状态说明。
- **删除 / 清空联动**：历史列表「· 记忆 N 条」；删除确认框「这条对话的 N 条长期记忆也会一并删除。」；清空全部对话同步清空记忆。
- **中英文**：约 30 条记忆词条与历史副标题 / chip 正则规则。
- **并入原 v1.17.1 输入修复**：剪贴板主线程 Looper、旧系统读回全选 4096、粘贴兜底校验、`UnreadableEdit` 读取修复；保留 v1.17.1 的截屏相册 / 产物 / 存储 / 截屏服务静态修复。

### 修复

- 初版记忆 chip 放在横向滚动模式条第 4 个，1080 宽屏被挤出屏幕；已移到顶栏常驻（标题右侧、历史/新建图标左侧），重新构建安装后验证可见可点。

### 验证（Android 7.0 API 24 x86_64 模拟器 + 本地 mock 8790，测试 Key 非真实 Key）

- `rememberdemo` → 审批允许 → `ok=true, count=1`；prefs 当前对话写入记忆，另一对话为空；下一轮 `sys_has_memory=true`。
- `listmemodemo` 只读返回 1 条；`forgetdemo` 审批后 `removed=1, count=0`，后续请求不再带记忆块。
- 删除对话确认框提示「这条对话的 1 条长期记忆也会一并删除。」；确认后记忆文本检索为 0，另一对话 `appenddemo` 保留。
- 手动添加 / 删除 / 强杀重启持久化、清空所有对话清记忆、English UI 均通过；全流程无 FATAL EXCEPTION。
- 如实说明：本地离线模型记忆注入、上限 / 重复 / 无匹配与悬浮面板审批预览为代码走查；`UnreadableEdit` 最后一处修复已并入本版但未单独重跑；仅 Android 7.0 模拟器测试。

### 包体

- APK：`掌上Agent-v1.18.0.apk`，8,625,816 字节，SHA-256 `4894920efa777f30ece8fc9c3d4b6a6d597a26564b2401dc7360c7d531d87cf5`，versionCode 26 / versionName 1.18.0。
- 源码：`掌上Agent-v1.18.0-源码.zip`，3,530,648 字节，SHA-256 `0b7c76e2e48dce030ed8032e2919d764703951c6014be61e14016af8cf633a3d`（含 keystore 与 `test/mock_llm_v1180.py`）。
- 下载页：https://4kd36qa6nxf5f.doubao.link/app/app_17n0h14cnav · APK：https://aka.doubaocdn.com/s/YPLxcislN3 · 源码：https://aka.doubaocdn.com/s/YOcqLgb1Ky · 测试报告：https://aka.doubaocdn.com/s/PuMzLujmjs · 完整说明：https://aka.doubaocdn.com/s/bRuhbCKiFs

## 历史版本（v1.17.0 及更早）

- v1.17.0（versionCode 24）：真截屏进相册 · 真触屏输入 · 对话产物联动清理 · 清理缓存；详见 Releases v1.17.0 与 `掌上Agent-v1.17.0-测试报告.md`。
- 更早版本（v1.0–v1.16.1）请查看 GitHub Releases 与历史提交。
