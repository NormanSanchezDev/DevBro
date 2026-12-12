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
public struct DBCardView<Content: View>: View {

    @Environment(\.dbTheme) private var theme
    private let content: Content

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
