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

    /// The section that the card's button opens.
    var destination: MainTab {
        self == .skills ? .quizzes : .bro
    }

    var model: DBComplexCardModel {
        switch self {
        case .learnProgramming:
            card(title: "home.card.learn.title", subtitle: "home.card.learn.subtitle",
                 body: "home.card.learn.body", action: "home.card.learn.action",
                 systemImage: "chevron.left.forwardslash.chevron.right", style: .gradient)
        case .advancedConcepts:
            card(title: "home.card.concepts.title", subtitle: "home.card.concepts.subtitle",
                 body: "home.card.concepts.body", action: "home.card.concepts.action",
                 systemImage: "brain.head.profile")
        case .skills:
            card(title: "home.card.skills.title", subtitle: "home.card.skills.subtitle",
                 body: "home.card.skills.body", action: "home.card.skills.action",
                 systemImage: "target", style: .plane)
        case .realProblems:
            card(title: "home.card.problems.title", subtitle: "home.card.problems.subtitle",
                 body: "home.card.problems.body", action: "home.card.problems.action",
                 systemImage: "puzzlepiece.extension")
        case .stayUpdated:
            card(title: "home.card.updated.title", subtitle: "home.card.updated.subtitle",
                 body: "home.card.updated.body", action: "home.card.updated.action",
                 systemImage: "arrow.triangle.2.circlepath")
        }
    }

    private func card(
        title: LocalizedStringKey,
        subtitle: LocalizedStringKey,
        body: LocalizedStringKey,
        action: LocalizedStringKey,
        systemImage: String,
        style: DBBackgroundStyle = .surface
    ) -> DBComplexCardModel {
        let button = DBButtonModel(title: action, type: style == .surface ? .primary : .secondary, bundle: .module)
        return DBComplexCardModel(
            title: title,
            subtitle: subtitle,
            body: body,
            systemImage: systemImage,
            actions: (primary: button, secondary: nil, tertiary: nil),
            backgroundStyle: style,
            bundle: .module
        )
    }
}
