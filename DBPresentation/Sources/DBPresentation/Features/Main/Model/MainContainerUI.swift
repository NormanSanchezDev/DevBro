//
//  MainContainerUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import SwiftUI

struct MainContainerUI {
    let tabBar = DBTabBarModel(
        tabs: [
            .init(id: MainTab.home.rawValue, "tab_home", icon: "house"),
            .init(id: MainTab.achievements.rawValue, "tab_achievements", icon: "trophy"),
            .init(id: MainTab.quizzes.rawValue, "tab_quizzes", icon: "brain"),
            .init(id: MainTab.settings.rawValue, "tab_settings", icon: "gearshape")
        ],
        sections: [
            .init(
                id: "assistant",
                "tab_section_assistant",
                tabs: [.init(id: MainTab.bro.rawValue, "tab_bro", icon: "apple.intelligence", isProminent: true)]
            )
        ],
        bundle: .module
    )
}
