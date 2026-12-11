//
//  WelcomeUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI
import DBDesignSystem

public struct WelcomeUI {
    var headerModel: DBHeaderModel
    let imageModel: DBImageModel
    let buttonModel: DBButtonModel
    let disclaimerAI: DBPlaceholderModel
    
    public init() {
        self.headerModel = .init(
            title: LocalizedStringKey("welcome_title"),
            subtitle: LocalizedStringKey("welcome_subtitle"),
            bundle: .module
        )
        self.buttonModel = .init(
            title: LocalizedStringKey("welcome_button_get_started"),
            bundle: .module
        )
        self.imageModel = .init(imageName: "DevBro", bundle: .module)
        self.disclaimerAI = .init(
            title: "Powered by",
            title2: "Apple Intelligence",
            image: .init(systemImage: "apple.intelligence"),
            imagePlacement: .bottom,
            animatesSystemImage: true
        )
    }
}
