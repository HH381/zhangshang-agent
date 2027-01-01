# Zhangshang Agent v1.12.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content)

Talk to it like Doubao / WorkBuddy. It can read and write files you authorize on your phone, generate Word documents and web pages, run approved shell commands and scripts, download GGUF models for offline chat, and preview local HTML through the built-in server. With the **little fat fish / big fat fish** floating helper plus the accessibility service, it can also handle phone tasks like "open Douyin and watch 5 videos". **Every change goes through your approval first.**

## What's new in v1.12.0 (current)

Version `1.12.0` (versionCode 17), same signing key as v1.0–v1.11.2, in-place upgrade with data kept. Inspired by the engineering ideas of the open-source project dsh-purge (**not** its safety-evasion / host-fingerprint-removal parts), this release adds a **Control Center** under Settings → "Run control (self-check · snapshots · presets)".

- **Layer-by-layer self-check (8 layers)**: workspace real write probe, online model / API Key, local model engine, built-in server, fish overlay, accessibility service, notifications, latest snapshot; shows an OK / Attention / Info summary and a "N items need attention" line. **Copy diagnostics** produces a redacted report that **never includes the API Key**, localized in Chinese and English.
- **Snapshots & rollback**: a manual full snapshot saves config + workspace files (limits: 25 MB / 600 files / depth 32); automatic snapshots save config only. Automatic snapshots are taken before saving settings, switching expert, toggling skills, saving custom skills, saving / deleting presets, saving rules, applying a preset and restoring a snapshot.
- **One-tap restore that can itself be undone**: before restoring, a "pre-restore auto snapshot" is taken (including the current workspace if the target has one); snapshots can be deleted; up to 20 snapshots and 40 recent actions are kept; trimming protects the snapshot currently being restored.
- **Presets & rules**: 5 built-in presets (Daily assistant / Coding / Documents & office / Study coach / Phone automation), each bundling expert, skills, custom rules, thinking mode and max steps; save the current configuration as a custom preset (same-name overwrite, deletable), with an "In use" badge; custom rules are stored on-device and injected into the system prompt.
- **Found and fixed during this round's testing**: (1) **restoring the oldest snapshot at the 20-snapshot limit failed** — the pre-restore auto snapshot pushed the target out of the limit and deleted its directory; fixed with `protectId` protecting the target. Verified by injecting 11 archive snapshots to reach 20 and restoring the oldest from the UI: workspace restored exactly, target kept, next-oldest trimmed, total stays 20. (2) preset pre-snapshots were labeled "Manual" instead of "Auto". (3) English control center showed `1 items` and mixed-language nested events like `Auto snapshot: Delete preset: …`; added a singular rule and recursive `Lang.tEvent()`. (4) opening Control Center could overwrite unsaved settings input / leave stale file-browser entries; settings are now saved first and `fbEntries` cleared. (5) async snapshot buttons could double-fire; added `WORKING` guard. (6) English chat footer stats and thinking header stayed Chinese; now shows `took 1.6s`, `Deep thinking done · took 993 ms (tap to expand)`, etc.
- **Verified on Android 7.0 (API 24) x86_64 emulator (540×960, 240dpi, TCG) — 11 checks passed**: in-place install / metadata / signature, Control Center entry & 8-layer self-check, full snapshot creation & workspace restore, 20-limit oldest-snapshot restore edge case, snapshot delete UI, apply "Coding" preset & restore, save rule and save / delete custom preset, English / Chinese Control Center, mock online model fetch & chat regression (`deepseek-r2`, `think_test`), zh / en switching regression, stability (no app FATAL / ANR).
- **Honest notes**: tested only on the Android 7.0 API 24 x86_64 emulator — not re-run on ARM devices or Android 8–15; online model tests used the local mock and `test-key-ok` only, no live third-party API; local GGUF download / inference was not re-run this round; snapshots live in app-private storage and are cleared on uninstall (no cloud sync); English still uses a lightweight dictionary + rules, so older dynamic strings may still fall back to Chinese.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.12.0 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.12.0.apk](https://aka.doubaocdn.com/s/lsstAuUgHt)** | Installer (8,539,800 bytes ≈ 8.1 MB), Android 7.0+, install directly (CDN link) |
| [Zhangshang-Agent-v1.12.0-source.zip](https://aka.doubaocdn.com/s/muJwwRvul7) | Full source + b6000 native inference library + resources + signing key + mocks (3,390,660 bytes ≈ 3.2 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/o3sPO4QEGK) | Screenshots + changelog page; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/VtpqcrTduV) | Every feature, screen and configuration detail (includes the v1.12.0 chapter) |
| [Test report (Chinese) · 掌上Agent-v1.12.0-测试报告.md](https://aka.doubaocdn.com/s/BD5Qy6J4Ln) | Android 7.0 records, 7 fixes and the 20-snapshot edge-case verification |

- Version `1.12.0` (versionCode 17) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK: 8,539,800 bytes · SHA-256 `2965432c1a7917b31825deacaf05387d233ae76843ad64a1eeb102d6fbc036e6`
- Source zip: 3,390,660 bytes · SHA-256 `a87658c43f2b8ce4c97839bf97b6f0dc4f8476ea979364378d4febd936255868`
- The GitHub Actions Release APK is built from the same v1.12.0 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file actually downloaded.
- Same signing key as v1.0–v1.11.2, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Download `掌上Agent-v1.12.0.apk`, tap it from the notification bar or a file manager; allow "Install unknown apps" if prompted. Old v1.0–v1.11.2 installs can be updated in place.
2. Open the app → "Settings" → "Model service": pick a provider, fill in the API URL and API Key → tap **"Fetch available models"** → search and pick a model → tap "Save settings". You can also type a model name manually, or download a local GGUF model on the Models tab.
3. Try this round's feature: Settings → **"Run control (self-check · snapshots · presets)" → Control Center**: run a self-check, create a full snapshot, change something and restore the snapshot to see the workspace come back; in "Presets & rules" apply Coding / Documents / Study coach or save your own rules and preset.
4. Want English UI? Scroll to the bottom of Settings → "Language" → tap `English`; the Control Center and chat stats are English too.

### Enable phone control (optional)

1. Settings → "Phone control (fish overlay · accessibility)" → tap **On** next to the floating helper and grant "Display over other apps".
2. Tap **Enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and say what you need, e.g. "open Douyin and watch 5 videos"; any `phone_*` tool call first asks for permission; allow from the chat card, fish panel or notification shade.
4. The little / big fat fish appears at the screen edge: tap it to open the panel — switch fish style, return to chat, stop the task, watch videos ×3 / ×5, close the floating helper, and handle pending AI approvals; drag and release to snap to the left / right edge.

## Main features

- **Control Center (v1.12.0)**: 8-layer self-check, redacted diagnostics, full / config snapshots, auto snapshots before changes, one-tap restore with pre-restore backup, 5 built-in presets, custom presets & rules, recent-action audit; up to 20 snapshots.
- **Approval everywhere (v1.11.2)**: chat card / fish floating panel / notification shade share one approval center; auto-show panel in other apps; orange "!" badge, Allow / Reject, Processing state and cleanup on stop; automatic snapshot before approved changes (since v1.12.0).
- **Fetch and pick models (v1.11.0)**: pulls the list from the provider's `/models` endpoint, native bottom sheet with live search, current model marked "In use", tap to use and save; tolerant Base URL handling and clear error messages.
- **Chinese / English UI (v1.10.0, refined in v1.12.0)**: switch in Settings → Language; covers bars, welcome page, pills, experts / skills panels, chat model sheet, Settings, providers, clear-history dialog, empty history, Files, Browser start page, Model Hub, local chat status, fish panel, notifications, approval cards, Control Center and chat stats.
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

- `README.md` (Chinese) / `README.en.md` (English): intro + downloads; full manual: [README-掌上Agent.md](https://aka.doubaocdn.com/s/VtpqcrTduV)
- `.github/workflows/build-apk.yml`: downloads and verifies the v1.12.0 source package → builds the APK → publishes a GitHub Release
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
./build.sh            # outputs ../掌上Agent-v1.12.0.apk
```

- Native inference libraries and launcher icons ship inside the source package; no NDK needed for Java / resource changes. Rebuilding llama.cpp: `jni/build_native.sh` (NDK r26d + llama.cpp b6000 source).
- Local mocks: `python3 test/mock_llm.py 8765`, `python3 test/mock_llm_v18.py 8765`, `python3 test/mock_llm_v111.py 8765`, or `python3 test/mock_llm_v1112.py 8765` (v1.12.0 regression reuses `mock_llm_v1112.py`: `GET /v1/models`, `think_test`, plain echo, etc.); use `http://10.0.2.2:8765/v1` in app settings with `test-key-ok`.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations

- v1.12.0 was verified only on the Android 7.0 API 24 x86_64 emulator; not on ARM or Android 8–15 devices; online model tests used the local mock and `test-key-ok` only; local GGUF download / inference was not re-run this round.
- Snapshots live in app-private `filesDir/snapshots/` and are cleared on uninstall (no cloud sync); up to 20 snapshots and 40 audit events; workspace larger than 25 MB / 600 files / depth 32 saves config only with a warning (this oversized-workspace path was not exercised in testing).
- English still uses a lightweight dictionary + rules; this round covered Control Center and chat stats / thinking header, while other old dynamic strings may still fall back to Chinese.
- Fetching models depends on the provider offering an OpenAI-compatible `GET /models` endpoint; a few providers with private protocols or extra signing may return 401 / 404 — you can still type the model name manually.
- Online chat needs your own function-calling-capable model API Key; token stats depend on `usage` returned by the server.
- The UI supports Chinese / English, but built-in expert / Skill prompt bodies stay in Chinese (the actual content sent to the model); the reply language is decided by the model.
- Home-screen local models do plain-text chat only and do not call file / phone-control tools; CPU-only, GGUF text models (llama.cpp b6000, Qwen3 / Gemma 3 supported), 2048 context, max 768 tokens per turn, last 10 history entries; slow under the TCG emulator.
- `run_shell` runs as the app's own sandbox UID; cannot root or read other apps' private data; workspace subfolders only; 1–120 s timeout, 64 KB output cap; approval required each time.
- The built-in server is plain HTTP with no authentication and listens on 127.0.0.1 by default; LAN mode lets any device on the same Wi-Fi read workspace files — turn it off when done.
- The built-in browser relies on Android System WebView; single window http(s), no tabs / incognito / ad-block, no `blob:` / `data:` downloads; downloads live in app-private `browser_downloads/`.
- Auto watch-videos only swipes at a fixed interval (panel ×3 / ×5 swipes every 6 s on the current screen), does not understand video content, switch apps or call the model; the target app must be in the foreground with the screen on.
- Overlay and accessibility must be enabled manually; OEM ROMs may impose extra background limits — not tested on OEM devices in v1.12.0.
- `phone_screen` sends visible text to your configured online model API; don't use it on password, payment or verification-code screens.
- As confirmed with the user, the dsh-purge inspiration covers engineering mechanisms only (self-check, snapshots, rollback, presets / rules, audit); its safety-evasion / content-restriction bypass / host-fingerprint-removal parts are **not** implemented.
- More details: [user manual](https://aka.doubaocdn.com/s/VtpqcrTduV) (Chinese); test records: [v1.12.0 test report](https://aka.doubaocdn.com/s/BD5Qy6J4Ln) (Chinese).

## Privacy

Chat history, API Key, file backups, snapshots (config and workspace copies), model download records, browser recent visits and the UI language setting are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
