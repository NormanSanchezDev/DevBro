//
//  Onboarding+Extensions.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDomain

public extension OnboardingStep {
    var route: AppRoute {
        switch self {
        case .welcome: .welcome
        case .experience: .programmingExperience
        case .quizTutorial: .tutorial
        case .quiz: .quiz
        case .result: .seniorityAssigned
        case .introduction: .howItWorks
        case .registration: .registration
        case .signUp: .signUp
        case .confirmation: .confirmation
        }
    }
}
