import DBDesignSystem

extension DBFlowFeedbackModel {
    /// Maps a flow state to the feedback component, using the strings of this module.
    init(message: FlowMessage?, busy: Bool) {
        self.init(
            message: message?.text,
            loadingTitle: "flow_loading",
            isBusy: busy,
            bundle: .module
        )
    }
}
