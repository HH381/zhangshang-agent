# Zhangshang Agent v1.18.0

**English** | [中文](README.md)

> A 100% native Android AI agent (Java + system widgets; WebView is used only for HTML preview and the built-in browser). Talk to it like Doubao / WorkBuddy; it edits files, writes docs and searches — and after your approval it can control the phone, take screenshots, tap and type. It can also download GGUF models for offline chat. **Every change asks for your approval first.**

## What's new in v1.18.0 · per-chat long-term memory · deleting a chat deletes its memories

Version `1.18.0` (versionCode 26), same signing key as v1.0–v1.17.0, upgrades in place.

- **Per-chat long-term memory**: each chat owns its memories (`id / text / ts`), persisted in the chat JSON; up to 30 items, 400 characters each; never shared with other chats.
- **AI memory tools**: `save_memory` (needs approval, duplicate content skipped), `forget_memory` (needs approval, by id or keyword) and `list_memories` (read-only). Current-chat memories are injected into the system prompt every turn for both online and local offline models.
- **Top-bar Memory entry**: shows “记忆 · 未启用 / 记忆 · N 条” (Memory · off / Memory · N); dialog supports viewing, manual add, per-item delete with confirmation and an empty state.
- **Delete chat = delete memories**: history subtitle shows “· 记忆 N 条”; the delete confirmation says “这条对话的 N 条长期记忆也会一并删除。”; other chats are unaffected; clearing all chats clears all memories.
- **English / Chinese UI**: memory entry, dialog, history subtitles and messages are fully translated.
- **Input fixes folded in from the planned v1.17.1**: Android 7 clipboard main-looper fix, API<29 select-all 4096, paste fallback verification semantics, etc. All v1.17.0 features remain (screenshots to gallery, real tapping & typing, artifact cleanup, clear cache).

### Verification (Android 7.0 API 24 emulator + local mock, dummy key)

| Test | Result |
| --- | --- |
| `save_memory` approval & write | Pass: Allow returns `ok=true, count=1`; prefs current chat has the memory, other chat empty |
| System prompt injection | Pass: next request `sys_has_memory=true`, prompt contains 【当前对话的长期记忆】 |
| `list_memories` / `forget_memory` | Pass: read-only returns 1 item; approved forget returns `removed=1, count=0` |
| Delete chat removes memory | Pass: confirm says “1 条长期记忆也会一并删除”; after confirm memory text is gone and the other chat remains |
| Manual add / delete / restart persistence | Pass: chip and list refresh; after force-stop and relaunch chip still shows “记忆 · 1 条” |
| Clear all chats / English UI | Pass: only default chat remains with empty memories; `Memory · off`, `Memory in this chat` etc. display correctly |

> Honest notes: local offline memory injection, 30-item / 400-char limits, duplicate no-op, `forget_memory` no-match and floating-panel memory approval preview were verified by code walkthrough only; the final `UnreadableEdit` legacy readback fix is included but not re-run separately; only Android 7.0 emulator tested, no Android 11+/12 or vivo device.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.18.0 APK and full source package built by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.18.0.apk](https://aka.doubaocdn.com/s/YPLxcislN3)** | Installer (8,625,816 bytes ≈ 8.6 MB), Android 7.0+ |
| [Zhangshang-Agent-v1.18.0-source.zip](https://aka.doubaocdn.com/s/YOcqLgb1Ky) | Full source + b6000 native inference library + resources + signing key + mocks (3,530,648 bytes) |
| [Download page (HTML, Chinese)](https://4kd36qa6nxf5f.doubao.link/app/app_17n0h14cnav) | v1.18.0 release notes + real screenshots; QR code points here |
| [Full manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/bRuhbCKiFs) | Every feature, screen and configuration detail (includes v1.18.0 chapter) |
| [Test report (Chinese) · 掌上Agent-v1.18.0-测试报告.md](https://aka.doubaocdn.com/s/PuMzLujmjs) | 18 memory checks, evidence, limitations and screenshots |

- Version `1.18.0` (versionCode 26) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK SHA-256: `4894920efa777f30ece8fc9c3d4b6a6d597a26564b2401dc7360c7d531d87cf5`
- Source zip SHA-256: `0b7c76e2e48dce030ed8032e2919d764703951c6014be61e14016af8cf633a3d`
- GitHub Actions builds from the same source package with the same signing certificate; ZIP timestamps may differ, compare with the downloaded file.

### Install steps

1. Download `掌上Agent-v1.18.0.apk` and install it; existing installs upgrade in place keeping chats, memories and API settings.
2. Configure an online API in Settings or download GGUF local models on the Models tab; Settings → Language switches Chinese / English.
3. For phone control: Settings → Phone control → enable the Little / Big Fat Fish overlay, then enable Zhangshang Agent in Accessibility and tap Test phone control.
4. In Chat, say “记住我喜欢简短回答” to let the AI request saving a memory for this chat; tap “记忆” in the top bar to view, add or delete; deleting a chat deletes its memories too.

## Main features

- **Per-chat long-term memory (v1.18.0)**: `MemoryStore`, `save_memory` / `forget_memory` / `list_memories`, system prompt injection, top-bar Memory dialog, memories deleted with the chat and cleared with clear-all, Chinese / English UI.
- **Real screenshots & typing (v1.17.0)**: `phone_screenshot` saves to workspace and system gallery; `phone_tap` / `phone_input` focus, write, read back and fall back to paste; deleting a chat cleans its artifacts; Files tab clears cache / artifacts.
- **Phone control**: read screen, tap, long-press, swipe, type, open apps, back/home/recents — every action asks first; the floating fat fish shows live AI work status.
- **Experts & Skills**: built-in expert roles and skill packs with custom Skills.
- **Models & APIs**: OpenAI-compatible APIs, fetch and pick available models, thinking process display, local GGUF engine (llama.cpp b6000).
- **Built-in server & browser**: HTML preview, local HTTP server and a Browser tab.
- **Background tasks**: tasks continue after leaving the app; notifications allow stopping or handling approvals.
- **100% native Android**: Java + system widgets, no HTML shell.

## Build from source

```bash
bash scripts/get_source.sh
cd zhangshang-agent
# edit JAVA_HOME / SDK at the top of build.sh, then:
bash build.sh
```

## Changelog

See [docs/CHANGELOG.md](docs/CHANGELOG.md) and GitHub Releases.

## Notes

- All automated tests use a local mock and a dummy key; no real API key was used.
- See Release notes and `掌上Agent-v1.18.0-测试报告.md` for details and limitations.
