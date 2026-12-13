import SwiftUI

/// DevBro's primitive palette and appearance-aware semantic colors.
///
/// Prefer the semantic properties, which follow light and dark appearance. Use the
/// primitive palettes (``Violet``, ``Neutral`` and ``Feedback``) only for artwork that
/// keeps the same color in both appearances.
///
/// Read the colors from the theme so a view respects a parent's override:
///
/// ## Example
///
/// ```swift
/// struct Banner: View {
///     @Environment(\.dbTheme) private var theme
///
///     var body: some View {
///         Text("Saved")
///             .foregroundStyle(theme.colors.successText)
///             .background(theme.colors.successBackground)
///     }
/// }
/// ```
public struct DBColor: Sendable {
    /// The brand violet palette. Each value is an asset in the design system bundle.
    public enum Violet {
        /// Light appearance value of ``DBColor/onTertiary``.
        public static let ink = Color("violeta-tinta", bundle: .module)
        /// Dark appearance value of ``DBColor/onAction``.
        public static let deep = Color("violeta-profundo", bundle: .module)
        /// Dark appearance value of ``DBColor/selection``.
        public static let selection = Color("violeta-seleccion", bundle: .module)
        /// Dark ``DBColor/primary``, light ``DBColor/secondary`` and brand gradient end.
        public static let indigo = Color("violeta-indigo", bundle: .module)
        /// The light appearance brand color for primary, tertiary, accent and action.
        public static let intense = Color("violeta-intenso", bundle: .module)
        /// The base of the cover gradient.
        public static let electric = Color("violeta-electrico", bundle: .module)
        /// Dark ``DBColor/secondary`` and brand gradient start.
        public static let accent = Color("violeta-acento", bundle: .module)
        /// Dark appearance value of ``DBColor/tertiary`` and ``DBColor/accent``.
        public static let lilac = Color("violeta-lila", bundle: .module)
        /// The glow of the cover gradient.
        public static let glow = Color("violeta-brillo", bundle: .module)
        /// Dark appearance value of ``DBColor/action``.
        public static let action = Color("violeta-accion", bundle: .module)
        /// A soft violet that no semantic role uses.
        public static let soft = Color("violeta-suave", bundle: .module)
        /// Light appearance value of ``DBColor/selection``.
        public static let pale = Color("violeta-palido", bundle: .module)
    }

    /// The neutral palette used by backgrounds, surfaces, borders and text.
    public enum Neutral {
        /// Dark appearance value of ``DBColor/background``.
        public static let background = Color("neutro-fondo", bundle: .module)
        /// Dark ``DBColor/surface`` and light ``DBColor/primaryText``.
        public static let surface = Color("neutro-superficie", bundle: .module)
        /// Dark appearance value of ``DBColor/elevatedSurface``.
        public static let elevated = Color("neutro-elevado", bundle: .module)
        /// Dark appearance value of ``DBColor/border``.
        public static let border = Color("neutro-borde", bundle: .module)
        /// Light appearance value of ``DBColor/secondaryText``.
        public static let graphite = Color("neutro-grafito", bundle: .module)
        /// A muted neutral that no semantic role uses.
        public static let muted = Color("neutro-tenue", bundle: .module)
        /// Dark appearance value of ``DBColor/secondaryText``.
        public static let secondary = Color("neutro-secundario", bundle: .module)
        /// A lavender neutral that no semantic role uses.
        public static let lavender = Color("neutro-lavanda", bundle: .module)
        /// A mist neutral that no semantic role uses.
        public static let mist = Color("neutro-niebla", bundle: .module)
        /// Light appearance value of ``DBColor/border``.
        public static let divider = Color("neutro-division", bundle: .module)
        /// Light appearance value of ``DBColor/background``.
        public static let light = Color("neutro-claro", bundle: .module)
        /// Light ``DBColor/elevatedSurface`` and dark ``DBColor/primaryText``.
        public static let ice = Color("neutro-hielo", bundle: .module)
        /// Light ``DBColor/surface`` and text over filled brand colors.
        public static let white = Color("neutro-blanco", bundle: .module)
    }

