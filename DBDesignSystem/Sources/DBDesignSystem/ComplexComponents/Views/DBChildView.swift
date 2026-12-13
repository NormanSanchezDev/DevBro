//
//  DBChildView.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

/// The layout of a screen inside a section of the app: themed background, optional header,
/// scrolling content and optional actions pinned at the bottom.
///
/// Unlike ``DBFlowPage``, it keeps the navigation title style of the screen that uses it
/// and aligns its content to the leading edge.
///
/// ## Example
///
/// ```swift
/// DBChildView(header: .init(title: "main_title", subtitle: "main_summary", bundle: .module)) {
///     DBText(model: .init("main_detail", bundle: .module))
/// } actions: {
///     DBButton(model: .init(title: "flow_continue", bundle: .module)) {
///         viewModel.continueFlow()
///     }
/// }
/// ```
public struct DBChildView<Content: View, Actions: View>: View {
    private let header: DBHeaderModel?
    private let content: Content
    private let actions: Actions

    /// Creates a screen with its content, its actions and an optional header.
    ///
    /// - Parameters:
    ///   - header: The title and subtitle at the top of the scrolling content. `nil` shows none.
    ///   - content: The views below the header, stacked vertically.
    ///   - actions: The buttons of the bottom bar, primary action first.
    public init(
        header: DBHeaderModel? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder actions: () -> Actions
    ) {
        self.header = header
        self.content = content()
        self.actions = actions()
    }

    public var body: some View {
        DBBackground {
            ScrollView {
                VStack(alignment: .leading, spacing: DBSpacing.small) {
                    if let header {
                        DBHeaderView(model: header)
                            .accessibilityAddTraits(.isHeader)
                    }
                    VStack(alignment: .leading, spacing: DBSpacing.small) {
                        content
                    }
                    .padding(.top, DBSpacing.medium)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, DBSpacing.medium)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if Actions.self != EmptyView.self {
                DBActionBar {
                    actions
                }
            }
        }
    }
}

extension DBChildView where Actions == EmptyView {
    /// Creates a screen without bottom actions.
    ///
    /// - Parameters:
    ///   - header: The title and subtitle at the top of the scrolling content. `nil` shows none.
    ///   - content: The views below the header, stacked vertically.
    public init(header: DBHeaderModel? = nil, @ViewBuilder content: () -> Content) {
        self.init(header: header, content: content) {
            EmptyView()
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview("Single action") {
    ChildViewWithSingleButton()
}

#Preview("Two actions") {
    ChildViewWithTwoButtons()
}

#Preview("Three actions") {
    ChildViewWithThreeButtons()
}
#endif
