//
//  AchievementsUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

struct AchievementsUI {
    let header = DBHeaderModel(title: "achievements_title", subtitle: "achievements_summary", bundle: .module)

    func card(for achievement: Achievement) -> DBCardModel {
        let name = "achievement_" + achievement.kind.rawValue
        return DBCardModel(
            title: .init(LocalizedStringKey(name), type: .headline, isMultiline: true, bundle: .module),
            subtitle: .init(LocalizedStringKey(name + "_detail"), isMultiline: true, bundle: .module),
            description: .init(
                achievement.isUnlocked ? "achievement_unlocked" : "achievement_locked",
                type: .caption,
                bundle: .module
            )
        )
    }
}
