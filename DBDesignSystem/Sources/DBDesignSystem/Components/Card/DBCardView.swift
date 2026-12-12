//
//  CardView.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

//
//  CardView.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// Wraps custom content in a padded, themed card with a rounded border.
///
/// The card hugs its content and adds its own horizontal margin. For a title,
/// subtitle and description use ``DBCard``.
///
/// ## Example
///
/// ```swift
/// DBCardView {
///     VStack(alignment: .leading, spacing: DBSpacing.space8) {
///         DBText(model: .init("card_title", type: .headline, bundle: .module))
///         DBText(model: .init("card_detail", bundle: .module))
///     }
/// }
/// ```
public struct DBCardView<Content: View>: View {

    @Environment(\.dbTheme) private var theme
    private let content: Content

    /// Creates a card around the content.
    ///
    /// - Parameter content: The views shown inside the card.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .padding(DBSpacing.space16)
            .background {
                RoundedRectangle(cornerRadius: DBRadius.radius24, style: .continuous)
                    .fill(theme.card.background)
                    .shadow(color: Color.black.opacity(0.1), radius: DBShadow.cardRadius, x: 0, y: DBShadow.cardOffset)
            }
            .overlay {
                RoundedRectangle(cornerRadius: DBRadius.radius24, style: .continuous)
                    .stroke(theme.card.border, lineWidth: DBSize.hairline)
            }
            .padding(.horizontal, DBSpacing.space20)
    }
}

#if DEBUG
#Preview {
    DBBackground {
        VStack(alignment: .leading) {
            DBCardView {
                DBText(
                    model: .init(
                        LocalizedStringKey("Lorem ipsum dolor sit amet, consectetur adipiscing elit.")
                    )
                )
            }
        }
        .padding(.horizontal, DBSpacing.space20)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
#endif
