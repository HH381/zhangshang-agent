# Zhangshang Agent v1.9.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; the WebView is used only for HTML preview and the web content of the built-in browser)

Talk to it like Doubao / WorkBuddy, and it can read and write files you authorize on your phone, generate Word documents and web pages; with the **little fat fish / big fat fish** floating helper at the screen edge plus the accessibility service, one sentence like "open Douyin and watch 5 videos" gets it done. **Every change goes through your approval first.**

- **Little fat fish / big fat fish floating helper (new in v1.9.0)**: `FatFishView.java` draws it from scratch with native Canvas (no third-party artwork) — a 60dp white circle (thin outline + soft shadow) holding a round blue fish with a gradient body, white belly, side fin, blush, timed blink and smile. **Big fat fish** (default) has a water-spout tuft + 2 rising bubbles; **little fat fish** is more compact (no tuft, no bubbles). Switch forms with one tap in the panel (persisted), drag and snap to the left / right edge, the panel moves to the opposite side automatically; a green progress ring wraps the fish while auto-watching videos.
- **Redesigned floating panel (v1.9.0)**: a restrained light card in the spirit of DSH Go — 252dp white rounded card with 38dp fish avatar, title / subtitle, status card (idle / watching x of N / done / stopped / aborted), amber hint when accessibility is off, "Fish style" little / big fat fish chips, back to chat / stop task, watch videos ×3 / ×5, close floating helper and a footer hint.
- **Notification & Settings sync (v1.9.0)**: notification icon is now the fish silhouette `ic_fish`, title "掌上Agent · 小肥鱼", body follows the current form; Settings card adds a 38dp fish preview and the title "小肥鱼大肥鱼悬浮球"; the welcome screen shows a 54dp fish mascot.
- **100% native Android**: the whole UI is built with Java + Android system widgets; no HTML-wrapper pages. The WebView is only used for (1) previewing `.html` files in the workspace and (2) the **Browser** tab (its top bar, address bar and bottom toolbar are still native widgets).
- **`run_shell` command / script execution (v1.8.0)**: the AI runs shell commands or scripts inside the app sandbox via `/system/bin/sh`, default cwd `/工作区`, workspace subfolders only, timeout 1–120 s, output capped at 64 KB; it is a modifying tool with an approval card; Stop or timeout kills `sh` and the whole child process tree.
- **`app_control` app self-control (v1.8.0)**: switch pages (Chat / Files / Browser / Models / Settings), open http/https URLs in the built-in browser, start / stop the built-in server; read-only, no approval, keyboard dismissed before switching.
- **Online thinking process (v1.8.0)**: accepts `reasoning_content / reasoning / reasoning_text / thinking / thinking_content / reasoning_details / thought`, array content, SSE chunks and inline `<think>` tags; Settings adds "Thinking process: Auto / On / Off"; Auto also sends `enable_thinking` for Qwen3-style reasoning models behind custom gateways.
- **Local GGUF loading fixed (v1.8.0)**: llama.cpp upgraded from b4500 to **b6000** and rebuilt for x86_64 / arm64-v8a, supporting Qwen3 / Gemma 3 and other new GGUF architectures, with arm64 ELF LOAD 0x4000 alignment for 16 KB page devices; local chat max output raised to 768 tokens, streaming thinking splitter and collapsible thinking box added.
- **Built-in browser (v1.7.0)**: the 5th bottom tab "Browser". Native start page (built-in server status card, favourite sites, recent visits), address bar (URLs, keywords → Bing search, `localhost` gets `http://`, domains get `https://`, dangerous schemes rejected, tap-to-select-all), progress bar, bottom toolbar (back / forward / home / refresh), JavaScript and relative links, in-page downloads (redirects, `.part` temp file, `name(1).ext` de-duplication, saved to app-private `browser_downloads/`), native error page, locally stored recent visits; workspace HTML preview gets an "Open in browser" button.
- **Every change asks you first**: writing, overwriting, deleting, moving, creating folders and generating Word docs all show an approval card with a diff preview; nothing is written until you tap "Allow".
- **Undo anytime**: automatic backup before every change; undo in one tap from the tool card or File → Recent changes.
- **Visible agent process**: while generating, the thinking box auto-expands and streams; a status line shows "requesting model / thinking deeply / generating reply… · N s elapsed"; every reply ends with "model · duration · output N tokens (total M) · K steps", with "Step N" titles on tool cards.
- **Built-in HTTP server**: one card starts a pure-Java HTTP server (default `http://127.0.0.1:8080`, auto-fallback ports, optional LAN access). Directory index, `index.html` priority, Range, Chinese filenames, path-traversal protection; auto-restores after restart (v1.7.0 fixes 302 redirects for Chinese directory names).
- **HTML rendering preview**: tap an `.html` file to render it in-app (JavaScript works) with a "Preview / Source" switch; v1.7.0 adds "Open in browser".
- **Experts & Skills**: 8 built-in experts + 7 built-in Skills; toggle them, inspect steps, or create your own Skills.
- **Floating helper · Phone control**: the little / big fat fish floating helper plus the accessibility service lets the AI run approved commands: open apps, read the screen, tap, swipe, back, home, and auto-swipe videos.
- **Keeps running when swiped away**: foreground service (START_STICKY + `stopWithTask=false` + `onTaskRemoved` fallback), accessibility service in the same process, watch-videos on its own thread.
- **Model hub + local models in chat**: browse 62 curated GGUF models by category or search Hugging Face live, inspect files, download with resume; built-in llama.cpp **b6000** engine (x86_64 + arm64-v8a, Qwen3 / Gemma 3 support). Tap "Use in chat" to chat offline on the home screen; switch back to online API with the "Model" pill.
- **Models can actually be deleted**: both the trash button on downloaded cards and "Downloaded · tap to remove" in the detail sheet show a confirm dialog and remove files cleanly; the loaded llama engine is released first, deletion is verified, and deleting the currently selected local model falls back to the online model.
- **Qiniu AI preset (v1.7.0)**: Settings → provider list adds "七牛云 AI": `https://api.qnaigc.com/v1` (OpenAI-compatible), suggested models `qiniu/conatus-free`, `deepseek-v3.1`, `qwen3-max`, `glm-4.5`. **No API Key is bundled.**
- **Privacy stays on device**: no storage permission is requested — the app can only access folders you pick via the system folder picker. Chats, API Keys, backups, models and browser history stay on your phone; the built-in server listens on 127.0.0.1 by default.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | The repo's Releases page: APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.9.0.apk](https://aka.doubaocdn.com/s/mUuUfpAwEP)** | Installer (8,478,360 bytes ≈ 8.1 MB), Android 7.0+, install directly (backup CDN link) |
| [Zhangshang-Agent-v1.9.0-source.zip](https://aka.doubaocdn.com/s/0Xen2blTHf) | Full source + b6000 native inference library `libzsllama.so` + resources + signing key + mocks (3,315,391 bytes ≈ 3.2 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/aFDC2kL39L) | Screenshots + changelog page; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/YVJfgVP30f) | Every feature, screen and configuration detail |
| [Test report (Chinese) · 掌上Agent-v1.9.0-测试报告.md](https://aka.doubaocdn.com/s/maByDxofgX) | Android 9 emulator records, 12-item bug-fix report and what was not re-tested |

- Version `1.9.0` (versionCode 11) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- Direct-link APK: 8,478,360 bytes · SHA-256 `f64c9c8e2f21788e683c398d201bdc4181a4b5b68520b76561711a2166910713`
- Source zip size: 3,315,391 bytes · SHA-256: `dad181b4de74f8b35843a760db641cce6ad1b7c7f556655d3c8a245c24cfc4ff`
- The GitHub Actions Release APK is built from the same v1.9.0 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file you actually downloaded (the local build matches the direct link).
- Same signing key as v1.0–v1.8.0, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Tap the link above to download `掌上Agent-v1.9.0.apk`, then tap it from the notification bar or a file manager. On first install, allow "Install unknown apps" when prompted.
2. Open the app → "Settings" → "Model service": pick a provider (DeepSeek / Qwen / Kimi / SiliconFlow / Zhipu GLM / Qiniu AI / OpenAI / Custom), fill in your API Key and model name (e.g. `deepseek-chat`, or `qiniu/conatus-free` for Qiniu AI), tap "Test connection" → "Save".
3. To chat offline on the home screen: download a GGUF chat model (e.g. `qwen2.5-0.5b-instruct`) on the "Models" tab, go back to the Chat tab, tap the "Model" pill at the top and pick it.
4. To use the built-in server / browser: on the Files tab tap "Start" on the "Built-in server" card; the Browser tab's start page will show the running server card — tap "Open". In an `.html` preview, tap "Open in browser".

### Enable phone control (optional)

1. Settings → "Phone control (little fat fish overlay · accessibility)" → tap **On** next to "Floating helper control panel" and grant "Display over other apps".
2. Tap **Go enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and say what you need, e.g. "open Douyin and watch 5 videos". Before any `phone_*` tool call the AI shows an approval card; the phone is only operated after you tap "Allow".
4. The little / big fat fish appears at the screen edge: tap it to open the panel — switch fish style, return to chat, stop the task, watch videos ×3 / ×5, close the floating helper; drag and release to snap to the left / right edge.

## What's new & fixed in v1.9.0

### Added

1. **Little fat fish / big fat fish floating helper**: `FatFishView.java` draws everything with native Canvas (blue gradient body, white belly, side fin, blush, blink, smile; big fat fish at 60dp with water-spout tuft + 2 bubbles, little fat fish at bodyScale 0.80 with no tuft / bubbles); fixed 60dp white circle window + thin outline + soft shadow.
2. **Redesigned panel**: 252dp light card — 38dp fish avatar, title "掌上Agent", subtitle "小肥鱼大肥鱼 · 悬浮助手", "Collapse", status card, "Fish style" little / big fat fish chips, amber accessibility hint, back to chat / stop task, watch videos ×3 / ×5, close floating helper, footer hint.
3. **Switchable & persisted style**: `Data.loadOverlayFishStyle/saveOverlayFishStyle` (key `overlay_fish_style`, 1 = big, 0 = little, default 1); switching only redraws, never resizes the window.
4. **Drag-snap & adaptive panel**: drag the fish anywhere, release to snap to the left / right edge; the panel automatically moves to the other side and stays on screen; `onConfigurationChanged` clamps everything back.
5. **Watch-videos progress ring**: while watching, a grey track + green arc (done / total) wraps the fish and the wiggle speeds up; resets on stop / finish.
6. **Notification / Settings / Welcome page**: notification icon `ic_fish`, title "掌上Agent · 小肥鱼", body follows the style; Settings adds a 38dp fish preview + "小肥鱼大肥鱼悬浮球"; home welcome page adds a 54dp fish mascot; animation moved from 60fps VSync to `Handler.postDelayed` (~12fps idle, ~20fps active; once every 2 s when invisible).

### Fixed (12 items, all compiled into the final APK)

1. "Floating helper enabled" toast fired before the real `addBall()` result (still said enabled when overlay permission was refused) → Settings waits 400 ms and checks `OverlayService.running` before toasting.
2. Late callbacks after `onDestroy` still called `nm.notify()` and put the cleared notification back → `updateNotification()` now checks `running`.
3. Rotation / resolution changes could leave the fish off-screen and the panel overflow (hard-coded 340dp estimate) → `onConfigurationChanged` clamps the fish back; the panel is clamped using its measured height.
4. Rapid taps on "watch ×3 / ×5" ignored the return value of `startQuickWatch()` → now returns false and shows a hint when a task already exists.
5. With accessibility off, tapping watch-videos left the panel covering the system accessibility settings page → `hidePanel()` first, then open settings.
6. `onTaskRemoved` used `PendingIntent.getService`, which is unreliable under Android 12+ background launch limits → API 26+ now uses `getForegroundService`.
7. Notification actions "stop task / close floating helper" also used `getService` → unified `servicePendingIntent()` (API 26+ uses `getForegroundService`).
8. Switching style by resizing the window / repeatedly adding and removing the panel triggered `system_server` `SurfaceControl.finalize() timed out after 10 seconds` on the TCG emulator → fixed 60dp window only redraws the style + the panel is created once and only toggles VISIBLE / GONE.
9. Status text was hard-coded "小肥鱼在陪你" → now follows the current style ("大肥鱼在陪你 / 小肥鱼在陪你").
10. Panel "Back to chat" only hid the panel while the app was in the foreground on Settings / Files → added `zs_action=open_chat` and `MainActivity.onNewIntent()` to really switch to the Chat page.
11. First foreground notification text was hard-coded "小肥鱼悬浮球已开启" → now uses `overlayOnText()` to follow the style.
12. The fish animation burned a 60fps VSync loop even when the panel was collapsed → per-frame `Handler` timing + 2 s low-frequency check when invisible.

> Verified on an Android 9 (API 28) x86_64 emulator (720×1280, TCG without hardware acceleration) with the final build `f64c9c8e…10713`: in-place upgrade succeeded with data kept; home 54dp fish mascot, Settings fish preview / "小肥鱼大肥鱼悬浮球" / accessibility green, enabling shows the big fat fish on the right + correct notification title and body, big-fish panel status "空闲 · 大肥鱼在陪你", switching to little fish (avatar / text / selected chip / ball all update, no bubbles or tuft) and back, collapse and reopen reuses the same panel, dragging to the left edge snaps and moves the panel to the right, "Back to chat" from the system accessibility page returns to the app's Chat page, closing leaves 0 overlay windows / 0 notifications / no service and the Settings card back to "Enable", and after re-enabling, swiping the app away from Recents keeps the fish window alive (`onTaskRemoved: keep floating service alive`). **Not completed**: the full auto watch-videos ×3 UI flow — on TCG `dispatchGesture` was rejected ("系统未接受这次滑动手势"), the app aborted by design showing "启动失败：第 1 个视频上滑失败…（已完成 0 个）", then the emulator's `system_server` was restarted by its own Watchdog after `SurfaceControl.finalize() timed out after 10 seconds` (not an app crash); the `PhoneBridge` watch loop was unchanged this round (relies on the v1.4.1 test), and the progress ring / in-progress panel states were only statically reviewed and compiled. v1.8.0-tested chat, thinking process, local GGUF, run_shell, app_control, browser / server, model download & delete were not re-run this round (their code was not changed). Not tested on ARM devices. Full records: [test report](https://aka.doubaocdn.com/s/maByDxofgX) (Chinese).

## What's in this repository

- `README.md` (Chinese) / `README.en.md` (English): project intro + download links
- `.github/workflows/build-apk.yml`: GitHub Actions workflow — downloads and verifies the v1.9.0 source package in the cloud → builds the APK → uploads the artifact → publishes to Releases (also runnable via `workflow_dispatch`)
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
./build.sh            # outputs ../掌上Agent-v1.9.0.apk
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
├── res/                     # Vector icons and theme (v1.9.0 adds ic_fish; v1.8.0 adds ic_terminal; v1.7.0 adds ic_globe / ic_arrow_right / ic_refresh / ic_home)
├── java/com/zhangshang/agent/
│   ├── MainActivity.java    # Main UI: chat / files / browser / models / settings, approvals, diff, history, process UI, server card, HTML preview
│   ├── FatFishView.java     # v1.9.0: original Canvas drawing of little / big fat fish, blink / wiggle / progress ring
│   ├── OverlayService.java  # v1.9.0: fish window, 252dp panel, style switch, notification, rotation handling, keep-alive
│   ├── BrowserPage.java     # Built-in browser (start page, address bar, progress, bottom toolbar, WebView, downloads, recent visits, error page)
│   ├── ShellBridge.java     # v1.8.0: sandboxed command / script runner, timeout and process-tree cleanup
│   ├── AppBridge.java       # v1.8.0: app self-control bridge for app_control
│   ├── Agent.java           # Agent loop: streaming chat, tool calls, approval gate, cancel
│   ├── LocalServer.java     # Built-in HTTP file server (v1.7.0 fixes Chinese-directory 302)
│   ├── FsBridge.java / Tools.java / SafStore.java / DocxWriter.java
│   ├── Skills.java / SkillsPanel.java      # Experts & Skills system
│   ├── PhoneBridge.java / AgentAccessibilityService.java  # Phone control & accessibility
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
- Auto watch-videos only swipes at a fixed interval; it doesn't understand video content, like or comment; the target app must be in the foreground with the screen on; `count` 1–50, `seconds` 3–30. The panel's "watch ×3 / ×5" only swipes the current screen every 6 s, without switching apps or calling the model. **The full v1.9.0 watch-videos ×3 UI flow was not completed on the TCG emulator (system gesture rejected + system_server Watchdog restart); try it once on a real phone.**
- Overlay and accessibility must be enabled manually; OEM ROMs may impose extra background limits. This build was only tested on an Android 9 (API 28) x86_64 emulator — not on OEM devices.
- `phone_screen` sends the visible text on the current screen to the online model API you configure; don't use it on password, payment or verification-code screens.
- For more details see the [user manual](https://aka.doubaocdn.com/s/YVJfgVP30f) (Chinese).

## Privacy

Chat history, API Key, file backups, model download records and browser recent visits are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
