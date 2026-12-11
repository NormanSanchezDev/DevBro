//
//  WelcomeViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
public final class WelcomeViewModel {
    public private(set) var uiState: WelcomeUI = .init()
    let router: AppRouter
    
    public init(router: AppRouter) {
        self.router = router
    }

    func start() {
        guard router.path.last != .programmingExperience else { return }
        router.push(.programmingExperience)
    }
}
