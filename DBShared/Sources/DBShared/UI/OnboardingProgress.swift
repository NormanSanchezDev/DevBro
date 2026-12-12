//
//  OnboardingProgress.swift
//  DBShared
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public struct OnboardingProgress: Codable, Sendable, Equatable {
    public var step: OnboardingStep = .welcome
    public var experience: ProgrammingExperience?
    public var assessment: QuizAssessment?
    public var pendingUserID: UUID?
    public var pendingEmail: String?
    public var pendingOAuthRegistration: Bool?
    public var pendingEmailConfirmed: Bool?
    public var hasAuthenticated = false
    public var completions: [UUID: LearningLevel?] = [:]

    public init() {}

    public mutating func resetDraft() {
        step = .welcome
        experience = nil
        assessment = nil
        pendingUserID = nil
        pendingEmail = nil
        pendingOAuthRegistration = nil
        pendingEmailConfirmed = nil
    }
}
