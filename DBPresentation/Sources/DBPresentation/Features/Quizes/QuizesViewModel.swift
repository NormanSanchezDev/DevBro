//
//  QuizesViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain
import Observation

@MainActor
@Observable
final class QuizesViewModel {
    let uiState = QuizesUI()
    private(set) var summaries: [QuizSummary] = []
    private let user: AuthUser
    private let session: AppSessionViewModel
    private let router: MainRouter
    private let list: ListQuizzesUseCase

    // MARK: - Initializer
    init(user: AuthUser, session: AppSessionViewModel, router: MainRouter, list: ListQuizzesUseCase) {
        self.user = user
        self.session = session
        self.router = router
        self.list = list
    }

    // MARK: - Actions
    func load() async {
        do {
            summaries = try await list.execute(ownerID: user.id)
        } catch {
            session.report(.storageFailed)
        }
    }

    func open(_ area: KnowledgeArea) {
        router.push(.quiz(area))
    }
}
