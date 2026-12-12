//
//  OnboardingUseCases.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDomain
import Foundation

public struct OnboardingUseCases: Sendable {
    let load: GetOnboardingProgressUseCase
    let save: SaveOnboardingProgressUseCase
    let complete: CompleteOnboardingUseCase
    let quiz: GenerateOnboardingQuizUseCase

    public init(load: GetOnboardingProgressUseCase, save: SaveOnboardingProgressUseCase,
                complete: CompleteOnboardingUseCase, quiz: GenerateOnboardingQuizUseCase) {
        self.load = load
        self.save = save
        self.complete = complete
        self.quiz = quiz
    }
}
