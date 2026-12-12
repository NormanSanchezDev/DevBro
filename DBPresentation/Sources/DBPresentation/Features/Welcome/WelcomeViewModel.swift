//
//  WelcomeViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation
import Observation
import DBShared

@MainActor
@Observable
public final class WelcomeViewModel {
    public private(set) var uiState: WelcomeUI = .init()
    let router: AppRouter
    private let session: AppSessionViewModel?
    
    public init(router: AppRouter) {
        self.router = router
        self.session = nil
    }

    init(session: AppSessionViewModel) {
        self.router = session.router
        self.session = session
    }

    var showsSignIn: Bool { session != nil }
    var feedback: FlowMessage? { session?.error }
    var busy: Bool { session?.saving ?? false }

    func signIn() {
        guard !busy, router.current == .welcome else { return }
        router.push(.signIn)
    }

    func start() {
        guard router.current == .welcome, !busy else { return }
        if let session {
            Task { await session.advance(from: .welcome, to: .experience) }
        } else {
            router.push(.programmingExperience)
        }
    }
}
