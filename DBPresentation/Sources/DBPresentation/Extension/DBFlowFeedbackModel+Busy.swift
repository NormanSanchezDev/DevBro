//
//  DBFlowFeedbackModel+Busy.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem

extension DBFlowFeedbackModel {
    /// The progress indicator of a flow, labelled with this module's strings.
    init(busy: Bool) {
        self.init(loadingTitle: "flow_loading", isBusy: busy, bundle: .module)
    }
}
