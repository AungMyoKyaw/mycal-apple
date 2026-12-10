# MyCal 2.0 — Ground-Up Redesign Specification (DESIGN.md)

## 1. Product Philosophy — Built to Win & Keep Users
- **Pure Calendar Craft**: Zero personal/persona clutter. Focused 100% on what Myanmar Calendar users actually open the app for every day: instant Burmese date & moon phase, Sabbath (`ဥပုသ်နေ့`) & Full Moon (`လပြည့်`) radar, official Public Holidays, Almanac (`ရက်ရာဇာ` / `ပြဿဒါး`), Baydin (`မဟာဘုတ်` / `နဂါးခေါင်း`), Thingyan countdown, bidirectional Converter, and effortless Apple Calendar / Widget / Menu Bar / Watch integration.
- **Light-First Identity**: **Light Mode (`Celestial Paper & Liquid Glass`) is the explicit default** on first launch across iOS, macOS, Menu Bar, and Widgets. Dark Mode remains available as an opt-in preference (`Light (Default)` / `Dark` / `System`) in Settings; watchOS stays OLED pure black per Apple Watch guidelines.
- **Navigation Simplification**: 3 iconic bottom tabs on iOS (`Calendar`, `Today`, `Converter`) with Settings in the top-right chrome, eliminating crowded 6-button nav bars and 5-card vertical scroll dumps.

## 2. Semantic Color System
```yaml
colors:
  light: # Default theme
    canvas: "#F8F7F4"
    surface: "#FFFFFF"
    surfaceSubtle: "#F1EFEA"
    hairline: "#E8E5DE"
    inkPrimary: "#171615"
    inkSecondary: "#6B6863"
    inkTertiary: "#A8A49E"
    accentInk: "#171615"
    accentBlue: "#1D4ED8"
    accentBlueSoft: "#EAF1FF"
    vermilion: "#C82820"
    vermilionSoft: "#FDF0EF"
    gold: "#B4690E"
    goldSoft: "#FEF6E6"
    eve: "#8B7355"
  dark: # Opt-in in Settings + OLED watchOS
    canvas: "#0B0C10"
    surface: "#16181F"
    surfaceSubtle: "#22252F"
    hairline: "#2A2D38"
    inkPrimary: "#F5F5F7"
    inkSecondary: "#989AA6"
    inkTertiary: "#5E616E"
    accentBlue: "#60A5FA"
    accentBlueSoft: "#16243D"
    vermilion: "#FF5A4E"
    vermilionSoft: "#331717"
    gold: "#F5C451"
    goldSoft: "#2D2310"
```

## 3. Typography & Myanmar Script Safety
- **Latin & Tabular Numerals**: SF Pro Display / Text (`font-variant-numeric: tabular-nums`).
- **Myanmar Unicode**: `Noto Sans Myanmar` (400–700) with `line-height >= 1.5` so stacked Burmese consonants and vowels never clip.

## 4. Canvas Screens (v2 Light-First Rewrite)
1. `screens/ios-calendar-light.html` (390×884) — Airy Month Grid + Next Milestone Pill + Unified Day Sheet + 3-Tab Liquid Glass Bar
2. `screens/ios-today-almanac.html` (390×884) — Celestial Moon Hero + Sabbath & Thingyan Radar + Upcoming Milestones + Almanac Grid
3. `screens/ios-converter-baydin.html` (390×884) — Bidirectional Date Converter + Instant Result Card + Full Baydin Birth Profile
4. `screens/macos-main-light.html` (1440×900) — Tahoe Unified Window + Editorial Hairline Month Grid + Serene 324px Day Inspector
5. `screens/macos-menubar-watch.html` (1280×884) — Light Menu Bar Popover + Light iOS Home Screen Widgets + OLED watchOS 26 Companion

## App Icon — Saffron Bodhi & Moon (သင်္ကန်းရောင် ဗောဓိညောင်ရွက်)

- **Concept**: Monastic robe saffron gradient (`#DC6D1E` → `#A63B10` → `#6B1C08`), Pagoda Gold Bodhi leaf (`#FFF5CC` → `#F6C44E` → `#CC7F12`), and a glowing Uposatha full moon (`#FFF4C8`) at its center.
- **Variants**: Default Light (iOS/macOS/watchOS), iOS Dark Appearance (`icon_1024_dark.png`), and iOS Tinted/Liquid Glass (`icon_1024_tinted.png`). All exported as opaque RGB PNGs in `Shared/Assets.xcassets/AppIcon.appiconset/` from `design/app_icon_saffron_bodhi*.svg`.
