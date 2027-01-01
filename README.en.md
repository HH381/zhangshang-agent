# Zhangshang Agent v1.17.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content).

Talk to it like Doubao / WorkBuddy. It can read and write files you authorize, generate Word documents and web pages, run approved shell commands and scripts, download GGUF models for offline chat, and preview local HTML via the built-in server. With the **little fat fish / big fat fish** floating helper and accessibility service, **after you tap Allow it really taps controls, long-presses, types text, swipes, opens apps, switches recent apps and pulls down notifications — and it takes real screenshots saved to both the workspace and the system gallery**. **Every screen-changing action asks for your approval first.**

## What's new in v1.17.0 (current) · real screenshots in the gallery · real typing & tapping · chat-artifact cleanup · clear cache

Version `1.17.0` (versionCode 24), same signing key as v1.0–v1.16.1, in-place upgrade with data kept.

### New

- **Real screenshots (`phone_screenshot` / Settings → Take screenshot)**: saves two copies — workspace `/工作区/屏幕截图/screen_yyyyMMdd_HHmmss_SSS.png` and system gallery `Pictures/掌上Agent/<same name>.png`. Android 11+ with accessibility connected uses `AccessibilityService.takeScreenshot()` with no extra permission; Android 7–10 or accessibility disconnected shows one system screen-capture consent dialog (transparent `ScreenCaptureActivity` → foreground service `ScreenCaptureService` + `MediaProjection` + `ImageReader` single-frame PNG), 45 s timeout with a reason. API 29+ saves via MediaStore `RELATIVE_PATH=Pictures/掌上Agent` + `IS_PENDING` without storage permission; Android 7–9 writes the public gallery with a media scan and Settings offers “Grant gallery permission”. Failures give clear reasons (cancelled / unsupported / FLAG_SECURE / gallery failed but workspace copy saved); results list paths, capture method and artifact ownership.
- **Real tapping and typing**: `phone_tap` (index / text / coordinates, accessibility click first with gesture fallback, auto switches back to the target app after approval) and `phone_input`: locate field (focused / first editable / index / hint / screen position / text match) → refuse password fields → actively focus (`ACTION_FOCUS`, gesture-tap center if needed) → `ACTION_SET_TEXT` write and read-back verification → clipboard select-all + `ACTION_PASTE` fallback → explicit error; supports `append=true` and clearing, max 10000 chars; returns `method / verified / characters / text / readback / summary`; Android 11+ `submit=true` uses `ACTION_IME_ENTER`.
- **Chat artifact ownership & delete-chat cleanup (`ArtifactStore`)**: `Data.Artifact` / `Chat.artifacts` record type (`workspace` / `gallery`), path, URI, file name, size and time, backward compatible with old chat JSON; automatically registers new files from `write_file` / `create_docx`, migrated paths from `move_file`, new/changed files from before/after `run_shell` snapshots, and screenshots from `phone_screenshot` / `phone_screen` (workspace + gallery entries); overwriting a pre-existing user file not created by this chat is not claimed. Before deleting a chat, dynamically lists workspace files N (size), gallery screenshots N (size), change backups N (size) and total; shared artifacts are kept; on confirm it deletes workspace files, gallery screenshots (including MediaStore rows), backups and prunes empty folders without touching other chats; deleting the current chat creates a fresh empty chat; history rows and the chat header show “N artifacts (size)”.
- **Clear cache / Clear artifacts (`StorageManager` + `storage_stats` / `clean_storage` + Files tab “Storage & cache” card)**: the card reports temporary cache (internal + external cache), all workspace files (with screenshot count), change backups count/size, gallery screenshots count/size, registered artifacts count/size (deduplicated), free/total device space and an occupancy explanation. **Clear cache** only deletes regenerable internal/external cache files, leaving chats, settings, API key, workspace, backups and gallery untouched; **Clear artifacts** deletes all registered artifacts (workspace + gallery), clears leftovers in the `屏幕截图` folder, sweeps the app's gallery screenshots, clears change backups and artifact lists of all chats and prunes empty folders, keeping unregistered workspace files outside the screenshot folder, chat history, settings and API key; a confirmation lists what will be deleted and kept; irreversible. If a backup no longer exists, the tool card shows “改动备份已清理（清理产物时移除），无法撤销” instead of a dead Undo button.
- **Two bugs found and fixed during verification**: (1) Android 7–9 artifact cleanup double-counted gallery screenshots / inflated freed space (1 real 404 KB image reported as 2 images / 1.2 MB) → `GallerySaver.delete` removes the MediaStore row by `DATA` right after file deletion, and `deleteAllAppScreenshots` on API < 29 counts only files that still exist; regression shows “229 KB: workspace 1 file, gallery 1 image”. (2) “Undo this change” stayed clickable after backups were cleared → new `FsBridge.hasBackup(id)` checks the backup JSON and shows “改动备份已清理（清理产物时移除），无法撤销”.