    /// The raw success and warning pairs behind the semantic feedback colors.
    public enum Feedback {
        /// The dark coral of a warning pair.
        public static let coralInk = Color("estado-coral-tinta", bundle: .module)
        /// The light coral of a warning pair.
        public static let coral = Color("estado-coral", bundle: .module)
        /// The dark mint of a success pair.
        public static let mintInk = Color("estado-menta-tinta", bundle: .module)
        /// The light mint of a success pair.
        public static let mint = Color("estado-menta", bundle: .module)
        /// The red that marks an invalid value in light appearance.
        public static let red = Color("estado-rojo", bundle: .module)
    }

    private let colorScheme: ColorScheme

    /// Resolves the semantic colors for an appearance.
    ///
    /// Views normally read `theme.colors` instead of creating this value.
    ///
    /// - Parameter colorScheme: The appearance the semantic colors follow.
    public init(colorScheme: ColorScheme) {
        self.colorScheme = colorScheme
    }

    /// The screen background.
    public var background: Color { resolve(light: Neutral.light, dark: Neutral.background) }
    /// The fill of cards, inputs and other content surfaces.
    public var surface: Color { resolve(light: Neutral.white, dark: Neutral.surface) }
    /// A surface that sits above ``surface``, such as an assistant chat bubble.
    public var elevatedSurface: Color { resolve(light: Neutral.ice, dark: Neutral.elevated) }
    /// Strokes and dividers.
    public var border: Color { resolve(light: Neutral.divider, dark: Neutral.border) }
    /// Titles and body text.
    public var primaryText: Color { resolve(light: Neutral.surface, dark: Neutral.ice) }
    /// Subtitles, captions and supporting text.
    public var secondaryText: Color { resolve(light: Neutral.graphite, dark: Neutral.secondary) }
    /// Main brand action and emphasis color.
    public var primary: Color { resolve(light: Violet.intense, dark: Violet.indigo) }
    /// Supporting brand color for secondary controls and assistant content.
    public var secondary: Color { resolve(light: Violet.indigo, dark: Violet.accent) }
    /// Quiet brand color for tertiary controls and subtle emphasis.
    public var tertiary: Color { resolve(light: Violet.intense, dark: Violet.lilac) }
    /// Content drawn over ``primary``.
    public var onPrimary: Color { Neutral.white }
    /// Content drawn over ``secondary``.
    public var onSecondary: Color { resolve(light: Neutral.white, dark: Neutral.white) }
    /// Content drawn over ``tertiary``.
    public var onTertiary: Color { resolve(light: Violet.ink, dark: Neutral.ice) }
    /// Decorative emphasis, such as icons and tinted backgrounds.
    public var accent: Color { resolve(light: Violet.intense, dark: Violet.lilac) }
    /// Interactive elements such as checks and highlighted cards.
    public var action: Color { resolve(light: Violet.intense, dark: Violet.action) }
    /// Content drawn over ``action``.
    public var onAction: Color { resolve(light: Neutral.white, dark: Violet.deep) }
    /// The background of a selected item.
    public var selection: Color { resolve(light: Violet.pale, dark: Violet.selection) }
    /// The background of a success message.
    public var successBackground: Color { resolve(light: Feedback.mint, dark: Feedback.mintInk) }
    /// Text over ``successBackground``.
    public var successText: Color { resolve(light: Feedback.mintInk, dark: Feedback.mint) }
    /// The background of a warning message.
    public var warningBackground: Color { resolve(light: Feedback.coral, dark: Feedback.coralInk) }
    /// Text over ``warningBackground``.
    public var warningText: Color { resolve(light: Feedback.coralInk, dark: Feedback.coral) }
    /// The border and message of an invalid value.
    public var error: Color { resolve(light: Feedback.red, dark: Feedback.coral) }

    private func resolve(light: Color, dark: Color) -> Color {
        colorScheme == .dark ? dark : light
    }
}
