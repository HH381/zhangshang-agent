# Zhangshang Agent v1.10.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content)

Talk to it like Doubao / WorkBuddy, and it can read and write files you authorize on your phone, generate Word documents and web pages; with the **little fat fish / big fat fish** floating helper at the screen edge plus the accessibility service, one sentence like "open Douyin and watch 5 videos" gets it done. **Every change goes through your approval first.**

## What's new in v1.10.0 (current)

Version `1.10.0` (versionCode 13), same signing key as v1.0–v1.9.1, in-place upgrade with data kept.

- **Chinese / English in-app UI**: a separate "Language / 语言" card is at the bottom of Settings (**the only entry — not on the home screen**), offering 简体中文 and English. Simplified Chinese is the default; switching applies immediately and is saved on-device (`SharedPreferences: zs_native_v1` → `app_lang`), surviving cold starts.
- **`Lang.java` lightweight translation layer**: about 300 exact entries + about 60 regex rules; `Ui.tv()` / `Ui.toast()` translate automatically, and every raw `setText` / `setHint` / `AlertDialog` goes through `Lang.t()`. `attachBaseContext` applies the Locale via `Lang.wrap()` (system dialog buttons such as CANCEL / CLEAR turn English too).
- **Stays in place after switching**: `recreate()` restores the current tab and the Settings scroll position through `onSaveInstanceState`, so you remain where you were in Settings.
- **Overlay & notification follow the language**: `OverlayService` adds `ACTION_REFRESH_LANG`; switching language removes the old panel, rebuilds it in the new language and refreshes the notification text without restarting the service.
- **10 UI issues found and fixed in this round**: expert suffix only half-translated; `v1.10.0 · 原生 Android` suffix; custom-requirement hint; provider list; overlay notification / panel not refreshing; dynamic Model Hub buttons, download status, delete confirmation and search failure; local chat status and thinking labels; Skill steps / expert prompt dialog titles and Skill hint; connection-test status and Skill delete confirmation; Settings jumping back to top after switching.
- **Verified on Android 7.0 (API 24) x86_64 emulator (540×960, TCG without hardware acceleration)**: v1.9.1 → v1.10.0 in-place install succeeded; Chinese default with no language entry on the home screen; tapping English kept the Settings scroll position, switched the UI immediately and stayed English after cold start; Settings top / middle / bottom, provider dialog, chat page, empty history, experts / skills panels, model sheet, Model Hub and detail, downloaded empty state, Files, Browser start page and clear-history dialog all checked in English; with the fish overlay running, notification and panel were English; switching back to 简体中文 while the overlay stayed on instantly changed the notification to Chinese and rebuilt the panel in Chinese; no app FATAL.
- **Honest notes**: built-in expert / Skill prompt bodies (what the model actually receives) stay in Chinese — only the UI and titles are translated; switching language while a watch-videos task is running was not tested; not tested on ARM devices; features verified in v1.8.0 / v1.9.1 (chat, thinking process, local GGUF, run_shell, app_control, built-in browser / server, model download / delete) were not re-run one by one in this round.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.10.0 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.10.0.apk](https://aka.doubaocdn.com/s/H1YAX5me3w)** | Installer (8,494,744 bytes ≈ 8.1 MB), Android 7.0+, install directly (backup CDN link) |
| [Zhangshang-Agent-v1.10.0-source.zip](https://aka.doubaocdn.com/s/VhUElxUECD) | Full source + b6000 native inference library + resources + signing key + mocks (3,336,627 bytes ≈ 3.2 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/5MrqaBV25D) | Screenshots + changelog page; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/q8EuxxjTuK) | Every feature, screen and configuration detail |
| [Test report (Chinese) · 掌上Agent-v1.10.0-测试报告.md](https://aka.doubaocdn.com/s/BKeg2bkd3c) | Android 7.0 records, 10 self-found fixes and what was not re-run |

- Version `1.10.0` (versionCode 13) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- Direct-link APK: 8,494,744 bytes · SHA-256 `64fe2cbcc2b2808e072586b4c2c9e3e9a175e8477ad5eb63867dfcad60599412`
- Source zip size: 3,336,627 bytes · SHA-256 `65d2b6bcd6c36f1077402b09484d5764cde0cb2d1089b8c19a6bf0056b016803`
- The GitHub Actions Release APK is built from the same v1.10.0 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file you actually downloaded.
- Same signing key as v1.0–v1.9.1, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Download `掌上Agent-v1.10.0.apk`, tap it from the notification bar or a file manager; allow "Install unknown apps" if prompted.
2. Open the app → "Settings" → "Model service": pick a provider (DeepSeek / Qwen / Kimi / SiliconFlow / Zhipu GLM / Qiniu AI / OpenAI / Custom), fill in your API Key and model name, tap "Test connection" → "Save".
3. To chat offline on the home screen: download a GGUF chat model on the "Models" tab, go back to the Chat tab and pick it via the "Model" pill.
4. Want English UI? Scroll to the bottom of Settings → "Language" → tap `English`; it applies immediately and keeps your scroll position.

### Enable phone control (optional)

1. Settings → "Phone control (fish overlay · accessibility)" → tap **On** next to "Floating helper control panel" and grant "Display over other apps".
2. Tap **Enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and say what you need, e.g. "open Douyin and watch 5 videos"; before any `phone_*` tool call the AI shows an approval card; the phone is only operated after you tap "Allow".
4. The little / big fat fish appears at the screen edge: tap it to open the panel — switch fish style, return to chat, stop the task, watch videos ×3 / ×5, close the floating helper; drag and release to snap to the left / right edge.

## Main features

- **Chinese / English UI (v1.10.0)**: switch in Settings → Language; covers bottom bar and top bar, welcome page, mode pills, experts panel, skills panel, chat model sheet, every Settings card, provider list, clear-history dialog, empty history, Files page, Browser start page, Model Hub (62 model descriptions and quantization info), local chat status, fish overlay panel and foreground notification.
- **Little / big fat fish floating helper**: `FatFishView.java` draws everything from scratch with native Canvas on a 60dp white circle; the restrained light panel follows DSH Go, with style switch, drag-snap, green watch-videos progress ring and close actions; the panel and notification follow language changes immediately.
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
- `.github/workflows/build-apk.yml`: downloads and verifies the v1.10.0 source package → builds the APK → publishes a GitHub Release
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
./build.sh            # outputs ../掌上Agent-v1.10.0.apk
```

- Native inference libraries and launcher icons ship inside the source package; no NDK needed for Java / resource changes. Rebuilding llama.cpp: `jni/build_native.sh` (NDK r26d + llama.cpp b6000 source).
- Local mock: `python3 test/mock_llm.py 8765` or `python3 test/mock_llm_v18.py 8765`; set the API base to `http://10.0.2.2:8765/v1` in app settings.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations

- Online chat needs your own function-calling-capable model API Key; token stats depend on `usage` returned by the server.
- The UI supports Chinese / English, but built-in expert / Skill prompt bodies stay in Chinese (the actual content sent to the model); the reply language is decided by the model.
- Home-screen local models do plain-text chat only and do not call file / phone-control tools; CPU-only, GGUF text models (llama.cpp b6000, Qwen3 / Gemma 3 supported), 2048 context, max 768 tokens per turn, last 10 history entries; slow under the TCG emulator.
- `run_shell` runs as the app's own sandbox UID; cannot root or read other apps' private data; workspace subfolders only; 1–120 s timeout, 64 KB output cap; approval required each time.
- The built-in server is plain HTTP with no authentication and listens on 127.0.0.1 by default; LAN mode lets any device on the same Wi-Fi read workspace files — turn it off when done.
- The built-in browser relies on Android System WebView; single window http(s), no tabs / incognito / ad-block, no `blob:` / `data:` downloads; downloads live in app-private `browser_downloads/`.
- Auto watch-videos only swipes at a fixed interval (panel ×3 / ×5 swipes every 6 s on the current screen), does not understand video content, switch apps or call the model; the target app must be in the foreground with the screen on.
- Overlay and accessibility must be enabled manually; OEM ROMs may impose extra background limits — not tested on OEM devices in v1.10.0.
- `phone_screen` sends visible text to your configured online model API; don't use it on password, payment or verification-code screens.
- More details: [user manual](https://aka.doubaocdn.com/s/q8EuxxjTuK) (Chinese); test records: [v1.10.0 test report](https://aka.doubaocdn.com/s/BKeg2bkd3c) (Chinese).

## Privacy

Chat history, API Key, file backups, model download records, browser recent visits and the UI language setting are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
