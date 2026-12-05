# Changelog

All notable changes to MyCal will be documented in this file.

## [1.1.0] - 2026-12-06

### Added
- **Personal Lunar Events**: Create, edit, and track recurring Myanmar lunar-date events (birthdays, anniversaries, and observances) across macOS, iOS, and Apple Watch (`LunarEvent`, `LunarEventStore`, `LunarEventEditorSheet`).
- **Unified Search**: Search across Myanmar dates, public holidays, and events from a unified search interface (`SearchEngine`, `UnifiedSearchView`).
- **Jump to Date**: Quickly jump to any Gregorian or Myanmar date (`JumpToDateView`).
- **ICS Calendar Export**: Export Myanmar holidays and lunar calendar data to `.ics` files (`ICSExporter`, `ICSExportSheet`).
- **Calendar Printing**: Print monthly Myanmar calendars directly from the app (`CalendarPrintView`).
- **Date Sharing & Deep Links**: Share dates with `mycal://` deep link support on macOS and iOS (`DateShareHelper`, `CFBundleURLTypes`).
- **Expanded Public Holidays**: Added New Year's Day, Union Day Holiday, Kayin New Year, Thadingyut Eve & Holiday, Tazaungdaing Eve, dynamic Chinese New Year & Eve, and 2026 announced holidays (New Year's Holiday, Eid al-Adha).
- **Granular Reminders**: Added individual notification toggles for Full/New Moon, Thingyan, and Personal Lunar Events.
- **App Store Screenshots**: Added updated framed marketing screenshots for iPhone, iPad, macOS, and Apple Watch.

### Changed
- **Apple Calendar Integration**: Added color-coded calendar event overlays and expanded month-grid event fetching across leading/trailing week edges.
- **macOS & iOS UI**: Refined macOS menu bar moon phase icons, window sizing, and iOS tab navigation.
- **Performance**: Scoped Thingyan holiday calculation strictly to April dates and switched `Calendar.gregorianCivil` to `TimeZone.autoupdatingCurrent`.

### Fixed
- **Baydin Numerology**: Fixed numerology root calculation to use the Gregorian day of month.
- **App Group Defaults**: Added safe fallback to standard `UserDefaults` when App Group container URL is unavailable.

## [1.0.0] - 2026-11-28

### Added
- Initial native SwiftUI release for macOS, iOS, iPadOS, and watchOS with `MyCalCore`, traditional Myanmar almanac indicators, Baydin profile, EventKit calendar overlay, WidgetKit widgets, and offline notifications.
