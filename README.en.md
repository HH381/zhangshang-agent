# Zhangshang Agent v1.9.1

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content)

Talk to it like Doubao / WorkBuddy, and it can read and write files you authorize on your phone, generate Word documents and web pages; with the **little fat fish / big fat fish** floating helper at the screen edge plus the accessibility service, one sentence like "open Douyin and watch 5 videos" gets it done. **Every change goes through your approval first.**

## What's new in v1.9.1 (current)

Version `1.9.1` (versionCode 12), same signing key as v1.0–v1.9.0, in-place upgrade with data kept.

- **Fixed: the floating panel swallowed swipe gestures (critical, silent failure)**: in v1.9.0, tapping "watch ×3 / ×5" on the panel left the panel open; its 378×~458px window covered the centre swipe start point `(270, 710)`. The touch was consumed by the panel while the app underneath never moved, yet `dispatchGesture` still reported completion — logs said `swipe up ok` and the counter went up (fake progress). Fix: `OverlayService.quickWatch()` calls `hidePanel()` right after start; `OverlayService.onPhoneTask()` hides the panel while a task is active; `PhoneBridge.runWatch()` notifies the main thread and waits 200 ms before every swipe.
- **Fixed: reopening the fish panel mid-task blocked the next swipe**: the panel now auto-hides before the next swipe without interrupting the task; "Stop task" stays tappable while the panel is open.
- **Fixed: Android 7.0 auto-popped the soft keyboard on first launch, covering the welcome page**: `MainActivity` now sets `windowSoftInputMode="stateHidden|adjustResize"`.
- **Diagnostics**: `dispatchOnMain()` wait raised from 4 s to 6 s and logs now distinguish `gesture rejected by system`, `gesture cancelled by system` and `gesture callback timeout`.
- **Verified on Android 7.0 (API 24) x86_64 emulator (540×960, TCG without hardware acceleration)**: v1.9.0 reproduced "panel stays open, Settings does not move, log counts 1/3"; v1.9.1 completed ×3 end-to-end, Settings really scrolled from Suggestions to Device/Display, the 1/3 green progress ring appeared, the panel showed "已完成（共 3 个）" after completion, ×5 showed "正在自动看视频 1/5" mid-task, stopping at 4/5 showed "已停止（完成 4/5）", and the panel auto-hid as designed; the final build cold-started without a keyboard and scrolled normally again after resetting Settings to the top; no app FATAL in logcat.
- **Honest notes**: the older Android 9 (API 28) 720×1280 AVD still suffers system-level input injection timeouts / Watchdog restarts under TCG (not an app crash), so this round's full watch-videos regression ran on the lighter Android 7.0 AVD (the minimum supported version). Features verified in v1.8.0 / v1.9.0 (chat, thinking process, local GGUF, run_shell, app_control, built-in browser / server, model download / delete, experts / Skills) were not re-run; not tested on ARM devices.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.9.1 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.9.1.apk](https://aka.doubaocdn.com/s/CvxWPjH16U)** | Installer (8,478,360 bytes ≈ 8.1 MB), Android 7.0+, install directly (backup CDN link) |
| [Zhangshang-Agent-v1.9.1-source.zip](https://aka.doubaocdn.com/s/Ts2Uhsk99I) | Full source + b6000 native inference library + resources + signing key + mocks (3,315,757 bytes ≈ 3.2 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/Jjhm5dPY5i) | Screenshots + changelog page; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/XTLeIiB59y) | Every feature, screen and configuration detail |
| [Test report (Chinese) · 掌上Agent-v1.9.1-测试报告.md](https://aka.doubaocdn.com/s/6EwcVdXWwz) | Android 7.0 records, 3 fixes + 1 diagnostics item, and what was not re-run |

- Version `1.9.1` (versionCode 12) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- Direct-link APK: 8,478,360 bytes · SHA-256 `36c4e27245452cd5135dd6a5f7e3112af3746d68985c15fbfb83764a2bd46fe2`
- Source zip size: 3,315,757 bytes · SHA-256: `2e3892b5f62851e83fc4db7192f51b1e39598aad0939e95789e67f9ebb66eacc`
- The GitHub Actions Release APK is built from the same v1.9.1 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file you actually downloaded.
- Same signing key as v1.0–v1.9.0, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Download `掌上Agent-v1.9.1.apk`, tap it from the notification bar or a file manager; allow "Install unknown apps" if prompted.
2. Open the app → "Settings" → "Model service": pick a provider (DeepSeek / Qwen / Kimi / SiliconFlow / Zhipu GLM / Qiniu AI / OpenAI / Custom), fill in your API Key and model name, tap "Test connection" → "Save".
3. To chat offline on the home screen: download a GGUF chat model on the "Models" tab, go back to the Chat tab and pick it via the "Model" pill.
4. To use the built-in server / browser: tap "Start" on the "Built-in server" card in the Files tab; the Browser tab start page will show the running server card.

### Enable phone control (optional)

1. Settings → "Phone control (little fat fish overlay · accessibility)" → tap **On** next to "Floating helper control panel" and grant "Display over other apps".
2. Tap **Go enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and say what you need, e.g. "open Douyin and watch 5 videos"; before any `phone_*` tool call the AI shows an approval card; the phone is only operated after you tap "Allow".
4. The little / big fat fish appears at the screen edge: tap it to open the panel — switch fish style, return to chat, stop the task, watch videos ×3 / ×5, close the floating helper; drag and release to snap to the left / right edge.

## Main features

- **Little / big fat fish floating helper**: `FatFishView.java` draws everything from scratch with native Canvas on a 60dp white circle; the restrained light panel follows DSH Go, with style switch, drag-snap, green watch-videos progress ring and close actions.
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
- `.github/workflows/build-apk.yml`: downloads and verifies the v1.9.1 source package → builds the APK → publishes a GitHub Release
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
./build.sh            # outputs ../掌上Agent-v1.9.1.apk
```

- Native inference libraries and launcher icons ship inside the source package; no NDK needed for Java / resource changes. Rebuilding llama.cpp: `jni/build_native.sh` (NDK r26d + llama.cpp b6000 source).
- Local mock: `python3 test/mock_llm.py 8765` or `python3 test/mock_llm_v18.py 8765`; set the API base to `http://10.0.2.2:8765/v1` in app settings.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations

- Online chat needs your own function-calling-capable model API Key; token stats depend on `usage` returned by the server.
- Home-screen local models do plain-text chat only and do not call file / phone-control tools; CPU-only, GGUF text models (llama.cpp b6000, Qwen3 / Gemma 3 supported), 2048 context, max 768 tokens per turn, last 10 history entries; slow under the TCG emulator.
- `run_shell` runs as the app's own sandbox UID; cannot root or read other apps' private data; workspace subfolders only; 1–120 s timeout, 64 KB output cap; approval required each time.
- The built-in server is plain HTTP with no authentication and listens on 127.0.0.1 by default; LAN mode lets any device on the same Wi-Fi read workspace files — turn it off when done.
- The built-in browser relies on Android System WebView; single window http(s), no tabs / incognito / ad-block, no `blob:` / `data:` downloads; downloads live in app-private `browser_downloads/`.
- Auto watch-videos only swipes at a fixed interval (panel ×3 / ×5 swipes every 6 s on the current screen), does not understand video content, switch apps or call the model; the target app must be in the foreground with the screen on. Verified on the Android 7.0 (API 24) x86_64 emulator for ×3 completion, progress ring and ×5 mid-task stop; not tested on ARM devices.
- Overlay and accessibility must be enabled manually; OEM ROMs may impose extra background limits — not tested on OEM devices.
- `phone_screen` sends visible text to your configured online model API; don't use it on password, payment or verification-code screens.
- More details: [user manual](https://aka.doubaocdn.com/s/XTLeIiB59y) (Chinese); test records: [v1.9.1 test report](https://aka.doubaocdn.com/s/6EwcVdXWwz) (Chinese).

## Privacy

Chat history, API Key, file backups, model download records and browser recent visits are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
