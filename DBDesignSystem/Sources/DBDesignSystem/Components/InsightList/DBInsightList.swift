//
//  DBInsightList.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// A heading followed by short findings, each with the same symbol. It draws nothing
/// when there are no findings.
///
/// ## Example
///
/// ```swift
/// DBInsightList(model: .init(
///     title: "strengths",
///     systemImage: "checkmark.circle",
///     items: ["area_testing"],
///     bundle: .module
/// ))
/// ```
public struct DBInsightList: View {
    @Environment(\.dbTheme) private var theme
    private let model: DBInsightListModel

    /// Creates the list.
    ///
    /// - Parameter model: The heading, symbol and rows.
    public init(model: DBInsightListModel) {
        self.model = model
    }

    public var body: some View {
        if !model.items.isEmpty {
            VStack(alignment: .leading, spacing: DBSpacing.space8) {
                Text(model.title, bundle: model.bundle)
                    .dbTypography(theme.typography.subtitle)
                    .foregroundStyle(theme.colors.primaryText)
                    .accessibilityAddTraits(.isHeader)
                ForEach(model.items.indices, id: \.self) { index in
                    Label {
                        Text(model.items[index], bundle: model.bundle)
                            .dbTypography(theme.typography.body)
                            .foregroundStyle(theme.colors.secondaryText)
                    } icon: {
                        Image(systemName: model.systemImage)
                            .foregroundStyle(theme.colors.accent)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    DBInsightList(model: .init(title: "Strengths", systemImage: "checkmark.circle", items: ["Testing"]))
        .padding(DBSpacing.medium)
}
#endif
