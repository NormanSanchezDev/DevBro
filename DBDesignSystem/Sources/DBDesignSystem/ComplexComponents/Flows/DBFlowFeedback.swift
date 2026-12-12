import SwiftUI

/// Shows the progress of an operation and the message it produced.
///
/// The component knows nothing about app errors. The caller maps its own states to
/// localized keys and passes the bundle that owns them.
///
/// ## Example
///
/// ```swift
/// DBFlowFeedback(model: .init(
///     message: "flow_save_failed",
///     loadingTitle: "flow_loading",
///     isBusy: false,
///     bundle: .module
/// ))
/// ```
public struct DBFlowFeedback: View {
    private let model: DBFlowFeedbackModel

    /// Creates the feedback from its model.
    ///
    /// - Parameter model: The progress state and message. With neither, nothing shows.
    public init(model: DBFlowFeedbackModel) {
        self.model = model
    }

    public var body: some View {
        if model.isBusy {
            ProgressView {
                Text(model.loadingTitle, bundle: model.bundle)
            }
        }
        if let message = model.message {
            DBText(model: .init(message, isMultiline: true, bundle: model.bundle))
                .accessibilityAddTraits(.updatesFrequently)
        }
    }
}
