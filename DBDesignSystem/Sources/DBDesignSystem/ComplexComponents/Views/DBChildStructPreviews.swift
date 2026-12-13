//
//  DBChildStructPreviews.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

struct ChildViewWithTwoButtons: View {
    var body: some View {
        DBChildView(
            header: .init(
                model: .init(
                    title: LocalizedStringKey("Dummy Title"),
                    subtitle: LocalizedStringKey("Lorem ipsum dolor sit amet, consectetur adipiscing elit."),
                    bundle: .module
                )
            ),
            actions: (
                primary: DBButtonModel.init(
                    title: LocalizedStringKey("Primary button"),
                    type: .primary
                ),
                secondary: DBButtonModel.init(
                    title: LocalizedStringKey("Secondary button"),
                    type: .secondary
                ),
                tertiary: nil
            ),
            content: {
                DBText(model: .init(LocalizedStringKey("Child View"), type: .title, textAlignment: .leading, bundle: .module))
            }
        )
    }
}

struct ChildViewWithThreeButtons: View {
    var body: some View {
        DBChildView(
            header: .init(
                model: .init(
                    title: LocalizedStringKey("Dummy Title"),
                    subtitle: LocalizedStringKey("Lorem ipsum dolor sit amet, consectetur adipiscing elit."),
                    bundle: .module
                )
            ),
            actions: (
                primary: DBButtonModel.init(
                    title: LocalizedStringKey("Primary button"),
                    type: .primary
                ),
                secondary: DBButtonModel.init(
                    title: LocalizedStringKey("Secondary button"),
                    type: .secondary
                ),
                tertiary: DBButtonModel.init(
                    title: LocalizedStringKey("Tertiary button"),
                    type: .tertiary
                )
            )
        ) {
            DBText(model: .init(LocalizedStringKey("Child View"), type: .title, textAlignment: .leading, bundle: .module))
        }
    }
}

struct ChildViewWithSingleButton: View {
    var body: some View {
        DBChildView(
            header: .init(
                model: .init(
                    title: LocalizedStringKey("Dummy Title"),
                    subtitle: LocalizedStringKey("Lorem ipsum dolor sit amet, consectetur adipiscing elit."),
                    bundle: .module
                )
            ),
            actions: (
                primary: DBButtonModel.init(
                    title: LocalizedStringKey("Primary button"),
                    type: .primary
                ),
                secondary: nil,
                tertiary: nil
            ),
            content: {
                DBText(model: .init(LocalizedStringKey("Child View"), type: .title, textAlignment: .leading, bundle: .module))
            }
        )
    }
}
