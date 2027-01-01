# Zhangshang Agent v1.13.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content).

Talk to it like Doubao / WorkBuddy. It can read and write files you authorize on your phone, generate Word documents and web pages, run approved shell commands and scripts, download GGUF models for offline chat, and preview local HTML through the built-in server. With the **little fat fish / big fat fish** floating helper plus the accessibility service, it can also handle phone tasks like "open Douyin and watch 5 videos". **Every change goes through your approval first.**

## What's new in v1.13.0 (current)

Version `1.13.0` (versionCode 18), same signing key as v1.0–v1.12.0, in-place upgrade with data kept. Settings → Model service → Provider now includes two official API presets: **Doubao · Volcengine Ark** and **Tencent Cloud Token Plan (the same model gateway behind WorkBuddy)**. Enter your own official API Key to chat, use deep thinking and tool calling with the same models. **This is an official API-key integration, not a personal account login to Doubao / WorkBuddy.**

- **Doubao · Volcengine Ark**: Base URL `https://ark.cn-beijing.volces.com/api/v3`; candidate models `doubao-seed-2-2-turbo-261215`, `doubao-seed-2-1-pro-260915`, `doubao-seed-2-1-lite-260915`, `doubao-seed-evolving`; console `https://ark.volcengine.com/region:cn-beijing/apikey`.
- **Tencent Cloud Token Plan (WorkBuddy upstream)**: Base URL `https://tokenhub.tencentmaas.com/plan/v3`; candidate models `hy4`, `hy4-flash`, `minimax-m4`, `glm-5.4`, `kimi-k3.1-pro`, `deepseek/deepseek-flash`; console `https://console.cloud.tencent.com/tokenhub/apikey`.
- Both preset cards are clearly labeled "Official API access (not account login)" and include a "Get an API Key from the official console →" link that opens the official page in the built-in browser. Fetch models from `/models`, test the connection, pick a candidate chip or type a model ID manually.
- **Thinking parameters**: both official endpoints use `thinking: {"type":"enabled"|"disabled"}` — Auto sends nothing, On sends `enabled`, Off sends `disabled`; `enable_thinking` is no longer sent. Always-thinking / adaptive-only models (GLM-5.4 / GLM-5.3 series, Kimi K3 series, MiniMax M4 series, etc.) send no `thinking` field in any mode to avoid 400 errors.
- **Reasoning replay**: Volcengine Ark's `encrypted_content` is captured from streamed chunks, merged, persisted with chat history, and replayed together with `reasoning_content` across tool-call rounds, history rounds and even after a force-stop restart. Tencent Token Plan replays `reasoning_content` for Hunyuan Hy4 / Hy3, and does not replay it for GLM / Kimi / MiniMax / DeepSeek models that do not need it. Both providers are in the `stream_options.include_usage` allowlist so token stats show correctly.
- **Found and fixed in this round**: (1) **model picker auto-opened the keyboard and left it covering Settings after picking** (since v1.11.0) — now opens with `SOFT_INPUT_STATE_ALWAYS_HIDDEN` + `clearFocus()`, hides the IME on pick / close / dismiss, while tapping the search box still opens and filters normally; (2) **switching providers kept the old API Key** — now clears it with a toast, preventing a key from being sent to the wrong provider; (3) **always-thinking models could receive unsupported `thinking.type=enabled` in On mode** — skipped in all three modes; (4) **English UI still showed Chinese provider names** — settings, chat model sheet and self-check now go through `Lang.t()`.
- **Tested on Android 7.0 (API 24) x86_64 emulator, 540×960, 240dpi — 15 checks passed**: in-place install / metadata / signature; both presets in Chinese and English; console links; key cleared on provider switch; Doubao mock fetch 4 models / pick / test connection / three thinking modes / two-round tool call replaying `encrypted_content` (chunk merge) / history and post-force-stop persistence; Token Plan mock fetch 6 models / test connection / `hy4` three thinking modes / tool and history `reasoning_content` replay; GLM-5.4 and MiniMax-M4 always-thinking protection (including no replay for GLM); wrong-key 401 message without crash; DeepSeek old-mock regression (9 models, search filter, thinking reply); Control Center self-check; no app FATAL / ANR.
- **Honest notes**: no real paid official API key was used for online generation on the emulator. Tests used a local mock covering `/models`, SSE, thinking fields, `encrypted_content` chunks, tool calls, `usage` and 401; both official `/models` endpoints were confirmed to return 401 without a key (routes exist), and parameters / model IDs were checked against official docs. Personal Doubao / WorkBuddy accounts do not expose an official "log in and call their chat model" API; WorkBuddy's open-platform OAuth still requires a reviewed app plus a server-side client, which this release does not implement. The emulator's sandbox proxy caused SSL certificate errors for every external HTTPS site in the built-in browser (including Baidu), which is an environment issue; both console link targets were verified in the address bar. Local GGUF download / inference was not re-run.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.13.0 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.13.0.apk](https://aka.doubaocdn.com/s/WE6CgL11BM)** | Installer (8,539,800 bytes ≈ 8.1 MB), Android 7.0+, install directly (CDN link) |
| [Zhangshang-Agent-v1.13.0-source.zip](https://aka.doubaocdn.com/s/JiGugJ5Z3M) | Full source + b6000 native inference library + resources + signing key + mocks (3,394,177 bytes ≈ 3.2 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/yUDA77lkh6) | Screenshots + changelog page; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/znVHsTs4NA) | Every feature, screen and configuration detail (includes the v1.13.0 chapter) |
| [Test report (Chinese) · 掌上Agent-v1.13.0-测试报告.md](https://aka.doubaocdn.com/s/SmrzVeH2ZN) | Android 7.0 records: 15 checks, 4 fixes, 401 and limitations |

- Version `1.13.0` (versionCode 18) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK: 8,539,800 bytes · SHA-256 `a95230ab50c46b238bc443d4352adc238d9c6fb0fbeda34255ae30166c888d9d`
- Source zip: 3,394,177 bytes · SHA-256 `3427b9cb4bfb9d38e6436f2a873bdaabc655cbb878a3171caebb32c3347a8037`
- The GitHub Actions Release APK is built from the same v1.13.0 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file actually downloaded.
- Same signing key as v1.0–v1.12.0, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Download `掌上Agent-v1.13.0.apk`, tap it from the notification bar or a file manager; allow "Install unknown apps" if prompted. Old installs can be updated in place.
2. Open the app → "Settings" → "Model service": choose **Doubao · Volcengine Ark** or **Tencent Token Plan (for WorkBuddy)**, tap "Get an API Key from the official console →" to create a key on the official site, and paste it back. DeepSeek / Qwen / Kimi / SiliconFlow / Zhipu / Qiniu / OpenAI / Custom remain available.
3. Tap **Test connection** → tap **Fetch available models** to search and pick from `/models`, or tap a candidate chip / type a model ID → **Save settings**.
4. Go back to Chat to use deep thinking (Auto / On / Off) and tools; scroll to the bottom of Settings → Language to switch to English.

### Enable phone control (optional)

1. Settings → "Phone control (fish overlay · accessibility)" → tap **On** next to the floating helper and grant "Display over other apps".
2. Tap **Enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and say what you need, e.g. "open Douyin and watch 5 videos"; any `phone_*` tool call first asks for permission; allow from the chat card, fish panel or notification shade.
4. The little / big fat fish appears at the screen edge: tap it to open the panel — switch fish style, return to chat, stop the task, watch videos ×3 / ×5, close the floating helper, and handle pending AI approvals; drag and release to snap to the left / right edge.

## Main features

- **Official API presets (v1.13.0)**: Doubao · Volcengine Ark and Tencent Cloud Token Plan (WorkBuddy upstream), with model fetching, connection test, three thinking modes, always-thinking protection, `reasoning_content` / `encrypted_content` replay, console links, and automatic API-key clearing when switching providers.
- **Control Center (v1.12.0)**: 8-layer self-check, redacted diagnostics, full / config snapshots, auto snapshots before changes, one-tap restore with pre-restore backup, 5 built-in presets, custom presets & rules, recent-action audit; up to 20 snapshots.
- **Approval everywhere (v1.11.2)**: chat card / fish floating panel / notification shade share one approval center; auto-show panel in other apps; orange "!" badge, Allow / Reject, Processing state and cleanup on stop; automatic snapshot before approved changes.
- **Fetch and pick models (v1.11.0, keyboard fix in v1.13.0)**: pulls `/models`, native bottom sheet with live search, current model marked "In use", tap to use and save; tolerant Base URL handling and clear error messages.
- **Chinese / English UI (v1.10.0, refined in v1.13.0)**: switch in Settings → Language; covers bars, welcome page, pills, experts / skills panels, chat model sheet, Settings, providers & preset descriptions, dialogs, empty history, Files, Browser start page, Model Hub, local chat status, fish panel, notifications, approval cards, Control Center, chat stats and thinking header.
- **Little / big fat fish floating helper**: `FatFishView.java` draws everything from scratch with native Canvas on a 60dp white circle; restrained light panel with style switch, drag-snap, green watch-videos progress ring, approval card and close actions.
- **Phone control + survives swiping away**: foreground service (START_STICKY + `stopWithTask=false` + `onTaskRemoved` fallback) with the accessibility service in the same process; approved commands open apps, read the screen, tap, swipe, back, home and auto-swipe videos.
- **Every change asks first / undo anytime**: writes, deletes, moves, folders and Word generation show an approval card with diff; automatic backups undo in one tap.
- **100% native Android**: Java + system widgets; WebView only renders workspace `.html` previews and the Browser tab content.
- **Experts & Skills**: 8 built-in experts + Skill packs, with custom Skills persisted.
- **Local GGUF hub + offline chat on the home screen**: llama.cpp b6000 (x86_64 + arm64-v8a), curated models + Hugging Face search + resumable downloads; "Use in chat" switches the home chat to offline inference; deleted models are released and verified before removal.
- **Built-in browser**: native start page, smart address bar, progress bar, bottom toolbar, downloads to `browser_downloads/`, native error page, recent visits; workspace HTML gets "Open in browser".
- **Built-in HTTP server + HTML preview**: default `http://127.0.0.1:8080`, directory index, Range, Chinese filenames, traversal protection, auto-restore after restart; HTML preview runs JavaScript with Preview / Source toggle.
- **run_shell & app_control (v1.8.0)**: sandboxed shell commands / scripts (workspace cwd, 1–120 s timeout, 64 KB output cap, process-tree cleanup); switch pages, open URLs in the built-in browser, start / stop the server; `run_shell` always needs approval.
- **Full online thinking process (v1.8.0)**: multiple reasoning fields, array content, SSE chunks, `<think>` tag splitting; Auto / On / Off (v1.13.0 adapts `thinking.type` for the two official providers).

## What's in this repository

- `README.md` (Chinese) / `README.en.md` (English): intro + downloads; full manual: [README-掌上Agent.md](https://aka.doubaocdn.com/s/znVHsTs4NA)
- `.github/workflows/build-apk.yml`: downloads and verifies the v1.13.0 source package → builds the APK → publishes a GitHub Release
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
./build.sh            # outputs ../掌上Agent-v1.13.0.apk
```

- Native inference libraries and launcher icons ship inside the source package; no NDK needed for Java / resource changes. Rebuilding llama.cpp: `jni/build_native.sh` (NDK r26d + llama.cpp b6000 source).
- Local mocks: `python3 test/mock_llm_v1130.py 8765` (v1.13.0 main mock: `GET /ark/v3/models`, `GET /plan/v3/models`, SSE chat for both providers, `encrypted_content` chunk and `reasoning_content` replay checks, `ark_tool_test`, `ark_history_probe`, `plan_tool_test`, `glm_no_replay_test`, `plan_history_probe`; key `test-key-ok`); old regression mock `python3 test/mock_llm_v1112.py 8766` (`/v1`, 9 models, `think_test`). Use `http://10.0.2.2:8765/ark/v3` or `.../plan/v3` (or `http://10.0.2.2:8766/v1`) in app settings.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations

- v1.13.0 was verified only on the Android 7.0 API 24 x86_64 emulator; not on ARM or Android 8–15 devices. Official API integration was verified against a local mock and official docs, without a real paid official key; local GGUF download / inference was not re-run.
- The official presets use API keys, **not account login**. Personal Doubao / WorkBuddy accounts do not expose an official model API; WorkBuddy open-platform OAuth requires a reviewed app + server and is not implemented.
- The emulator sandbox proxy returns SSL certificate errors for all external HTTPS sites in the built-in browser (including Baidu); the console link targets are correct and real devices are unaffected.
- The Volcengine Ark `/models` response depends on the models enabled for your account; candidate chips can be tapped or a model ID typed manually.
- Snapshots live in app-private `filesDir/snapshots/` and are cleared on uninstall (no cloud sync); up to 20 snapshots and 40 audit events; workspace larger than 25 MB / 600 files / depth 32 saves config only with a warning.
- English still uses a lightweight dictionary + rules; older dynamic strings may still fall back to Chinese.
- Fetching models depends on the provider offering an OpenAI-compatible `GET /models` endpoint; some providers may return 401 / 404 — you can still type the model name manually.
- Online chat needs your own function-calling-capable model API Key; token stats depend on `usage` returned by the server.
- The UI supports Chinese / English, but built-in expert / Skill prompt bodies stay in Chinese (the actual content sent to the model); the reply language is decided by the model.
- Home-screen local models do plain-text chat only and do not call file / phone-control tools; CPU-only, GGUF text models (llama.cpp b6000), 2048 context, max 768 tokens per turn, last 10 history entries; slow under the TCG emulator.
- `run_shell` runs as the app's own sandbox UID; cannot root or read other apps' private data; workspace subfolders only; 1–120 s timeout, 64 KB output cap; approval required each time.
- The built-in server is plain HTTP with no authentication and listens on 127.0.0.1 by default; LAN mode lets any device on the same Wi-Fi read workspace files — turn it off when done.
- The built-in browser relies on Android System WebView; single window http(s), no tabs / incognito / ad-block, no `blob:` / `data:` downloads; downloads live in app-private `browser_downloads/`.
- Auto watch-videos only swipes at a fixed interval (panel ×3 / ×5 swipes every 6 s on the current screen), does not understand video content, switch apps or call the model; the target app must be in the foreground with the screen on.
- Overlay and accessibility must be enabled manually; OEM ROMs may impose extra background limits — not tested on OEM devices in v1.13.0.
- `phone_screen` sends visible text to your configured online model API; don't use it on password, payment or verification-code screens.
- As confirmed with the user, the dsh-purge inspiration covers engineering mechanisms only (self-check, snapshots, rollback, presets / rules, audit); its safety-evasion / content-restriction bypass / host-fingerprint-removal parts are **not** implemented.
- More details: [user manual](https://aka.doubaocdn.com/s/znVHsTs4NA) (Chinese); test records: [v1.13.0 test report](https://aka.doubaocdn.com/s/SmrzVeH2ZN) (Chinese).

## Privacy

Chat history (including encrypted reasoning fields), API Key, file backups, snapshots (config and workspace copies), model download records, browser recent visits and the UI language setting are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
