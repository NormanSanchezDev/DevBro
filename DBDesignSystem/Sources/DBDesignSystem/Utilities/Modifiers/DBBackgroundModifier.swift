//
//  DBBackgroundModifier.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

/// Draws the fill of a ``DBBackgroundStyle`` behind a view.
///
/// ## Example
///
/// ```swift
/// Text(verbatim: "DevBro")
///     .dbBackgroundStyle(.gradient)
/// ```
public struct DBBackgroundModifier: ViewModifier {
    @Environment(\.dbTheme) private var theme
    let style: DBBackgroundStyle

    public func body(content: Content) -> some View {
        content
            .background {
                background
            }
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .surface:
            theme.colors.surface
        case .plane:
            theme.colors.primary
        case .gradient:
            DBAnimatedGradient()
        }
    }
}
