//
//  ProgrammingExperienceUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

public struct ProgrammingExperienceUI {
    let cloud = DBImageModel(imageName: "ExperienceCloud", bundle: .module)
    let mascot = DBImageModel(imageName: "ExperienceMascot", bundle: .module)
    let speechBubble = Image("ExperienceBubble", bundle: .module)
    let introduction: LocalizedStringKey = "experience_intro"
    let questionEmphasis: LocalizedStringKey = "experience_question_emphasis"
    let options: [Option] = [
        .init(experience: .experienced, card: .init(
            title: "experience_experienced_title",
            subtitle: "experience_experienced_subtitle",
            variant: .prominent,
            bundle: .module
        )),
        .init(experience: .beginner, card: .init(
            title: "experience_beginner_title",
            subtitle: "experience_beginner_subtitle",
            bundle: .module
        )),
    ]

    func question(emphasis: Text) -> LocalizedStringKey {
        "experience_question \(emphasis)"
    }

    struct Option: Identifiable {
        let experience: ProgrammingExperience
        let card: DBButtonCardModel

        var id: ProgrammingExperience { experience }
    }
}
