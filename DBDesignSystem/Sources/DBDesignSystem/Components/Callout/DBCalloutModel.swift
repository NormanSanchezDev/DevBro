//
//  DBCalloutModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Supplies the texts and intent of a ``DBCallout``.
///
/// ## Example
///
/// ```swift
/// let model = DBCalloutModel(
///     title: .init("analogy_title", type: .headline, bundle: .module),
///     description: .init("analogy_text", bundle: .module),
///     type: .tip
/// )
/// ```
public struct DBCalloutModel {
    let title: DBTextModel
    let description: DBTextModel?
    let type: DBCalloutType

    /// Creates the callout description.
    ///
    /// - Parameters:
    ///   - title: The heading.
    ///   - description: The text under the heading.
    ///   - type: The intent, which selects the symbol and tint.
    public init(
        title: DBTextModel,
        description: DBTextModel? = nil,
        type: DBCalloutType = .info
    ) {
        self.title = title
        self.description = description
        self.type = type
    }
}
