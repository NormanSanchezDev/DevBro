//
//  DBScoreCardModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// Configures a score out of one hundred and its localized caption.
///
/// ## Example
///
/// ```swift
/// let model = DBScoreCardModel(score: 76, caption: "score_caption", bundle: .module)
/// ```
public struct DBScoreCardModel {
    let score: Int
    let caption: LocalizedStringKey
    let bundle: Bundle?

    /// Creates the content of a score card.
    ///
    /// - Parameters:
    ///   - score: The value to show. It is limited to the range from 0 to 100.
    ///   - caption: The localized meaning of the value.
    ///   - bundle: The bundle that owns the key. `nil` uses the main bundle.
    public init(score: Int, caption: LocalizedStringKey, bundle: Bundle? = nil) {
        self.score = min(max(score, 0), 100)
        self.caption = caption
        self.bundle = bundle
    }
}
