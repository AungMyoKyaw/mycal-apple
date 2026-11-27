import SwiftUI

public struct LiquidGlassCardModifier<S: InsettableShape>: ViewModifier {
    let shape: S
    let tint: Color?

    public func body(content: Content) -> some View {
        #if os(watchOS)
        content
            .background(tint ?? ThemeTokens.surface, in: shape)
        #else
        if #available(iOS 26.0, macOS 26.0, *) {
            content
                .glassEffect(.regular.tint(tint ?? .clear), in: shape)
        } else {
            content
                .background(.ultraThinMaterial, in: shape)
                .overlay(shape.stroke(ThemeTokens.border, lineWidth: 1))
        }
        #endif
    }
}

public extension View {
    func liquidGlass<S: InsettableShape>(in shape: S = RoundedRectangle(cornerRadius: 16, style: .continuous), tint: Color? = nil) -> some View {
        modifier(LiquidGlassCardModifier(shape: shape, tint: tint))
    }
}
