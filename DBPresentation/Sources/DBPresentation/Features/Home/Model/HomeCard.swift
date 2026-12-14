//
//  HomeCard.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import SwiftUI

/// The topics offered on the home screen, in display order.
enum HomeCard: CaseIterable, Identifiable {
    case learnProgramming
    case advancedConcepts
    case skills
    case realProblems
    case stayUpdated

    var id: Self { self }

    /// The section that pressing the card opens, or `nil` for the programming school.
    var destination: MainTab? {
        switch self {
        case .learnProgramming: nil
        case .skills: .quizzes
        case .advancedConcepts, .realProblems, .stayUpdated: .bro
        }
    }

    var model: DBComplexCardModel {
        switch self {
        case .learnProgramming:
            card(title: "home.card.learn.title", subtitle: "home.card.learn.subtitle",
                 body: "home.card.learn.body",
                 systemImage: "chevron.left.forwardslash.chevron.right", style: .gradient)
        case .advancedConcepts:
            card(title: "home.card.concepts.title", subtitle: "home.card.concepts.subtitle",
                 body: "home.card.concepts.body", systemImage: "brain.head.profile")
        case .skills:
            card(title: "home.card.skills.title", subtitle: "home.card.skills.subtitle",
                 body: "home.card.skills.body", systemImage: "target", style: .plane)
        case .realProblems:
            card(title: "home.card.problems.title", subtitle: "home.card.problems.subtitle",
                 body: "home.card.problems.body", systemImage: "puzzlepiece.extension")
        case .stayUpdated:
            card(title: "home.card.updated.title", subtitle: "home.card.updated.subtitle",
                 body: "home.card.updated.body", systemImage: "arrow.triangle.2.circlepath")
        }
    }

    private func card(
        title: LocalizedStringKey,
        subtitle: LocalizedStringKey,
        body: LocalizedStringKey,
        systemImage: String,
        style: DBBackgroundStyle = .surface
    ) -> DBComplexCardModel {
        DBComplexCardModel(
            title: title,
            subtitle: subtitle,
            body: body,
            systemImage: systemImage,
            backgroundStyle: style,
            bundle: .module
        )
    }
}
