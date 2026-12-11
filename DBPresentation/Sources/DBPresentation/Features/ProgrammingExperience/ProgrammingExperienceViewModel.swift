//
//  ProgrammingExperienceViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import Observation

@MainActor
@Observable
final class ProgrammingExperienceViewModel {
    private(set) var uiState = ProgrammingExperienceUI()

    func select(_ experience: ProgrammingExperience) {
        guard uiState.selection != experience else { return }
        uiState = ProgrammingExperienceUI(selection: experience)
    }
}
