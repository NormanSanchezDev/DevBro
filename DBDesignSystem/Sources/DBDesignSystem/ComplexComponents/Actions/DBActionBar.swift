import SwiftUI

/// Stacks the actions of a screen with the margins and spacing they share.
///
/// Place it in a bottom safe area inset, with the primary action first.
///
/// ## Example
///
/// ```swift
/// .safeAreaInset(edge: .bottom) {
///     DBActionBar {
///         DBButton(model: .init(title: "flow_continue", bundle: .module))
///     }
/// }
/// ```
public struct DBActionBar<Content: View>: View {
    private let content: Content

    /// Creates the bar from its actions, listed from top to bottom.
    ///
    /// - Parameter content: The buttons and their feedback.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: DBSpacing.space8) {
            content
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, DBSpacing.medium)
        .padding(.vertical, DBSpacing.space8)
    }
}
