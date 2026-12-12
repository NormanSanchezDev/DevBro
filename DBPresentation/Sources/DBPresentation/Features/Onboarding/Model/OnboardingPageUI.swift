//
//  OnboardingPageUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI
import DBDesignSystem

struct OnboardingPageUI {
    let header: DBHeaderModel
    let button: DBButtonModel

    init(
        title: LocalizedStringKey,
        summary: LocalizedStringKey,
        action: LocalizedStringKey = "flow_continue"
    ) {
        header = .init(
            title: title,
            subtitle: summary,
            bundle: .module
        )
        button = .init(
            title: action,
            bundle: .module
        )
    }
}
