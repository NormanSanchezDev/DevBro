//
//  SwiftSyntaxTheme.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Provides colors for the code surface and its Swift syntax tokens.
public struct SwiftSyntaxTheme {

    public let background: Color
    public let foreground: Color
    public let keyword: Color
    public let type: Color
    public let declaration: Color
    public let function: Color
    public let string: Color
    public let number: Color
    public let comment: Color
    public let attribute: Color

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
