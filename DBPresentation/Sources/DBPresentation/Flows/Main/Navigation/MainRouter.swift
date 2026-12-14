//
//  MainRouter.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation
import Observation

/// The router of the flow after sign in: the visible section and the history of each one.
@MainActor
@Observable
final class MainRouter {
    var tab: MainTab = .home {
        didSet {
            guard tab == .bro, oldValue != .bro else { return }
            returnTab = oldValue
            chatVisits += 1
        }
    }
    /// How many times the chat section was entered. Each visit offers to resume a session.
    private(set) var chatVisits = 0
    /// The section to go back to from the chat, which covers the tab bar.
    private(set) var returnTab: MainTab = .home
    private var paths: [MainTab: [MainRoute]] = [:]
    private(set) var conversationToResume: UUID?
    /// Whether the programming school covers the flow. It has its own router.
    var isShowingSchool = false

    /// The visible section as the value that the tab bar selects.
    var selection: String {
        get { tab.rawValue }
        set { tab = MainTab(rawValue: newValue) ?? .home }
    }

    subscript(path tab: MainTab) -> [MainRoute] {
        get { paths[tab] ?? [] }
        set { paths[tab] = newValue }
    }

    func select(_ tab: MainTab) {
        self.tab = tab
    }

    func openSchool() {
        isShowingSchool = true
    }

    func leaveChat() {
        tab = returnTab
    }

    /// Adds a destination to the visible section.
    func push(_ route: MainRoute) {
        guard self[path: tab].last != route else { return }
        self[path: tab].append(route)
    }

    func pop() {
        _ = paths[tab]?.popLast()
    }

    /// Returns from the history to the chat, which opens the chosen conversation.
    func resume(_ conversationID: UUID) {
        conversationToResume = conversationID
        pop()
    }

    /// Hands over the conversation chosen in the history, only once.
    func takeConversationToResume() -> UUID? {
        defer { conversationToResume = nil }
        return conversationToResume
    }
}
