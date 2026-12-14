//
//  DBChip.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI

/// A small capsule that says where something belongs. It is not a button.
///
/// ## Example
///
/// ```swift
/// DBChip(model: .init(title: "school_name", systemImage: "book", bundle: .module))
/// ```
public struct DBChip: View {
    @Environment(\.dbTheme) private var theme
    private let model: DBChipModel

    /// Creates the chip.
    ///
    /// - Parameter model: The label and symbol.
    public init(model: DBChipModel) {
        self.model = model
    }

    public var body: some View {
        HStack(spacing: DBSpacing.space4) {
            if let systemImage = model.systemImage {
                Image(systemName: systemImage)
                    .accessibilityHidden(true)
            }
            Text(model.title, bundle: model.bundle ?? .module)
        }
        .dbTypography(theme.typography.label)
        .foregroundStyle(theme.colors.accent)
        .padding(.horizontal, DBSpacing.space12)
        .padding(.vertical, DBSpacing.space5)
        .background(theme.colors.selection, in: .capsule)
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    DBChip(model: .init(title: "Programming foundations", systemImage: "curlybraces"))
        .padding(DBSpacing.medium)
}
#endif
