import DBDesignSystem
import SwiftUI

struct FlowPage<Content: View>: View {
    let header: DBHeaderModel
    @ViewBuilder let content: Content

    var body: some View {
        DBBackground {
            ScrollView {
                VStack(alignment: .leading, spacing: DBSpacing.small) {
                    DBHeaderView(model: header)
                        .accessibilityAddTraits(.isHeader)
                    content
                }
                .frame(maxWidth: 520)
                .padding(DBSpacing.medium)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FlowFeedback: View {
    let message: FlowMessage?
    let busy: Bool

    var body: some View {
        if busy {
            ProgressView {
                Text("flow_loading", bundle: .module)
            }
        }
        if let message {
            DBText(model: .init(message.text, isMultiline: true, bundle: .module))
                .accessibilityAddTraits(.updatesFrequently)
        }
    }
}

public struct AppConfigurationErrorView: View {
    private let retry: () -> Void

    public init(retry: @escaping () -> Void) { self.retry = retry }

    public var body: some View {
        FlowPage(header: .init(title: "flow_startup_title", subtitle: "flow_configuration_failed", bundle: .module)) {
            DBButton(model: .init(title: "flow_retry", bundle: .module), onAction: retry)
        }
    }
}
