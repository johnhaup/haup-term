---
name: verify-ui
description: Launch the app and look at a UI change working before reporting it done, on the iOS simulator, Android emulator or a browser. Use after any change to screens, components, layout, styling, navigation or animations, or when asked to "check it in the simulator", "screenshot it" or "make sure it works".
---

# Verify UI

A UI change is not done until you have seen it on screen. Type checks prove it compiles, not that it looks or behaves right.

## Runner jobs

Use the job's device instructions. For an iOS engineer sharing the simulator, use the runner executable named in the prompt with `sim acquire` when ready to test. Follow its returned instructions and release promptly with `sim release`. For a preassigned device, use its exact ID. Never start your own simulator or Metro in a runner job unless the job specifically authorizes it. Skip the interactive setup below. A read-only plan does no device work.

## 1. Use the project's own tooling first

Check `CLAUDE.md`, `AGENTS.md` and repo skills in `.agents/skills/` or `.claude/skills/` for a QA skill or script (e.g. `device-qa`, `scripts/sim-run.sh`, `.maestro/`). If one exists, use it and stop reading here.

## 2. Pick a device you own

- **Never drive the default booted simulator** or an emulator someone else is using. Other projects run Metro or Expo on it and the two fight.
- Create or reuse a dedicated simulator named `<App> QA`:
  `xcrun simctl list devices | grep "<App> QA"` or `xcrun simctl create "<App> QA" "iPhone 17 Pro"` and boot it by UDID. Pass that UDID to every command below.

## 3. Build and launch

| Project | Build and install |
|---|---|
| Native iOS (Xcode / XcodeGen) | `xcodebuild -scheme <App> -sdk iphonesimulator -destination "id=<UDID>" -derivedDataPath ~/.cache/xcode-dd/<app> build`, then `xcrun simctl install <UDID> <.app>` and `xcrun simctl launch <UDID> <bundle id>` |
| Expo / React Native, JS-only change with a dev build already installed | Start Metro on a free port and open the dev client on that simulator |
| Expo / React Native, native change or no dev build | `bunx expo run:ios --device <UDID>` (or the project's own build script) |
| Android | Boot a named AVD, `./gradlew installDebug` or `bunx expo run:android`, then `adb shell am start` |
| Web | Start the dev server and open it with the browser tools available in this session |

Keep `-derivedDataPath` fixed so repeat builds hit the compiler cache.

## 4. Drive it and look

iOS: read with AXe, drive with Maestro. On Xcode 27 simulators `axe tap`, `swipe` and `type` report success but do nothing (checked 2026-10-30); Maestro's driver works.

```bash
axe describe-ui --udid $U                  # elements, labels, frames
axe screenshot --output <scratchpad>/shot.png --udid $U
```

```yaml
# flow.yaml, run with: maestro --udid $U test flow.yaml
appId: com.example.app
---
- tapOn: "Save"                 # accessibility label or visible text
- inputText: "hello"
- swipe: { start: "90%,50%", end: "10%,50%" }
- assertVisible: "Saved"
- takeScreenshot: saved          # lands under ~/.maestro/tests/<run>/
```

Android: `adb shell input tap X Y`, `adb exec-out screencap -p > shot.png`. Maestro flows work on both if the project has them.

Read every screenshot you take. Walk every path the change touches, including empty, loading, error and long-text states, dark mode, and a large Dynamic Type size if text changed.

## 5. Report

Say what you looked at and what you saw, with the screenshot paths. If you could not verify something (needs a real device, CarPlay, a server, an account), say that instead of implying it works.
