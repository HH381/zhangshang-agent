# Zhangshang Agent v1.5.0

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets, no WebView)

Talk to it like Doubao / WorkBuddy, and it can read and write files you authorize on your phone, generate Word documents and web pages; with the floating ball at the screen edge plus the accessibility service, one sentence like "open Douyin and watch 5 videos" gets it done. **Every change goes through your approval first.**

- **100% native Android**: the whole UI is built with Java + Android system widgets; no WebView, no HTML pages loaded.
- **Every change asks you first**: writing, overwriting, deleting, moving, creating folders and generating Word docs all show an approval card with a diff preview; nothing is written until you tap "Allow"; rejecting changes nothing.
- **Undo anytime**: automatic backup before every change; undo in one tap from the tool card or File → Recent changes.
- **Experts & Skills**: 8 built-in experts (General / Writing / Coding / Study Tutor / Document Organizer / Translation / Data Analysis / Life Planning) + 7 built-in Skills; toggle them, inspect steps, or create your own Skills.
- **Floating ball · Phone control**: a draggable "掌" floating ball rests at the screen edge; tap it to open a control panel (Back to chat / Watch ×3 / Watch ×5 / Stop task / Close floating ball). With the accessibility service, the AI can run approved commands: open apps, read the screen, tap, swipe, back, home, and auto-swipe videos.
- **Keeps running when swiped away**: the floating ball runs in a foreground service (START_STICKY + `stopWithTask=false` + `onTaskRemoved` fallback), the accessibility service shares the same process, and the watch-videos task runs on its own thread.
- **Model hub + local models in the chat home**: browse ModelScope / Hugging Face / Ollama GGUF models in the app with resumable downloads; a built-in llama.cpp engine (x86_64 + arm64-v8a) runs them on the phone CPU. Downloaded models show up under the "Model" pill at the top of the Chat tab — open "Choose chat model" to switch between the online API and an offline local model in one tap, then chat right on the main chat screen with no internet and no API Key.
- **Privacy stays on device**: no storage permission is requested — the app can only access folders you pick via the system folder picker. Chats, API Keys, backups and models stay on your phone.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | The repo's Releases page: APK and full source package built in the cloud by GitHub Actions — one click to download |
| ⬇️ **[Zhangshang-Agent-v1.5.0.apk](https://aka.doubaocdn.com/s/fMzOyDM1fr)** | Installer (6.5 MB), Android 7.0+, install directly (backup CDN link) |
| [Zhangshang-Agent-v1.5.0-source.zip](https://aka.doubaocdn.com/s/fF1F3Hg2e5) | Full source + native inference library `libzsllama.so` + resources + signing key (2.5 MB) |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/7szDqQKNNl) | Every feature, screen and configuration detail |
| [Test report (Chinese) · 掌上Agent-测试报告.md](https://aka.doubaocdn.com/s/jyyLKe2L7n) | Android 9 emulator test records (T00–T13) and the fix list |

- Version `1.5.0` (versionCode 7) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK size: 6,823,141 bytes · SHA-256: `e9f7bfbf5a502f4c939d2dbe4fa4c00be27b0d57cc6054d824cf80f354f752f0`
- Same signing key as v1.4.x, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Tap the link above to download `掌上Agent-v1.5.0.apk`, then tap it from the notification bar or a file manager. On first install, allow "Install unknown apps" when prompted.
2. Open the app → "Settings" (bottom-right) → "Model service": pick a provider, fill in your API Key and model name (e.g. `deepseek-chat`), tap "Test connection" → "Save".
3. To chat offline on the home screen: download a GGUF chat model (e.g. `qwen2.5-0.5b-instruct`) on the "Models" tab, go back to the Chat tab, tap the "Model" pill at the top and pick it (or tap "Use in chat" on the downloaded card). Messages are then answered on-device — no internet, no API Key. The old "Local chat" bottom sheet is still there.

### Enable phone control (optional)

1. Settings → "Phone control (overlay · accessibility)" → tap **On** next to "Floating ball control panel" and grant "Display over other apps".
2. Tap **Go enable** next to "Accessibility service" → turn on "掌上Agent" in the system accessibility list.
3. Go back to the chat tab and just say what you need, e.g. "open Douyin and watch 5 videos". Before any `phone_*` tool call the AI shows an approval card; the phone is only operated after you tap "Allow".

## What's new & fixed in v1.5.0

### New: local models right on the Chat home

1. **"Model" pill**: the top of the Chat tab now has three horizontally scrollable pills — Model / Expert / Skills. Online shows "模型 · deepseek-chat"; a local model shows a bold outlined "本地 · qwen2.5-0.5b". Tapping opens the "Choose chat model" sheet: a local-model section (chat models only, embedding models filtered out, with an empty state "Go to Model hub →") plus the online API section — one tap switches.
2. **Streaming local chat on the home screen**: with a local model selected the welcome screen says "本地模型离线对话，不联网也能聊" and offers 4 local text prompts; sending runs llama.cpp on the phone CPU with streaming output (~80 ms throttle), saves to the chat history on disk, and can be stopped with ■ at any time. While generating you cannot switch models, create, switch or delete chats.
3. **Model hub entry**: downloaded cards get a black "在对话中使用" (Use in chat) button + green "已完成" + outlined "本地对话"; the model detail sheet's done button is "在对话中使用（离线）". Deleting the currently selected local model clears the selection and falls back to the online model.
4. **Shared engine**: new `LocalEngine` (app-wide single-thread queue + single-model cache), `LocalAgent` (home local runner: expert role in the system prompt with tool-only lines filtered out, last 10 history entries, at most 512 new tokens), `ChatModelSheet` (chat model chooser); `LocalChat` was refactored onto the shared `LocalEngine`.

### Fixed (3 issues)

1. **Blank reply after the app is killed mid-generation**: `Data.Msg.toJson()` did not save `streaming` → now a restart shows "回复被中断（应用已重启），可点击重试。" with a Retry button; partial content is kept and marked stopped.
2. **Long local model names pushed the "Skills" pill off screen**: `localChipName()` trims at `-instruct` (e.g. `qwen2.5-0.5b`).
3. **Closing the local-chat sheet could stop a home-screen task after the engine became shared**: `inNative` now guards the engine stop to the caller's own run only.

> Emulator results: in-place upgrade keeps data, full local reply "OK" on the home screen, offline reply "YES" in airplane mode, kill -9 mid-generation → interrupted/retry card, retry then stop, switch back to online (mock) reply "连接成功", local-chat sheet regression. Not re-tested: the detail sheet's "在对话中使用（离线）" entry (ModelScope file-list TLS error on the emulator) and falling back to online after deleting the selected model (code review only). Full records: [test report](https://aka.doubaocdn.com/s/jyyLKe2L7n) (Chinese).

## What's in this repository

- `README.md` (中文) / `README.en.md` (English): project intro + download links
- `.github/workflows/build-apk.yml`: GitHub Actions workflow — downloads and verifies the v1.5.0 source package in the cloud → builds the APK → uploads the artifact → publishes automatically to Releases (can also be run manually from the Actions tab via `workflow_dispatch`)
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
./build.sh            # outputs ../掌上Agent-v1.5.0.apk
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
│   ├── MainActivity.java    # Main UI: chat / files / models / settings, approval cards, diff, history, Model / Expert / Skills pills
│   ├── Agent.java           # Agent loop: streaming chat, tool calls, approval gate, cancel
│   ├── Tools.java / FsBridge.java / SafStore.java / DocxWriter.java
│   ├── Skills.java / SkillsPanel.java      # Experts & Skills system
│   ├── PhoneBridge.java / AgentAccessibilityService.java / OverlayService.java  # Phone control & floating ball
│   ├── ModelHub.java / ChatModelSheet.java / LocalEngine.java / LocalAgent.java / LocalChat.java / LocalLlama.java  # Model hub, chat model chooser & on-device inference
│   └── NetClient.java / MarkdownView.java / Data.java / Ui.java …
├── test/mock_llm.py         # Local mock OpenAI service (SSE + reasoning + tool_calls)
└── keystore/                # Signing key (in the source package — keep it private)
```

## Known limitations

- Online chat requires your own model API Key that supports function calling; the app will tell you if the model doesn't support tool calls.
- Home-screen local models do plain-text chat only and don't call file / phone-control tools; the current expert's role prompt applies, but Skill steps that need tools won't run. Local inference is CPU-only, text GGUF models only, 2048 context, max 512 tokens per turn, last 10 history entries kept; extremely slow under the TCG emulator (a 0.5B model took tens of seconds to 10+ minutes per turn), speed not measured on ARM devices.
- Auto watch-videos only swipes at a fixed interval; it doesn't understand video content, like or comment; the target app must be in the foreground with the screen on; `count` 1–50, `seconds` 3–30.
- Floating panel "Watch ×3 / ×5" swipes the current screen once every 6 seconds; it doesn't switch apps and doesn't use the model.
- Overlay and accessibility must be enabled manually; OEM ROMs (MIUI / HyperOS / HarmonyOS / ColorOS, etc.) may impose extra background limits. This build was only tested on an Android 9 (API 28) x86_64 emulator — not on OEM devices.
- `phone_screen` sends the visible text on the current screen to the online model API you configured; don't use it on password, payment or verification-code screens. The accessibility service does not listen to key presses, collect input or access the network.
- For more details see the [user manual](https://aka.doubaocdn.com/s/7szDqQKNNl) (Chinese), section 9 "Known limitations".

## Privacy

Chat history, API Key, file backups and model download records are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
