# Zhangshang Agent v1.15.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content).

Talk to it like Doubao / WorkBuddy. It can read and write files you authorize on your phone, generate Word documents and web pages, run approved shell commands and scripts, download GGUF models for offline chat, and preview local HTML through the built-in server. With the **little fat fish / big fat fish** floating helper plus the accessibility service, **after you tap Allow it really taps controls, long-presses, types text, swipes, opens apps, switches recent apps and pulls down notifications** — then reads the screen or waits to verify. **Every screen-changing action goes through your approval first.**

## What's new in v1.15.0 (current) · background tasks keep running · fix misleading HTTP 402

Version `1.15.0` (versionCode 21), same signing key as v1.0–v1.14.0, in-place upgrade with data kept. This release answers: “when it starts in the background it stops and tells me my balance is insufficient, but my balance is enough.”

### Root causes

1. **Tasks stopped when leaving the app**: `MainActivity.onDestroy()` used to call `agent.abort()` / `localAgent.abort()` / `agent.detach()` unconditionally, so leaving the UI or letting the system destroy the Activity killed the running chat / tool task. There was also no dedicated foreground service for chat tasks.
2. **False “insufficient balance”**: every HTTP 402 used to be translated as “insufficient account balance (402)”. In addition, the Qiniu Conatus free-model campaign ended at **23:59 on 2026-12-31** (official campaign page); after that `qiniu/conatus-free` is rejected by the provider (often HTTP 402) even when the account still has balance. Qiniu billing / package / request metering can also lag by about 15 minutes.

### Fixes

- **`AgentHub.java` (new)**: process-wide session hub holds `chats / Agent / LocalAgent`; destroying the Activity only detaches it from the UI instead of aborting the agent. Streaming callbacks go to the attached Activity, or are persisted every 2.5 s when no Activity is attached. The keep-alive service stops automatically when the task ends.
- **`TaskKeepAliveService.java` (new)**: foreground service (`foregroundServiceType="specialUse"`, `stopWithTask="false"`). Notification “掌上Agent · 后台任务 / AI 正在后台执行任务，点按回到对话” with a **Stop task** action; tapping the notification opens Chat. **When approval is pending, the notification changes to “掌上Agent · 等待你的允许”**; returning to the app restores the pending approval card.
- **`MainActivity.java`**: uses shared state via `AgentHub.attach()`; reuses the running built-in server port; `onDestroy` only calls `AgentHub.detach(this)` and no longer stops the built-in server; starts the keep-alive service when a task starts.
- **`Agent.java` / `NetClient.java`**: blocks any model name containing `conatus-free` before sending a request and explains the expiry; HTTP 402 now says “服务商拒绝计费请求（402）” and explains that 402 does not necessarily mean empty balance, with Qiniu-specific 15-minute delay / package / key-quota hints; 402 is not retried to avoid double charging; network errors / 429 / 5xx are retried up to 2 times (3 requests total, delays 1.5 s / 3.5 s, can be interrupted by Stop).
- **`Data.java`**: Qiniu presets remove `qiniu/conatus-free` and use `deepseek-v3.1 / qwen3-max / glm-4.5`.
- **`Lang.java`**: Chinese / English strings for the new 402 wording, background notification, waiting-for-approval notification and Conatus expiry notice.
- **`test/mock_llm_v1150.py` (new)**: local mock on port 8769 with `t12think / t12retry / t12err402 / t12free / t12bg / t12tool / t12phone` and `/v1/models`.

### Final-build verification (Android 7.0 API 24 x86_64 emulator 540×960)

