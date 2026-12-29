# Zhangshang Agent v1.8.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; the WebView is used only for HTML preview and the web content of the built-in browser)

Talk to it like Doubao / WorkBuddy, and it can read and write files you authorize on your phone, generate Word documents and web pages; with the floating ball at the screen edge plus the accessibility service, one sentence like "open Douyin and watch 5 videos" gets it done. **Every change goes through your approval first.**

- **100% native Android**: the whole UI is built with Java + Android system widgets; no HTML-wrapper pages. The WebView is only used for (1) previewing `.html` files in the workspace and (2) the **Browser** tab (its top bar, address bar and bottom toolbar are still native widgets).
- **Local GGUF loading fixed (v1.8.0)**: llama.cpp upgraded from b4500 to **b6000** and rebuilt for x86_64 / arm64-v8a, supporting Qwen3 / Gemma 3 and other new GGUF architectures, with arm64 ELF LOAD 0x4000 alignment for 16 KB page devices; local chat max output raised to 768 tokens, streaming thinking splitter and collapsible thinking box added. A real Qwen3-0.6B Q2 GGUF loaded and streamed on the Android 9 emulator.
- **Online thinking process (v1.8.0)**: accepts `reasoning_content / reasoning / reasoning_text / thinking / thinking_content / reasoning_details / thought`, array content, SSE chunks and inline `<think>` tags; Settings adds "Thinking process: Auto / On / Off"; Auto now also sends `enable_thinking` for Qwen3-style reasoning models behind custom gateways.
- **`run_shell` command / script execution (new in v1.8.0)**: the AI runs shell commands or scripts inside the app sandbox via `/system/bin/sh`, default cwd `/工作区`, workspace subfolders only, timeout 1–120 s, output capped at 64 KB; it is a modifying tool with an approval card; Stop or timeout kills `sh` and the whole child process tree.
- **`app_control` app self-control (new in v1.8.0)**: switch pages (Chat / Files / Browser / Models / Settings), open http/https URLs in the built-in browser, start / stop the built-in server; read-only, no approval, keyboard dismissed before switching.
- **Built-in browser (new in v1.7.0)**: the 5th bottom tab "Browser". Native start page (built-in server status card, favourite sites, recent visits), address bar (URLs, keywords → Bing search, `localhost` gets `http://`, domains get `https://`, dangerous schemes rejected, tap-to-select-all), progress bar, bottom toolbar (back / forward / home / refresh), JavaScript and relative links, in-page downloads (redirects, `.part` temp file, `name(1).ext` de-duplication, saved to app-private `browser_downloads/`), native error page, locally stored recent visits; workspace HTML preview gets an "Open in browser" button.
- **Every change asks you first**: writing, overwriting, deleting, moving, creating folders and generating Word docs all show an approval card with a diff preview; nothing is written until you tap "Allow".
- **Undo anytime**: automatic backup before every change; undo in one tap from the tool card or File → Recent changes.
- **Visible agent process**: while generating, the thinking box auto-expands and streams; a status line shows "requesting model / thinking deeply / generating reply… · N s elapsed"; every reply ends with "model · duration · output N tokens (total M) · K steps", with "Step N" titles on tool cards.
- **Built-in HTTP server**: one card starts a pure-Java HTTP server (default `http://127.0.0.1:8080`, auto-fallback ports, optional LAN access). Directory index, `index.html` priority, Range, Chinese filenames, path-traversal protection; auto-restores after restart (v1.7.0 fixes 302 redirects for Chinese directory names).
- **HTML rendering preview**: tap an `.html` file to render it in-app (JavaScript works) with a "Preview / Source" switch; v1.7.0 adds "Open in browser".
- **Experts & Skills**: 8 built-in experts + 7 built-in Skills; toggle them, inspect steps, or create your own Skills.
- **Floating ball · Phone control**: a draggable "掌" floating ball opens a control panel; with the accessibility service, the AI can run approved commands: open apps, read the screen, tap, swipe, back, home, and auto-swipe videos.
- **Keeps running when swiped away**: foreground service (START_STICKY + `stopWithTask=false` + `onTaskRemoved` fallback), accessibility service in the same process, watch-videos on its own thread.
- **Model hub + local models in chat**: browse 62 curated GGUF models by category or search Hugging Face live, inspect files, download with resume; built-in llama.cpp **b6000** engine (x86_64 + arm64-v8a, Qwen3 / Gemma 3 support). Tap "Use in chat" to chat offline on the home screen; switch back to online API with the "Model" pill.
- **Models can actually be deleted**: both the trash button on downloaded cards and "Downloaded · tap to remove" in the detail sheet show a confirm dialog and remove files cleanly; the loaded llama engine is released first, deletion is verified, and deleting the currently selected local model falls back to the online model.
- **Qiniu AI preset (new in v1.7.0)**: Settings → provider list adds "七牛云 AI": `https://api.qnaigc.com/v1` (OpenAI-compatible), suggested models `qiniu/conatus-free`, `deepseek-v3.1`, `qwen3-max`, `glm-4.5`. **No API Key is bundled.**
- **Privacy stays on device**: no storage permission is requested — the app can only access folders you pick via the system folder picker. Chats, API Keys, backups, models and browser history stay on your phone; the built-in server listens on 127.0.0.1 by default.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | The repo's Releases page: APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.8.0.apk](https://aka.doubaocdn.com/s/BgUGwekKym)** | Installer (8,470,098 bytes ≈ 8.1 MB), Android 7.0+, install directly (backup CDN link) |
| [Zhangshang-Agent-v1.8.0-source.zip](https://aka.doubaocdn.com/s/6nN5P7Csam) | Full source + b6000 native inference library `libzsllama.so` + resources + signing key + v1.8 mock (3,307,113 bytes ≈ 3.2 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/EJBSdJvvz3) | Screenshots + changelog page; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/caV4oaWrDa) | Every feature, screen and configuration detail |
| [Test report (Chinese) · 掌上Agent-v1.8.0-测试报告.md](https://aka.doubaocdn.com/s/LRJbljHCP1) | Android 9 emulator records, 9-item bug-fix report and what was not re-tested |

- Version `1.8.0` (versionCode 10) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- Direct-link APK: 8,470,098 bytes · SHA-256 `73d1e1bffd53e2244ca7696f501aabc1f2eb5b60e0ae8c70fc00d4cf0def4a66`
- Source zip size: 3,307,113 bytes · SHA-256: `2493f4c2d88e609e8e17d2e7c44befa0967e991ddd17f840220915104604742d`
- The GitHub Actions Release APK is built from the same v1.8.0 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file you actually downloaded (the local build matches the direct link).
- Same signing key as v1.0–v1.7.x, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Tap the link above to download `掌上Agent-v1.8.0.apk`, then tap it from the notification bar or a file manager. On first install, allow "Install unknown apps" when prompted.
2. Open the app → "Settings" → "Model service": pick a provider (DeepSeek / Qwen / Kimi / SiliconFlow / Zhipu GLM / Qiniu AI / OpenAI / Custom), fill in your API Key and model name (e.g. `deepseek-chat`, or `qiniu/conatus-free` for Qiniu AI), tap "Test connection" → "Save".
3. To chat offline on the home screen: download a GGUF chat model (e.g. `qwen2.5-0.5b-instruct`) on the "Models" tab, go back to the Chat tab, tap the "Model" pill at the top and pick it.
4. To use the built-in server / browser: on the Files tab tap "Start" on the "Built-in server" card; the Browser tab's start page will show the running server card — tap "Open". In an `.html` preview, tap "Open in browser".

### Enable phone control (optional)

1. Settings → "Phone control (overlay · accessibility)" → tap **On** next to "Floating ball control panel" and grant "Display over other apps".
2. Tap **Go enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and say what you need, e.g. "open Douyin and watch 5 videos". Before any `phone_*` tool call the AI shows an approval card; the phone is only operated after you tap "Allow".

## What's new & fixed in v1.8.0

### Added

1. **Local GGUF loading fixed (llama.cpp b6000)**: rebuilt `jniLibs/arm64-v8a/libzsllama.so` and `jniLibs/x86_64/libzsllama.so` with b6000 (Qwen3 / Gemma 3 support, arm64 ELF LOAD 0x4000 alignment); `jni/zsllama.cpp` adapted to the b6000 API; `LocalAgent` error hint mentions Qwen3 / Gemma 3; local chat max output 768 tokens; streaming output wired to `ThinkSplitter` and the collapsible thinking box.
2. **Online thinking process**: `NetClient.ThinkSplitter` fixes trailing-tag detection; supports 7 reasoning fields, array content, SSE chunks and inline `<think>` splitting; Settings adds "Thinking process: Auto / On / Off" persisted in prefs; `Agent.applyThinkingOptions` sends `enable_thinking: true` in Auto mode for Qwen3-style reasoning models behind custom gateways.
3. **`ShellBridge.java` + `run_shell` tool**: real `/system/bin/sh -c` execution inside the app sandbox; default cwd `/工作区`, workspace subfolders only, timeout 1–120 s, output capped at 64 KB; JSON result (ok / exit_code / timed_out / canceled / duration_ms / cwd / command / output / output_truncated); `Agent.abort()` calls `ShellBridge.cancelAll()`; approval card previews the command, result card shows exit code, duration and output; new `ic_terminal` vector icon.
4. **`AppBridge.java` + `app_control` tool**: `open_page` (chat / files / browser / models / settings), `open_url` (http/https in the built-in browser), `server_start`, `server_stop`; read-only, no approval; hides the keyboard before switching.

### Fixed (9 items, all compiled into the final APK)

1. **All downloaded local models failed to load**: old llama.cpp b4500 did not support Qwen3 / Gemma 3, and the arm64 library was only 4 KB aligned for 16 KB page devices → rebuilt with b6000 and adapted the JNI.
2. **Trailing `<think>` tag across chunks**: `partialSuffix` compared from the wrong position → now compares the end of the string.
3. **"Auto" thinking mode did not enable `enable_thinking` for Qwen3 on custom gateways** → now sends `true` when `(force || reasoningName) && not openai/deepseek/kimi`.
4. **`app_control` result card only showed "已完成"** → `doneSummary` now returns the `app_control` result text first.
5. **Soft keyboard covered the page after `open_page` / `open_url`** → `hideKeyboard()` before switching.
6. **`app_control`'s `new_chat` could never succeed** (the Agent is always busy while executing tools) → removed from schema, system prompt, handler and error copy.
7. **Stopping `run_shell` let the command run to the 30 s / 120 s limit** (Android 9 `Process.destroy()` unreliable on `sh`, `waitFor()` blocked forever) → cancel / timeout now kills the process tree and polls for at most 1.2 s.
8. **Android 9 has no `/proc/<pid>/task/<pid>/children`** → added a BFS fallback scanning the PPID (4th column) of `/proc/<pid>/stat`.
9. **Residual child processes / wrong kill order**: killing children first let `sh` run the next command → collect children first, SIGKILL `sh`, then SIGKILL the children.

> Verified on an Android 9 (API 28) x86_64 emulator with the final v1.8.0 build: real `Qwen3-0.6B-UD-Q2_K_XL.gguf` (301,727,424 bytes) loaded — "model ready (40.468 s) · context 2048 · 1 thread" — streamed thinking + text "用户您好" and stopped cleanly (TCG is very slow, so a full answer was not awaited); mock verified the three thinking modes (on / off / auto all send the expected `enable_thinking`), `<think>` splitting, run_shell single command / two-step script / stop / timeout with no leftover processes, app_control four actions and result summaries, built-in browser opening the local server, and deleting a model (records cleared); no app crashes in logcat. Not tested on ARM devices; `https://example.com/` showed an SSL certificate error in the emulator's old WebView (environment issue). Full records: [test report](https://aka.doubaocdn.com/s/LRJbljHCP1) (Chinese).

## What's in this repository

- `README.md` (Chinese) / `README.en.md` (English): project intro + download links
- `.github/workflows/build-apk.yml`: GitHub Actions workflow — downloads and verifies the v1.8.0 source package in the cloud → builds the APK → uploads the artifact → publishes to Releases (also runnable via `workflow_dispatch`)
- `docs/CHANGELOG.md`: version history (Chinese)
- `scripts/get_source.sh`: one command to download, verify and unzip the full source package
- `.gitignore`: build output ignore rules

> Note: the GitHub connector can only write text files, not binary files, so the phone installer is built in the cloud by GitHub Actions and published on the Releases page.

## Build from source

Requires JDK 17, Android SDK (android-34, build-tools 34.0.0) and `curl` / `unzip`; no Gradle needed:

```bash
# 1. Fetch the full source package (verifies SHA-256 and extracts to ./zhangshang-agent/)
bash scripts/get_source.sh
# 2. Edit JAVA_HOME, SDK paths and signing keystore path/password at the top of build.sh
cd zhangshang-agent
./build.sh            # outputs ../掌上Agent-v1.8.0.apk
```

- The native inference libraries `jniLibs/x86_64|arm64-v8a/libzsllama.so` and launcher icons ship inside the source package; no NDK needed for Java / resource changes.
- To rebuild llama.cpp, see `jni/build_native.sh` (NDK r26d + llama.cpp b6000 source).
- Local mock: `python3 test/mock_llm.py 8765` starts the general mock OpenAI service, or `python3 test/mock_llm_v18.py 8765` starts the v1.8 mock (`think_test` / `tag_test` / `shell_test` / `script_test` / `stop_test` / `timeout_test` / `app_test`); set the API base to `http://10.0.2.2:8765/v1` in the app settings.
- The signing key is only for same-author in-place upgrades. If you redistribute or publish, use your own keystore and never publish your signing key.

## Project layout

```
zhangshang-agent/
├── AndroidManifest.xml
├── build.sh                 # Gradle-free build: aapt2 → javac → d8 → zipalign → apksigner
├── jni/                     # JNI wrapper + llama.cpp cross-compile script
├── jniLibs/                 # Prebuilt native inference libraries (in the source package)
├── res/                     # Vector icons and theme (v1.8.0 adds ic_terminal; v1.7.0 adds ic_globe / ic_arrow_right / ic_refresh / ic_home)
├── java/com/zhangshang/agent/
│   ├── MainActivity.java    # Main UI: chat / files / browser / models / settings, approvals, diff, history, process UI, server card, HTML preview
│   ├── BrowserPage.java     # Built-in browser (start page, address bar, progress, bottom toolbar, WebView, downloads, recent visits, error page)
│   ├── ShellBridge.java     # v1.8.0: sandboxed command / script runner, timeout and process-tree cleanup
│   ├── AppBridge.java       # v1.8.0: app self-control bridge for app_control
│   ├── Agent.java           # Agent loop: streaming chat, tool calls, approval gate, cancel
│   ├── LocalServer.java     # Built-in HTTP file server (v1.7.0 fixes Chinese-directory 302)
│   ├── FsBridge.java / Tools.java / SafStore.java / DocxWriter.java
│   ├── Skills.java / SkillsPanel.java      # Experts & Skills system
│   ├── PhoneBridge.java / AgentAccessibilityService.java / OverlayService.java  # Phone control & floating ball
│   ├── ModelHub.java / ChatModelSheet.java / LocalEngine.java / LocalAgent.java / LocalChat.java / LocalLlama.java
│   └── NetClient.java / MarkdownView.java / Data.java / Ui.java …
├── test/mock_llm.py         # General mock OpenAI service (SSE + reasoning + tool_calls + usage)
├── test/mock_llm_v18.py     # v1.8 mock (thinking / tags / shell / script / stop / timeout / app_control)
└── keystore/                # Signing key (in the source package — keep it private)
```

## Known limitations

- Online chat requires your own model API Key that supports function calling. Footer token stats depend on the server returning `usage`. The Qiniu free model depends on server quota (observed 429 `free_campaign_global_limit` once).
- Home-screen local models do plain-text chat only and don't call file / phone-control tools. Local inference is CPU-only, text GGUF models only (llama.cpp b6000, Qwen3 / Gemma 3 supported), 2048 context, max 768 tokens per turn, last 10 history entries kept; very slow under the TCG emulator (about 1 Chinese character every 5–10 s), speed not measured on ARM devices.
- `run_shell` runs as the app's own sandbox UID: it cannot root or read other apps' private data; default cwd is the workspace and only workspace subfolders are allowed; timeout 1–120 s, output up to 64 KB; every call needs approval. `app_control` is read-only with no approval and only switches pages, opens http/https URLs in the built-in browser and toggles the built-in server.
- The built-in server is **plain HTTP with no authentication** and listens on 127.0.0.1 by default; with LAN access enabled any device on the same Wi-Fi can read workspace files — turn it off when done. Static GET / HEAD only; no upload / WebDAV / HTTPS.
- The built-in browser relies on the system Android System WebView (update it on old devices); single window, http(s) only, no tabs / incognito / ad-block; `blob:` / `data:` downloads unsupported; downloads live in app-private `browser_downloads/` and are removed on uninstall; it is not a sandbox — don't log in to untrusted sites.
- HTML preview uses the system WebView and is not sandboxed — don't preview untrusted HTML. Without the built-in server, `loadDataWithBaseURL` is used and relative resources won't load.
- Auto watch-videos only swipes at a fixed interval; it doesn't understand video content, like or comment; the target app must be in the foreground with the screen on; `count` 1–50, `seconds` 3–30.
- Overlay and accessibility must be enabled manually; OEM ROMs may impose extra background limits. This build was only tested on an Android 9 (API 28) x86_64 emulator — not on OEM devices.
- `phone_screen` sends the visible text on the current screen to the online model API you configure; don't use it on password, payment or verification-code screens.
- For more details see the [user manual](https://aka.doubaocdn.com/s/caV4oaWrDa) (Chinese).

## Privacy

Chat history, API Key, file backups, model download records and browser recent visits are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
