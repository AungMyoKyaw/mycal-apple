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

    public static let canvas = adaptive(light: 0xF5F5F7, dark: 0x0E0F12)
    public static let surface = adaptive(light: 0xFFFFFF, dark: 0x17191F)
    public static let surfaceElevated = adaptive(light: 0xFFFFFF, dark: 0x20232B)
    public static let surfaceSubtle = adaptive(light: 0xEBEBF0, dark: 0x262A34)
    public static let border = adaptive(light: 0xD8D8DF, dark: 0x2E3340)
    public static let textPrimary = adaptive(light: 0x111216, dark: 0xF5F6F8)
    public static let textSecondary = adaptive(light: 0x5A5D68, dark: 0xA1A6B5)
    public static let textTertiary = adaptive(light: 0x8A8E9B, dark: 0x6E7385)

    public static let gold = adaptive(light: 0xB8860B, dark: 0xF2C94C)
    public static let goldSoft = adaptive(light: 0xFDF6E3, dark: 0x2C2514)

    public static let vermilion = adaptive(light: 0xD93829, dark: 0xFF5A4E)
    public static let vermilionSoft = adaptive(light: 0xFDECEB, dark: 0x2E1818)

    public static let indigo = adaptive(light: 0x4F46E5, dark: 0x818CF8)
    public static let indigoSoft = adaptive(light: 0xEEF2FF, dark: 0x1D1F33)

    public static let sabbathEve = adaptive(light: 0x0D9488, dark: 0x2DD4BF)
    public static let sabbathEveSoft = adaptive(light: 0xE6F7F5, dark: 0x122A28)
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
