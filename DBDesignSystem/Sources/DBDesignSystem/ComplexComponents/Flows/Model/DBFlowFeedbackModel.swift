import SwiftUI

/// Describes the progress and message shown by a ``DBFlowFeedback``.
///
/// ## Example
///
/// ```swift
/// let model = DBFlowFeedbackModel(
///     message: nil,
///     loadingTitle: "flow_loading",
///     isBusy: true,
///     bundle: .module
/// )
/// ```
public struct DBFlowFeedbackModel {
    /// The localized message, or `nil` when there is nothing to report.
    public let message: LocalizedStringKey?
    /// The label of the progress indicator.
    public let loadingTitle: LocalizedStringKey
    /// Shows the progress indicator while an operation runs.
    public let isBusy: Bool
    /// The bundle that owns both strings.
    public let bundle: Bundle

    /// Creates the feedback content.
    ///
    /// - Parameters:
    ///   - message: An optional localized message.
    ///   - loadingTitle: The label of the progress indicator.
    ///   - isBusy: Whether an operation is running.
    ///   - bundle: The bundle of the module that owns the strings, usually the caller's `.module`.
    public init(
        message: LocalizedStringKey?,
        loadingTitle: LocalizedStringKey,
        isBusy: Bool,
        bundle: Bundle
    ) {
        self.message = message
        self.loadingTitle = loadingTitle
        self.isBusy = isBusy
        self.bundle = bundle
    }
}
