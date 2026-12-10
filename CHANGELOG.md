# Changelog

All notable changes to MyCal will be documented in this file.

## [2.0.0] - 2026-12-10

### Changed
- **App Icon (Saffron Bodhi & Moon)**: New Myanmar Buddhist heritage app icon across iOS (Default, Dark, and Tinted/Liquid Glass), macOS, and watchOS (`Shared/Assets.xcassets/AppIcon.appiconset/`).
- **Celestial Paper & Liquid Glass Redesign**: Rebuilt the entire iOS, macOS, Menu Bar, Widget, and watchOS visual system around Light-First Warm Alabaster Paper (`#F8F7F4`), crisp hairline month grids, and separated semantic color tokens (Ink Today badge, Celestial Blue selection/controls, Pagoda Gold Full Moon & Sabbath, Burmese Lacquer Vermilion Holidays/Sundays).
- **Light Mode Default**: App now defaults to Light Mode on first launch, with `Dark` and `System` available as opt-in preferences in Settings (watchOS remains OLED black).
- **Streamlined 3-Tab iOS Navigation**: Focused iOS around `Calendar`, `Today`, and `Converter` with Settings cleanly tucked into the top bar, an instant Next Sabbath & Full Moon radar strip, and a unified Day Detail card.
- **Decluttered macOS Inspector & Pure Calendar Focus**: Replaced stacked boxed cards with a serene 324px grouped inspector, added Baydin & Almanac readouts to Converter, upgraded Medium Widgets with upcoming milestones, and removed Personal Lunar Event UI clutter.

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
