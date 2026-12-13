//
//  DBHTripleButton.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

public struct DBHTripleButton: View {
    let actions: DBButtonActions
    
    public init(actions: DBButtonActions) {
        self.actions = actions
    }
    
    public var body: some View {
        HStack(alignment: .center, spacing: DBSpacing.medium) {
            
            if (actions.tertiary != nil) {
                DBButton(model: actions.tertiary!)
            }
            if (actions.secondary != nil) {
                DBButton(model: actions.secondary!)
            }
            DBButton(model: actions.primary)
        }
    }
}

#if DEBUG

#Preview {
    DBHTripleButton(
        actions: (
            primary: DBButtonModel.init(title: LocalizedStringKey("Primary"), type: .primary),
            secondary: DBButtonModel.init(title: LocalizedStringKey("Secondary"), type: .secondary),
            tertiary: DBButtonModel.init(title: LocalizedStringKey("Tertiary"), type: .tertiary)
        )
    )
}
#endif
