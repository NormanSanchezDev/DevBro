//
//  DBPopupModel+FlowMessage.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import SwiftUI

extension DBPopupModel {
    /// The dialog that reports a flow state, using the strings of this module.
    init(notice: FlowMessage) {
        self.init(
            title: LocalizedStringKey(notice.titleKey),
            message: notice.text,
            confirmTitle: "popup_understood",
            bundle: .module,
            showsMascot: true
        )
    }
}
