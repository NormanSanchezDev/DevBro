//
//  HomeViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation
import Observation

@Observable
@MainActor
public final class HomeViewModel {
    public private(set) var uiState: HomeUI = .init()
    
    let router: AppRouter
    
    public init(router: AppRouter) {
        self.router = router
    }
}
