# Zhangshang Agent v1.7.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; the WebView is used only for HTML preview and the web content of the built-in browser)

Talk to it like Doubao / WorkBuddy, and it can read and write files you authorize on your phone, generate Word documents and web pages; with the floating ball at the screen edge plus the accessibility service, one sentence like "open Douyin and watch 5 videos" gets it done. **Every change goes through your approval first.**

- **100% native Android**: the whole UI is built with Java + Android system widgets; no HTML-wrapper pages. The WebView is only used for (1) previewing `.html` files in the workspace and (2) the new v1.7.0 **Browser** tab (its top bar, address bar and bottom toolbar are still native widgets).
- **Built-in browser (new in v1.7.0)**: the 5th bottom tab "Browser". Native start page (built-in server status card, favourite sites, recent visits), address bar (URLs, keywords → Bing search, `localhost` gets `http://`, domains get `https://`, dangerous schemes rejected, tap-to-select-all), progress bar, bottom toolbar (back / forward / home / refresh), JavaScript and relative links, in-page downloads (redirects, `.part` temp file, `name(1).ext` de-duplication, saved to app-private `browser_downloads/`), native error page, locally stored recent visits; workspace HTML preview gets an "Open in browser" button.
- **Every change asks you first**: writing, overwriting, deleting, moving, creating folders and generating Word docs all show an approval card with a diff preview; nothing is written until you tap "Allow".
- **Undo anytime**: automatic backup before every change; undo in one tap from the tool card or File → Recent changes.
- **Visible agent process**: while generating, the thinking box auto-expands and streams; a status line shows "requesting model / thinking deeply / generating reply… · N s elapsed"; every reply ends with "model · duration · output N tokens (total M) · K steps", with "Step N" titles on tool cards.
- **Built-in HTTP server**: one card starts a pure-Java HTTP server (default `http://127.0.0.1:8080`, auto-fallback ports, optional LAN access). Directory index, `index.html` priority, Range, Chinese filenames, path-traversal protection; auto-restores after restart (v1.7.0 fixes 302 redirects for Chinese directory names).
- **HTML rendering preview**: tap an `.html` file to render it in-app (JavaScript works) with a "Preview / Source" switch; v1.7.0 adds "Open in browser".
- **Experts & Skills**: 8 built-in experts + 7 built-in Skills; toggle them, inspect steps, or create your own Skills.
- **Floating ball · Phone control**: a draggable "掌" floating ball opens a control panel; with the accessibility service, the AI can run approved commands: open apps, read the screen, tap, swipe, back, home, and auto-swipe videos.
- **Keeps running when swiped away**: foreground service (START_STICKY + `stopWithTask=false` + `onTaskRemoved` fallback), accessibility service in the same process, watch-videos on its own thread.
- **Model hub + local models in chat**: browse 62 curated GGUF models by category or search Hugging Face live, inspect files, download with resume; built-in llama.cpp engine (x86_64 + arm64-v8a). Tap "Use in chat" to chat offline on the home screen; switch back to online API with the "Model" pill.
- **Models can actually be deleted**: both the trash button on downloaded cards and "Downloaded · tap to remove" in the detail sheet show a confirm dialog and remove files cleanly; the loaded llama engine is released first, deletion is verified, and deleting the currently selected local model falls back to the online model.
- **Qiniu AI preset (new in v1.7.0)**: Settings → provider list adds "七牛云 AI": `https://api.qnaigc.com/v1` (OpenAI-compatible), suggested models `qiniu/conatus-free`, `deepseek-v3.1`, `qwen3-max`, `glm-4.5`. **No API Key is bundled.**
- **Privacy stays on device**: no storage permission is requested — the app can only access folders you pick via the system folder picker. Chats, API Keys, backups, models and browser history stay on your phone; the built-in server listens on 127.0.0.1 by default.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | The repo's Releases page: APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.7.0.apk](https://aka.doubaocdn.com/s/QhSkbU9CI2)** | Installer (6.5 MB), Android 7.0+, install directly (backup CDN link) |
| [Zhangshang-Agent-v1.7.0-source.zip](https://aka.doubaocdn.com/s/racc7XqtmU) | Full source + native inference library `libzsllama.so` + resources + signing key (2.6 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/zjTVJVIl0t) | Screenshots + changelog page; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/hkGFJEchfY) | Every feature, screen and configuration detail |
| [Test report (Chinese) · 掌上Agent-v1.7.0-测试报告.md](https://aka.doubaocdn.com/s/mH8pz66nDg) | Android 9 emulator records, bug-fix report and what was not re-tested |

- Version `1.7.0` (versionCode 9) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- Direct-link APK: 6,856,200 bytes · SHA-256 `4aa2a1f8daccff57605d22ba0ebf1c1b5d1799e25607ad67ae9a4dd576080c2d`
- GitHub Actions Release APK: also 6,856,200 bytes; every unzipped file is byte-identical to the direct-link build (same signing certificate), only ZIP timestamps differ → SHA-256 `90d315397044f07e9c8f50e1d792190849b279b80409136300a37900348c94ce`. Either link works; verify against the matching hash.
- Source zip size: 2,688,554 bytes · SHA-256: `c6e0bc58882b6f9c8279da2505aa3b44fa0e44e04ab6694286b47f484e9144a6`
- Same signing key as v1.0–v1.6.x, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Tap the link above to download `掌上Agent-v1.7.0.apk`, then tap it from the notification bar or a file manager. On first install, allow "Install unknown apps" when prompted.
2. Open the app → "Settings" → "Model service": pick a provider (DeepSeek / Qwen / Kimi / SiliconFlow / Zhipu GLM / Qiniu AI / OpenAI / Custom), fill in your API Key and model name (e.g. `deepseek-chat`, or `qiniu/conatus-free` for Qiniu AI), tap "Test connection" → "Save".
3. To chat offline on the home screen: download a GGUF chat model (e.g. `qwen2.5-0.5b-instruct`) on the "Models" tab, go back to the Chat tab, tap the "Model" pill at the top and pick it.
4. To use the built-in server / browser: on the Files tab tap "Start" on the "Built-in server" card; the Browser tab's start page will show the running server card — tap "Open". In an `.html` preview, tap "Open in browser".

### Enable phone control (optional)

1. Settings → "Phone control (overlay · accessibility)" → tap **On** next to "Floating ball control panel" and grant "Display over other apps".
2. Tap **Go enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and say what you need, e.g. "open Douyin and watch 5 videos". Before any `phone_*` tool call the AI shows an approval card; the phone is only operated after you tap "Allow".

## What's new & fixed in v1.7.0

### Added

1. **Built-in browser `BrowserPage.java`** (~750 lines) + 4 vector icons; the bottom navigation now has 5 tabs (Chat / Files / Browser / Models / Settings). Pure-native start page; address bar normalisation (direct http(s), LAN/IP → `http://`, dotted host → `https://`, keywords → Bing search, `javascript:` / `file:` / `content:` / `intent:` / `blob:` rejected, tap-to-select-all); bottom toolbar back / forward / home / refresh; WebView disables file & content access, geolocation and password saving; SSL errors cancel to a native error page; download thread follows 301/302/303/307/308, writes `.part` then renames, de-duplicates `name(1).ext`, saves to `Android/data/com.zhangshang.agent/files/browser_downloads/`; recent visits stored locally as `browser_hist` (max 12); hardware Back first walks WebView history.
2. **"Open in browser" from HTML preview**: starts the built-in server, closes the preview, opens `http://127.0.0.1:8080/<relative path>` in the Browser tab; http(s) links inside the preview also open in the built-in browser.
3. **Qiniu AI preset**: `Data.PROVIDER_*` adds qiniu (`https://api.qnaigc.com/v1`; models `qiniu/conatus-free`, `deepseek-v3.1`, `qwen3-max`, `glm-4.5`).
4. **Settings About text / system prompt** updated to mention the built-in browser.

### Fixed (13 items, all compiled into the final APK)

1. **Moving a folder into its own subfolder was not blocked**: `FsBridge.move()` compared root objects with `==`, but `loadRoots()` creates new objects every time → now compares by `root.name`; `Tools.buildPreview move_file` also blocks moving into itself / its own subtree.
2. **Empty `mode` on write**: `FsBridge.write()` normalises empty or literal `"null"` mode to `overwrite`.
3. **302 redirect for Chinese directories in the built-in server**: `LocalServer` double-encoded the path and dropped the leading `/` → now `"/" + encodePath(decoded) + "/"`; 404 text is HTML-escaped.
4. **SSE line over 16 KB crashed**: `NetClient` used `mark(16384)` + `reset()` to detect SSE → now reads the first line, and if it is SSE puts it back with a `SequenceInputStream`.
5. **Two consecutive user messages after a failed local reply**: `LocalChat` now removes the trailing user message when stopping/failing with no output (avoids Qwen "roles must alternate" errors).
6. **Local chat kept generating after the sheet was dismissed**: load-complete callback checks sheet alive/stopped flag; input box now refreshes the send button colour via a TextWatcher.
7. **LocalAgent history alternation**: forces user / assistant alternation (keeps only the newest of consecutive user messages, drops the latter of consecutive assistant messages, removes a trailing assistant message).
8. **Model download task concurrency**: `ModelHub.tasks` is a `ConcurrentHashMap`; `finally` only removes when `tasks.get(key) == task`.
9. **Preview race**: `MainActivity` adds `previewSeq`, checked in 4 async callbacks and bumped in `onDismiss`; hides the Preview/Source switch when HTML rendering fails.
10. **LAN toggle failure left stale state**: on failure calls `saveServerOn(false)` and shows the correct toast.
11. **Floating-ball start crash**: `startForegroundService` wrapped in try/catch.
12. **Browser issues found in self-test**: touch-focus on the address bar did not select all → `OnFocusChangeListener` + `post selectAll`; download links overwrote the address bar / left the progress bar stuck → restore the address bar and `lastUrl` when a download starts.
13. **Version & copy**: `appVersionName()` fallback set to `1.7.0`; About text and system prompt updated.

> Verified on an Android 9 (API 28) x86_64 emulator with the final v1.7.0 build (overlay upgrade from v1.6.0): browser start page / local server page / JS execution / relative links / back-forward / download `sample.zip` and `sample(1).zip` / Bing search / native error page / recent visits / hardware Back / "Open in browser" from preview; chat write approval → allow → undo; history / Skills / Experts sheets; Models tab; Qiniu preset autofill; server auto-restores after force-stop; no app crashes in logcat. Not re-tested: full GGUF download-load chat flow, floating ball & accessibility keep-alive, ARM devices, LAN access from a second device, a real Qiniu key chatting in-app (the free model returned 429 global limit once). See the [test report](https://aka.doubaocdn.com/s/mH8pz66nDg) (Chinese).

## What's in this repository

- `README.md` (Chinese) / `README.en.md` (English): project intro + download links
- `.github/workflows/build-apk.yml`: GitHub Actions workflow — downloads and verifies the v1.7.0 source package in the cloud → builds the APK → uploads the artifact → publishes to Releases (also runnable via `workflow_dispatch`)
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
./build.sh            # outputs ../掌上Agent-v1.7.0.apk
```

- The native inference libraries `jniLibs/x86_64|arm64-v8a/libzsllama.so` and launcher icons ship inside the source package; no NDK needed for Java / resource changes.
- To rebuild llama.cpp, see `jni/build_native.sh` (NDK r26d + llama.cpp b4500 source).
- Local mock: `python3 test/mock_llm.py 8765` starts a mock OpenAI service; set the API base to `http://10.0.2.2:8765/v1` in the app settings.
- The signing key is only for same-author in-place upgrades. If you redistribute or publish, use your own keystore and never publish your signing key.

## Project layout

```
zhangshang-agent/
├── AndroidManifest.xml
├── build.sh                 # Gradle-free build: aapt2 → javac → d8 → zipalign → apksigner
├── jni/                     # JNI wrapper + llama.cpp cross-compile script
├── jniLibs/                 # Prebuilt native inference libraries (in the source package)
├── res/                     # Vector icons and theme (v1.7.0 adds ic_globe / ic_arrow_right / ic_refresh / ic_home)
├── java/com/zhangshang/agent/
│   ├── MainActivity.java    # Main UI: chat / files / browser / models / settings, approvals, diff, history, process UI, server card, HTML preview
│   ├── BrowserPage.java     # v1.7.0: built-in browser (start page, address bar, progress, bottom toolbar, WebView, downloads, recent visits, error page)
│   ├── Agent.java           # Agent loop: streaming chat, tool calls, approval gate, cancel
│   ├── LocalServer.java     # Built-in HTTP file server (v1.7.0 fixes Chinese-directory 302)
│   ├── FsBridge.java / Tools.java / SafStore.java / DocxWriter.java
│   ├── Skills.java / SkillsPanel.java      # Experts & Skills system
│   ├── PhoneBridge.java / AgentAccessibilityService.java / OverlayService.java  # Phone control & floating ball
│   ├── ModelHub.java / ChatModelSheet.java / LocalEngine.java / LocalAgent.java / LocalChat.java / LocalLlama.java
│   └── NetClient.java / MarkdownView.java / Data.java / Ui.java …
├── test/mock_llm.py         # Local mock OpenAI service (SSE + reasoning + tool_calls + usage)
└── keystore/                # Signing key (in the source package — keep it private)
```

## Known limitations

- Online chat requires your own model API Key that supports function calling. Footer token stats depend on the server returning `usage`. The Qiniu free model depends on server quota (observed 429 `free_campaign_global_limit` once).
- Home-screen local models do plain-text chat only and don't call file / phone-control tools. Local inference is CPU-only, text GGUF models only, 2048 context, max 512 tokens per turn, last 10 history entries kept; very slow under the TCG emulator, speed not measured on ARM devices.
- The built-in server is **plain HTTP with no authentication** and listens on 127.0.0.1 by default; with LAN access enabled any device on the same Wi-Fi can read workspace files — turn it off when done. Static GET / HEAD only; no upload / WebDAV / HTTPS.
- The built-in browser relies on the system Android System WebView (update it on old devices); single window, http(s) only, no tabs / incognito / ad-block; `blob:` / `data:` downloads unsupported; downloads live in app-private `browser_downloads/` and are removed on uninstall; it is not a sandbox — don't log in to untrusted sites.
- HTML preview uses the system WebView and is not sandboxed — don't preview untrusted HTML. Without the built-in server, `loadDataWithBaseURL` is used and relative resources won't load.
- Auto watch-videos only swipes at a fixed interval; it doesn't understand video content, like or comment; the target app must be in the foreground with the screen on; `count` 1–50, `seconds` 3–30.
- Overlay and accessibility must be enabled manually; OEM ROMs may impose extra background limits. This build was only tested on an Android 9 (API 28) x86_64 emulator — not on OEM devices.
- `phone_screen` sends the visible text on the current screen to the online model API you configure; don't use it on password, payment or verification-code screens.
- For more details see the [user manual](https://aka.doubaocdn.com/s/hkGFJEchfY) (Chinese), section 9 "Known limitations".

## Privacy

Chat history, API Key, file backups, model download records and browser recent visits are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
