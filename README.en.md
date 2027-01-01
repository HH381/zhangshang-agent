# Zhangshang Agent v1.16.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content).

Talk to it like Doubao / WorkBuddy. It can read and write files you authorize, generate Word documents and web pages, run approved shell commands and scripts, download GGUF models for offline chat, and preview local HTML via the built-in server. With the **little fat fish / big fat fish** floating helper and accessibility service, **after you tap Allow it really taps controls, long-presses, types text, swipes, opens apps, switches recent apps and pulls down notifications**. **Every screen-changing action asks for your approval first.**

## What's new in v1.16.0 (current) · live work status · real phone control

Version `1.16.0` (versionCode 22), same signing key as v1.0–v1.15.0, in-place upgrade with data kept. Answers two reports: “I can't tell whether the model is working in the floating window” and “it still can't control the phone”.

### 1. Live AI work status in the fish overlay

- `AgentHub` adds a work-state hub (`beginWork / workPhase / workTool / endWork`): phase, model, step, start/end time, elapsed time and end summary; both online `Agent` and local `LocalAgent` report every step.
- `FatFishView` adds a `working` state: a **blue spinning work ring** around the fish (green = watching videos, amber `!` = waiting for approval), faster swaying and more frequent blinking.
- `OverlayService` panel card updates live: `● AI 正在工作 · 正在请求模型 / 思考中 / 正在生成回复 / 等待你的允许 / 正在执行操作… / 模型 xxx · 第 N 步 · 已用 N 秒` (English: `● AI is working · … / Model xxx · Step N · Elapsed Ns`); the notification shows `AI 正在工作：阶段 · 模型 · 已用 N 秒` / `AI is working: phase · model · Elapsed Ns`.
- Panel **Stop task** aborts both chat tasks and auto-watch; after stopping it shows `■ 已停止 · 用时 N 秒 / 空闲中` and disables the button; after completing it shows `✓ 任务完成` + elapsed for 8 seconds, then returns to idle.
- English UI verified on the final build: `AI is working: Thinking… · mock-agent · Elapsed 3s`, `● AI is working · Generating reply… / Model mock-agent · Step 1 · Elapsed 28s`, `■ Stopped · took 51s / Big Fat Fish is idle`.

### 2. Phone control pipeline reworked

- `PhoneBridge` stores each app's launcher activity and the last target screen; `phone_open_app` now builds an explicit Component Intent with fallback, prefers starting from the accessibility service context (helps with Android 10+ background start restrictions), waits up to 6 seconds for the target to reach the foreground and reports a real error on timeout instead of pretending success.
- `guardOwnForeground` blocks blind tapping on the agent's own chat screen and tells the AI to call `phone_open_app / phone_screen` first; `phone_tap` with `index` first tries a background accessibility `ACTION_CLICK` when the agent itself is in front.
- The fish and panel windows get `FLAG_NOT_TOUCHABLE` added/removed around gesture dispatch; panel Allow now does `afterTouch 90ms → hidePanel() → ApprovalCenter.decide()`, so the panel hides before acting and never eats the tap.
- Without the overlay, approving in Chat calls `maybeRestoreTargetScreen` to switch back to the last target app and wait for it to be foreground before acting.
- Settings and `phone_status` distinguish “off / checked but not connected / on”; a read-only **Test phone control** dialog checks connectivity, screen reading, foreground package and node count. Local offline models refuse phone-control requests with a clear hint to switch to an online model.

### 3. Final-build verification (Android 7.0 API 24 x86_64 emulator 540×960 @240dpi + mock 8770)

