//
//  DBRequirementList.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// A list of rules that check themselves as the user meets them.
///
/// Each row is read by assistive technologies as its title followed by whether it is met.
///
/// ## Example
///
/// ```swift
/// DBRequirementList(model: .init(items: [
///     .init(id: "length", title: "password_rule_length", isMet: true)
/// ], bundle: .module))
/// ```
public struct DBRequirementList: View {
    @Environment(\.dbTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let model: DBRequirementListModel

    /// Creates the list from its model.
    ///
    /// - Parameter model: The rules and whether each one is met.
    public init(model: DBRequirementListModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DBSpacing.space4) {
            ForEach(model.items) { item in
                row(item)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ item: DBRequirementListModel.Item) -> some View {
        HStack(spacing: DBSpacing.space8) {
            Image(systemName: item.isMet ? "checkmark.square.fill" : "square")
                .foregroundStyle(item.isMet ? theme.colors.action : theme.colors.secondaryText)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: DBSize.size20, height: DBSize.size20)
            Text(item.title, bundle: model.bundle ?? .module)
                .dbTypography(theme.typography.label)
                .foregroundStyle(item.isMet ? theme.colors.primaryText : theme.colors.secondaryText)
        }
        .animation(reduceMotion ? nil : .snappy, value: item.isMet)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isStaticText)
        .accessibilityLabel(Text(item.title, bundle: model.bundle ?? .module))
        .accessibilityValue(Text(item.isMet ? "requirement_met" : "requirement_pending", bundle: .module))
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    DBRequirementList(model: .init(items: [
        .init(id: "length", title: "8 characters", isMet: true),
        .init(id: "number", title: "1 number", isMet: false)
    ], bundle: .main))
    .padding(DBSpacing.medium)
}
#endif
