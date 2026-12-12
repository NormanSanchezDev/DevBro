//
//  DBChatTypingIndicator.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Indicates that the assistant is typing. The dots stay static when Reduce Motion is enabled.
///
/// ## Example
///
/// ```swift
/// if viewModel.isResponding {
///     DBChatTypingIndicator()
/// }
/// ```
public struct DBChatTypingIndicator: View {

    @Environment(\.dbTheme)
    private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var isAnimating = false

    /// Creates the indicator.
    public init() {}

    public var body: some View {
        HStack {
            HStack(spacing: DBSpacing.space8) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(theme.colors.secondary)
                        .frame(width: DBSize.size8, height: DBSize.size8)
                        .opacity(reduceMotion || isAnimating ? 1 : 0.3)
                        .animation(
                            reduceMotion ? nil : .easeInOut(duration: 0.6)
                                .repeatForever()
                                .delay(Double(index) * 0.2),
                            value: isAnimating
                        )
                }
            }
            .padding(.horizontal, DBSpacing.space16)
            .padding(.vertical, DBSpacing.space12)
            .background(theme.colors.elevatedSurface, in: Capsule())

            Spacer(minLength: DBSpacing.space48)
        }
        .onChange(of: reduceMotion, initial: true) { _, reduceMotion in
            isAnimating = !reduceMotion
        }
        .accessibilityLabel("SwiftBro está escribiendo")
    }
}
