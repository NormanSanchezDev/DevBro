import SwiftUI

/// Describes the progress shown by a ``DBFlowFeedback``.
///
/// ## Example
///
/// ```swift
/// let model = DBFlowFeedbackModel(
///     loadingTitle: "flow_loading",
///     isBusy: true,
///     bundle: .module
/// )
/// ```
public struct DBFlowFeedbackModel {
    /// The accessibility label of the progress indicator.
    public let loadingTitle: LocalizedStringKey
    /// Shows the progress indicator while an operation runs.
    public let isBusy: Bool
    /// The bundle that owns the label.
    public let bundle: Bundle

    /// Creates the progress content.
    ///
    /// - Parameters:
    ///   - loadingTitle: The accessibility label of the progress indicator.
    ///   - isBusy: Whether an operation is running.
    ///   - bundle: The bundle of the module that owns the label, usually the caller's `.module`.
    public init(
        loadingTitle: LocalizedStringKey,
        isBusy: Bool,
        bundle: Bundle
    ) {
        self.loadingTitle = loadingTitle
        self.isBusy = isBusy
        self.bundle = bundle
    }
}
