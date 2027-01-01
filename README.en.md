# Zhangshang Agent v1.16.1

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content).

Talk to it like Doubao / WorkBuddy. It can read and write files you authorize, generate Word documents and web pages, run approved shell commands and scripts, download GGUF models for offline chat, and preview local HTML via the built-in server. With the **little fat fish / big fat fish** floating helper and accessibility service, **after you tap Allow it really taps controls, long-presses, types text, swipes, opens apps, switches recent apps and pulls down notifications**. **Every screen-changing action asks for your approval first.**

## What's new in v1.16.1 (current) · vivo WeChat empty-node compatibility · screen diagnostics · auto screenshot

Version `1.16.1` (versionCode 23), same signing key as v1.0–v1.16.0, in-place upgrade with data kept. Fixes the report: “On vivo V1986A / Android 12, when WeChat is in the foreground `phone_screen` keeps returning 0 visible nodes; the launcher reads 44/70 nodes; and the AI has no screenshot ability.”

### 1. Root cause

- Public reports (droidrun/mobilerun-portal issue #142, GKD issue #1306) show that some vivo OriginOS builds hide WeChat's node tree from third-party accessibility services and return an empty shell root, while system TalkBack still reads the full tree.
- The old code only read `getRootInActiveWindow()` and strictly filtered `isVisibleToUser`; it had no multi-window merge, no visibility fallback, no empty-tree diagnostics and no screenshot fallback. `phone_open_app` only checked the foreground package, so it still reported success.

### 2. Changes

- **Five-stage read chain** (`PhoneBridge.readScreenSnapshot`): (1) strict main window; (2) compatible main-window read ignoring `isVisibleToUser` with on-screen bounds validation; (3) enumerate `getWindows()` and merge same-package app windows; (4) only on a WeChat empty tree, temporarily request `FLAG_REQUEST_TOUCH_EXPLORATION_MODE` for 650 ms and restore the original flags in `finally`; (5) if still empty, output diagnostics and auto-screenshot. Depth limit 48, up to 1800 visited nodes.
- **Full empty-tree diagnostics**: `phone_screen` with 0 nodes reports main window package/class/children/bounds, visited/visible-with-text counts, interactive window count and per-window details (type, package, layer, root children, hits), vivo/WeChat compatibility hints, screenshot path or failure reason, and coordinate-tap advice.
- **Compatible reads wired into actions**: `collectSmart()` is used by `findByText`, cross-window lookup, input-field lookup and pre-action refresh; coordinate `phone_tap` still works with 0 nodes.
- **New read-only tool `phone_screenshot`**: new `ScreenCapture.java` isolates API 30 classes; on Android 11+ it calls `AccessibilityService.takeScreenshot()` and saves a PNG to `/工作区/屏幕截图/screen_yyyyMMdd_HHmmss.png`; below Android 11 it returns an explicit unsupported message; failures return error codes and secure-screen hints. `phone_screen` auto-attempts a screenshot when 0 nodes are found.
- **Accessibility config**: `accessibility_config.xml` adds `canRequestTouchExplorationMode="true"` and `canTakeScreenshot="true"`, feedback type `feedbackSpoken|feedbackGeneric` (emulator `dumpsys accessibility` capabilities=35).
- **Prompts & Skills**: retry at most twice on 0 nodes, never invent screen content; after reading diagnostics/screenshot, ask the user for coordinates and use `phone_tap x,y`; `phone_status` lists `phone_screenshot`.
- **Version**: `AndroidManifest.xml` versionCode 23 / versionName 1.16.1; `build.sh` outputs `掌上Agent-v1.16.1.apk`; new `test/mock_llm_v1161.py` (port 8770: `t161wechat / t161normal / t161shot`).

### 3. Verification (Android 7.0 API 24 x86_64 emulator 540×960 @240dpi + fake WeChat empty-node app + mock 8770)

| Test | Result |
|---|---|
| In-place install & launch | `adb install -r 掌上Agent-v1.16.1.apk` Success; versionCode 23 / versionName 1.16.1; launches without crash, accessibility auto-connects |
| Fake WeChat empty-node `com.tencent.mm` (Canvas-drawn, no nodes) | `phone_open_app` brings `com.tencent.mm` to foreground; `phone_screen` returns 0 visible nodes and starts compatible probing |
| Empty-tree diagnostics | Pass: main window package/class/children/bounds, visited/visible/text counts, interactive windows and per-window details |
| Touch exploration restored | Pass: `touchExplorationEnabled=false`, `touch_exploration_enabled=0`, service stays connected |
| Coordinate tap with 0 nodes | Pass: panel approves `phone_tap x=270 y=480` → `method=gesture`; fake WeChat turns from green to blue and shows “已收到点击 x=270 y=444”; a second `phone_screen` still returns full diagnostics |
| Settings regression `t161normal` | Pass: reads 40 nodes → taps Wi‑Fi (accessibility click) → `phone_wait` matches in 0.1 s → enters `WifiSettingsActivity`, reads 18 nodes |
| Settings **Test phone control** self-test | Pass: accessibility connected, screen reading OK, 26 nodes |
| `phone_screenshot` on old Android | Pass: Android 7.0 returns “unsupported (requires Android 11+)” |

### 4. Honest notes / limitations

- No vivo V1986A device was available: we cannot confirm whether vivo opens WeChat's node tree after the temporary touch-exploration probe. If it remains empty, v1.16.1 prints full diagnostics and auto-saves a screenshot (Android 11+); review the screenshot, tell the AI the target coordinates, and use `phone_tap x,y`.
- The Android 12 screenshot path was not run on the emulator (only Android 7 available); it is compiled against API 30 and guarded by version checks; `FLAG_SECURE` screens fail with an error code.
- The compatible read (ignoring `isVisibleToUser`) and multi-window merge paths had no text nodes to read in the fake WeChat test and were not separately verified on a real device.
- All tests used the local mock and test key `test-key-ok-123456`; no real API key was used.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.16.1 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.16.1.apk](https://aka.doubaocdn.com/s/wBj8DNS57e)** | Installer (8,580,760 bytes ≈ 8.2 MB), Android 7.0+, install directly (CDN link) |
| [Zhangshang-Agent-v1.16.1-source.zip](https://aka.doubaocdn.com/s/Zq0A29mtnI) | Full source + b6000 native inference library + resources + signing key + mocks (3,470,802 bytes ≈ 3.3 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/BT75KBzVMp) | vivo WeChat empty-node fix + five-stage reads + screenshots; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/jegrTmByAv) | Every feature, screen and configuration detail (includes the v1.16.1 chapter) |
| [Test report (Chinese) · 掌上Agent-v1.16.1-测试报告.md](https://aka.doubaocdn.com/s/S6fv4rYx5n) | 8 checks, root cause, code changes and limitations |

- Version `1.16.1` (versionCode 23) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK: 8,580,760 bytes · SHA-256 `c3abd4093536a6744fbac0eb17e5de5107e2d79d141d4722a3f53925d25313fa`
- Source zip: 3,470,802 bytes · SHA-256 `e6efb5d9bc3945b715d8a48313af7ebc9528ca11a7525ad2b70351c05307b8cf`
- The GitHub Actions Release APK is built from the same v1.16.1 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file actually downloaded.
- Same signing key as v1.0–v1.16.0, so it upgrades in place and keeps your data.

### Install steps

1. Download `掌上Agent-v1.16.1.apk` and install it; old installs can be updated in place.
2. Configure an online API (Doubao · Volcengine Ark, Tencent Cloud Token Plan, DeepSeek, Qwen, Kimi, SiliconFlow, Zhipu, Qiniu, OpenAI, Custom) or download GGUF local models on the Models tab; Settings → Language switches Chinese / English.
3. For phone control: Settings → Phone control → enable the Little / Big Fat Fish overlay, then enable Zhangshang Agent in system Accessibility and tap **Test phone control** to confirm connection and screen reading.
4. Back in Chat, say “open Settings and tell me what's on screen”; every screen-changing action pops up “AI 请求你的允许” and acts only after you tap Allow.

## Main features

- **vivo WeChat empty-node compatibility & diagnostics (v1.16.1)**: five-stage read chain, full empty-tree diagnostics, temporary touch-exploration probe restored in `finally`, `phone_screenshot` (Android 11+), coordinate-tap fallback and bilingual hints.
- **Live overlay work status (v1.16.0)**: blue ring + live phase, model, step and elapsed in the panel and notification; Stop task aborts anytime; ✓ done / ■ stopped result.
- **Real phone control (v1.16.0 pipeline fixes)**: explicit launch + 6 s foreground confirmation; target app tracking and auto-switch back; gesture pass-through over overlay; guard against tapping its own UI; connection-state detection and one-tap self-test.
- **Background tasks keep running (v1.15.0)**: `AgentHub` + `TaskKeepAliveService`; tasks continue after leaving the app / destroying the Activity; notification can stop the task and alerts when approval is pending.
- **HTTP 402 fix & auto retry (v1.15.0)**: 402 reads “provider rejected billing request (402)” with hints; Qiniu 15-minute delay hint; Conatus expiry blocked before request; network / 429 / 5xx auto retry up to 2 times.
- **Approval everywhere (v1.11.2)**: chat card / fish floating panel / notification share one approval center; auto panel in other apps or auto-switch back to target app.
- **Little / big fat fish floating helper (v1.9.x)**: `FatFishView.java` draws an original blue fish with native Canvas.
- **Official API presets (v1.13.x)**: Doubao · Volcengine Ark and Tencent Cloud Token Plan (WorkBuddy upstream), with model fetching, connection test, three thinking modes and `reasoning_content` / `encrypted_content` replay.
- **Control Center (v1.12.0)**: 8-layer self-check, redacted diagnostics, full / config snapshots, one-tap restore, 5 built-in presets and recent-action audit.
- **Chinese / English UI**: switch in Settings → Language.
- **Every change asks first / undo anytime**: writes, deletes, moves, folders and Word generation show an approval card with diff; automatic backups undo in one tap; `run_shell` commands / scripts also ask first.
- **100% native Android**: Java + system widgets; WebView only renders workspace `.html` previews and the Browser tab content.
- **Experts & Skills**: 8 built-in experts + Skill packs, with custom Skills persisted.
- **Local GGUF hub + offline chat on the home screen**: llama.cpp b6000 (x86_64 + arm64-v8a), curated models + Hugging Face search + resumable downloads.

## What's in this repository

- `README.md` (Chinese) / `README.en.md` (English): intro + downloads; full manual: [README-掌上Agent.md](https://aka.doubaocdn.com/s/jegrTmByAv)
- `.github/workflows/build-apk.yml`: downloads and verifies the v1.16.1 source package → builds the APK → publishes a GitHub Release
- `docs/CHANGELOG.md`: version history
- `scripts/get_source.sh`: one command to download, verify and unzip the full source package
- `.gitignore`: build output ignore rules

## Build from source

Requires JDK 17, Android SDK (android-34, build-tools 34.0.0), `curl` / `unzip`; no Gradle needed:

```bash
bash scripts/get_source.sh
cd zhangshang-agent
./build.sh            # outputs ../掌上Agent-v1.16.1.apk
```

- Local mock: `python3 test/mock_llm_v1161.py 8770` (v1.16.1 mock: `t161wechat / t161normal / t161shot`; key `test-key-ok-123456`). Use `http://10.0.2.2:8770/v1` and model `mock-agent`.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations

- Verified on the Android 7.0 API 24 x86_64 emulator (540×960 @240dpi) this round; no vivo V1986A device; not verified on ARM devices or Android 8–15 devices; vendor ROM restrictions were not device-tested.
- Whether vivo opens the WeChat node tree after the temporary touch-exploration probe is unknown; the Android 12 screenshot path was not run on the emulator.
- Tests were driven by a local mock LLM and test key, not a real API key; real model tool-calling ability may vary.
- Local GGUF inference was not re-tested with a real model; historical scenarios such as `t16badown` were not re-run.
- Official presets use API keys, **not account login**. Personal Doubao / WorkBuddy accounts do not expose an official model API.
- More details: [user manual](https://aka.doubaocdn.com/s/jegrTmByAv) (Chinese); test records: [v1.16.1 test report](https://aka.doubaocdn.com/s/S6fv4rYx5n) (Chinese).

## Privacy

Chat history (including encrypted reasoning fields), API Key, file backups, snapshots, model download records, browser recent visits and the UI language setting are stored only on the phone and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat). Phone control reads only current screen nodes and every screen-changing action waits for your approval.
