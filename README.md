<p align="center">
  <img src="design/app_icon_readme.png" width="128" height="128" alt="MyCal App Icon" />
</p>

<h1 align="center">MyCal (<code>မြန်မာပြက္ခဒိန်</code>)</h1>

<p align="center">
  Native Myanmar Calendar for macOS, iOS, iPadOS, and Apple Watch.
</p>

<p align="center">
  <a href="https://apps.apple.com/sg/app/mycal-myanmar-calendar/id6840354277">
    <img src="https://img.shields.io/badge/App_Store-Download_MyCal-0D96F6?logo=apple&logoColor=white" alt="Download on the App Store" />
  </a>
</p>

## Install

- **App Store (macOS, iOS, iPadOS & Apple Watch)**: [Download MyCal on the App Store](https://apps.apple.com/sg/app/mycal-myanmar-calendar/id6840354277)
- **Direct macOS Download**: Grab the latest universal macOS build from [GitHub Releases](https://github.com/AungMyoKyaw/mycal-apple/releases/latest)

## Features

- **Myanmar & Gregorian Calendar**: Zero-dependency Swift 6 conversion engine covering Thingyan, Watat, Moon Phases, Sabbath days, Yatyaza, Pyathada, Mahabote, Nagahle, and Baydin numerology.
- **Myanmar Public Holidays**: Includes official Myanmar holidays, Thingyan, Thadingyut & Tazaungdaing periods, Kayin New Year, dynamic Chinese New Year, and annual announced holidays.
- **Search, Jump & Export**: Unified search across dates and holidays; Jump to Date for Gregorian or Myanmar dates; `.ics` calendar export; monthly calendar printing; and `mycal://` deep link sharing.
- **Apple Ecosystem Native**: Light-first Celestial Paper & Liquid Glass UI (with opt-in Dark and System modes), macOS Menu Bar popover & desktop widgets, iOS/iPadOS Home & Lock Screen widgets, independent Apple Watch app & complications, Apple Calendar (EventKit) overlays, granular lunar reminders, and bilingual English & Myanmar localization.

## Structure

- `Packages/MyCalCore` — Zero-dependency Swift 6 package (Gregorian ↔ Myanmar conversion, Thingyan, Watat, Almanac, Holidays, Baydin).
- `Shared/` — Light-first Celestial Paper & Dark design tokens, `Noto Sans Myanmar` typography, Liquid Glass modifiers, localization (`EN`/`MY`), EventKit & notification schedulers, `PrivacyInfo.xcprivacy`.
- `Apps/` — `MyCalMac` (+ Menu Bar + Widgets), `MyCaliOS` (+ Home/Lock Screen Widgets + embedded independent `MyCalWatch` + Complications).
- `design/` — Saffron Bodhi & Moon vector masters (`app_icon_saffron_bodhi*.svg`), README icon, and FigCraft sources.

## Build & Test

For device signing, copy `Signing.xcconfig.example` to `Signing.xcconfig` and set your `DEVELOPMENT_TEAM`.

```sh
swift test --package-path Packages/MyCalCore
xcodegen generate
xcodebuild -project MyCal.xcodeproj -scheme MyCalMac -destination 'platform=macOS' CODE_SIGN_ALLOWED=NO build
xcodebuild -project MyCal.xcodeproj -scheme MyCaliOS -destination 'generic/platform=iOS Simulator' CODE_SIGN_ALLOWED=NO build
xcodebuild -project MyCal.xcodeproj -scheme MyCalWatch -destination 'generic/platform=watchOS Simulator' CODE_SIGN_ALLOWED=NO build
```

## CI/CD & App Store Release

- `.github/workflows/ci.yml` — Runs `MyCalCore` unit tests and compiles macOS, iOS/iPadOS, and watchOS targets on `xcode-27`.
- `.github/workflows/release.yml` — Triggered on `v*` tags or `workflow_dispatch`; archives and uploads all Apple platforms (iOS + embedded watchOS, and universal macOS) to App Store Connect using cloud-managed signing, and publishes a GitHub Release.
- Required GitHub Actions secrets: `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64`.

## License

Licensed under the [GNU Affero General Public License v3.0 (AGPL-3.0)](LICENSE).
