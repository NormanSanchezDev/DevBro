//
//  MainContainerViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import DBDomain
import Observation
import SwiftUI

@MainActor
@Observable
public final class MainContainerViewModel {
    private let session: AppSessionViewModel
    private let signOut: SignOutUseCase
    let user: AuthUser
    private(set) var message: FlowMessage?
    private(set) var level: DeveloperKnowledgeLevel?
    private let assessments: GetAssessmentUseCase

    public init(
        user: AuthUser,
        session: AppSessionViewModel,
        signOut: SignOutUseCase,
        assessments: GetAssessmentUseCase
    ) {
        self.assessments = assessments
        self.user = user
        self.session = session
        self.signOut = signOut
    }

    public var learningLevel: LocalizedStringKey? { level?.alignmentKey }

    public var busy: Bool { session.authenticating }
    public var feedback: FlowMessage? { message ?? session.error }

    /// Reads the account's assessment once any upload in progress has finished.
    public func load() async {
        await session.finishSynchronization()
        level = try? await assessments.latest(for: user.id)?.result.estimatedLevel
    }

    public func leave() async {
        guard session.beginAuthentication() else { return }
        do {
            try await signOut.execute()
            await session.finishSignOut()
        } catch {
            message = .init(authentication: error)
            await session.finishAuthentication()
        }
    }
}
