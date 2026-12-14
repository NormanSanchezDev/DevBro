//
//  DBCallout.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI

/// A tinted block that sets an idea apart from the surrounding text.
///
/// The type selects the symbol and tint. The symbol is decorative, so the title must
/// say what the block is about. VoiceOver reads title and description together.
///
/// ## Example
///
/// ```swift
/// DBCallout(model: .init(
///     title: .init("analogy_title", type: .headline, bundle: .module),
///     description: .init("analogy_text", bundle: .module),
///     type: .tip
/// ))
/// ```
public struct DBCallout: View {
    @Environment(\.dbTheme) private var theme
    @ScaledMetric(relativeTo: .headline) private var iconSize = DBSize.size24
    private let model: DBCalloutModel

    /// Creates the callout.
    ///
    /// - Parameter model: The texts and intent.
    public init(model: DBCalloutModel) {
        self.model = model
    }

    public var body: some View {
        let tint = model.type.tint(in: theme)
        HStack(alignment: .top, spacing: DBSpacing.space12) {
            Image(systemName: model.type.systemImage)
                .resizable()
                .scaledToFit()
                .frame(width: iconSize, height: iconSize)
                .foregroundStyle(tint)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: DBSpacing.space4) {
                DBText(model: model.title)
                if let description = model.description {
                    DBText(model: description)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(DBSpacing.space16)
        .background(tint.opacity(0.12), in: .rect(cornerRadius: DBRadius.radius14))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    ScrollView {
        VStack(spacing: DBSpacing.space12) {
            ForEach(DBCalloutType.allCases) { type in
                DBCallout(model: .init(
                    title: .init("Lorem ipsum", type: .headline),
                    description: .init("Lorem ipsum dolor sit amet, consectetur adipiscing elit."),
                    type: type
                ))
            }
        }
        .padding(DBSpacing.medium)
    }
}
#endif
