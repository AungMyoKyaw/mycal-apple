# MyCal (`မြန်မာပြက္ခဒိန်`)

Native Myanmar Calendar for macOS, iOS, iPadOS, and Apple Watch.

## Structure

- `Packages/MyCalCore` — Zero-dependency Swift 6 package (Gregorian ↔ Myanmar conversion, Thingyan, Watat, Almanac, Holidays, Baydin).
- `Shared/` — Adaptive Light/Dark design tokens, `Noto Sans Myanmar` typography, Liquid Glass modifiers, localization (`EN`/`MY`), EventKit & notification schedulers, `PrivacyInfo.xcprivacy`.
- `Apps/` — `MyCalMac` (+ Menu Bar + Widgets), `MyCaliOS` (+ Home/Lock Screen Widgets + embedded independent `MyCalWatch` + Complications).
- `design/` — FigCraft master (`mycal.figcraft`, `app_icon.figcraft`) and exported references.

## Build & Test

For device signing, copy `Signing.xcconfig.example` to `Signing.xcconfig` and set your `DEVELOPMENT_TEAM`.

```sh
swift test --package-path Packages/MyCalCore
xcodegen generate
xcodebuild -project MyCal.xcodeproj -scheme MyCalMac -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO build
xcodebuild -project MyCal.xcodeproj -scheme MyCaliOS -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
xcodebuild -project MyCal.xcodeproj -scheme MyCalWatch -destination 'generic/platform=watchOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

## CI/CD & App Store Release

- `.github/workflows/ci.yml` — Runs `MyCalCore` unit tests and compiles macOS, iOS/iPadOS, and watchOS targets on `xcode-27`.
- `.github/workflows/release.yml` — Triggered on `v*` tags or `workflow_dispatch`; archives and uploads all Apple platforms (iOS + embedded watchOS, and universal macOS) to App Store Connect using cloud-managed signing, and publishes a GitHub Release.
- Required GitHub Actions secrets: `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64`.

## License

Licensed under the [GNU Affero General Public License v3.0 (AGPL-3.0)](LICENSE).
