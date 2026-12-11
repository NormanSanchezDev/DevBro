//
//  SignInWithEmailUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public struct SignInWithEmailUseCase: Sendable {

    private let repository: any AuthenticationRepository

    public init(repository: any AuthenticationRepository) {
        self.repository = repository
    }

    public func execute(
        email: String,
        password: String
    ) async throws -> AuthSession {
        try await repository.signIn(
            email: email,
            password: password
        )
    }
}
