import SwiftUI

public enum ThemeTokens {
    public static func adaptive(light: UInt32, dark: UInt32) -> Color {
        #if os(macOS)
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return NSColor(hex: isDark ? dark : light)
        })
        #elseif os(iOS)
        Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
        #else
        Color(hex: dark)
        #endif
    }

    // Celestial Paper (Light Default) & Obsidian (Dark Opt-in / watchOS)
    public static let canvas = adaptive(light: 0xF8F7F4, dark: 0x0B0C10)
    public static let surface = adaptive(light: 0xFFFFFF, dark: 0x16181F)
    public static let surfaceElevated = adaptive(light: 0xFFFFFF, dark: 0x1E212B)
    public static let surfaceSubtle = adaptive(light: 0xF1EFEA, dark: 0x22252F)
    public static let border = adaptive(light: 0xE8E5DE, dark: 0x2A2D38)

    public static let textPrimary = adaptive(light: 0x171615, dark: 0xF5F5F7)
    public static let textSecondary = adaptive(light: 0x6B6863, dark: 0x989AA6)
    public static let textTertiary = adaptive(light: 0xA8A49E, dark: 0x5E616E)

    // Today & Primary Ink Accent
    public static let accentInk = adaptive(light: 0x171615, dark: 0xF5F5F7)
    public static let accentInkForeground = adaptive(light: 0xFFFFFF, dark: 0x0B0C10)

    // Celestial Blue (Selection, Interactive Controls, Apple Calendar)
    public static let indigo = adaptive(light: 0x1D4ED8, dark: 0x60A5FA)
    public static let indigoSoft = adaptive(light: 0xEAF1FF, dark: 0x16243D)

    // Pagoda Gold (Full Moon, New Moon, Sabbath)
    public static let gold = adaptive(light: 0xB4690E, dark: 0xF5C451)
    public static let goldSoft = adaptive(light: 0xFEF6E6, dark: 0x2D2310)

    // Burmese Lacquer Vermilion (Public Holidays, Thingyan, Sundays)
    public static let vermilion = adaptive(light: 0xC82820, dark: 0xFF5A4E)
    public static let vermilionSoft = adaptive(light: 0xFDF0EF, dark: 0x331717)

    // Muted Bronze (Sabbath Eve)
    public static let sabbathEve = adaptive(light: 0x8B7355, dark: 0xB8A386)
    public static let sabbathEveSoft = adaptive(light: 0xF5EFE6, dark: 0x262018)
}

public extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

#if os(macOS)
import AppKit
private extension NSColor {
    convenience init(hex: UInt32) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        self.init(srgbRed: r, green: g, blue: b, alpha: 1.0)
    }
}
#elseif os(iOS)
import UIKit
private extension UIColor {
    convenience init(hex: UInt32) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}
#endif
