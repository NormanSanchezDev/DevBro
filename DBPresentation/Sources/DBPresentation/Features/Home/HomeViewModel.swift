//
//  HomeViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain
import Observation
import SwiftUI

@MainActor
@Observable
final class HomeViewModel {
    let uiState = HomeUI()
    private(set) var level: DeveloperKnowledgeLevel?
    private let user: AuthUser
    private let session: AppSessionViewModel
    private let router: MainRouter
    private let assessments: GetAssessmentUseCase

    // MARK: - Initializer
    init(user: AuthUser, session: AppSessionViewModel, router: MainRouter, assessments: GetAssessmentUseCase) {
        self.user = user
        self.session = session
        self.router = router
        self.assessments = assessments
    }

    var name: String? { user.displayName ?? user.email }
    var learningLevel: LocalizedStringKey? { level?.alignmentKey }

    // MARK: - Actions

    /// Reads the account's assessment once any upload in progress has finished.
    func load() async {
        await session.finishSynchronization()
        level = try? await assessments.latest(for: user.id)?.result.estimatedLevel
    }

    /// Selects the section that serves the card's topic, or opens the school.
    func open(_ card: HomeCard) {
        if let destination = card.destination {
            router.select(destination)
        } else {
            router.openSchool()
        }
    }

    func openChat() {
        router.select(.bro)
    }

    func openQuizzes() {
        router.select(.quizzes)
    }
}
