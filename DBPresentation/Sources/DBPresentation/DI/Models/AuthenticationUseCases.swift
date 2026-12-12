//
//  AuthenticationUseCases.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDomain
import Foundation

public struct AuthenticationUseCases: Sendable {
    let signIn: SignInWithEmailUseCase
    let signUp: SignUpUseCase
    let provider: SignInWithProviderUseCase
    let resend: ResendConfirmationUseCase
    let current: GetCurrentSessionUseCase
    let observe: ObserveAuthStateUseCase
    let signOut: SignOutUseCase

    public init(
        signIn: SignInWithEmailUseCase,
        signUp: SignUpUseCase,
        provider: SignInWithProviderUseCase,
        resend: ResendConfirmationUseCase,
        current: GetCurrentSessionUseCase,
        observe: ObserveAuthStateUseCase,
        signOut: SignOutUseCase
    ) {
        self.signIn = signIn
        self.signUp = signUp
        self.provider = provider
        self.resend = resend
        self.current = current
        self.observe = observe
        self.signOut = signOut
    }
}
