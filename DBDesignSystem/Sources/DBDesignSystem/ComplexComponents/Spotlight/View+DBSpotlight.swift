//
//  View+DBSpotlight.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

extension View {
    /// Marks the view as an element that `dbSpotlight(target:tip:onContinue:)` can highlight.
    ///
    /// The view also takes `AnyHashable(id)` as its identity, so a `ScrollViewProxy`
    /// can bring it on screen.
    ///
    /// - Parameter id: The value that names the target.
    /// - Returns: A view that publishes its bounds.
    public func dbSpotlightTarget(_ id: some Hashable) -> some View {
        let key = AnyHashable(id)
        return transformAnchorPreference(key: DBSpotlightPreferenceKey.self, value: .bounds) { targets, anchor in
            targets[key] = anchor
        }
        .id(key)
    }

    /// Darkens the view except for one target and explains it with a tip.
    ///
    /// Apply it after any safe area inset so the inset content is covered too. While a
    /// target is set, only the tip accepts touches and VoiceOver focus.
    ///
    /// ```swift
    /// content
    ///     .dbSpotlight(target: viewModel.target, tip: viewModel.tip) {
    ///         viewModel.showNextTip()
    ///     }
    /// ```
    ///
    /// - Parameters:
    ///   - target: The identifier given to `dbSpotlightTarget(_:)`. `nil` hides the spotlight.
    ///   - tip: The texts shown next to the target. `nil` hides the spotlight.
    ///   - onContinue: Runs when the tip button is pressed.
    /// - Returns: A view with the spotlight overlay.
    public func dbSpotlight(
        target: AnyHashable?,
        tip: DBSpotlightTipModel?,
        onContinue: @escaping () -> Void
    ) -> some View {
        accessibilityHidden(target != nil && tip != nil)
            .overlayPreferenceValue(DBSpotlightPreferenceKey.self) { anchors in
                if let target, let tip {
                    DBSpotlightOverlay(
                        anchor: anchors[target],
                        target: target,
                        tip: tip,
                        onContinue: onContinue
                    )
                }
            }
    }
}