### Verification (Android 7.0 API 24 x86_64 emulator 1080×1920 + real test app + local mock 8790)

| Test | Result |
|---|---|
| `phone_screenshot` (API 24) | Pass: cancel returns a clear reason; after consent saves 119,890 B PNG in workspace and gallery `Pictures/掌上Agent`, MediaStore `_id=11`, registers workspace + gallery artifacts |
| Settings → Take screenshot | Pass: 413,608 B saved to workspace and gallery, dialog “截屏已保存” lists both paths and capture method |
| Real tapping (`phone_open_app` / text `phone_tap`) | Pass: target `com.example.inputtest` in foreground after approval; auto switch back to target; `method=accessibility`, field focused |
| Real typing (`phone_input`) | Pass: `method=set_text, verified=true, characters=14, readback=掌上Agent 测试 123`, text visibly shown in the test app |
| Tap “提交” and coordinate tap (540,980) | Pass: submit `method=accessibility` (submitted, count 1); coordinate `method=gesture` (button 2 count 1) |
| Write / overwrite backup / multi-chat isolation | Pass: create 24 B → overwrite 34 B (2 backups, artifact size 34); chat B tracked separately, history shows per-chat counts |
| Delete chat A (not current) | Pass: confirm dialog “workspace 2 files 117 KB · gallery 1 image 117 KB · backups 2 files 360 B”; after confirm chat A artifacts, gallery folder/MediaStore and 2 backups are gone; chat B files and backups remain |
| Clear cache UI / tool | Pass: 30 KB 1 file → “缓存已清理 已释放 30 KB：临时缓存 1 个文件”; `clean_storage(cache)` freedBytes=20480; other data untouched |
| Clear artifacts (after fix) | Pass: 117,394 B screenshot ×2 → “已释放 229 KB：工作区文件 1 个；相册截图 1 张；改动备份 0 份；已清空 1 条对话的产物记录”; unregistered `用户文件.txt`, chats, settings/API key kept |
| Delete current chat / crash check | Pass: new empty chat created, settings and unregistered files kept; logcat has no FATAL EXCEPTION |

### Honest notes / limitations

