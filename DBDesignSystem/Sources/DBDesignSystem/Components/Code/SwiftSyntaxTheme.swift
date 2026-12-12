//
//  SwiftSyntaxTheme.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Provides colors for the code surface and its Swift syntax tokens.
///
/// ``CodeVisualizer`` applies it automatically. Create one to color your own code view.
///
/// ## Example
///
/// ```swift
/// @Environment(\.colorScheme) private var colorScheme
///
/// let theme = SwiftSyntaxTheme.xcode(colorScheme: colorScheme)
/// Text("let answer = 42")
///     .foregroundStyle(theme.foreground)
///     .background(theme.background)
/// ```
public struct SwiftSyntaxTheme {

    /// The fill behind the code.
    public let background: Color
    /// Text that matches no token.
    public let foreground: Color
    /// Language keywords such as `let` and `func`.
    public let keyword: Color
    /// Type names.
    public let type: Color
    /// Names introduced by a declaration.
    public let declaration: Color
    /// Function and method calls.
    public let function: Color
    /// String literals.
    public let string: Color
    /// Numeric literals.
    public let number: Color
    /// Comments.
    public let comment: Color
    /// Attributes such as `@State`.
    public let attribute: Color

    /// The colors modeled on Xcode's default themes.
    ///
    /// - Parameter colorScheme: The appearance the colors follow.
    /// - Returns: The light or dark syntax theme.
    public static func xcode(
        colorScheme: ColorScheme
    ) -> SwiftSyntaxTheme {

        let isDark = colorScheme == .dark

        return SwiftSyntaxTheme(
            background: Color(
                isDark ? .black : .white
            ),
            foreground: .primary,

            keyword: isDark
                ? Color(red: 1.00, green: 0.38, blue: 0.65)
                : Color(red: 0.62, green: 0.15, blue: 0.58),

            type: isDark
                ? Color(red: 0.82, green: 0.66, blue: 1.00)
                : Color(red: 0.42, green: 0.21, blue: 0.67),

            declaration: isDark
                ? Color(red: 0.37, green: 0.79, blue: 0.97)
                : Color(red: 0.04, green: 0.31, blue: 0.48),

            function: isDark
                ? Color(red: 0.63, green: 0.40, blue: 0.90)
                : Color(red: 0.20, green: 0.43, blue: 0.46),

            string: isDark
                ? Color(red: 0.99, green: 0.42, blue: 0.37)
                : Color(red: 0.77, green: 0.10, blue: 0.09),

            number: isDark
                ? Color(red: 0.82, green: 0.75, blue: 0.41)
                : Color(red: 0.11, green: 0.00, blue: 0.81),

            comment: .secondary,

            attribute: isDark
                ? Color(red: 0.99, green: 0.56, blue: 0.25)
                : Color(red: 0.39, green: 0.22, blue: 0.13)
        )
    }
}
