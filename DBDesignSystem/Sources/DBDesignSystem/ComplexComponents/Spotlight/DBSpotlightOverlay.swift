//
//  DBSpotlightOverlay.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// Darkens the screen except for one target and places its tip in the roomier side.
struct DBSpotlightOverlay: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let anchor: Anchor<CGRect>?
    let target: AnyHashable
    let tip: DBSpotlightTipModel
    let onContinue: () -> Void

    var body: some View {
        GeometryReader { safe in
            let insets = safe.safeAreaInsets
            GeometryReader { screen in
                let bounds = CGRect(origin: .zero, size: screen.size)
                let hole = anchor.map {
                    screen[$0].insetBy(dx: -DBSpacing.space8, dy: -DBSpacing.space8).intersection(bounds)
                } ?? CGRect(x: bounds.midX, y: bounds.midY, width: 0, height: 0)

                ZStack {
                    scrim(hole)
                    callout(hole: hole, size: screen.size, insets: insets)
                }
                .animation(reduceMotion ? nil : .smooth, value: target)
            }
            .ignoresSafeArea()
        }
    }

    private func scrim(_ hole: CGRect) -> some View {
        DBSpotlightShape(hole: hole)
            .fill(.black.opacity(0.75), style: FillStyle(eoFill: true))
            .contentShape(Rectangle())
            .accessibilityHidden(true)
    }

    private func callout(hole: CGRect, size: CGSize, insets: EdgeInsets) -> some View {
        let gap = DBSpacing.space12
        let above = hole.minY - insets.top - gap * 2
        let below = size.height - hole.maxY - insets.bottom - gap * 2
        let isBelow = below >= above
        let height = max(isBelow ? below : above, 0)
        let centerY = isBelow ? hole.maxY + gap + height / 2 : hole.minY - gap - height / 2
        let card = DBSpotlightTip(model: tip, onContinue: onContinue)

        return ViewThatFits(in: .vertical) {
            card
            ScrollView { card }
        }
        .frame(height: height, alignment: isBelow ? .top : .bottom)
        .padding(.horizontal, DBSpacing.medium)
        .id(target)
        .transition(.opacity)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .position(x: size.width / 2, y: centerY)
    }
}
