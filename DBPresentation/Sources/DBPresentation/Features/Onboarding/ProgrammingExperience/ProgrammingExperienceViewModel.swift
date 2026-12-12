//
//  ProgrammingExperienceViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDomain
import Observation

@MainActor
@Observable
public final class ProgrammingExperienceViewModel {
    private let session: AppSessionViewModel?
    public let uiState = ProgrammingExperienceUI()

    // MARK: - Initializer
    public init(session: AppSessionViewModel? = nil) {
        self.session = session
    }

    var busy: Bool { session?.saving ?? false }
    var feedback: FlowMessage? { session?.error }

    // MARK: - Actions
    public func select(_ experience: ProgrammingExperience) {
        guard !busy, let session else { return }
        Task { await session.changeExperience(experience) }
    }
}
