import SwiftUI

/// The layout of a flow step: background, optional header, scrolling content and bottom actions.
///
/// Actions stay pinned in the bottom safe area while the content scrolls.
///
/// ## Example
///
/// ```swift
/// DBFlowPage(header: .init(title: "main_title", subtitle: "main_summary", bundle: .module)) {
///     DBText(model: .init("main_detail", bundle: .module))
/// } actions: {
///     DBButton(model: .init(title: "flow_continue", bundle: .module))
/// }
/// ```
public struct DBFlowPage<Content: View, Actions: View>: View {
    private let header: DBHeaderModel?
    private let content: Content
    private let actions: Actions

    /// Creates a page with its content, its actions and an optional header.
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
                    content
                }
                .frame(maxWidth: .infinity)
                .padding(DBSpacing.medium)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .safeAreaInset(edge: .bottom) {
            DBActionBar {
                actions
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

extension DBFlowPage where Actions == EmptyView {
    /// Creates a page without bottom actions.
    ///
    /// - Parameters:
    ///   - header: The title and subtitle at the top of the scrolling content.
    ///   - content: The views below the header, stacked vertically.
    public init(header: DBHeaderModel, @ViewBuilder content: () -> Content) {
        self.init(header: header, content: content) {
            EmptyView()
        }
    }
}