| Test | Result |
|---|---|
| In-place install & launch | `adb install -r 掌上Agent-v1.16.0.apk` Success; versionCode 22 / versionName 1.16.0; settings and accessibility kept and reconnected |
| Enable overlay | Tap Enable in Settings → Big Fat Fish appears at bottom-right and the foreground-service notification appears |
| Phone-control self-test | “无障碍已连接，读屏正常：当前 com.zhangshang.agent（掌上Agent），读到 29 个节点，可执行点击 / 长按 / 输入 / 滑动。” |
| Work status (Chinese) | Notification: “AI 正在工作：正在生成回复… · mock-agent · 已用 16 秒”; panel: blue ring + “● AI 正在工作 · 正在生成回复… / 模型 mock-agent · 第 1 步 · 已用 35 秒” |
| Stop task | Tap Stop task in panel → chat shows “已停止生成”; panel shows “■ 已停止 · 用时 28 秒 / 大肥鱼空闲中” and button disabled; a completed turn showed “✓ 任务完成 · 已用 1 秒” in the notification |
| Approval in the fish panel | For `t16phone` request “打开应用 · 设置” the fish shows amber `!`; panel shows “AI 请求你的允许 · 待确认”, package `com.android.settings`, Reject / Allow buttons |
| Real phone control `t16phone` | Allow in panel → foreground becomes `com.android.settings/.Settings`; second request “点击屏幕 · 文字 [Wi-Fi]” pops up automatically → Allow → foreground becomes `Settings$WifiSettingsActivity`; screen read finds 7 nodes (On/ON switch); `phone_wait` matched in 0.3 s |
| Gesture pass-through | With the panel covering part of the Wi-Fi row, Allow hides the panel first and the accessibility click opens the Wi-Fi settings page |
| English work status | Notification “AI is working: Thinking… · mock-agent · Elapsed 3s”; panel “● AI is working · Generating reply… / Model mock-agent · Step 1 · Elapsed 28s”; after stop “■ Stopped · took 51s / Big Fat Fish is idle” |

### Honest notes / limitations

