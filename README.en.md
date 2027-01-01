# Zhangshang Agent v1.14.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content).

Talk to it like Doubao / WorkBuddy. It can read and write files you authorize on your phone, generate Word documents and web pages, run approved shell commands and scripts, download GGUF models for offline chat, and preview local HTML through the built-in server. With the **little fat fish / big fat fish** floating helper plus the accessibility service, **after you tap Allow it really taps controls, long-presses, types text, swipes, opens apps, switches recent apps and pulls down notifications** — then reads the screen or waits to verify. **Every screen-changing action goes through your approval first.**

## What's new in v1.14.0 (current) · real phone control: tap · long-press · type · swipe · recents

Version `1.14.0` (versionCode 20), same signing key as v1.0–v1.13.1, in-place upgrade with data kept. This release answers “add the ability to click things and really control the phone”: the AI no longer just chats, reads the screen or pretends to tap — **it performs real actions after the user approves**, then verifies with `phone_screen` / `phone_wait`.

### New & upgraded tools

- **Read screen (read-only, no approval)**: `phone_screen` returns the current app, screen size and up to 120 visible nodes (`#index`, `[clickable][input][checked][focused][disabled][password][long-clickable]`, center coordinates and bounds); `phone_wait` waits by seconds, text or foreground app and returns a normal timeout message.
- **Tap `phone_tap`**: by `text` (ignores case, spaces, hyphens, dashes and full/half-width differences), `index` or `x+y`; uses accessibility `ACTION_CLICK` first and falls back to gesture coordinates.
- **Long-press `phone_long_press`**: by `index / text / x+y`, duration 300–3000 ms (default 650 ms).
- **Type text `phone_input`**: `value` is the text; targets the focused/first input or use `index` / `hint`; `append=true` appends, `submit=true` submits (Android 11+ uses `ACTION_IME_ENTER`; older versions return a clear hint); falls back to clipboard paste if `ACTION_SET_TEXT` fails; refuses password fields.
- **Swipe `phone_swipe`**: `direction` or exact `x1/y1/x2/y2`, `duration` 50–3000 ms, `times` 1–10.
- **Apps & navigation**: `phone_open_app` (waits until the target is foreground), `phone_back`, `phone_home`, `phone_recents`, `phone_notifications`.
- **Approval everywhere**: only `phone_status / phone_screen / phone_wait` are read-only; every screen-changing or typing action asks first via the chat card, the fish floating panel or the notification, and any Allow / Reject resolves all of them.
- **Works without the fish overlay**: if the AI just read another app and the approval card is in Chat, tapping Allow automatically brings that app back to the foreground, refreshes nodes and performs the action — never tapping chat history by mistake.
- **New built-in Skill “Phone control”** (`sk_phone_control`), plus updates to the auto-watch-videos Skill and system prompt.

### Bugs found and fixed this round

| # | Issue | Fix | Verified |
|---|---|---|---|
| 1 | Could not tap `Wi-Fi` in system Settings (screen shows `Wi‑Fi` with U+2011 non-breaking hyphen) | Added `normKey()`: NFKC + strip spaces / hyphens / dashes / underscores | `t11tap` really opened the Wi‑Fi settings page |
| 2 | Without overlay, after Allow the tap still missed the app's controls | `prepareForAction()` restores the last screen package, refreshes nodes; `locateByText` searches target app / last nodes / other windows and supports background `ACTION_CLICK` | Final build with overlay stopped: Allow switched back to Settings and opened Wi‑Fi settings |
| 3 | New approval card at the bottom was hidden behind the input bar, hiding Allow | `scrollToBottom()` now registers an `OnGlobalLayoutListener` and re-scrolls after 120 ms when the new card is laid out | Final build: full card and Allow button visible without manual scrolling |
| 4 | Typing / appending / submitting compatibility | `ACTION_SET_TEXT` + clipboard `ACTION_PASTE` fallback, auto focus, input targeting, password check, `append` / `submit` | `t11input`: typed `bluetooth`, appended ` x` → field shows `bluetooth x` |
| 5 | Missing English labels and outdated Settings copy | `Lang.java` adds the new tool labels and two paragraphs; Settings subtitle updated with a new “Real control” paragraph | Source strings cross-checked with Lang keys; Settings screenshot confirmed |

### Emulator verification (Android 7.0 API 24 x86_64 · 540×960)

