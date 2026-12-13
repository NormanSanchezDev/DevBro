import CoreText
import SwiftUI
import Testing
@testable import DBDesignSystem

struct DBThemeTests {
    @Test(arguments: [ColorScheme.light, .dark])
    func semanticColorsMatchFigma(scheme: ColorScheme) {
        let colors = DBTheme(colorScheme: scheme).colors
        let roles: [(Color, UInt32, UInt32)] = [
            (colors.background, 0xF7F7FA, 0x0C0B0F),
            (colors.surface, 0xFFFFFF, 0x151319),
            (colors.elevatedSurface, 0xF8F5FA, 0x201D25),
            (colors.border, 0xDBD6E2, 0x302C35),
            (colors.primaryText, 0x151319, 0xF8F5FA),
            (colors.secondaryText, 0x5E4C6D, 0xAAA4B1),
            (colors.accent, 0x5B00CD, 0xB76BFF),
            (colors.action, 0x5B00CD, 0xDC8DFF),
            (colors.onAction, 0xFFFFFF, 0x2B073F),
            (colors.selection, 0xEEE5F5, 0x2D1B3E),
            (colors.successBackground, 0x65D3A8, 0x123228),
            (colors.successText, 0x123228, 0x65D3A8),
            (colors.warningBackground, 0xFF9389, 0x3A1C1C),
            (colors.warningText, 0x3A1C1C, 0xFF9389),
        ]
        for (color, light, dark) in roles {
            let resolved = color.resolve(in: EnvironmentValues())
            let rgb = [resolved.red, resolved.green, resolved.blue].reduce(UInt32(0)) { value, channel in
                (value << 8) | UInt32((channel * 255).rounded())
            }
            #expect(resolved.opacity == 1)
            #expect(rgb == (scheme == .dark ? dark : light))
        }
    }

    @MainActor @Test func themeTracksSwiftUIAppearanceAndAllowsOverrides() throws {
        let light = ThemeSwatch().environment(\.colorScheme, .light)
        let dark = ThemeSwatch().environment(\.colorScheme, .dark)
        let overridden = ThemeSwatch()
            .environment(\.dbTheme, DBTheme(colorScheme: .dark))
            .environment(\.colorScheme, .light)

        #expect(try renderedPixel(light) == [0xF7, 0xF7, 0xFA, 0xff])
        #expect(try renderedPixel(dark) == [0x0C, 0x0B, 0x0F, 0xff])
        #expect(try renderedPixel(overridden) == [0x0C, 0x0B, 0x0F, 0xff])
    }

    @MainActor @Test func typographyUsesBundledFontsAndScalesWithDynamicType() throws {
        let typography = DBTheme(colorScheme: .light).typography
        let faces: [(DBTypography.Style, String)] = [
            (typography.title, "PlusJakartaSans-SemiBold"),
            (typography.body, "Inter-Regular"),
            (typography.label, "Inter-SemiBold"),
            (typography.providerButton, "GoogleSans-TextMedium"),
            (typography.data, "JetBrainsMono-Regular"),
        ]
        for (style, name) in faces {
            _ = style.font
            let font = CTFontCreateWithName(name as CFString, style.size, nil)
            #expect(CTFontCopyPostScriptName(font) as String == name)
        }

        let text = DBText(model: .init("DevBro"))
        let standard = ImageRenderer(content: text.environment(\.dynamicTypeSize, .large))
        let accessible = ImageRenderer(content: text.environment(\.dynamicTypeSize, .accessibility3))
        let standardSize = try #require(standard.cgImage?.size)
        let accessibleSize = try #require(accessible.cgImage?.size)
        #expect(accessibleSize.height > standardSize.height)
    }

    @MainActor @Test func backgroundUsesTheOverriddenTheme() throws {
        let view = DBBackground(isAnimated: false) {}
            .frame(width: 16, height: 16)
        let light = try renderedPixel(view.environment(\.colorScheme, .light))
        let dark = try renderedPixel(view.environment(\.colorScheme, .dark))
        let overridden = try renderedPixel(
            view.environment(\.dbTheme, DBTheme(colorScheme: .dark))
                .environment(\.colorScheme, .light)
        )

        #expect(light != dark)
        #expect(overridden == dark)
    }

    @MainActor @Test func profileCardCanGrowAtAccessibilityTextSizes() throws {
        let card = DBProfileCard(model: .init(
            title: "Developer education and hands-on practice",
            status: "Available now",
            image: .init(systemImage: "photo"),
            avatar: .init(systemImage: "person"),
            username: "DevBro",
            timestamp: "Today",
            actionTitle: "Open profile"
        ))
        .frame(width: 280)

        let standard = ImageRenderer(content: card.environment(\.dynamicTypeSize, .large))
        let accessible = ImageRenderer(content: card.environment(\.dynamicTypeSize, .accessibility5))
        let standardHeight = try #require(standard.cgImage).size.height
        let accessibleHeight = try #require(accessible.cgImage).size.height

        #expect(accessibleHeight > standardHeight)
    }

    @MainActor
    private func renderedPixel(_ content: some View) throws -> [UInt8] {
        let image = try #require(ImageRenderer(content: content).cgImage)
        var rgba = [UInt8](repeating: 0, count: 4)
        try rgba.withUnsafeMutableBytes { buffer in
            let colorSpace = try #require(CGColorSpace(name: CGColorSpace.sRGB))
            let context = try #require(CGContext(
                data: buffer.baseAddress,
                width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            context.draw(image, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        }
        return rgba
    }
}

private struct ThemeSwatch: View {
    @Environment(\.dbTheme) private var theme

    var body: some View {
        theme.colors.background.frame(width: 8, height: 8)
    }
}
