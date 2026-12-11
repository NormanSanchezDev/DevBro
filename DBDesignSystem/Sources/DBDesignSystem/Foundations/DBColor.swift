import SwiftUI

/// DevBro's primitive palette and appearance-aware semantic colors.
public struct DBColor: Sendable {
    public enum Violet {
        public static let ink = Color("violeta-tinta", bundle: .module)
        public static let deep = Color("violeta-profundo", bundle: .module)
        public static let selection = Color("violeta-seleccion", bundle: .module)
        public static let indigo = Color("violeta-indigo", bundle: .module)
        public static let intense = Color("violeta-intenso", bundle: .module)
        public static let electric = Color("violeta-electrico", bundle: .module)
        public static let accent = Color("violeta-acento", bundle: .module)
        public static let lilac = Color("violeta-lila", bundle: .module)
        public static let glow = Color("violeta-brillo", bundle: .module)
        public static let action = Color("violeta-accion", bundle: .module)
        public static let soft = Color("violeta-suave", bundle: .module)
        public static let pale = Color("violeta-palido", bundle: .module)
    }

    public enum Neutral {
        public static let background = Color("neutro-fondo", bundle: .module)
        public static let surface = Color("neutro-superficie", bundle: .module)
        public static let elevated = Color("neutro-elevado", bundle: .module)
        public static let border = Color("neutro-borde", bundle: .module)
        public static let graphite = Color("neutro-grafito", bundle: .module)
        public static let muted = Color("neutro-tenue", bundle: .module)
        public static let secondary = Color("neutro-secundario", bundle: .module)
        public static let lavender = Color("neutro-lavanda", bundle: .module)
        public static let mist = Color("neutro-niebla", bundle: .module)
        public static let divider = Color("neutro-division", bundle: .module)
        public static let light = Color("neutro-claro", bundle: .module)
        public static let ice = Color("neutro-hielo", bundle: .module)
        public static let white = Color("neutro-blanco", bundle: .module)
    }

    public enum Feedback {
        public static let coralInk = Color("estado-coral-tinta", bundle: .module)
        public static let coral = Color("estado-coral", bundle: .module)
        public static let mintInk = Color("estado-menta-tinta", bundle: .module)
        public static let mint = Color("estado-menta", bundle: .module)
    }

    private let colorScheme: ColorScheme

    public init(colorScheme: ColorScheme) {
        self.colorScheme = colorScheme
    }

    public var background: Color { resolve(light: Neutral.light, dark: Neutral.background) }
    public var surface: Color { resolve(light: Neutral.white, dark: Neutral.surface) }
    public var elevatedSurface: Color { resolve(light: Neutral.ice, dark: Neutral.elevated) }
    public var border: Color { resolve(light: Neutral.divider, dark: Neutral.border) }
    public var primaryText: Color { resolve(light: Neutral.surface, dark: Neutral.ice) }
    public var secondaryText: Color { resolve(light: Neutral.graphite, dark: Neutral.secondary) }
    /// Main brand action and emphasis color.
    public var primary: Color { resolve(light: Violet.intense, dark: Violet.indigo) }
    /// Supporting brand color for secondary controls and assistant content.
    public var secondary: Color { resolve(light: Violet.indigo, dark: Violet.accent) }
    /// Quiet brand color for tertiary controls and subtle emphasis.
    public var tertiary: Color { resolve(light: Violet.intense, dark: Violet.lilac) }
    public var onPrimary: Color { Neutral.white }
    public var onSecondary: Color { resolve(light: Neutral.white, dark: Neutral.white) }
    public var onTertiary: Color { resolve(light: Violet.ink, dark: Neutral.ice) }
    public var accent: Color { resolve(light: Violet.intense, dark: Violet.lilac) }
    public var action: Color { resolve(light: Violet.intense, dark: Violet.action) }
    public var onAction: Color { resolve(light: Neutral.white, dark: Violet.deep) }
    public var selection: Color { resolve(light: Violet.pale, dark: Violet.selection) }
    public var successBackground: Color { resolve(light: Feedback.mint, dark: Feedback.mintInk) }
    public var successText: Color { resolve(light: Feedback.mintInk, dark: Feedback.mint) }
    public var warningBackground: Color { resolve(light: Feedback.coral, dark: Feedback.coralInk) }
    public var warningText: Color { resolve(light: Feedback.coralInk, dark: Feedback.coral) }

    private func resolve(light: Color, dark: Color) -> Color {
        colorScheme == .dark ? dark : light
    }
}