- `t11tap` text `Wi-Fi` → opened `WifiSettingsActivity`; `t11index` tapped node #6 → `method:"accessibility"`; `t11coord` (134,254) → `method:"gesture"`, dump confirms Wi‑Fi settings.
- `t11input`: tapped Search settings → typed `bluetooth` → appended ` x` → input text `bluetooth x` (9→11 chars).
- `t11long`: long-pressed `bluetooth` → `method:"accessibility"`, nodes 3→14.
- `t11swipe`: swipe up + exact coordinates → Wi‑Fi row y 254→164; second swipe put Display on top, nodes 15→31→33.
- `t11recents`: recents ×2 → home → notifications → screen dump: all ok, read System UI shade/quick settings with 66 nodes.
- `t11wait`: timed wait / text timeout / open Settings / wait for Settings foreground 1.4 s / `phone_status`: passed; timeout is a normal message, not an error.
- `t11bad`: tapping missing text returns a clear JSON error asking to call `phone_screen` first — no crash, no wrong tap.
- No-overlay path: final build `t11tap` allowed in Chat → auto-switched back to Settings → really opened Wi‑Fi settings; approval card auto-scrolled to the bottom.
- Full records (13 checks, 5 fixes, limitations): [v1.14.0 test report](https://aka.doubaocdn.com/s/kwQA2fprxF) (Chinese).

### Honest notes / limitations

- Verified on the Android 7.0 (API 24) x86_64 emulator only; not on physical phones / Android 8–15. Vendor ROMs (MIUI / HyperOS / HarmonyOS etc.) may add restrictions for background pop-ups, accessibility or clipboard — grant permissions as prompted on first use.
- Control tests were driven by a local mock LLM; no real API key was used. Whether a real model calls these tools correctly depends on the model's tool-calling ability.
- `phone_input` `submit` uses `ACTION_IME_ENTER` on Android 11+ and returns a clear hint on Android 7–10; password / verification-code fields are refused.
- Long-press and notifications were verified on API 24 emulator for action success and UI change; other apps / vendor notification shades and long-press menus may differ in node count.
- Older model / API / file / browser features were not all re-run this round; v1.13.1 conclusions still apply. Real online APIs are still verified with mocks and a test key, not a paid key.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.14.0 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.14.0.apk](https://aka.doubaocdn.com/s/Dlg9Uoplhp)** | Installer (8,556,184 bytes ≈ 8.2 MB), Android 7.0+, install directly (CDN link) |
| [Zhangshang-Agent-v1.14.0-source.zip](https://aka.doubaocdn.com/s/czO9mAUgvE) | Full source + b6000 native inference library + resources + signing key + mocks (3,421,853 bytes ≈ 3.3 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/WHKcUMSgKY) | Real-control notes + fix list + screenshots; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/sUwneB1C7p) | Every feature, screen and configuration detail (includes the v1.14.0 chapter) |
| [Test report (Chinese) · 掌上Agent-v1.14.0-测试报告.md](https://aka.doubaocdn.com/s/kwQA2fprxF) | 9 control scenarios + final-build retests, 5 fixes and limitations |

- Version `1.14.0` (versionCode 20) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK: 8,556,184 bytes · SHA-256 `6756234a527668b97344fbbcd17125dcb3e6bc2049bf413736f52be0982d6a96`
- Source zip: 3,421,853 bytes · SHA-256 `aa1794fc704e619bcd6a49100ccab8af0bfc60ffe61466fdd91e3448b7402083`
- The GitHub Actions Release APK is built from the same v1.14.0 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file actually downloaded.
- Same signing key as v1.0–v1.13.1, so it upgrades in place and keeps your data.

### Install steps

1. Download `掌上Agent-v1.14.0.apk` and install it; allow “Install unknown apps” if prompted. Old installs can be updated in place.
2. Open the app → Settings → Phone control: turn on **Little / Big Fat Fish overlay** (allow “Display over other apps”) and **Accessibility service** (find “掌上Agent” in system accessibility settings). Chat approval also works without the overlay, but the overlay lets you approve right over the target app.
3. Go back to Chat and try: “Open Settings, find Wi‑Fi and tap it”, “Type bluetooth in the Settings search box and append x”, or “Open Douyin and watch 3 videos”. The AI reads the screen first, asks for approval, then performs the action and verifies.
4. Settings → Model service works as before (Doubao · Volcengine Ark, Tencent Cloud Token Plan, DeepSeek, Qwen, Kimi, SiliconFlow, Zhipu, Qiniu, OpenAI, Custom), or download GGUF local models on the Models tab; Settings → Language switches Chinese / English.

## Main features

- **Real phone control (v1.14.0)**: read screen, tap text / node index / coordinates, long-press, type text with append / submit, swipe, open apps, Back / Home / Recents / Notifications — every screen-changing action asks first.
- **Approval everywhere (v1.11.2)**: chat card / fish floating panel / notification share one approval center; auto panel in other apps or auto-switch back to target app; orange “!” badge, Allow / Reject, processing state and cleanup on stop.
- **Little / big fat fish floating helper (v1.9.x)**: `FatFishView.java` draws an original blue fish with native Canvas; light panel with style switch, drag-snap, green watch-videos progress ring, approval card and close; foreground service keeps tasks alive after swiping the app away.
- **Official API presets (v1.13.x)**: Doubao · Volcengine Ark and Tencent Cloud Token Plan (WorkBuddy upstream), with model fetching (non-chat models filtered), connection test, three thinking modes, always-thinking protection, `reasoning_content` / `encrypted_content` replay.
- **Control Center (v1.12.0)**: 8-layer self-check, redacted diagnostics, full / config snapshots, auto snapshots before changes, one-tap restore with pre-restore backup, 5 built-in presets, custom presets & rules, recent-action audit.
- **Chinese / English UI (since v1.10.0)**: switch in Settings → Language; v1.14.0 adds the new tool labels and explanations.
- **Every change asks first / undo anytime**: writes, deletes, moves, folders and Word generation show an approval card with diff; automatic backups undo in one tap; `run_shell` commands / scripts also ask first.
- **100% native Android**: Java + system widgets; WebView only renders workspace `.html` previews and the Browser tab content.
- **Experts & Skills**: 8 built-in experts + Skill packs (including “Phone control” and “Watch videos”), with custom Skills persisted.
- **Local GGUF hub + offline chat on the home screen**: llama.cpp b6000 (x86_64 + arm64-v8a), curated models + Hugging Face search + resumable downloads.
- **Built-in browser / HTTP server / HTML preview / app_control**: see the full manual.

## What's in this repository

- `README.md` (Chinese) / `README.en.md` (English): intro + downloads; full manual: [README-掌上Agent.md](https://aka.doubaocdn.com/s/sUwneB1C7p)
- `.github/workflows/build-apk.yml`: downloads and verifies the v1.14.0 source package → builds the APK → publishes a GitHub Release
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
./build.sh            # outputs ../掌上Agent-v1.14.0.apk
```

- Native inference libraries and launcher icons ship inside the source package; no NDK needed for Java / resource changes.
- Local mock: `python3 test/mock_llm_v1140.py 8768` (v1.14.0 phone-control mock: `t11tap / t11index / t11coord / t11input / t11long / t11swipe / t11recents / t11wait / t11bad`; key `test-key-ok`). Use `http://10.0.2.2:8768/v1` and model `mock` in app settings.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations

- v1.14.0 control was verified only on the Android 7.0 API 24 x86_64 emulator; not on ARM physical devices or Android 8–15. Vendor ROM restrictions (background pop-ups, accessibility, clipboard) were not device-tested.
- Control tests were driven by a local mock LLM, not a real API key; real model tool-calling ability may vary.
- Password / verification-code typing is refused; `submit` returns a clear hint on Android 7–10; long-press menus and notification shades differ across apps and vendors.
- Official presets use API keys, **not account login**. Personal Doubao / WorkBuddy accounts do not expose an official model API.
- Older v1.13.x model / API / file / browser features were not all re-run this round; v1.13.1 conclusions still apply.
- More details: [user manual](https://aka.doubaocdn.com/s/sUwneB1C7p) (Chinese); test records: [v1.14.0 test report](https://aka.doubaocdn.com/s/kwQA2fprxF) (Chinese).

## Privacy

Chat history (including encrypted reasoning fields), API Key, file backups, snapshots, model download records, browser recent visits and the UI language setting are stored only on the phone and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat). Phone control reads only visible screen nodes and every screen-changing action waits for your approval.
