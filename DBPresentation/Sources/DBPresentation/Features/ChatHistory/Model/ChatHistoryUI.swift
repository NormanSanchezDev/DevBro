//
//  ChatHistoryUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

struct ChatHistoryUI {
    let title: LocalizedStringKey = "chat_history_title"
    let searchPrompt: LocalizedStringKey = "chat_history_search"

    var empty: String { String(localized: "chat_history_empty", bundle: .module) }
    var noMatches: String { String(localized: "chat_history_no_matches", bundle: .module) }
}
