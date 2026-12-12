//
//  OnboardingStep.swift
//  DBShared
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public enum OnboardingStep: String, Codable, Sendable {
    case welcome
    case experience
    case quizTutorial
    case quiz
    case result
    case introduction
    case registration
    case signUp
    case confirmation
}
