//
//  View+DBPopup.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

extension View {
    /// Darkens the view and shows a centered ``DBPopup`` over it.
    ///
    /// Apply it after any safe area inset so the inset content is covered too. While it
    /// is visible only the popup accepts touches, and it is modal for VoiceOver.
    ///
    /// ```swift
    /// content
    ///     .dbPopup(viewModel.popup) {
    ///         viewModel.confirm()
    ///     } onCancel: {
    ///         viewModel.cancel()
    ///     }
    /// ```
    ///
    /// - Parameters:
    ///   - model: The texts of the popup. `nil` hides it.
    ///   - onConfirm: Runs when the main action is pressed.
    ///   - onCancel: Runs when the user gives up. Omit it for a popup with a single action.
    /// - Returns: A view with the popup overlay.
    public func dbPopup(
        _ model: DBPopupModel?,
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void = {}
    ) -> some View {
        overlay {
            if let model {
                ZStack {
                    Color.black.opacity(0.75)
                        .contentShape(Rectangle())
                        .ignoresSafeArea()
                        .accessibilityHidden(true)
                    let popup = DBPopup(model: model, onConfirm: onConfirm, onCancel: onCancel)
                        .padding(DBSpacing.medium)
                    ViewThatFits(in: .vertical) {
                        popup
                        ScrollView {
                            popup
                        }
                    }
                }
            }
        }
    }
}
