# Zhangshang Agent v1.11.1

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content)

Talk to it like Doubao / WorkBuddy. It can read and write files you authorize on your phone, generate Word documents and web pages, run approved shell commands and scripts, preview local HTML through the built-in server, and — with the **little fat fish / big fat fish** floating helper plus the accessibility service — handle phone tasks like "open Douyin and watch 5 videos". **Every change goes through your approval first.**

## What's new in v1.11.1 (current)

Version `1.11.1` (versionCode 15), same signing key as v1.0–v1.11.0, in-place upgrade with data kept. This release is a full review of everything **other than** the v1.11.0 "fetch available models and pick one" flow; 12 real issues were fixed and re-tested on an Android 7.0 emulator.

- **Shell stdin hang fixed**: `ShellBridge.run()` now closes the child process's stdin immediately after starting `/system/bin/sh -c`, so commands like `cat` get EOF instead of waiting for the timeout. Verified: `cat; echo AFTER_EOF` finished in 265 ms with exit code 0 and `timed_out=false`.
- **Empty HTTP 200 replies no longer pass the connection test**: `Agent.hasReplyPayload()` checks for real `message.content` / `reasoning_content` / `tool_calls`. A stream that only carries `finish_reason: stop` now fails with "The model returned an empty response (HTTP 200 but no content)…" (Chinese + English).
- **Model deletion no longer removes another model's same-named file**: `deleteDlFiles()` deletes only the record's own `savedName` (and `.part`); the legacy fallback (`title` / `file` basename) runs only when `savedName` is empty and skips names owned by another record. Both new-format and legacy-format cases were verified: deleting record B left `Tiny.gguf` and record A untouched.
- **Model hub robustness**: `uniqueSavedName()` keeps adding `2_`, `3_` until the name is unique; `startDownload()` ignores duplicate starts for the same key; `DlTask.deleted` stops in-flight downloads from writing deleted records back or leaving `.part` files.
- **Confirm dialogs inside bottom sheets are visible**: `SkillsPanel.showText()` / `confirmDelete()` and `MainActivity.confirmDeleteChat()` now create their `AlertDialog` from the sheet's own `Context`, so "View steps", "Delete custom Skill" and "Delete chat history" confirmations appear above the sheet. Verified with screenshots.
- **API Key show/hide toggle works both ways**: uses `TYPE_MASK_VARIATION == TYPE_TEXT_VARIATION_VISIBLE_PASSWORD`, so hidden → shown → hidden again works.
- **Language switch keeps unsaved Settings input and blocks while busy**: the language chip saves current inputs before `Lang.setLanguage` + `recreate()`, and refuses to switch while an agent is running with "正在处理中，请稍候再切换语言". Verified with an unsaved `deepseek-r2-tmp` model name and while waiting on a `timeout_test` approval.
- **Lifecycle / file / browser cleanups**: `MainActivity.onDestroy()` aborts the online `agent`; `FsBridge` discards backup metadata when write/docx/move fails and no longer swallows move-undo delete failures; `BrowserPage` disconnects the connection after a successful download; overlay panel buttons that remove the window defer the action with `afterTouch()`.
- **Verified on Android 7.0 (API 24) x86_64 emulator (540×960, 240dpi, TCG) — 14 checks passed**: APK metadata/signature, API Key toggle, unsaved input across language switch, empty-reply test, `stdin_test` shell command, Skill steps dialog, custom Skill delete confirm, chat history delete confirm, same-name model delete (new / legacy formats), busy language-switch block, built-in server + HTML preview + browser open, overlay fish show/close, and stability (no app FATAL / ANR).
- **Honest notes**: failure-cleanup paths in `FsBridge`, download-disconnect in `BrowserPage`, the download race and `onDestroy()` abort were code-reviewed and compiled, not fault-injected through the UI; no live third-party provider API and no ARM device were used; the v1.11.0 model-fetch flow was not fully re-run (only save/persistence/chat smoke checks).

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.11.1 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.11.1.apk](https://aka.doubaocdn.com/s/tG1FHg4JG8)** | Installer (8,507,032 bytes ≈ 8.1 MB), Android 7.0+, install directly (backup CDN link) |
| [Zhangshang-Agent-v1.11.1-source.zip](https://aka.doubaocdn.com/s/Dhrjbeb4E9) | Full source + b6000 native inference library + resources + signing key + mocks (3,358,210 bytes ≈ 3.2 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/vZeQnGzezT) | Screenshots + changelog page; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/BzMv2UsScS) | Every feature, screen and configuration detail (includes v1.11.1 chapter) |
| [Test report (Chinese) · 掌上Agent-v1.11.1-测试报告.md](https://aka.doubaocdn.com/s/NePn8JdEEO) | Android 7.0 records, 13 bug checks and what was not tested |

- Version `1.11.1` (versionCode 15) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- Direct-link APK: 8,507,032 bytes · SHA-256 `ece3d46793eb3ab2fcbf5212fbb92d7007ad61999f67ef691604e979308c72f6`
- Source zip: 3,358,210 bytes · SHA-256 `9d8c3f47bc77a2fafa672f20b5d7330b8e9517b81f2f6c99f2ba6c1ec55a2fca`
- The GitHub Actions Release APK is built from the same v1.11.1 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file actually downloaded.
- Same signing key as v1.0–v1.11.0, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Download `掌上Agent-v1.11.1.apk`, tap it from the notification bar or a file manager; allow "Install unknown apps" if prompted. Old v1.0–v1.11.0 installs can be updated in place.
2. Open the app → "Settings" → "Model service": pick a provider, fill in the API URL and API Key → tap **"Fetch available models"** → search and pick a model → tap "Save settings". You can also type a model name manually, or download a local GGUF model on the Models tab.
3. Try this round's fixes: "Test connection", a `run_shell` command containing `cat`, "View steps" / deleting a custom Skill in Experts & Skills, or deleting one downloaded model while another repo's same-named file stays intact.
4. Want English UI? Scroll to the bottom of Settings → "Language" → tap `English`; it applies immediately and keeps your scroll position.

### Enable phone control (optional)

1. Settings → "Phone control (fish overlay · accessibility)" → tap **On** next to "Floating helper control panel" and grant "Display over other apps".
2. Tap **Enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and say what you need, e.g. "open Douyin and watch 5 videos"; before any `phone_*` tool call the AI shows an approval card; the phone is only operated after you tap "Allow".
4. The little / big fat fish appears at the screen edge: tap it to open the panel — switch fish style, return to chat, stop the task, watch videos ×3 / ×5, close the floating helper; drag and release to snap to the left / right edge.

## Main features

- **Full stability pass (v1.11.1)**: Shell stdin EOF, empty-reply detection, safe model deletion for same-named files, visible confirm dialogs inside bottom sheets, API Key show/hide toggle, language-switch persistence and busy guard, backup cleanup, browser download disconnect, Agent abort on destroy.
- **Fetch and pick models (v1.11.0)**: pulls the list from the provider's `/models` endpoint, native bottom sheet with live search, current model marked "In use", tap to use and save; tolerant Base URL handling and clear error messages.
- **Chinese / English UI (v1.10.0)**: switch in Settings → Language; covers bottom bar and top bar, welcome page, mode pills, experts panel, skills panel, chat model sheet, every Settings card, provider list, clear-history dialog, empty history, Files page, Browser start page, Model Hub, local chat status, fish overlay panel and foreground notification.
- **Little / big fat fish floating helper**: `FatFishView.java` draws everything from scratch with native Canvas on a 60dp white circle; restrained light panel with style switch, drag-snap, green watch-videos progress ring and close actions.
- **Phone control + survives swiping away**: foreground service (START_STICKY + `stopWithTask=false` + `onTaskRemoved` fallback) with the accessibility service in the same process; approved commands open apps, read the screen, tap, swipe, back, home and auto-swipe videos.
- **Every change asks first / undo anytime**: writes, deletes, moves, folders and Word generation show an approval card with diff; automatic backups undo in one tap.
- **100% native Android**: Java + system widgets; WebView only renders workspace `.html` previews and the Browser tab content.
- **Experts & Skills**: 8 built-in experts + 7 built-in Skills, with custom Skills persisted.
- **Local GGUF hub + offline chat on the home screen**: llama.cpp b6000 (x86_64 + arm64-v8a), 62 curated GGUF models + Hugging Face search + resumable downloads; "Use in chat" switches the home chat to offline inference; deleted models are released and verified before removal.
- **Built-in browser**: native start page, smart address bar, progress bar, bottom toolbar, downloads to `browser_downloads/`, native error page, recent visits; workspace HTML gets "Open in browser".
- **Built-in HTTP server + HTML preview**: default `http://127.0.0.1:8080`, directory index, Range, Chinese filenames, traversal protection, auto-restore after restart; HTML preview runs JavaScript with Preview / Source toggle.
- **run_shell & app_control (v1.8.0)**: sandboxed shell commands / scripts (workspace cwd, 1–120 s timeout, 64 KB output cap, process-tree cleanup); switch pages, open URLs in the built-in browser, start / stop the server; `run_shell` always needs approval.
- **Full online thinking process (v1.8.0)**: 7 reasoning fields, array content, SSE chunks, `<think>` tag splitting; Auto / On / Off setting.
- **Qiniu AI preset**: `https://api.qnaigc.com/v1` (OpenAI-compatible), models `qiniu/conatus-free`, `deepseek-v3.1`, `qwen3-max`, `glm-4.5`; no API Key bundled.

## What's in this repository

- `README.md` (Chinese) / `README.en.md` (English): intro + downloads
- `.github/workflows/build-apk.yml`: downloads and verifies the v1.11.1 source package → builds the APK → publishes a GitHub Release
- `docs/CHANGELOG.md`: version history
- `scripts/get_source.sh`: one command to download, verify and unzip the full source package
- `.gitignore`: build output ignore rules

> Note: the GitHub connector can only write text files, not binary files, so the phone installer is built in the cloud by GitHub Actions and published on the Releases page.

## Build from source

Requires JDK 17, Android SDK (android-34, build-tools 34.0.0), `curl` / `unzip`; no Gradle needed:

```bash
# 1. Fetch the full source package (verifies SHA-256 and extracts to ./zhangshang-agent/)
bash scripts/get_source.sh
# 2. Edit JAVA_HOME, SDK paths and signing keystore path/password at the top of build.sh
cd zhangshang-agent
./build.sh            # outputs ../掌上Agent-v1.11.1.apk
```

- Native inference libraries and launcher icons ship inside the source package; no NDK needed for Java / resource changes. Rebuilding llama.cpp: `jni/build_native.sh` (NDK r26d + llama.cpp b6000 source).
- Local mocks: `python3 test/mock_llm.py 8765`, `python3 test/mock_llm_v18.py 8765` (adds `/v1/models` and error endpoints), or `python3 test/mock_llm_v111.py 8765` (adds `/v1emptyreply` empty-reply endpoint and `stdin_test` tool flow); use `http://10.0.2.2:8765/v1` in app settings with `test-key-ok`.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations

- Failure-cleanup / download-race / Agent-abort fixes in v1.11.1 were code-reviewed and compiled, not fault-injected through the UI.
- Fetching models depends on the provider offering an OpenAI-compatible `GET /models` endpoint; a few providers with private protocols or extra signing may return 401 / 404 — you can still type the model name manually.
- Online chat needs your own function-calling-capable model API Key; token stats depend on `usage` returned by the server.
- The UI supports Chinese / English, but built-in expert / Skill prompt bodies stay in Chinese (the actual content sent to the model); the reply language is decided by the model.
- Home-screen local models do plain-text chat only and do not call file / phone-control tools; CPU-only, GGUF text models (llama.cpp b6000, Qwen3 / Gemma 3 supported), 2048 context, max 768 tokens per turn, last 10 history entries; slow under the TCG emulator.
- `run_shell` runs as the app's own sandbox UID; cannot root or read other apps' private data; workspace subfolders only; 1–120 s timeout, 64 KB output cap; approval required each time.
- The built-in server is plain HTTP with no authentication and listens on 127.0.0.1 by default; LAN mode lets any device on the same Wi-Fi read workspace files — turn it off when done.
- The built-in browser relies on Android System WebView; single window http(s), no tabs / incognito / ad-block, no `blob:` / `data:` downloads; downloads live in app-private `browser_downloads/`.
- Auto watch-videos only swipes at a fixed interval (panel ×3 / ×5 swipes every 6 s on the current screen), does not understand video content, switch apps or call the model; the target app must be in the foreground with the screen on.
- Overlay and accessibility must be enabled manually; OEM ROMs may impose extra background limits — not tested on OEM devices in v1.11.1.
- `phone_screen` sends visible text to your configured online model API; don't use it on password, payment or verification-code screens.
- More details: [user manual](https://aka.doubaocdn.com/s/BzMv2UsScS) (Chinese); test records: [v1.11.1 test report](https://aka.doubaocdn.com/s/NePn8JdEEO) (Chinese).

## Privacy

Chat history, API Key, file backups, model download records, browser recent visits and the UI language setting are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
