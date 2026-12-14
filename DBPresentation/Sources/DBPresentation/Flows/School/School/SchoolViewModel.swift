//
//  SchoolViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import Observation

@MainActor
@Observable
final class SchoolViewModel {
    let uiState = SchoolUI()
    private let router: SchoolRouter

    // MARK: - Initializer
    init(router: SchoolRouter) {
        self.router = router
    }

    // MARK: - Actions
    func open(_ card: SchoolCard) {
        router.push(.course(card.course))
    }
}
