# Zhangshang Agent v1.6.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; the system WebView is used only to preview HTML files)

Talk to it like Doubao / WorkBuddy, and it can read and write files you authorize on your phone, generate Word documents and web pages; with the floating ball at the screen edge plus the accessibility service, one sentence like "open Douyin and watch 5 videos" gets it done. **Every change goes through your approval first.**

- **100% native Android**: the whole UI is built with Java + Android system widgets; no HTML-wrapper pages. The only WebView is the v1.6.0 HTML preview — tapping a `.html` file in the workspace renders that page in the system WebView.
- **Every change asks you first**: writing, overwriting, deleting, moving, creating folders and generating Word docs all show an approval card with a diff preview; nothing is written until you tap "Allow".
- **Undo anytime**: automatic backup before every change; undo in one tap from the tool card or File → Recent changes.
- **Visible agent process (v1.6.0)**: while generating, the thinking box auto-expands and streams; a status line shows "requesting model / thinking deeply / generating reply… · N s elapsed"; when done the thinking box collapses to "Deeply thought · X s (tap to expand)" and every reply ends with "model · duration · output N tokens (total M) · K steps", with "Step N" titles on tool cards.
- **Built-in HTTP server (v1.6.0)**: a card at the top of the Files tab starts a pure-Java HTTP server (default `http://127.0.0.1:8080`, auto-fallback ports, optional LAN access). Browse / download workspace files in a browser; directory index, `index.html` priority, Range, Chinese filenames, path-traversal protection; auto-restores after restart.
- **HTML rendering preview (v1.6.0)**: tap an `.html` file to render it in-app (JavaScript works); a "Preview / Source" switch sits at the top of the sheet.
- **Experts & Skills**: 8 built-in experts + 7 built-in Skills; toggle them, inspect steps, or create your own Skills.
- **Floating ball · Phone control**: a draggable "掌" floating ball opens a control panel; with the accessibility service, the AI can run approved commands: open apps, read the screen, tap, swipe, back, home, and auto-swipe videos.
- **Keeps running when swiped away**: foreground service (START_STICKY + `stopWithTask=false` + `onTaskRemoved` fallback), accessibility service in the same process, watch-videos on its own thread.
- **Model hub + local models in chat**: browse curated GGUF models by category or search Hugging Face live, inspect files, download with resume; built-in llama.cpp engine (x86_64 + arm64-v8a). Tap "Use in chat" to chat offline on the home screen; switch back to online API with the "Model" pill.
- **Models can actually be deleted (v1.6.0 fix)**: both the trash button on downloaded cards and "Downloaded · tap to remove" in the detail sheet show a confirm dialog and remove files cleanly; the loaded llama engine is released first, deletion is verified (failure is reported and the record kept), and deleting the currently selected local model falls back to the online model.
- **Privacy stays on device**: no storage permission is requested — the app can only access folders you pick via the system folder picker. Chats, API Keys, backups and models stay on your phone; the built-in server listens on 127.0.0.1 by default.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | The repo's Releases page: APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.6.0.apk](https://aka.doubaocdn.com/s/ABwelyOsqS)** | Installer (6.5 MB), Android 7.0+, install directly (backup CDN link) |
| [Zhangshang-Agent-v1.6.0-source.zip](https://aka.doubaocdn.com/s/SJ6tHxjwyD) | Full source + native inference library `libzsllama.so` + resources + signing key (2.5 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/nWUIcfIcP5) | Screenshots + changelog page; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/KbqZqJf4tO) | Every feature, screen and configuration detail |
| [Test report (Chinese) · 掌上Agent-v1.6.0-测试报告.md](https://aka.doubaocdn.com/s/QI645Qi2X6) | Android 9 emulator records, bug-fix report and what was not re-tested |

- Version `1.6.0` (versionCode 8) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK size: 6,839,525 bytes · SHA-256: `90b996e97bc2486ccd5bb454081791dfa140ffc67969d18001cb6c94edf1dd80`
- Source zip size: 2,673,890 bytes · SHA-256: `4d9a644774f20d4c75cc56210a03d27f01fe3f85df1ce1d7f649c440e3dc3289`
- Same signing key as v1.0–v1.5.x, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Tap the link above to download `掌上Agent-v1.6.0.apk`, then tap it from the notification bar or a file manager. On first install, allow "Install unknown apps" when prompted.
2. Open the app → "Settings" → "Model service": pick a provider, fill in your API Key and model name (e.g. `deepseek-chat`), tap "Test connection" → "Save".
3. To chat offline on the home screen: download a GGUF chat model (e.g. `qwen2.5-0.5b-instruct`) on the "Models" tab, go back to the Chat tab, tap the "Model" pill at the top and pick it (or tap "Use in chat" on the downloaded card).
4. To use the built-in server: on the Files tab tap "Start" on the "Built-in server" card, then open `http://127.0.0.1:8080` in a local browser. Turn on "Allow LAN access" only when another device on the same Wi-Fi needs it (plain HTTP, no auth — turn it off when done).

### Enable phone control (optional)

1. Settings → "Phone control (overlay · accessibility)" → tap **On** next to "Floating ball control panel" and grant "Display over other apps".
2. Tap **Go enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and say what you need, e.g. "open Douyin and watch 5 videos". Before any `phone_*` tool call the AI shows an approval card; the phone is only operated after you tap "Allow".

## What's new & fixed in v1.6.0

### Fixed

1. **Could not delete a model from the detail sheet**: `ModelHub.confirmDeleteDl()` built its `AlertDialog` with the Activity Context, so the bottom detail sheet covered it completely → new `confirmDeleteDl(r, Dialog host)` uses the sheet's own Context so the confirmation shows above the sheet.
2. **Loaded model was not released before deletion**: `LocalEngine.closeIfLoaded(File)` / `isFileLoaded(File)`; `ModelHub.deleteDlFiles()` releases a loaded llama handle before deleting `.gguf` / `.part`.
3. **Failed deletion still reported success and removed the record**: now checks whether the file still exists after `File.delete()`; on failure shows "删除失败：模型文件仍被占用…" and keeps the record.
4. **Chat screen was not refreshed after deleting the selected local model**: `ModelHub.Listener.onLocalSelectionCleared()` → `MainActivity` clears `localModelKey`, refreshes the pill and falls back to the online model.
5. **`.part` file left behind after deleting a paused task**: `deleteDlFiles()` removes both the file and `.part` and verifies.
6. **No visible process in chat**: the thinking box auto-expands while generating and collapses to "Deeply thought · X s" (manual expand state remembered); per-second status line; footer stats; "Step N" on tool cards.
7. **Non-standard OpenAI integration**: parses streaming `usage` (including the empty-`choices` tail chunk) and `finish_reason`, accepts array `content`; sends `stream_options.include_usage` per provider allowlist (DeepSeek / Qwen / Kimi / SiliconFlow / OpenAI).
8. **HTML preview was source-only**: HTML preview now uses the system WebView with a "Preview / Source" switch, destroyed when the sheet closes.

### Added

1. **Built-in HTTP server `LocalServer.java`**: pure Java `ServerSocket`, starts at `127.0.0.1:8080` (falls back up to 8099), optional `0.0.0.0` binding; GET / HEAD only, directory index page, `index.html` priority, Range 206/416, 302 for directories, 404/405/403, MIME types, Chinese and space filenames, `getCanonicalPath` traversal protection; preferences persisted and restored on restart.
2. **"Built-in server" card in Files**: start / stop, status badge, local URL + copy, open in browser, LAN switch with amber warning.
3. **HTML rendering preview**: `loadUrl(local URL + encoded path)` when the server runs, otherwise `loadDataWithBaseURL`.
4. **`Data.Msg` process fields**: `startedAt / endedAt / promptTokens / completionTokens / totalTokens / hasUsage / finishReason / model`, persisted (old records compatible).
5. **mock_llm.py**: `慢思考` / `deepthink` slow-thinking branch and usage tail chunk when `stream_options.include_usage` is sent.

> Emulator results (Android 9 API 28 x86_64, clean install): model deletion via 3 paths (card delete selected / card delete paused / detail sheet delete), auto-expanding thinking box and token stats, 3-step tool approvals, 14 curl checks against the built-in server, HTML rendering and JS interaction, auto-restore after restart, Markdown preview and recent-changes regression. Not re-tested: deleting a model while loaded by llama (code review only), LAN access from a second device, a fresh multi-hundred-MB download, ARM devices. Full records and screenshots: [test report](https://aka.doubaocdn.com/s/QI645Qi2X6) (Chinese).

## What's in this repository

- `README.md` (Chinese) / `README.en.md` (English): project intro + download links
- `.github/workflows/build-apk.yml`: GitHub Actions workflow — downloads and verifies the v1.6.0 source package in the cloud → builds the APK → uploads the artifact → publishes to Releases (also runnable via `workflow_dispatch`)
- `docs/CHANGELOG.md`: version history (Chinese)
- `scripts/get_source.sh`: one command to download, verify and unzip the full source package
- `.gitignore`: build output ignore rules

> Note: the GitHub connector can only write text files, not binary files (APK, `libzsllama.so`, launcher icons, keystore), so the phone installer is built in the cloud by GitHub Actions and published on the Releases page.

## Build from source

Requires JDK 17, Android SDK (android-34, build-tools 34.0.0) and `curl` / `unzip`; no Gradle needed:

```bash
# 1. Fetch the full source package (verifies SHA-256 and extracts to ./zhangshang-agent/)
bash scripts/get_source.sh
# 2. Edit JAVA_HOME, SDK paths and signing keystore path/password at the top of build.sh
cd zhangshang-agent
./build.sh            # outputs ../掌上Agent-v1.6.0.apk
```

- The native inference libraries `jniLibs/x86_64|arm64-v8a/libzsllama.so` and launcher icons ship inside the source package; no NDK needed for Java / resource changes.
- To rebuild llama.cpp, see `jni/build_native.sh` (NDK r26d + llama.cpp b4500 source).
- Local mock: `python3 test/mock_llm.py 8765` starts a mock OpenAI service; set the API base to `http://10.0.2.2:8765/v1` in the app settings. Keywords include `番茄钟`, `weekly`, `todo`, `multi`, `think`, `deepthink`, `slow`, `replyonly`, `watchvideo`.
- The signing key is only for same-author in-place upgrades. If you redistribute or publish, use your own keystore and never publish your signing key.

## Project layout

```
zhangshang-agent/
├── AndroidManifest.xml
├── build.sh                 # Gradle-free build: aapt2 → javac → d8 → zipalign → apksigner
├── jni/                     # JNI wrapper + llama.cpp cross-compile script
├── jniLibs/                 # Prebuilt native inference libraries (in the source package)
├── res/                     # Vector icons and theme
├── java/com/zhangshang/agent/
│   ├── MainActivity.java    # Main UI: chat / files / models / settings, approvals, diff, history, process UI, server card, HTML preview
│   ├── Agent.java           # Agent loop: streaming chat, tool calls, approval gate, cancel (v1.6.0: usage / finish_reason / stream_options)
│   ├── LocalServer.java     # v1.6.0: built-in HTTP file server (ServerSocket)
│   ├── Tools.java / FsBridge.java / SafStore.java / DocxWriter.java
│   ├── Skills.java / SkillsPanel.java      # Experts & Skills system
│   ├── PhoneBridge.java / AgentAccessibilityService.java / OverlayService.java  # Phone control & floating ball
│   ├── ModelHub.java / ChatModelSheet.java / LocalEngine.java / LocalAgent.java / LocalChat.java / LocalLlama.java  # Model hub, chat model chooser & on-device inference
│   └── NetClient.java / MarkdownView.java / Data.java / Ui.java …
├── test/mock_llm.py         # Local mock OpenAI service (SSE + reasoning + tool_calls + usage)
└── keystore/                # Signing key (in the source package — keep it private)
```

## Known limitations

- Online chat requires your own model API Key that supports function calling. Footer token stats depend on the server returning `usage`; if it does not, only model and duration are shown.
- Home-screen local models do plain-text chat only and don't call file / phone-control tools. Local inference is CPU-only, text GGUF models only, 2048 context, max 512 tokens per turn, last 10 history entries kept; very slow under the TCG emulator, speed not measured on ARM devices.
- The built-in server is **plain HTTP with no authentication** and listens on 127.0.0.1 by default; with LAN access enabled any device on the same Wi-Fi can read workspace files — turn it off when done. Static GET / HEAD only; no upload / WebDAV / HTTPS.
- HTML preview uses the system WebView and is not sandboxed — don't preview untrusted HTML. Without the built-in server, `loadDataWithBaseURL` is used and relative resources won't load.
- Auto watch-videos only swipes at a fixed interval; it doesn't understand video content, like or comment; the target app must be in the foreground with the screen on; `count` 1–50, `seconds` 3–30. Floating panel "Watch ×3 / ×5" swipes the current screen once every 6 seconds; it doesn't switch apps and doesn't use the model.
- Overlay and accessibility must be enabled manually; OEM ROMs may impose extra background limits. This build was only tested on an Android 9 (API 28) x86_64 emulator — not on OEM devices.
- `phone_screen` sends the visible text on the current screen to the online model API you configured; don't use it on password, payment or verification-code screens. The accessibility service does not listen to key presses, collect input or access the network.
- For more details see the [user manual](https://aka.doubaocdn.com/s/KbqZqJf4tO) (Chinese), section 9 "Known limitations".

## Privacy

Chat history, API Key, file backups and model download records are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
