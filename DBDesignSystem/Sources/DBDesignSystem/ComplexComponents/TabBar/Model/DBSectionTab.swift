//
//  DBSectionTab.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

/// A titled group of tabs. It heads a sidebar section where the tab bar can become a sidebar.
///
/// ## Example
///
/// ```swift
/// let practice = DBSectionTab(
///     id: "practice",
///     "tab_section_practice",
///     tabs: [DBTab(id: "quiz", "tab_quiz", icon: "brain")]
/// )
/// ```
public struct DBSectionTab: Identifiable {
    /// The stable identifier of the section.
    public let id: String
    /// The localized heading of the section, read from the model's bundle.
    public let sectionName: LocalizedStringKey
    /// The tabs of the section.
    public let sectionTabs: [DBTab]

    /// Creates a section.
    ///
    /// - Parameters:
    ///   - id: The stable identifier of the section.
    ///   - sectionName: The localized heading.
    ///   - tabs: The tabs that the section groups.
    public init(id: String, _ sectionName: LocalizedStringKey, tabs: [DBTab]) {
        self.id = id
        self.sectionName = sectionName
        self.sectionTabs = tabs
    }
}
