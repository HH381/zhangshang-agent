# Zhangshang Agent v1.13.1

**English** | [中文](README.md)

> An Android AI agent that gets things done · 100% native Android (Java + system widgets; WebView is used only for HTML preview and the built-in browser's web content).

Talk to it like Doubao / WorkBuddy. It can read and write files you authorize on your phone, generate Word documents and web pages, run approved shell commands and scripts, download GGUF models for offline chat, and preview local HTML through the built-in server. With the **little fat fish / big fat fish** floating helper plus the accessibility service, it can also handle phone tasks like "open Douyin and watch 5 videos". **Every change goes through your approval first.**

## What's new in v1.13.1 (current) · audit & fixes for the v1.13.0 update

Version `1.13.1` (versionCode 19), same signing key as v1.0–v1.13.0, in-place upgrade with data kept. This release audits the official API presets added in v1.13.0 (**Doubao · Volcengine Ark** and **Tencent Cloud Token Plan · WorkBuddy upstream**), reproduces the issues on the original v1.13.0 build, then verifies on v1.13.1. **8 issues were found and fixed; 1 item was reviewed and confirmed already correct.**

- **High priority**
  1. **Ark always-thinking model IDs did not match**: the real IDs use hyphens (`glm-5-4-261123`, `glm-5-3-flash-260828`), while v1.13.0 checked dotted names; choosing Off still sent `thinking.type=disabled`, which the official API rejects with 400. IDs are now normalized (`.` / `_` → `-`), Ark matches `glm-5-4`, `glm-5-3-flash`, `kimi-k3`, `kimi-k2-8`, and always-thinking models skip `thinking` in all three modes. Reproduced `thinking=disabled` on v1.13.0; v1.13.1 returns `thinking=none` for both GLM IDs.
  2. **Token Plan always-thinking protection**: added `kimi-k2.8-preview` and `minimax-m3.1-flash`; `glm-5.4` / `glm-5.3` series match by prefix. Verified that `minimax-m3.1-flash` Off, `kimi-k3.1-pro` Off and `glm-5.4` On send no `thinking` field.
  3. **Reasoning replay completed**: Token Plan's Kimi series (including preset `kimi-k3.1-pro`) did not replay `reasoning_content` at all; now `kimi-*` replays it as required, while GLM / MiniMax / DeepSeek still follow their official no-replay rules. Ark now replays `glm-5-` and `kimi-` (including `glm-5-2-260617`). Verified with `KIMI_HISTORY_OK` and `GLM52_HISTORY_OK`.
  4. **Kimi K3 connection test**: Kimi K3 models on TokenHub / Kimi official endpoints require `max_completion_tokens`; now only Token Plan / Kimi official endpoints send `max_completion_tokens: 16`, while Ark and other models keep `max_tokens: 16`. Connection test passes.
- **Medium priority**
  5. **Ark `/models` now filters non-chat models**: image / video / 3D / audio / embedding models are filtered by `domain` / `output_modalities`; a mock returning 6 entries shows only 4 chat models. OpenAI-compatible endpoints without these metadata fields are unaffected.
  6. **Stale network responses no longer leak across providers**: switching providers invalidates in-flight fetch / test-connection callbacks, and callbacks verify provider / Base URL / Key (plus model for connection tests); mismatches are dropped with a message. Verified with a 25-second slow key: no stale picker, no stale success, buttons not stuck, key cleared.
- **Robustness details**: invalid `thinkingMode` falls back to `auto`; TokenHub detection covers `.com/.cn` and `intl` backup domains; the Ark console link uses the official `…/apiKey` spelling; `testConnection` now copies `thinkingMode`.
- **Reviewed, no change**: non-stream JSON fallback preserves and replays `encrypted_content` (`NONSTREAM_HISTORY_OK`); non-string `encrypted_content` is ignored without crashing (`BAD_ENC_IGNORED_OK`).
- **Tested**: Android 7.0 API 24 x86_64 emulator, 16 records; final build smoke passed (`hy4` returns `THINK_OK|thinking=disabled`; Settings shows `v1.13.1 · 原生 Android`). Full report: [v1.13.1 test report](https://aka.doubaocdn.com/s/svIwr0FqaA) (Chinese).
- **Honest notes**: official endpoints were verified with local mocks and `test-key-ok` / `test-key-slow`, not a paid official key. Conclusions for the listed model IDs come from official docs and code review, with mocks verifying the fields the app actually sends. This round focused on the v1.13.0 update paths and did not re-run all 15 checks from v1.13.0. The emulator sandbox proxy causes SSL certificate errors for external HTTPS in the built-in browser (environment issue). **Official presets use API keys — not personal Doubao / WorkBuddy account login.**

## v1.13.0 recap · official API presets

- Two compliant **official API presets**: **Doubao · Volcengine Ark** (`https://ark.cn-beijing.volces.com/api/v3`; candidates `doubao-seed-2-2-turbo-261215` / `doubao-seed-2-1-pro-260915` / `doubao-seed-2-1-lite-260915` / `doubao-seed-evolving`) and **Tencent Cloud Token Plan (WorkBuddy upstream)** (`https://tokenhub.tencentmaas.com/plan/v3`; candidates `hy4` / `hy4-flash` / `minimax-m4` / `glm-5.4` / `kimi-k3.1-pro` / `deepseek/deepseek-flash`).
- Preset cards are labeled "Official API access (not account login)" and link to the official console. Fetch models, test connection, candidate chips / manual IDs, three thinking modes, `stream_options.include_usage`, and `encrypted_content` / `reasoning_content` replay are supported.
- v1.13.1 fixes the Ark console URL to `https://ark.volcengine.com/region:cn-beijing/apiKey`; the Tencent console URL is `https://console.cloud.tencent.com/tokenhub/apikey`.

## Download & install

| File | Notes |
| --- | --- |
| ⬇️ **[GitHub Releases (recommended)](../../releases/latest)** | v1.13.1 APK and full source package built in the cloud by GitHub Actions |
| ⬇️ **[Zhangshang-Agent-v1.13.1.apk](https://aka.doubaocdn.com/s/3X3XOBWILH)** | Installer (8,543,896 bytes ≈ 8.1 MB), Android 7.0+, install directly (CDN link) |
| [Zhangshang-Agent-v1.13.1-source.zip](https://aka.doubaocdn.com/s/XRVvuauH9X) | Full source + b6000 native inference library + resources + signing key + mocks (3,400,202 bytes ≈ 3.2 MB) |
| [Download page (HTML, Chinese)](https://aka.doubaocdn.com/s/VIBjJZvRW4) | Audit/fix notes + screenshots; the QR code points here |
| [User manual (Chinese) · README-掌上Agent.md](https://aka.doubaocdn.com/s/Tb6lJ8mmDB) | Every feature, screen and configuration detail (includes the v1.13.1 chapter) |
| [Test report (Chinese) · 掌上Agent-v1.13.1-测试报告.md](https://aka.doubaocdn.com/s/svIwr0FqaA) | 16 audit checks, 8 fixes, before/after comparisons and limitations |

- Version `1.13.1` (versionCode 19) · Package `com.zhangshang.agent` · minSdk 24 / targetSdk 34 · arm64-v8a / x86_64
- APK: 8,543,896 bytes · SHA-256 `a620efa47fe0366fd4531d2471e443a9096234610bf576731a558a6756875359`
- Source zip: 3,400,202 bytes · SHA-256 `baa059bbc3e5a05d383b563dbe7da13b542e44bc071d7c1cf7f9c44173ab07a4`
- The GitHub Actions Release APK is built from the same v1.13.1 source package with the same signing certificate; ZIP timestamps may differ, so compare SHA-256 with the file actually downloaded.
- Same signing key as v1.0–v1.13.0, so it upgrades in place and keeps your data. Download links are CDN direct links; open an Issue if one expires.

### Install steps

1. Download `掌上Agent-v1.13.1.apk`, tap it from the notification bar or a file manager; allow "Install unknown apps" if prompted. Old installs can be updated in place.
2. Open the app → "Settings" → "Model service": choose **Doubao · Volcengine Ark** or **Tencent Token Plan (for WorkBuddy)**, tap "Get an API Key from the official console →" to create a key on the official site, and paste it back. DeepSeek / Qwen / Kimi / SiliconFlow / Zhipu / Qiniu / OpenAI / Custom remain available.
3. Tap **Test connection** → tap **Fetch available models** to search and pick from `/models` (Ark's image / embedding models are filtered automatically), or tap a candidate chip / type a model ID → **Save settings**.
4. Go back to Chat to use deep thinking (Auto / On / Off) and tools; scroll to the bottom of Settings → Language to switch between Chinese and English.

## Main features

- **Official API presets (v1.13.0, fixed in v1.13.1)**: Doubao · Volcengine Ark and Tencent Cloud Token Plan (WorkBuddy upstream), with model fetching (non-chat models filtered), connection test, three thinking modes, always-thinking protection, `reasoning_content` / `encrypted_content` replay, official console links, key clearing on provider switch and invalidation of in-flight requests.
- **Control Center (v1.12.0)**: 8-layer self-check, redacted diagnostics, full / config snapshots, auto snapshots before changes, one-tap restore with pre-restore backup, 5 built-in presets, custom presets & rules, recent-action audit; up to 20 snapshots.
- **Approval everywhere (v1.11.2)**: chat card / fish floating panel / notification shade share one approval center; auto-show panel in other apps; orange "!" badge, Allow / Reject, Processing state and cleanup on stop; automatic snapshot before approved changes.
- **Fetch and pick models (v1.11.0, keyboard fix in v1.13.0, non-chat filter in v1.13.1)**: pulls `/models`, native bottom sheet with live search, current model marked "In use", tap to use and save; tolerant Base URL handling and clear error messages.
- **Chinese / English UI (v1.10.0, refined in v1.13.0)**: switch in Settings → Language; covers bars, dialogs, preset descriptions, approval cards, Control Center, chat stats and thinking headers.
- **Little / big fat fish floating helper**: `FatFishView.java` draws everything from scratch with native Canvas on a 60dp white circle; restrained light panel with style switch, drag-snap, green watch-videos progress ring, approval card and close actions.
- **Phone control + survives swiping away**: foreground service (START_STICKY + `stopWithTask=false` + `onTaskRemoved` fallback) with the accessibility service in the same process; approved commands open apps, read the screen, tap, swipe, back, home and auto-swipe videos.
- **Every change asks first / undo anytime**: writes, deletes, moves, folders and Word generation show an approval card with diff; automatic backups undo in one tap.
- **100% native Android**: Java + system widgets; WebView only renders workspace `.html` previews and the Browser tab content.
- **Experts & Skills**: 8 built-in experts + Skill packs, with custom Skills persisted.
- **Local GGUF hub + offline chat on the home screen**: llama.cpp b6000 (x86_64 + arm64-v8a), curated models + Hugging Face search + resumable downloads; "Use in chat" switches the home chat to offline inference; deleted models are released and verified before removal.
- **Built-in browser / HTTP server / HTML preview / run_shell / app_control**: see the full manual.

## What's in this repository

- `README.md` (Chinese) / `README.en.md` (English): intro + downloads; full manual: [README-掌上Agent.md](https://aka.doubaocdn.com/s/Tb6lJ8mmDB)
- `.github/workflows/build-apk.yml`: downloads and verifies the v1.13.1 source package → builds the APK → publishes a GitHub Release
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
./build.sh            # outputs ../掌上Agent-v1.13.1.apk
```

- Native inference libraries and launcher icons ship inside the source package; no NDK needed for Java / resource changes. Rebuilding llama.cpp: `jni/build_native.sh` (NDK r26d + llama.cpp b6000 source).
- Local mocks: `python3 test/mock_llm_v1131.py 8765` (v1.13.1 audit mock: `/ark/v3`, `/plan/v3`, non-stream fallback, slow key `test-key-slow`, non-chat model filtering, GLM-5.2 / Kimi replay probes; key `test-key-ok`). The v1.13.0 mock `test/mock_llm_v1130.py` and old regression mock `test/mock_llm_v1112.py 8766` are still included. Use `http://10.0.2.2:8765/ark/v3` or `.../plan/v3` in app settings.
- The signing key is only for same-author in-place upgrades. Use your own keystore if you redistribute or publish; never publish your signing key.

## Known limitations

- v1.13.1 was verified only on the Android 7.0 API 24 x86_64 emulator; not on ARM or Android 8–15 devices. Official API integration was verified against local mocks and official docs, without a real paid official key; local GGUF download / inference was not re-run.
- The official presets use API keys, **not account login**. Personal Doubao / WorkBuddy accounts do not expose an official model API; WorkBuddy open-platform OAuth requires a reviewed app + server and is not implemented.
- The emulator sandbox proxy returns SSL certificate errors for all external HTTPS sites in the built-in browser (including Baidu); both official console link targets are correct and real devices are unaffected.
- The Volcengine Ark `/models` response depends on the models enabled for your account; candidate chips can be tapped or a model ID typed manually.
- This round focused on the v1.13.0 update paths and did not re-run all 15 checks from v1.13.0; see the [v1.13.0 test report](https://aka.doubaocdn.com/s/SmrzVeH2ZN) for those records.
- Snapshots live in app-private `filesDir/snapshots/` and are cleared on uninstall (no cloud sync); up to 20 snapshots and 40 audit events; workspace larger than 25 MB / 600 files / depth 32 saves config only with a warning.
- English still uses a lightweight dictionary + rules; older dynamic strings may still fall back to Chinese.
- Online chat needs your own function-calling-capable model API Key; token stats depend on `usage` returned by the server.
- More details: [user manual](https://aka.doubaocdn.com/s/Tb6lJ8mmDB) (Chinese); test records: [v1.13.1 test report](https://aka.doubaocdn.com/s/svIwr0FqaA) (Chinese).

## Privacy

Chat history (including encrypted reasoning fields), API Key, file backups, snapshots (config and workspace copies), model download records, browser recent visits and the UI language setting are stored only on the phone (app-private storage / SharedPreferences) and are not uploaded anywhere else (only sent to the model endpoint you configure when using online chat).
