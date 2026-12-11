//
//  WelcomeUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI
import DBDesignSystem

public struct WelcomeUI {
    let headerModel: DBHeaderModel
    let imageModel: DBImageModel
    let buttonModel: DBButtonModel
    
    public init() {
        self.headerModel = .init(
            title: LocalizedStringKey("welcome_title"),
            subtitle: LocalizedStringKey("welcome_subtitle"),
            bundle: .module
        )
        self.buttonModel = .init(
            title: LocalizedStringKey("welcome_button_get_started"),
            type: .disabled,
            bundle: .module
        )
        self.imageModel = .init(imageName: "DevBro", bundle: .module)
    }
}