| Test | Result |
|---|---|
| Install / launch / data kept | `adb install -r 掌上Agent-v1.15.0.apk` succeeded; process alive |
| Thinking process `t12think` | 1 request; “已深度思考 · 用时 2.9 秒（点击展开）”, expands to reasoning text |
| 503 auto retry `t12retry` | First two attempts 503, third succeeds (counts=3); UI shows retry success, 7.3 s, no error card |
| 402 wording `t12err402` | 1 request; error card “服务商拒绝计费请求（402）” + “402 不一定代表账户没钱”; Qiniu provider adds 15-minute delay / package / key quota hints |
| Conatus expiry `t12free` | **Mock received 0 requests**; shows the campaign ended at 2026-12-31 23:59, often 402 even with balance, and guides to Settings → Model service → Fetch available models to pick a paid model or switch provider |
| Background continuation `t12bg` | Pressed BACK twice to destroy Activity (`always_finish_activities=1`), Launcher foreground, PID alive, `TaskKeepAliveService isForeground=true`; mid-stream prefs `streaming=True len=440`; final `len=960 / error=None / finishReason=stop`; reopening shows the full reply |
| Background approval restore `t12tool` | After going background prefs `toolCall=write_file pending`; reopening shows “覆盖已有文件 · 79 B → 105 B”; Allow leads to mock `ok:true action:overwritten bytes:105` |
| Background approval notification | Notification shows “掌上Agent · 等待你的允许 / AI 申请执行操作，点按回到对话允许或拒绝” with the Stop task action |
| Notification Stop task | Triggering `STOP_TASK` during streaming stops the service, no done log; prefs `stopped=True len=180 finish=stop err=None` |
| Built-in server | Listens on `127.0.0.1:8080`; after leaving Activity PID stays alive, GET `/` still 200 / 2269 B; GET workspace file 200 |
| Built-in browser / HTML preview | Opens `v115-preview.html`; tapping the button runs JS and changes text to “按钮点击成功” |
| Files page / recent changes | Server running, file list, 2 recent changes with undo buttons |
| Fetch available models | GET `/v1/models` 200; sheet lists 4 models with search and selection |
| Phone control `t12phone` | **Passed after rebooting the emulator to restore accessibility binding**: `phone_status` connected / foreground app / 540×888 / full action list; `phone_screen` reads 28 visible nodes |

### Honest notes / limitations