- Only an Android 7.0 (API 24) emulator was available; no Android 11+/12 or vivo device. Android 11+ accessibility `takeScreenshot()`, Android 10+ MediaStore scoped storage save/cleanup and Android 11+ `ACTION_IME_ENTER` submit were compile-checked and code-reviewed only.
- The `phone_input` clipboard paste fallback (`ACTION_PASTE`) was not triggered this round (`ACTION_SET_TEXT` succeeded on API 24 and read back identically); no `FLAG_SECURE` screen was constructed; the v1.16.1 vivo WeChat empty-node branch was not re-run (code unchanged).
- All automated tests used the local mock and a test key; no real API key was used.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.17.0 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.17.0.apk](https://aka.doubaocdn.com/s/TuQrIQV3M0)** | Installer (8,605,336 bytes ≈ 8.6 MB), Android 7.0+, install directly (CDN link) |
| [Zhangshang-Agent-v1.17.0-source.zip](https://aka.doubaocdn.com/s/3e99YvHyXl) | Full source + b6000 native inference library + resources + signing key + mocks (3,506,553 bytes ≈ 3.5 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/yfuNVsbYV8) | v1.17.0 real screenshots / real tapping & typing / artifact cleanup / clear cache + real screenshots; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/HIP6AsVlxl) | Every feature, screen and configuration detail (includes the v1.17.0 chapter) |
| [Test report (Chinese) · 掌上Agent-v1.17.0-测试报告.md](https://aka.doubaocdn.com/s/W4K4rGgTmF) | 20 checks, 2 bug fixes, limitations and evidence |

- Version `1.17.0` (versionCode 24) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK: 8,605,336 bytes · SHA-256 `5d34c4f170ec780980c24ad330f60ec4195607d5103bfa6b9b046d3802e3f842`
- Source zip: 3,506,553 bytes · SHA-256 `2ed00cda7b1566599da707541aa04eb79ceac14a183608d93b158d7ca172ec1c`
- The GitHub Actions Release APK is built from the same v1.17.0 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file actually downloaded. Same signing key as v1.0–v1.16.1, so it upgrades in place and keeps your data.

### Install steps

1. Download `掌上Agent-v1.17.0.apk` and install it; old installs can be updated in place.
2. Configure an online API (Doubao · Volcengine Ark, Tencent Cloud Token Plan, DeepSeek, Qwen, Kimi, SiliconFlow, Zhipu, Qiniu, OpenAI, Custom) or download GGUF local models on the Models tab; Settings → Language switches Chinese / English; on Android 7–9 go to Settings → Phone control → Grant gallery permission.
3. For phone control: Settings → Phone control → enable the Little / Big Fat Fish overlay, then enable Zhangshang Agent in system Accessibility and tap **Test phone control**.
4. Back in Chat, say “take a screenshot”, “open Settings and tell me what's on screen” or “tap the input box and type text”; every screen-changing action pops up “AI 请求你的允许” and acts only after you tap Allow. The Files tab shows storage usage and lets you clear cache or artifacts.

## Main features

- **Real screenshots + gallery + cleanup (v1.17.0)**: `phone_screenshot` dual save (workspace + gallery), MediaProjection consent / Android 11+ permissionless capture, artifact ownership, delete-chat cleanup, Storage & cache card, clear cache / clear artifacts, `storage_stats` / `clean_storage` tools.
- **Real tapping & typing (v1.17.0)**: tap/long-press/swipe/open app/type text, focus + read-back verification + clipboard paste fallback, auto switch back to the target app after approval.
- **vivo WeChat empty-node compatibility & diagnostics (v1.16.1)**: five-stage read chain, full empty-tree diagnostics, temporary touch-exploration probe restored in `finally`, coordinate-tap fallback and bilingual hints.
- **Live overlay work status (v1.16.0)**: blue ring + live phase, model, step and elapsed in panel and notification; Stop task aborts anytime; ✓ done / ■ stopped result.
- **Background tasks keep running (v1.15.0)**: `AgentHub` + `TaskKeepAliveService`; tasks continue after leaving the app / destroying the Activity; notification can stop the task and alerts when approval is pending.
- **HTTP 402 fix & auto retry (v1.15.0)**: 402 reads “provider rejected billing request (402)” with hints; Qiniu 15-minute delay hint; network / 429 / 5xx auto retry up to 2 times.
- **Approval everywhere (v1.11.2)**, **little / big fat fish floating helper (v1.9.x)**, **official API presets (v1.13.x)**, **Control Center (v1.12.0)**, **Chinese / English UI**, **every change asks first / undo anytime**, **100% native Android**, **Experts & Skills**, **local GGUF hub + offline chat** (llama.cpp b6000, x86_64 + arm64-v8a).

## Repository & build from source

- `README.md` (Chinese) / `README.en.md` (English) · `.github/workflows/build-apk.yml` (downloads and verifies the v1.17.0 source package → builds APK → publishes GitHub Release) · `docs/CHANGELOG.md` · `scripts/get_source.sh` · `.gitignore`. The GitHub connector can only write text files, not binaries, so the APK is built in the cloud by GitHub Actions and published on Releases.

Requires JDK 17, Android SDK (android-34, build-tools 34.0.0), `curl` / `unzip`; no Gradle needed:

```bash
bash scripts/get_source.sh
cd zhangshang-agent
./build.sh            # outputs ../掌上Agent-v1.17.0.apk
```

- Local mock: `python3 test/mock_llm_v1170.py` (port 8790, key `test-key-123456`). Use `http://10.0.2.2:8790/v1` and model `mock-agent`.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations & privacy

- Verified on the Android 7.0 API 24 x86_64 emulator (1080×1920) this round; no Android 11+/12 or vivo V1986A device; not verified on ARM devices or Android 8–15 devices. Android 11+ accessibility screenshots, Android 10+ MediaStore scoped storage paths and `ACTION_IME_ENTER` submit were not run on a device; the `phone_input` clipboard paste fallback and FLAG_SECURE pages were not triggered.
- Tests were driven by a local mock LLM and test key, not a real API key; local GGUF inference was not re-tested with a real model; official presets use API keys, **not account login**. More details: [user manual](https://aka.doubaocdn.com/s/HIP6AsVlxl) (Chinese); test records: [v1.17.0 test report](https://aka.doubaocdn.com/s/W4K4rGgTmF) (Chinese).
- Chat history, API key, file backups, snapshots, model download records, browser recent visits and the UI language setting are stored only on the phone and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat). Phone control reads only current screen nodes and every screen-changing action waits for your approval; deleting chats / clearing artifacts removes only what is registered or saved by this app as described above.
