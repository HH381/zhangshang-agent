# Zhangshang Agent v1.11.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content)

Talk to it like Doubao / WorkBuddy, and it can read and write files you authorize on your phone, generate Word documents and web pages; with the **little fat fish / big fat fish** floating helper at the screen edge plus the accessibility service, one sentence like "open Douyin and watch 5 videos" gets it done. **Every change goes through your approval first.**

## What's new in v1.11.0 (current)

Version `1.11.0` (versionCode 14), same signing key as v1.0–v1.10.0, in-place upgrade with data kept.

- **Fetch available models**: a new **"Fetch available models"** button appears below Model name in Settings → Model service. After entering the Base URL and API Key, it calls the provider's `/models` endpoint and lists usable models.
- **Native bottom sheet `ModelPickerSheet.java`**: title + model-count subtitle + live search box + white-card list. Each row shows model ID and display name · owner; the current model is outlined and marked "In use"; no match shows "No matching models"; tapping a row fills Model name, saves it, and uses it for home chat (survives cold starts).
- **`NetClient.fetchModels()`**: `GET {Base URL}/models` with `Authorization: Bearer {API Key}`; trims trailing slashes, recognizes and unwraps a `/chat/completions` suffix; when only a bare host is given and `/models` returns 404, retries `/v1/models`. Parses `{data:[...]}`, `{models:[...]}`, `{result:...}`, bare arrays and string arrays with several field names; deduplicates by ID, fills missing display info, and sorts case-insensitively by ID.
- **Clear errors**: 401 invalid key, 403 forbidden, 404 wrong URL, 429 rate / quota, 5xx unavailable; empty list, non-JSON and connection failures all show clear messages. The button shows "Fetching…" and is disabled while busy, then re-enables; it never gets stuck.
- **English UI completed**: about 25 new dictionary entries and regex rules cover the button, hint, sheet, empty state, status messages and 401 / 404 / empty-list / parse-failure errors. The v1.10.0 language entry stays at the bottom of Settings (not on the home screen).
- **Verified on Android 7.0 (API 24) x86_64 emulator (540×960, 240dpi, TCG without hardware acceleration, 18 checks passed)**: 10 mock models deduplicated to 9, searching `deepseek`, empty state, current-model highlight, selecting `deepseek-r2` and persisting across cold start, chat request `model=deepseek-r2`, bare-host `/v1/models` fallback, `/chat/completions/` normalization, 401 / empty list / 404 / connection refused, required-field validation, and Chinese / English sheets and status all passed; no app FATAL / ANR.
- **Honest notes**: no live third-party provider API was tested (local mock covers standard / variant responses, Bearer auth and error codes); not tested on ARM devices; features verified in v1.8.0–v1.10.0 (chat, thinking process, local GGUF, run_shell, app_control, built-in browser / server, model download / delete, accessibility and auto watch-videos) were not re-run one by one in this round.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.11.0 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.11.0.apk](https://aka.doubaocdn.com/s/IMhTjo68Hw)** | Installer (8,502,936 bytes ≈ 8.1 MB), Android 7.0+, install directly (backup CDN link) |
| [Zhangshang-Agent-v1.11.0-source.zip](https://aka.doubaocdn.com/s/ZLKxKD45G7) | Full source + b6000 native inference library + resources + signing key + mocks (3,344,417 bytes ≈ 3.2 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/WwVy8K8GON) | Screenshots + changelog page; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/3biZzV7nlF) | Every feature, screen and configuration detail |
| [Test report (Chinese) · 掌上Agent-v1.11.0-测试报告.md](https://aka.doubaocdn.com/s/THtQwhJU6V) | Android 7.0 records, 16 edge-case checks and what was not re-run |

- Version `1.11.0` (versionCode 14) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- Direct-link APK: 8,502,936 bytes · SHA-256 `4bb534ebbe1daf4c39437afbf89939d448af9864fe72362bf0ee9173707d78b0`
- Source zip size: 3,344,417 bytes · SHA-256 `53bea04e9f80bf4d6f58f63b853177be5a3e822f73d023d43704531dc7c60da8`
- The GitHub Actions Release APK is built from the same v1.11.0 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file you actually downloaded.
- Same signing key as v1.0–v1.10.0, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Download `掌上Agent-v1.11.0.apk`, tap it from the notification bar or a file manager; allow "Install unknown apps" if prompted.
2. Open the app → "Settings" → "Model service": pick a provider (DeepSeek / Qwen / Kimi / SiliconFlow / Zhipu GLM / Qiniu AI / OpenAI / Custom), fill in the API URL and API Key → tap **"Fetch available models"** → search and pick a model → tap "Save settings". You can also type a model name manually, or download a local GGUF model on the Models tab.
3. To chat offline on the home screen: download a GGUF chat model on the "Models" tab, go back to the Chat tab and pick it via the "Model" pill.
4. Want English UI? Scroll to the bottom of Settings → "Language" → tap `English`; it applies immediately and keeps your scroll position.

### Enable phone control (optional)

1. Settings → "Phone control (fish overlay · accessibility)" → tap **On** next to "Floating helper control panel" and grant "Display over other apps".
2. Tap **Enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and say what you need, e.g. "open Douyin and watch 5 videos"; before any `phone_*` tool call the AI shows an approval card; the phone is only operated after you tap "Allow".
4. The little / big fat fish appears at the screen edge: tap it to open the panel — switch fish style, return to chat, stop the task, watch videos ×3 / ×5, close the floating helper; drag and release to snap to the left / right edge.

## Main features

- **Fetch and pick models (v1.11.0)**: pulls the list from the provider's `/models` endpoint, native bottom sheet with live search, current model marked "In use", tap to use and save; tolerant Base URL handling and clear error messages.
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
- `.github/workflows/build-apk.yml`: downloads and verifies the v1.11.0 source package → builds the APK → publishes a GitHub Release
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
./build.sh            # outputs ../掌上Agent-v1.11.0.apk
```

- Native inference libraries and launcher icons ship inside the source package; no NDK needed for Java / resource changes. Rebuilding llama.cpp: `jni/build_native.sh` (NDK r26d + llama.cpp b6000 source).
- Local mock: `python3 test/mock_llm.py 8765` or `python3 test/mock_llm_v18.py 8765` (v1.11.0 mock adds `/v1/models` with Bearer `test-key-ok`, `/v1empty/models`, `/v404/models`, `/vbad/models`); set the API base to `http://10.0.2.2:8765/v1` in app settings.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations

- Fetching models depends on the provider offering an OpenAI-compatible `GET /models` endpoint; a few providers with private protocols or extra signing may return 401 / 404 — you can still type the model name manually.
- Online chat needs your own function-calling-capable model API Key; token stats depend on `usage` returned by the server.
- The UI supports Chinese / English, but built-in expert / Skill prompt bodies stay in Chinese (the actual content sent to the model); the reply language is decided by the model.
- Home-screen local models do plain-text chat only and do not call file / phone-control tools; CPU-only, GGUF text models (llama.cpp b6000, Qwen3 / Gemma 3 supported), 2048 context, max 768 tokens per turn, last 10 history entries; slow under the TCG emulator.
- `run_shell` runs as the app's own sandbox UID; cannot root or read other apps' private data; workspace subfolders only; 1–120 s timeout, 64 KB output cap; approval required each time.
- The built-in server is plain HTTP with no authentication and listens on 127.0.0.1 by default; LAN mode lets any device on the same Wi-Fi read workspace files — turn it off when done.
- The built-in browser relies on Android System WebView; single window http(s), no tabs / incognito / ad-block, no `blob:` / `data:` downloads; downloads live in app-private `browser_downloads/`.
- Auto watch-videos only swipes at a fixed interval (panel ×3 / ×5 swipes every 6 s on the current screen), does not understand video content, switch apps or call the model; the target app must be in the foreground with the screen on.
- Overlay and accessibility must be enabled manually; OEM ROMs may impose extra background limits — not tested on OEM devices in v1.11.0.
- `phone_screen` sends visible text to your configured online model API; don't use it on password, payment or verification-code screens.
- More details: [user manual](https://aka.doubaocdn.com/s/3biZzV7nlF) (Chinese); test records: [v1.11.0 test report](https://aka.doubaocdn.com/s/THtQwhJU6V) (Chinese).

## Privacy

Chat history, API Key, file backups, model download records, browser recent visits and the UI language setting are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
