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

    public static let canvas = adaptive(light: 0xF7F7F8, dark: 0x121214)
    public static let surface = adaptive(light: 0xFFFFFF, dark: 0x1C1C1E)
    public static let surfaceElevated = adaptive(light: 0xFFFFFF, dark: 0x242426)
    public static let surfaceSubtle = adaptive(light: 0xEFEFF1, dark: 0x2C2C2E)
    public static let border = adaptive(light: 0xDCDCE0, dark: 0x36363A)
    public static let textPrimary = adaptive(light: 0x1D1D1F, dark: 0xF5F5F7)
    public static let textSecondary = adaptive(light: 0x636366, dark: 0x98989D)
    public static let textTertiary = adaptive(light: 0x8E8E93, dark: 0x636366)

    public static let gold = adaptive(light: 0xB45309, dark: 0xF5C451)
    public static let goldSoft = adaptive(light: 0xFDF6E7, dark: 0x2B2312)

    public static let vermilion = adaptive(light: 0xD93025, dark: 0xFF453A)
    public static let vermilionSoft = adaptive(light: 0xFCECEB, dark: 0x2E1616)

    public static let indigo = adaptive(light: 0xD93025, dark: 0xFF453A)
    public static let indigoSoft = adaptive(light: 0xFCECEB, dark: 0x2E1616)

    public static let sabbathEve = adaptive(light: 0x8C7355, dark: 0xB8A386)
    public static let sabbathEveSoft = adaptive(light: 0xF5EFE6, dark: 0x252019)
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
