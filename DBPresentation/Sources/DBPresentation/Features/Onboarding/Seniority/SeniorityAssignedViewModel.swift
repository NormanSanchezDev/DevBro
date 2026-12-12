//
//  SeniorityAssignedViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import Observation

@MainActor
@Observable
public final class SeniorityAssignedViewModel {

    let router: AppRouter
    private let session: AppSessionViewModel

    // MARK: - Initializer
    public init(session: AppSessionViewModel) {
        self.session = session
        self.router = session.router
    }

    public var uiState: SeniorityAssignedUI { .init(level: session.progress.assessment?.level) }
    var busy: Bool { session.saving }
    var feedback: FlowMessage? { session.error }

    // MARK: - Actions
    public func next() async {
        if session.progress.assessment?.level != nil {
            await session.advance(from: .seniorityAssigned, to: .introduction)
        } else {
            router.pop()
        }
    }
}
