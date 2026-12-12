//
//  ProgrammingExperienceViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDomain
import Observation
import DBShared

@MainActor
@Observable
final class ProgrammingExperienceViewModel {
    private let session: AppSessionViewModel?
    private(set) var uiState: ProgrammingExperienceUI

    init(session: AppSessionViewModel? = nil) {
        self.session = session
        uiState = ProgrammingExperienceUI(selection: session?.progress.experience)
    }

    var busy: Bool { session?.saving ?? false }
    var feedback: FlowMessage? { session?.error }

    func select(_ experience: ProgrammingExperience) {
        guard !busy else { return }
        uiState = ProgrammingExperienceUI(selection: experience)
        if let session {
            Task { await session.changeExperience(experience) }
        }
    }
}
