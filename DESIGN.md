# MyCal — Apple Ecosystem Design System (DESIGN.md)

## 1. Visual Identity & Aesthetic Direction
- **Product**: MyCal (`မြန်မာပြက္ခဒိန်`) — Native Myanmar Calendar for macOS, iOS, and Apple Watch.
- **Aesthetic**: Modern Apple Native (iOS 26 / macOS 26 / watchOS 26 Liquid Glass with `.ultraThinMaterial` fallbacks for iOS 18 / macOS 15 / watchOS 11).
- **Cultural Restraint**: System-native neutrals carry 90% of the chrome; restrained Myanmar cultural accents carry semantic meaning:
  - **Warm Gold**: Full Moon (`လပြည့်`) & Sabbath (`ဥပုသ်နေ့`).
  - **Myanmar Vermilion**: Public Holidays & Thingyan (`သင်္ကြန်`).
  - **Lunar Indigo**: New Moon (`လကွယ်`) & Today selection accents.

## 2. Color Tokens
```yaml
colors:
  light:
    canvas: "#F5F5F7"
    surface: "#FFFFFF"
    surfaceElevated: "#FFFFFF"
    surfaceSubtle: "#EBEBF0"
    border: "#D8D8DF"
    textPrimary: "#111216"
    textSecondary: "#5A5D68"
    textTertiary: "#8A8E9B"
    gold: "#B8860B"
    goldSoft: "#FDF6E3"
    vermilion: "#D93829"
    vermilionSoft: "#FDECEB"
    indigo: "#4F46E5"
    indigoSoft: "#EEF2FF"
    sabbathEve: "#0D9488"
  dark:
    canvas: "#0E0F12"
    surface: "#17191F"
    surfaceElevated: "#20232B"
    surfaceSubtle: "#262A34"
    border: "#2E3340"
    textPrimary: "#F5F6F8"
    textSecondary: "#A1A6B5"
    textTertiary: "#6E7385"
    gold: "#F2C94C"
    goldSoft: "#2C2514"
    vermilion: "#FF5A4E"
    vermilionSoft: "#2E1818"
    indigo: "#818CF8"
    indigoSoft: "#1D1F33"
    sabbathEve: "#2DD4BF"
```

## 3. Typography & Myanmar Script Safety
- **Latin / Numerals**: SF Pro (`Helvetica Neue` in FigCraft master) with tabular numerals (`tnum`).
- **Myanmar Unicode**: `Noto Sans Myanmar` (weights: Regular, Medium, SemiBold, Bold) with **minimum 1.45× line-height** and generous vertical padding so stacked Burmese consonants (`ဝဆွဲ`, `ယပင့်`, `အသတ်`, `တစ်ချောင်းငင်`) never clip.
- **Scale**:
  - Display Hero: 28pt Bold (lh 40pt)
  - Screen Title: 20pt Bold (lh 29pt)
  - Card Heading: 15pt SemiBold (lh 22pt)
  - Body / Burmese Date: 13pt Medium (lh 20pt)
  - Calendar Cell Gregorian: 14pt SemiBold
  - Calendar Cell Myanmar: 10pt Medium (lh 15pt)
  - Micro Badge / Watch Label: 10pt SemiBold (lh 14pt)

## 4. Iconography & Lunar Glyphs
- **UI Icons**: Lucide vector paths in `.figcraft` mapped 1:1 to native **SF Symbols** in SwiftUI (`calendar`, `sun.max`, `moon.stars`, `sparkles`, `plus`, `sidebar.right`, `gearshape`, `bell`, `arrow.left.arrow.right`). Zero Unicode emojis as UI icons.
- **Moon Phases**: Custom geometric vector discs (Waxing crescent, Golden Full Moon orb with halo, Waning gibbous, New Moon indigo ring).

## 5. Platform Surfaces Covered in `design/mycal.figcraft`
1. **01 Design System**: Color tokens (Light/Dark), Typography scale, Moon phase vectors, Calendar Day Cell anatomy.
2. **02 macOS**: Main Window Month + Right Day Inspector (Dark & Light), Menu Bar Popover (Dark & Light), Desktop Widgets (Small & Medium), Quick Add Event sheet.
3. **03 iOS**: Calendar Tab (Dark & Light), Today Tab, Converter & Baydin Tab, Settings Tab, Quick Add Event sheet, Home & Lock Screen Widgets.
4. **04 watchOS**: 3-page Vertical TabView (Today, Upcoming Sabbath/Holidays, Thingyan Countdown) + 4 Complication families (Circular, Rectangular, Inline, Corner).
