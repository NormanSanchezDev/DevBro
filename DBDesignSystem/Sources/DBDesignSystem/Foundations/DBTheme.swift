import SwiftUI

/// Theme tokens resolved for a SwiftUI appearance.
///
/// Views read the theme from the environment, which follows the system color scheme.
///
/// ## Example
///
/// ```swift
/// struct Panel: View {
///     @Environment(\.dbTheme) private var theme
///
///     var body: some View {
///         Text("Panel")
///             .dbTypography(theme.typography.subtitle)
///             .foregroundStyle(theme.colors.primaryText)
///             .padding(DBSpacing.small)
///             .background(theme.card.background, in: .rect(cornerRadius: theme.card.cornerRadius))
///     }
/// }
///
/// Panel()
///     .environment(\.dbTheme, DBTheme(colorScheme: .dark))
/// ```
public struct DBTheme: Sendable {
    /// The appearance the colors were resolved for.
    public let colorScheme: ColorScheme
    /// The semantic colors of this appearance.
    public let colors: DBColor
    /// The type scale, which is the same in every appearance.
    public let typography = DBTypography()

    /// Creates a theme for a specific appearance, useful for isolated previews.
    ///
    /// - Parameter colorScheme: The appearance used to resolve ``colors``.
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

    /// The tokens that describe a card surface.
    public struct Card: Sendable {
        /// The card fill.
        public let background: Color
        /// The card stroke color.
        public let border: Color
        /// The card corner radius.
        public let cornerRadius = DBRadius.radius14
    }

    /// The tokens that describe a primary button.
    public struct PrimaryButton: Sendable {
        /// The button fill.
        public let background: Color
        /// The label color.
        public let foreground: Color
        /// The button corner radius.
        public let cornerRadius = DBRadius.radius10
        /// The smallest height that keeps a comfortable touch target.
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
