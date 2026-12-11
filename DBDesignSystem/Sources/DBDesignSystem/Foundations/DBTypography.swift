import CoreText
import SwiftUI

/// The typography scale from Figma with fonts bundled for offline use.
public struct DBTypography: Sendable {
    public let display = Style(.jakartaSemiBold, size: 69.12, lineHeight: 68.43, tracking: -3.8, relativeTo: .largeTitle)
    public let title = Style(.jakartaSemiBold, size: 26, lineHeight: 31.2, tracking: -0.91, relativeTo: .title)
    let cardTitle = Style(.jakartaSemiBold, size: 20, lineHeight: 24, relativeTo: .headline)
    public let subtitle = Style(.jakartaSemiBold, size: 16, lineHeight: 20, relativeTo: .headline)
    public let body = Style(.interRegular, size: 15, lineHeight: 24.75, relativeTo: .body)
    public let label = Style(.interSemiBold, size: 12, lineHeight: 18, relativeTo: .caption)
    public let data = Style(.jetBrainsRegular, size: 10, lineHeight: 15, relativeTo: .caption2)

    public struct Style: Sendable {
        public let size: CGFloat
        public let lineHeight: CGFloat
        public let tracking: CGFloat
        fileprivate let relativeTo: Font.TextStyle
        private let face: Face

        fileprivate init(
            _ face: Face, size: CGFloat, lineHeight: CGFloat, tracking: CGFloat = 0, relativeTo: Font.TextStyle
        ) {
            self.face = face
            self.size = size
            self.lineHeight = lineHeight
            self.tracking = tracking
            self.relativeTo = relativeTo
        }

        /// The bundled typeface, scaled relative to the style's Dynamic Type category.
        public var font: Font {
            if Face.registeredNames.contains(face.rawValue) {
                return .custom(face.rawValue, size: size, relativeTo: relativeTo)
            }
            let design: Font.Design = face == .jetBrainsRegular ? .monospaced : .default
            let weight: Font.Weight = switch face {
            case .jakartaSemiBold, .interSemiBold: .semibold
            case .interRegular, .jetBrainsRegular: .regular
            }
            return .system(relativeTo, design: design).weight(weight)
        }
    }

    fileprivate enum Face: String, CaseIterable, Sendable {
        case jakartaSemiBold = "PlusJakartaSans-SemiBold"
        case interRegular = "Inter-Regular"
        case interSemiBold = "Inter-SemiBold"
        case jetBrainsRegular = "JetBrainsMono-Regular"

        static let registeredNames: Set<String> = Set(allCases.compactMap { face in
            let name = face.rawValue
            if let url = Bundle.module.url(forResource: name, withExtension: "ttf") {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
            let font = CTFontCreateWithName(name as CFString, 12, nil)
            return CTFontCopyPostScriptName(font) as String == name ? name : nil
        })
    }
}

extension View {
    /// Applies a DevBro font, line height, and tracking with Dynamic Type scaling.
    public func dbTypography(_ style: DBTypography.Style) -> some View {
        modifier(DBTypographyModifier(style: style))
    }
}

private struct DBTypographyModifier: ViewModifier {
    let style: DBTypography.Style
    @ScaledMetric private var lineHeight: CGFloat
    @ScaledMetric private var tracking: CGFloat

    init(style: DBTypography.Style) {
        self.style = style
        _lineHeight = ScaledMetric(wrappedValue: style.lineHeight, relativeTo: style.relativeTo)
        _tracking = ScaledMetric(wrappedValue: style.tracking, relativeTo: style.relativeTo)
    }

    func body(content: Content) -> some View {
        content
            .font(style.font)
            .lineHeight(.exact(points: lineHeight))
            .tracking(tracking)
    }
}
