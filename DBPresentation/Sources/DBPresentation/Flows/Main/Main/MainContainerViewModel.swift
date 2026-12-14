//
//  MainContainerViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDomain
import Observation

/// Owns the router and the account of the flow after sign in.
@MainActor
@Observable
final class MainContainerViewModel {
    let user: AuthUser
    let session: AppSessionViewModel
    let router = MainRouter()
    let uiState = MainContainerUI()

    init(user: AuthUser, session: AppSessionViewModel) {
        self.user = user
        self.session = session
    }
}
