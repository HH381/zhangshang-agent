# Zhangshang Agent v1.4.1

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets, no WebView)

Talk to it like Doubao / WorkBuddy, and it can read and write files you authorize on your phone, generate Word documents and web pages; with the floating ball at the screen edge plus the accessibility service, one sentence like "open Douyin and watch 5 videos" gets it done. **Every change goes through your approval first.**

- **100% native Android**: the whole UI is built with Java + Android system widgets; no WebView, no HTML pages loaded.
- **Every change asks you first**: writing, overwriting, deleting, moving, creating folders and generating Word docs all show an approval card with a diff preview; nothing is written until you tap "Allow"; rejecting changes nothing.
- **Undo anytime**: automatic backup before every change; undo in one tap from the tool card or File → Recent changes.
- **Experts & Skills**: 8 built-in experts (General / Writing / Coding / Study Tutor / Document Organizer / Translation / Data Analysis / Life Planning) + 7 built-in Skills; toggle them, inspect steps, or create your own Skills.
- **Floating ball · Phone control**: a draggable "掌" floating ball rests at the screen edge; tap it to open a control panel (Back to chat / Watch ×3 / Watch ×5 / Stop task / Close floating ball). With the accessibility service, the AI can run approved commands: open apps, read the screen, tap, swipe, back, home, and auto-swipe videos.
- **Keeps running when swiped away**: the floating ball runs in a foreground service (START_STICKY + `stopWithTask=false` + `onTaskRemoved` fallback), the accessibility service shares the same process, and the watch-videos task runs on its own thread.
- **Model hub + offline chat**: browse ModelScope / Hugging Face / Ollama GGUF models in the app with resumable downloads; a built-in llama.cpp engine (x86_64 + arm64-v8a) lets you chat offline on the phone CPU once a model is downloaded.
- **Privacy stays on device**: no storage permission is requested — the app can only access folders you pick via the system folder picker. Chats, API Keys, backups and models stay on your phone.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | The repo's Releases page: APK and full source package built in the cloud by GitHub Actions — one click to download |
| ⬇️ **[Zhangshang-Agent-v1.4.1.apk](https://aka.doubaocdn.com/s/AUQ5sjoCiR)** | Installer (6.5 MB), Android 7.0+, install directly (backup CDN link) |
| [Zhangshang-Agent-v1.4.1-source.zip](https://aka.doubaocdn.com/s/lSWfUX8M30) | Full source + native inference library `libzsllama.so` + resources + signing key (2.5 MB) |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/INJKFx2872) | Every feature, screen and configuration detail |
| [Test report (Chinese) · 掌上Agent-测试报告.md](https://aka.doubaocdn.com/s/PpsiqTlWoJ) | Android 9 emulator test records and the list of 12 fixes |

- Version `1.4.1` (versionCode 6) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK size: 6,814,949 bytes · SHA-256: `ce4c74ccad692064e84391b5c4ead27aab3a8f41a99c5bc8a94abdf4ba17bdc3`
- Same signing key as v1.4.0, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Tap the link above to download `掌上Agent-v1.4.1.apk`, then tap it from the notification bar or a file manager. On first install, allow "Install unknown apps" when prompted.
2. Open the app → "Settings" (bottom-right) → "Model service": pick a provider, fill in your API Key and model name (e.g. `deepseek-chat`), tap "Test connection" → "Save".
3. Alternatively, download a GGUF model on the "Models" tab and chat offline in "Local chat" (no internet, no API Key needed).

### Enable phone control (optional)

1. Settings → "Phone control (overlay · accessibility)" → tap **On** next to "Floating ball control panel" and grant "Display over other apps".
2. Tap **Go enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and just say what you need, e.g. "open Douyin and watch 5 videos". Before any `phone_*` tool call the AI shows an approval card; the phone is only operated after you tap "Allow".

## What's fixed in v1.4.1 (12 fixes)

1. **The notification disappears immediately when the floating ball is closed**: `onDestroy` now calls `stopForeground(true)` + `NotificationManager.cancel(1001)`.
2. **Interrupted watch-videos tasks no longer report "Completed" falsely**: if accessibility is turned off or a swipe fails mid-task, it stops honestly and shows "Aborted: … (N done)".
3. **The "Stop task" notification action only appears while watching**: when idle the notification only has "Close floating ball".
4. **Settings refresh instantly and no longer jump back to the top**: switching experts, toggling the floating ball, accessibility connecting/disconnecting all update the cards immediately and keep the scroll position.
5. **Double-tapping "Watch videos" only runs one task**: the slot is claimed synchronously on the calling thread; a second tap says a task is already running.
6. **App names are no longer confused**: "QQ Music", "WeRead" and "Douyin Lite" are no longer mistaken for QQ / WeChat / Douyin; the approval card title uses the resolved app name.
7. The other 6 fixes: no more false "enabled" state when the overlay window is blocked by the system, no stale counters after a failed watch task, no leftover result in the panel after reopening the floating ball, `openApp` failure state cleanup, etc.; see the [test report](https://aka.doubaocdn.com/s/PpsiqTlWoJ) (Chinese) for the full list.

## What's in this repository

- `README.md` (中文) / `README.en.md` (English): project intro + download links
- `.github/workflows/build-apk.yml`: GitHub Actions workflow — downloads and verifies the v1.4.1 source package in the cloud → builds the APK → uploads the artifact → publishes automatically to Releases (can also be run manually from the Actions tab via `workflow_dispatch`)
- `docs/CHANGELOG.md`: version history (Chinese)
- `scripts/get_source.sh`: one command to download, verify and unzip the full source package (including native inference libraries, resources and keystore)
- `.gitignore`: build output ignore rules

> Note: the current GitHub connector can only write text files, not binary files (APK, `libzsllama.so`, launcher icon PNGs, keystore), so building the phone installer is done in the cloud by GitHub Actions and the result is published on the Releases page of this repository.

## Build from source

Requires JDK 17, Android SDK (android-34, build-tools 34.0.0) and `curl` / `unzip`; no Gradle needed:

```bash
# 1. Fetch the full source package (verifies SHA-256 and extracts to ./zhangshang-agent/)
bash scripts/get_source.sh
# 2. Edit JAVA_HOME, SDK paths and signing keystore path/password at the top of build.sh
cd zhangshang-agent
./build.sh            # outputs ../掌上Agent-v1.4.1.apk
```

- The native inference libraries `jniLibs/x86_64|arm64-v8a/libzsllama.so` and launcher icons ship inside the source package; no NDK needed for Java / resource changes.
- To rebuild llama.cpp, see `jni/build_native.sh` (NDK r26d + llama.cpp b4500 source).
- Local mock: `python3 test/mock_llm.py 8765` starts a mock OpenAI service; set the API base to `http://10.0.2.2:8765/v1` in the app settings.
- The signing key is only for same-author in-place upgrades. If you redistribute or publish, use your own keystore and never publish your signing key.

## Project layout

```
zhangshang-agent/
├── AndroidManifest.xml
├── build.sh                 # Gradle-free build: aapt2 → javac → d8 → zipalign → apksigner
├── jni/                     # JNI wrapper + llama.cpp cross-compile script
├── jniLibs/                 # Prebuilt native inference libraries (in the source package)
├── res/                     # Vector icons and theme
├── java/com/zhangshang/agent/
│   ├── MainActivity.java    # Main UI: chat / files / models / settings, approval cards, diff, history
│   ├── Agent.java           # Agent loop: streaming chat, tool calls, approval gate, cancel
│   ├── Tools.java / FsBridge.java / SafStore.java / DocxWriter.java
│   ├── Skills.java / SkillsPanel.java      # Experts & Skills system
│   ├── PhoneBridge.java / AgentAccessibilityService.java / OverlayService.java  # Phone control & floating ball
│   ├── ModelHub.java / LocalChat.java / LocalLlama.java  # Model hub & on-device inference
│   └── NetClient.java / MarkdownView.java / Data.java / Ui.java …
├── test/mock_llm.py         # Local mock OpenAI service (SSE + reasoning + tool_calls)
└── keystore/                # Signing key (in the source package — keep it private)
```

## Known limitations

- Online chat requires your own model API Key that supports function calling; the app will tell you if the model doesn't support tool calls.
- Local chat is plain-text only and doesn't call file tools; local inference is CPU-only, text GGUF models only, 2048 context, max 256 tokens per turn, last 4 turns kept; very slow under the TCG emulator, speed not measured on ARM devices.
- Auto watch-videos only swipes at a fixed interval; it doesn't understand video content, like or comment; the target app must be in the foreground with the screen on; `count` 1–50, `seconds` 3–30.
- Floating panel "Watch ×3 / ×5" swipes the current screen once every 6 seconds; it doesn't switch apps and doesn't use the model.
- Overlay and accessibility must be enabled manually; OEM ROMs (MIUI / HyperOS / HarmonyOS / ColorOS, etc.) may impose extra background limits. This build was only tested on an Android 9 (API 28) x86_64 emulator — not on OEM devices.
- `phone_screen` sends the visible text on the current screen to the online model API you configured; don't use it on password, payment or verification-code screens. The accessibility service does not listen to key presses, collect input or access the network.
- For more details see the [user manual](https://aka.doubaocdn.com/s/INJKFx2872) (Chinese), section 9 "Known limitations".

## Privacy

Chat history, API Key, file backups and model download records are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
