//
//  HeaderView.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Displays a prominent title followed by a secondary subtitle.
public struct DBHeaderView: View {
    @Environment(\.dbTheme) var theme
    let model: DBHeaderModel
    
    public init(model: DBHeaderModel) {
        self.model = model
    }
    
    public var body: some View {
        VStack(alignment: .leading) {
            DBText(
                model: .init(
                    model.title,
                    type: .title,
                    isBold: true,
                    customColor: model.color,
                    bundle: model.bundle
                )
            )
            DBText(
                model: .init(
                    model.subtitle,
                    type: .headline,
                    isBold: false,
                    customColor: theme.colors.secondaryText,
                    bundle: model.bundle
                )
            )
        }.frame(maxWidth: .infinity)
    }
}


#Preview {
    VStack(alignment: .leading) {
        DBHeaderView(
            model: .init(
                title: LocalizedStringKey("Lorem ipsum"),
                subtitle: LocalizedStringKey("Lorem ipsum dolor sit amet, consectetur adipiscing elit."),
                bundle: .module
            )
        )
    }.frame(maxWidth: .infinity, maxHeight: .infinity)
}
