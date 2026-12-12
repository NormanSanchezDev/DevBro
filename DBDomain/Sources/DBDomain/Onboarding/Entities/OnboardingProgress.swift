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
    public var assessment: AssessmentSession?
    /// The highest assessment phase whose introduction was already dismissed.
    public var introducedPhase: Int?
    public var pendingUserID: UUID?
    public var pendingEmail: String?
    public var pendingOAuthRegistration: Bool?
    public var pendingEmailConfirmed: Bool?
    public var hasAuthenticated = false
    public var completedUserIDs: Set<UUID> = []

    public init() {}

    public mutating func resetDraft() {
        step = .welcome
        experience = nil
        assessment = nil
        introducedPhase = nil
        pendingUserID = nil
        pendingEmail = nil
        pendingOAuthRegistration = nil
        pendingEmailConfirmed = nil
    }
}
