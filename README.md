# MyCal (`မြန်မာပြက္ခဒိန်`)

Native Myanmar Calendar for macOS, iOS, and Apple Watch.

## Structure

- `Packages/MyCalCore` — Zero-dependency Swift 6 package (Gregorian ↔ Myanmar conversion, Thingyan, Watat, Almanac, Holidays, Baydin).
- `Shared/` — Adaptive Light/Dark design tokens, `Noto Sans Myanmar` typography, Liquid Glass modifiers, localization (`EN`/`MY`), EventKit & notification schedulers, `PrivacyInfo.xcprivacy`.
- `Apps/` — `MyCalMac` (+ Menu Bar + Widgets), `MyCaliOS` (+ Home/Lock Screen Widgets), `MyCalWatch` (+ Complications).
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
