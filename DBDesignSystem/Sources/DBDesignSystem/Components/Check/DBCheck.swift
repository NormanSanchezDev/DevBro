//
//  DBCheck.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Displays a standalone selection control or a decorative check inside another control.
///
/// A standalone check reports the next selection through its callback. Supply
/// an updated model to reflect the selection. A decorative check reserves its
/// space in each state and leaves accessibility semantics to its parent.
///
/// ## Example
///
/// ```swift
/// struct TermsRow: View {
///     @State private var accepted = false
///
///     var body: some View {
///         DBCheck(model: .init(
///             title: .init("terms_title", bundle: .module),
///             state: accepted ? .checked : .unchecked,
///             onChange: { accepted = $0 }
///         ))
///     }
/// }
/// ```
public struct DBCheck: View {
    @Environment(\.dbTheme) private var theme
    @ScaledMetric(relativeTo: .body) private var indicatorSize = DBSize.size20
    private let model: DBCheckModel

    /// Creates the check from its model.
    ///
    /// - Parameter model: A labeled control or a decorative indicator.
    public init(model: DBCheckModel) {
        self.model = model
    }

    @ViewBuilder
    public var body: some View {
        if let title = model.title, let onChange = model.onChange {
            Button {
                onChange(model.state != .checked)
            } label: {
                HStack(spacing: DBSpacing.space8) {
                    indicator(model.state == .checked ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(model.state == .disabled ? theme.colors.secondaryText : theme.colors.action)
                    VStack(alignment: .leading, spacing: DBSpacing.space4) {
                        DBText(model: title)
                        if let body = model.body {
                            DBText(model: body)
                        }
                    }
                }
                .frame(
                    minWidth: DBSize.minimumTouchTarget,
                    minHeight: DBSize.minimumTouchTarget,
                    alignment: .leading
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(model.state == .disabled)
            .accessibilityAddTraits(model.state == .checked ? .isSelected : [])
            .accessibilityIdentifier(model.identifier ?? "")
        } else {
            indicator("checkmark.circle.fill")
                .opacity(model.state == .checked ? 1 : 0)
        }
    }

    private func indicator(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: indicatorSize))
            .frame(width: indicatorSize, height: indicatorSize)
            .accessibilityHidden(true)
    }
}
