# Zhangshang Agent v1.11.2

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content)

Talk to it like Doubao / WorkBuddy. It can read and write files you authorize on your phone, generate Word documents and web pages, run approved shell commands and scripts, preview local HTML through the built-in server, and — with the **little fat fish / big fat fish** floating helper plus the accessibility service — handle phone tasks like "open Douyin and watch 5 videos". **Every change goes through your approval first.**

## What's new in v1.11.2 (current)

Version `1.11.2` (versionCode 16), same signing key as v1.0–v1.11.1, in-place upgrade with data kept. This release adds **"AI asks for permission" on every surface**: you can allow or reject AI requests directly from the little fat fish panel and the notification shade, without opening the app.

- **Orange "!" badge on the fish**: while an AI request is waiting, an orange pulsing "!" badge appears at the fish's top-right; its accessibility label becomes "AI is waiting for your permission".
- **Approval card inside the floating panel**: tap the fish to see a light amber card below the header — title, Pending / Processing badge, `Action · Target`, file size / line changes or shell timeout, working directory and command details, hint, and **Reject / Allow** buttons; the status card mirrors the waiting text.
- **Direct approval from the notification shade**: new high-importance actionable channel `zs_approval` (title "AI asks for permission", summary and details, Reject / Allow actions; tapping the body opens the chat with the full preview). The persistent notification also shows "AI requests permission: Action · Tap the fish to review".
- **Auto-show panel while you are in another app**: if the chat is not visible and the panel is collapsed when a request arrives, the fish panel pops up automatically; after allowing, rejecting or stopping, an auto-shown panel collapses back to what you were doing. A panel you opened manually stays open.
- **Unified `ApprovalCenter`**: a decision from the chat card, fish panel or notification clears the badge, card and notification everywhere and never executes twice; buttons switch to Processing and are disabled while resolving; stopping the task clears the request and collapses the panel and notification.
- **Found and fixed during this round's testing**: (1) the panel's "Back to chat" button stopped responding after its first use (`afterTouch()` never restored `clickable`); (2) English approval panel / notification mixed Chinese, the title was truncated by the Pending badge, and `${1}` appeared literally in translation rules. Added 16 tool-name translations and 13 detail rules; the English title is now `AI asks for permission`.
- **Verified on Android 7.0 (API 24) x86_64 emulator (540×960, 240dpi, TCG) — 14 checks passed**: metadata / signature, chat pending card + fish badge + high-priority notification, allow from the desktop panel (59 B file written), auto-popup in another app and allow (64 B), reject shell from panel, allow / reject from the notification shade, two consecutive approvals (in-app allow + shade reject), stop while waiting, zh / en switching, English auto-panel and notifications, "Back to chat" repeated clicks, final build in-app allow clearing, final build Chinese panel reject, stability (no app FATAL / ANR).
- **Honest notes**: tested only on the Android 7.0 API 24 x86_64 emulator — not re-run on ARM devices or Android 8–15; `POST_NOTIFICATIONS` on Android 13+ and notification-action styling on Android 12+ were not re-tested on a device; pending approvals live in process memory and disappear if the process is killed; the auto-shown panel briefly overlaps the heads-up notification for about 5 s; older dynamic tool-card wording in the English chat may still show Chinese; no live third-party API was used (mock key `test-key-ok` only).

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.11.2 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.11.2.apk](https://aka.doubaocdn.com/s/zLPpKrpFqe)** | Installer (8,511,128 bytes ≈ 8.1 MB), Android 7.0+, install directly (CDN link) |
| [Zhangshang-Agent-v1.11.2-source.zip](https://aka.doubaocdn.com/s/KydiqCFivU) | Full source + b6000 native inference library + resources + signing key + mocks (3,363,399 bytes ≈ 3.2 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/soW8z9KkNZ) | Screenshots + changelog page; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/KFOLw0CEuy) | Every feature, screen and configuration detail (includes the v1.11.2 chapter) |
| [Test report (Chinese) · 掌上Agent-v1.11.2-测试报告.md](https://aka.doubaocdn.com/s/yGmbcnkTy9) | Android 7.0 records, fixes and what was not tested |

- Version `1.11.2` (versionCode 16) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK: 8,511,128 bytes · SHA-256 `7581ce8516432f69ee001b0b183b50e054eeb95ac044b27ee57c930b46e898d4`
- Source zip: 3,363,399 bytes · SHA-256 `254e10643088ee69aaf14a46a332e5bdd24c0f44a463ef272e0db28dc7e7f5b1`
- The GitHub Actions Release APK is built from the same v1.11.2 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file actually downloaded.
- Same signing key as v1.0–v1.11.1, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Download `掌上Agent-v1.11.2.apk`, tap it from the notification bar or a file manager; allow "Install unknown apps" if prompted. Old v1.0–v1.11.1 installs can be updated in place.
2. Open the app → "Settings" → "Model service": pick a provider, fill in the API URL and API Key → tap **"Fetch available models"** → search and pick a model → tap "Save settings". You can also type a model name manually, or download a local GGUF model on the Models tab.
3. Try this round's feature: Settings → "Phone control" → turn on the fish overlay and accessibility; ask the AI in chat to write a file, then press Home while the approval card is shown — the fish gets an orange "!" badge; tap it and choose Allow / Reject in the panel, or use the notification shade.
4. Want English UI? Scroll to the bottom of Settings → "Language" → tap `English`; it applies immediately and keeps your scroll position.

### Enable phone control (optional)

1. Settings → "Phone control (fish overlay · accessibility)" → tap **On** next to "Floating helper control panel" and grant "Display over other apps".
2. Tap **Enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and say what you need, e.g. "open Douyin and watch 5 videos"; any `phone_*` tool call first asks for permission; the phone is only operated after you tap "Allow".
4. The little / big fat fish appears at the screen edge: tap it to open the panel — switch fish style, return to chat, stop the task, watch videos ×3 / ×5, close the floating helper, and handle pending AI approvals; drag and release to snap to the left / right edge.

## Main features

- **Approval everywhere (v1.11.2)**: chat card / fish floating panel / notification shade share one approval center; auto-show panel in other apps; orange "!" badge, Allow / Reject, Processing state and cleanup on stop.
- **Fetch and pick models (v1.11.0)**: pulls the list from the provider's `/models` endpoint, native bottom sheet with live search, current model marked "In use", tap to use and save; tolerant Base URL handling and clear error messages.
- **Chinese / English UI (v1.10.0)**: switch in Settings → Language; covers bottom bar and top bar, welcome page, mode pills, experts panel, skills panel, chat model sheet, every Settings card, provider list, clear-history dialog, empty history, Files page, Browser start page, Model Hub, local chat status, fish overlay panel, notifications and the v1.11.2 approval cards.
- **Little / big fat fish floating helper**: `FatFishView.java` draws everything from scratch with native Canvas on a 60dp white circle; restrained light panel with style switch, drag-snap, green watch-videos progress ring, approval card and close actions.
- **Phone control + survives swiping away**: foreground service (START_STICKY + `stopWithTask=false` + `onTaskRemoved` fallback) with the accessibility service in the same process; approved commands open apps, read the screen, tap, swipe, back, home and auto-swipe videos.
- **Every change asks first / undo anytime**: writes, deletes, moves, folders and Word generation show an approval card with diff; automatic backups undo in one tap.
- **100% native Android**: Java + system widgets; WebView only renders workspace `.html` previews and the Browser tab content.
- **Experts & Skills**: 8 built-in experts + 7 built-in Skills, with custom Skills persisted.
- **Local GGUF hub + offline chat on the home screen**: llama.cpp b6000 (x86_64 + arm64-v8a), 62 curated GGUF models + Hugging Face search + resumable downloads; "Use in chat" switches the home chat to offline inference; deleted models are released and verified before removal, without deleting another model's same-named file.
- **Built-in browser**: native start page, smart address bar, progress bar, bottom toolbar, downloads to `browser_downloads/`, native error page, recent visits; workspace HTML gets "Open in browser".
- **Built-in HTTP server + HTML preview**: default `http://127.0.0.1:8080`, directory index, Range, Chinese filenames, traversal protection, auto-restore after restart; HTML preview runs JavaScript with Preview / Source toggle.
- **run_shell & app_control (v1.8.0)**: sandboxed shell commands / scripts (workspace cwd, 1–120 s timeout, 64 KB output cap, process-tree cleanup); switch pages, open URLs in the built-in browser, start / stop the server; `run_shell` always needs approval.
- **Full online thinking process (v1.8.0)**: 7 reasoning fields, array content, SSE chunks, `<think>` tag splitting; Auto / On / Off setting.
- **Qiniu AI preset**: `https://api.qnaigc.com/v1` (OpenAI-compatible), models `qiniu/conatus-free`, `deepseek-v3.1`, `qwen3-max`, `glm-4.5`; no API Key bundled.

## What's in this repository

- `README.md` (Chinese) / `README.en.md` (English): intro + downloads; full manual: [README-掌上Agent.md](https://aka.doubaocdn.com/s/KFOLw0CEuy)
- `.github/workflows/build-apk.yml`: downloads and verifies the v1.11.2 source package → builds the APK → publishes a GitHub Release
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
./build.sh            # outputs ../掌上Agent-v1.11.2.apk
```

- Native inference libraries and launcher icons ship inside the source package; no NDK needed for Java / resource changes. Rebuilding llama.cpp: `jni/build_native.sh` (NDK r26d + llama.cpp b6000 source).
- Local mocks: `python3 test/mock_llm.py 8765`, `python3 test/mock_llm_v18.py 8765`, `python3 test/mock_llm_v111.py 8765`, or `python3 test/mock_llm_v1112.py 8765` (adds the v1.11.2 approval cases: `approval_write_test`, `approval_shell_test`, `approval_delayed_test`, `approval_notify_test`, `approval_two_test`); use `http://10.0.2.2:8765/v1` in app settings with `test-key-ok`.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations

- v1.11.2 was verified only on the Android 7.0 API 24 x86_64 emulator; not on ARM or Android 8–15 devices; pending approvals are in-process only; the auto-shown panel briefly overlaps the heads-up notification; older dynamic tool-card strings in English chat may still show Chinese.
- Fetching models depends on the provider offering an OpenAI-compatible `GET /models` endpoint; a few providers with private protocols or extra signing may return 401 / 404 — you can still type the model name manually.
- Online chat needs your own function-calling-capable model API Key; token stats depend on `usage` returned by the server.
- The UI supports Chinese / English, but built-in expert / Skill prompt bodies stay in Chinese (the actual content sent to the model); the reply language is decided by the model.
- Home-screen local models do plain-text chat only and do not call file / phone-control tools; CPU-only, GGUF text models (llama.cpp b6000, Qwen3 / Gemma 3 supported), 2048 context, max 768 tokens per turn, last 10 history entries; slow under the TCG emulator.
- `run_shell` runs as the app's own sandbox UID; cannot root or read other apps' private data; workspace subfolders only; 1–120 s timeout, 64 KB output cap; approval required each time.
- The built-in server is plain HTTP with no authentication and listens on 127.0.0.1 by default; LAN mode lets any device on the same Wi-Fi read workspace files — turn it off when done.
- The built-in browser relies on Android System WebView; single window http(s), no tabs / incognito / ad-block, no `blob:` / `data:` downloads; downloads live in app-private `browser_downloads/`.
- Auto watch-videos only swipes at a fixed interval (panel ×3 / ×5 swipes every 6 s on the current screen), does not understand video content, switch apps or call the model; the target app must be in the foreground with the screen on.
- Overlay and accessibility must be enabled manually; OEM ROMs may impose extra background limits — not tested on OEM devices in v1.11.2.
- `phone_screen` sends visible text to your configured online model API; don't use it on password, payment or verification-code screens.
- More details: [user manual](https://aka.doubaocdn.com/s/KFOLw0CEuy) (Chinese); test records: [v1.11.2 test report](https://aka.doubaocdn.com/s/yGmbcnkTy9) (Chinese).

## Privacy

Chat history, API Key, file backups, model download records, browser recent visits and the UI language setting are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
