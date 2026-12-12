//
//  DBInsightListModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// Configures a titled list of short findings.
///
/// ## Example
///
/// ```swift
/// let model = DBInsightListModel(
///     title: "strengths",
///     systemImage: "checkmark.circle",
///     items: ["area_testing", "area_concurrency"],
///     bundle: .module
/// )
/// ```
public struct DBInsightListModel {
    let title: LocalizedStringKey
    let systemImage: String
    let items: [LocalizedStringKey]
    let bundle: Bundle?

    /// Creates the content of a list.
    ///
    /// - Parameters:
    ///   - title: The localized heading.
    ///   - systemImage: The SF Symbol shown before each row.
    ///   - items: The localized rows.
    ///   - bundle: The bundle that owns the keys. `nil` uses the main bundle.
    public init(
        title: LocalizedStringKey,
        systemImage: String,
        items: [LocalizedStringKey],
        bundle: Bundle? = nil
    ) {
        self.title = title
        self.systemImage = systemImage
        self.items = items
        self.bundle = bundle
    }
}