- Physical vendor ROMs (HyperOS / ColorOS / OriginOS / HarmonyOS etc.) were not tested one by one; if a ROM restricts background pop-ups or starts, enable autostart, background pop-up permission, battery optimization whitelist and accessibility for Zhangshang Agent.
- `t16badown` (approve in Chat and auto-switch back to the target app before tapping, without the overlay) was not re-run separately this round; similar flow passed in v1.14 and the v1.16 code adds it.
- Local GGUF models were not re-tested with a real model this round; by design local models are plain text chat and cannot control the phone.
- All tests used the local mock and test key `test-key-ok-123456`; no real API key was used. Real model tool-calling quality depends on the model.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.16.0 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.16.0.apk](https://aka.doubaocdn.com/s/lzLvKH6kIJ)** | Installer (8,572,568 bytes ≈ 8.2 MB), Android 7.0+, install directly (CDN link) |
| [Zhangshang-Agent-v1.16.0-source.zip](https://aka.doubaocdn.com/s/dmKgShJCdk) | Full source + b6000 native inference library + resources + signing key + mocks (3,455,618 bytes ≈ 3.3 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/DB6wUdaz6j) | Work status + phone control proof + screenshots; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/7OmxxP5TF5) | Every feature, screen and configuration detail (includes the v1.16.0 chapter) |
| [Test report (Chinese) · 掌上Agent-v1.16.0-测试报告.md](https://aka.doubaocdn.com/s/Nc2KdumuLa) | 10 checks, root causes, code changes and limitations |

- Version `1.16.0` (versionCode 22) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK: 8,572,568 bytes · SHA-256 `f1b42cbd649e85186817c72345ec95dfc7ccb17f190295a173adf14abe9aecb4`
- Source zip: 3,455,618 bytes · SHA-256 `b5458c5d90874ca7440bf89b8c61254d25e2fe7214ec3c767f350a7bd6b4a6d3`
- The GitHub Actions Release APK is built from the same v1.16.0 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file actually downloaded.
- Same signing key as v1.0–v1.15.0, so it upgrades in place and keeps your data.

### Install steps

1. Download `掌上Agent-v1.16.0.apk` and install it; old installs can be updated in place.
2. Configure an online API (Doubao · Volcengine Ark, Tencent Cloud Token Plan, DeepSeek, Qwen, Kimi, SiliconFlow, Zhipu, Qiniu, OpenAI, Custom) or download GGUF local models on the Models tab; Settings → Language switches Chinese / English.
3. For phone control: Settings → Phone control → enable the Little / Big Fat Fish overlay, then enable Zhangshang Agent in system Accessibility and tap **Test phone control** to confirm connection and screen reading.
4. Back in Chat, say “open Settings and tell me what's on screen” or “open Douyin and watch 5 videos”; every screen-changing action pops up “AI 请求你的允许” and acts only after you tap Allow.

## Main features

- **Live overlay work status (v1.16.0)**: blue ring + live phase, model, step and elapsed in the panel and notification; Stop task aborts anytime; ✓ done / ■ stopped result; Chinese & English.
- **Real phone control (v1.16.0 pipeline fixes)**: explicit launch + 6 s foreground confirmation; target app tracking and auto-switch back; gesture pass-through over overlay; guard against tapping its own UI; connection-state detection and one-tap self-test.
- **Background tasks keep running (v1.15.0)**: `AgentHub` + `TaskKeepAliveService`; tasks continue after leaving the app / destroying the Activity; notification can stop the task and alerts when approval is pending.
- **HTTP 402 fix & auto retry (v1.15.0)**: 402 now reads “provider rejected billing request (402)” with troubleshooting hints; Qiniu 15-minute delay hint; Conatus expiry blocked before request; network / 429 / 5xx auto retry up to 2 times.
- **Approval everywhere (v1.11.2)**: chat card / fish floating panel / notification share one approval center; auto panel in other apps or auto-switch back to target app.
- **Little / big fat fish floating helper (v1.9.x)**: `FatFishView.java` draws an original blue fish with native Canvas; light panel with style switch, drag-snap, green watch-videos progress ring, approval card and close.
- **Official API presets (v1.13.x)**: Doubao · Volcengine Ark and Tencent Cloud Token Plan (WorkBuddy upstream), with model fetching, connection test, three thinking modes, always-thinking protection, `reasoning_content` / `encrypted_content` replay.
- **Control Center (v1.12.0)**: 8-layer self-check, redacted diagnostics, full / config snapshots, auto snapshots before changes, one-tap restore, 5 built-in presets, custom presets & rules, recent-action audit.
- **Chinese / English UI**: switch in Settings → Language; v1.16.0 adds translations for the new work-status and phone-control copy.
- **Every change asks first / undo anytime**: writes, deletes, moves, folders and Word generation show an approval card with diff; automatic backups undo in one tap; `run_shell` commands / scripts also ask first.
- **100% native Android**: Java + system widgets; WebView only renders workspace `.html` previews and the Browser tab content.
- **Experts & Skills**: 8 built-in experts + Skill packs (including “Phone control” and “Watch videos”), with custom Skills persisted.
- **Local GGUF hub + offline chat on the home screen**: llama.cpp b6000 (x86_64 + arm64-v8a), curated models + Hugging Face search + resumable downloads.

## What's in this repository

- `README.md` (Chinese) / `README.en.md` (English): intro + downloads; full manual: [README-掌上Agent.md](https://aka.doubaocdn.com/s/7OmxxP5TF5)
- `.github/workflows/build-apk.yml`: downloads and verifies the v1.16.0 source package → builds the APK → publishes a GitHub Release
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
./build.sh            # outputs ../掌上Agent-v1.16.0.apk
```

- Native inference libraries and launcher icons ship inside the source package; no NDK needed for Java / resource changes.
- Local mock: `python3 test/mock_llm_v1160.py 8770` (v1.16.0 mock: `t16work / t16quick / t16phone / t16badown`; key `test-key-ok-123456`). Use `http://10.0.2.2:8770/v1` and model `mock-agent` in app settings.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations

- Verified on the Android 7.0 API 24 x86_64 emulator (540×960 @240dpi) this round; not on ARM physical devices or Android 8–15. Vendor ROM restrictions (background pop-ups, foreground services, accessibility, battery optimization) were not device-tested.
- Tests were driven by a local mock LLM and test key, not a real API key; real model tool-calling ability may vary.
- Local GGUF inference was not re-tested with a real model; `t16badown` was not re-run separately.
- Official presets use API keys, **not account login**. Personal Doubao / WorkBuddy accounts do not expose an official model API.
- More details: [user manual](https://aka.doubaocdn.com/s/7OmxxP5TF5) (Chinese); test records: [v1.16.0 test report](https://aka.doubaocdn.com/s/Nc2KdumuLa) (Chinese).

## Privacy

Chat history (including encrypted reasoning fields), API Key, file backups, snapshots, model download records, browser recent visits and the UI language setting are stored only on the phone and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat). Phone control reads only visible screen nodes and every screen-changing action waits for your approval.
