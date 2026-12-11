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

public struct DBCardView<Content: View>: View {

    @Environment(\.dbTheme) private var theme
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: DBRadius.radius24, style: .continuous)
                    .fill(theme.card.background)
                    .glassEffect(in: RoundedRectangle(cornerRadius: DBRadius.radius24, style: .continuous))
                    .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
            }
            .overlay {
                RoundedRectangle(cornerRadius: DBRadius.radius24, style: .continuous)
                    .stroke(theme.card.border, lineWidth: 1)
            }
            .padding(.horizontal, 20)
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
        .padding(.horizontal, 20)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
#endif
