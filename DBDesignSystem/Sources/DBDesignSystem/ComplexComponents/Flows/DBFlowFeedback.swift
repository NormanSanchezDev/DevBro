import SwiftUI

/// Shows the progress of an operation.
///
/// It never draws text on screen, so it cannot be used to report a result. Messages
/// and errors belong in a popup, such as `dbPopup(_:onConfirm:onCancel:)`.
///
/// ## Example
///
/// ```swift
/// DBFlowFeedback(model: .init(
///     loadingTitle: "flow_loading",
///     isBusy: true,
///     bundle: .module
/// ))
/// ```
public struct DBFlowFeedback: View {
    private let model: DBFlowFeedbackModel

    /// Creates the progress indicator from its model.
    ///
    /// - Parameter model: The progress state. While idle, nothing shows.
    public init(model: DBFlowFeedbackModel) {
        self.model = model
    }

    public var body: some View {
        if model.isBusy {
            ProgressView()
                .accessibilityLabel(Text(model.loadingTitle, bundle: model.bundle))
        }
    }
}
