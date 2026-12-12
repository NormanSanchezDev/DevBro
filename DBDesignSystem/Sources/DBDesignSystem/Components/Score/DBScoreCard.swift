//
//  DBScoreCard.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// Presents a score out of one hundred with a caption and a progress bar.
///
/// ## Example
///
/// ```swift
/// DBScoreCard(model: .init(score: 76, caption: "score_caption", bundle: .module))
/// ```
public struct DBScoreCard: View {
    @Environment(\.dbTheme) private var theme
    private let model: DBScoreCardModel

    /// Creates the card.
    ///
    /// - Parameter model: The score and its caption.
    public init(model: DBScoreCardModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DBSpacing.space8) {
            Text(verbatim: "\(model.score) / 100")
                .dbTypography(theme.typography.title)
                .foregroundStyle(theme.colors.primaryText)
            Text(model.caption, bundle: model.bundle)
                .dbTypography(theme.typography.label)
                .foregroundStyle(theme.colors.secondaryText)
            ProgressView(value: Double(model.score), total: 100)
                .tint(theme.colors.accent)
                .accessibilityHidden(true)
        }
        .padding(DBSpacing.space16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.colors.surface, in: .rect(cornerRadius: DBRadius.radius14))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    DBScoreCard(model: .init(score: 76, caption: "Overall score"))
        .padding(DBSpacing.medium)
}
#endif
