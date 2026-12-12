//
//  ErrorUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem

public struct ErrorUI {
    let header: DBHeaderModel
    let retryButton = DBButtonModel(title: "flow_retry", bundle: .module)

    init(message: FlowMessage) {
        header = .init(title: "auth_error_title", subtitle: message.text, bundle: .module)
    }
}
