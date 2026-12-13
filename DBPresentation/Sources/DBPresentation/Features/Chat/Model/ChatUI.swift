//
//  ChatUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import SwiftUI

struct ChatUI {
    let composer = DBChatComposerModel(placeholder: "chat_placeholder", sendLabel: "chat_send", bundle: .module)
    let resumePopup = DBPopupModel(
        title: "chat_resume_title",
        message: "chat_resume_message",
        confirmTitle: "chat_resume_confirm",
        cancelTitle: "chat_resume_cancel",
        bundle: .module,
        showsMascot: true
    )

    var placeholder: DBPlaceholderModel {
        DBPlaceholderModel(
            title: String(localized: "chat_empty_title", bundle: .module),
            description: String(localized: "chat_empty_detail", bundle: .module),
            image: .init(systemImage: "apple.intelligence"),
            animatesSystemImage: true
        )
    }
}
