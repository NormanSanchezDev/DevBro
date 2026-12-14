//
//  SchoolContainerViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain
import Observation

/// Owns the router and the account of the programming school.
@MainActor
@Observable
final class SchoolContainerViewModel {
    let user: AuthUser
    let router = SchoolRouter()

    init(user: AuthUser) {
        self.user = user
    }
}