- On the first `t12phone` run the emulator accessibility binding was `DEAD` (system Settings showed On, `dumpsys accessibility` had no services, no app crash); attributed to the Android 7.0 emulator being force-stopped / reinstalled many times. After `adb reboot` accessibility rebound automatically and `t12phone` passed on the final build.
- The 9 full control scenarios from v1.14.0 were not all re-run this round (`PhoneBridge.java / Tools.java / AgentAccessibilityService.java` were not changed); records remain in the v1.14.0 test report.
- Local GGUF inference was not re-run (emulator model directory was empty after resets; local inference code was not changed).
- No real paid API was used: every scenario was driven by the local mock and test key `test-key-ok`.
- Qiniu Conatus cutoff is based on the official campaign page (ended 23:59 2026-12-31); if Qiniu extends or changes it, the official page prevails.
- Not verified on physical phones (MIUI / HyperOS / HarmonyOS etc.); vendor ROMs may restrict background pop-ups, foreground services, accessibility or battery optimization.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.15.0 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.15.0.apk](https://aka.doubaocdn.com/s/TDVUDbCveg)** | Installer (8,560,280 bytes ≈ 8.2 MB), Android 7.0+, install directly (CDN link) |
| [Zhangshang-Agent-v1.15.0-source.zip](https://aka.doubaocdn.com/s/iMWTjLrM3N) | Full source + b6000 native inference library + resources + signing key + mocks (3,437,416 bytes ≈ 3.3 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/3bhHbVGLvW) | Background keep-alive + 402 fixes + screenshots; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/OtdhpwJUyM) | Every feature, screen and configuration detail (includes the v1.15.0 chapter) |
| [Test report (Chinese) · 掌上Agent-v1.15.0-测试报告.md](https://aka.doubaocdn.com/s/DOFJ2TVJUy) | 15 regression checks, background timeline, root causes and limitations |

- Version `1.15.0` (versionCode 21) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK: 8,560,280 bytes · SHA-256 `6816d2d03117c5a85c5d6b77c2e19c3957468dbaa013ee9575e7a147108c7231`
- Source zip: 3,437,416 bytes · SHA-256 `e7c708a2498d8805edf68eef247b9286a5c8ee4d82bc0e5b138040a763538de6`
- The GitHub Actions Release APK is built from the same v1.15.0 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file actually downloaded.
- Same signing key as v1.0–v1.14.0, so it upgrades in place and keeps your data.

### Install steps

1. Download `掌上Agent-v1.15.0.apk` and install it; allow “Install unknown apps” if prompted. Old installs can be updated in place.
2. **Qiniu users**: if you were using `qiniu/conatus-free`, that free campaign ended at 23:59 on 2026-12-31. Go to Settings → Model service → Fetch available models and pick a paid model (`deepseek-v3.1 / qwen3-max / glm-4.5`) or switch provider. If your balance is sufficient but 402 still appears, follow the hints on the error card: package coverage, key quotas, or wait up to 15 minutes for metering sync.
3. Configure online APIs as before (Doubao · Volcengine Ark, Tencent Cloud Token Plan, DeepSeek, Qwen, Kimi, SiliconFlow, Zhipu, Qiniu, OpenAI, Custom), or download GGUF local models on the Models tab; Settings → Language switches Chinese / English.
4. Send a task and press Home: the notification “掌上Agent · 后台任务” appears; tap it to return to Chat or tap “停止任务” to stop. When the AI needs approval, the notification changes to “等待你的允许”.

## Main features

- **Background tasks keep running (v1.15.0)**: `AgentHub` + `TaskKeepAliveService`; online and local tasks continue after leaving the app / destroying the Activity, streaming output is persisted periodically; notification can stop the task and alerts when approval is pending.
- **HTTP 402 fix & auto retry (v1.15.0)**: 402 now reads “provider rejected billing request (402)” with troubleshooting hints; Qiniu 15-minute delay hint; Conatus expiry blocked before request; network / 429 / 5xx auto retry up to 2 times; 402 is not retried.
- **Real phone control (v1.14.0)**: read screen, tap text / node index / coordinates, long-press, type text with append / submit, swipe, open apps, Back / Home / Recents / Notifications — every screen-changing action asks first.
- **Approval everywhere (v1.11.2)**: chat card / fish floating panel / notification share one approval center; auto panel in other apps or auto-switch back to target app.
- **Little / big fat fish floating helper (v1.9.x)**: `FatFishView.java` draws an original blue fish with native Canvas; light panel with style switch, drag-snap, green watch-videos progress ring, approval card and close; foreground service keeps tasks alive.
- **Official API presets (v1.13.x)**: Doubao · Volcengine Ark and Tencent Cloud Token Plan (WorkBuddy upstream), with model fetching, connection test, three thinking modes, always-thinking protection, `reasoning_content` / `encrypted_content` replay.
- **Control Center (v1.12.0)**: 8-layer self-check, redacted diagnostics, full / config snapshots, auto snapshots before changes, one-tap restore with pre-restore backup, 5 built-in presets, custom presets & rules, recent-action audit.
- **Chinese / English UI**: switch in Settings → Language; this round adds translations for the new messages.
- **Every change asks first / undo anytime**: writes, deletes, moves, folders and Word generation show an approval card with diff; automatic backups undo in one tap; `run_shell` commands / scripts also ask first.
- **100% native Android**: Java + system widgets; WebView only renders workspace `.html` previews and the Browser tab content.
- **Experts & Skills**: 8 built-in experts + Skill packs (including “Phone control” and “Watch videos”), with custom Skills persisted.
- **Local GGUF hub + offline chat on the home screen**: llama.cpp b6000 (x86_64 + arm64-v8a), curated models + Hugging Face search + resumable downloads.

## What's in this repository

- `README.md` (Chinese) / `README.en.md` (English): intro + downloads; full manual: [README-掌上Agent.md](https://aka.doubaocdn.com/s/OtdhpwJUyM)
- `.github/workflows/build-apk.yml`: downloads and verifies the v1.15.0 source package → builds the APK → publishes a GitHub Release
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
./build.sh            # outputs ../掌上Agent-v1.15.0.apk
```

- Native inference libraries and launcher icons ship inside the source package; no NDK needed for Java / resource changes.
- Local mock: `python3 test/mock_llm_v1150.py 8769` (v1.15.0 mock: `t12think / t12retry / t12err402 / t12free / t12bg / t12tool / t12phone`; key `test-key-ok`). Use `http://10.0.2.2:8769/v1` and model `mock` in app settings.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations

- Verified only on the Android 7.0 API 24 x86_64 emulator this round; not on ARM physical devices or Android 8–15. Vendor ROM restrictions (background pop-ups, foreground services, accessibility, battery optimization) were not device-tested.
- Tests were driven by a local mock LLM, not a real API key; real model tool-calling ability may vary.
- Local GGUF inference was not re-run this round; the 9 full control scenarios from v1.14.0 were not all re-run (related code was not changed).
- The Qiniu Conatus cutoff follows the official campaign page; 402 can still come from package not covering the model, expired free quota, key quota, or 15-minute metering delay.
- Official presets use API keys, **not account login**. Personal Doubao / WorkBuddy accounts do not expose an official model API.
- More details: [user manual](https://aka.doubaocdn.com/s/OtdhpwJUyM) (Chinese); test records: [v1.15.0 test report](https://aka.doubaocdn.com/s/DOFJ2TVJUy) (Chinese).

## Privacy

Chat history (including encrypted reasoning fields), API Key, file backups, snapshots, model download records, browser recent visits and the UI language setting are stored only on the phone and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat). Phone control reads only visible screen nodes and every screen-changing action waits for your approval.
