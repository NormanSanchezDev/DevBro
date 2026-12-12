import SwiftUI

/// The scrolling page layout of a flow step: background, header, and content.
///
/// ```swift
/// DBFlowPage(header: .init(title: "main_title", subtitle: "main_summary", bundle: .module)) {
///     DBButton(model: .init(title: "flow_continue", bundle: .module))
/// }
/// ```
public struct DBFlowPage<Content: View>: View {
    private let header: DBHeaderModel
    private let content: Content

    /// Creates a page with a header and the content shown below it.
    public init(header: DBHeaderModel, @ViewBuilder content: () -> Content) {
        self.header = header
        self.content = content()
    }

    public var body: some View {
        DBBackground {
            ScrollView {
                VStack(alignment: .leading, spacing: DBSpacing.small) {
                    DBHeaderView(model: header)
                        .accessibilityAddTraits(.isHeader)
                    content
                }
                .frame(maxWidth: .infinity)
                .padding(DBSpacing.medium)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
