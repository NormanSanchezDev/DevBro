//
//  ProgrammingExperienceUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI
import DBShared

struct ProgrammingExperienceUI {
    let cloud = DBImageModel(imageName: "ExperienceCloud", bundle: .module)
    let mascot = DBImageModel(imageName: "ExperienceMascot", bundle: .module)
    let speechBubble = Image("ExperienceBubble", bundle: .module)
    let introduction: LocalizedStringKey = "experience_intro"
    let questionEmphasis: LocalizedStringKey = "experience_question_emphasis"
    let selection: ProgrammingExperience?
    let options: [Option]

    init(selection: ProgrammingExperience? = nil) {
        self.selection = selection
        options = [
            .init(experience: .experienced, card: .init(
                title: "experience_experienced_title",
                subtitle: "experience_experienced_subtitle",
                variant: .prominent,
                checkState: selection == .experienced ? .checked : .unchecked,
                bundle: .module
            )),
            .init(experience: .beginner, card: .init(
                title: "experience_beginner_title",
                subtitle: "experience_beginner_subtitle",
                checkState: selection == .beginner ? .checked : .unchecked,
                bundle: .module
            )),
        ]
    }

    func question(emphasis: Text) -> LocalizedStringKey {
        "experience_question \(emphasis)"
    }

    struct Option: Identifiable {
        let experience: ProgrammingExperience
        let card: DBButtonCardModel

        var id: ProgrammingExperience { experience }
    }
}
