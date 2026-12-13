//
//  AchievementsViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain
import Observation

@MainActor
@Observable
final class AchievementsViewModel {
    let uiState = AchievementsUI()
    private(set) var achievements: [Achievement] = []
    private let user: AuthUser
    private let session: AppSessionViewModel
    private let get: GetAchievementsUseCase

    // MARK: - Initializer
    init(user: AuthUser, session: AppSessionViewModel, get: GetAchievementsUseCase) {
        self.user = user
        self.session = session
        self.get = get
    }

    // MARK: - Actions
    func load() async {
        await session.finishSynchronization()
        do {
            achievements = try await get.execute(ownerID: user.id)
        } catch {
            session.report(.storageFailed)
        }
    }
}
