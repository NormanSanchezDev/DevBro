import SwiftUI

/// Theme tokens resolved for a SwiftUI appearance.
public struct DBTheme: Sendable {
    public let colorScheme: ColorScheme
    public let colors: DBColor
    public let typography = DBTypography()

    /// Creates a theme for a specific appearance, useful for isolated previews.
    public init(colorScheme: ColorScheme) {
        self.colorScheme = colorScheme
        colors = DBColor(colorScheme: colorScheme)
    }

    /// The Figma card aliases for surface, border, and radius.
    public var card: Card {
        Card(background: colors.surface, border: colors.border)
    }

    /// The Figma primary button aliases for action, foreground, and radius.
    public var primaryButton: PrimaryButton {
        PrimaryButton(background: colors.primary, foreground: colors.onPrimary)
    }

    public struct Card: Sendable {
        public let background: Color
        public let border: Color
        public let cornerRadius = DBRadius.radius14
    }

    public struct PrimaryButton: Sendable {
        public let background: Color
        public let foreground: Color
        public let cornerRadius = DBRadius.radius10
        public let minimumHeight = DBSize.minimumTouchTarget
    }
}

extension EnvironmentValues {
    @Entry private var dbThemeOverride: DBTheme? = nil

    /// The DevBro theme for the current color scheme, unless a parent view sets an override.
    ///
    /// Read with `@Environment(\.dbTheme)` and override with `environment(_:_:)`.
    public var dbTheme: DBTheme {
        get { dbThemeOverride ?? DBTheme(colorScheme: colorScheme) }
        set { dbThemeOverride = newValue }
    }
}
