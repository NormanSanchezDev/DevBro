//
//  SignUpRulesTests.swift
//  DBDomainTests
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation
import Testing
@testable import DBDomain

@Test(arguments: [
    ("   ", EmailAddressIssue.empty),
    ("devexample.com", .missingAt),
    ("dev@example", .missingDot),
    ("a@.c", .tooShort),
    ("a b@example.com", .invalidFormat),
    ("dev..bro@example.com", .invalidFormat),
    (".dev@example.com", .invalidFormat),
    ("dev@@example.com", .invalidFormat),
    ("dev@-example.com", .invalidFormat),
    ("dev@example.c", .invalidFormat)
])
func reportsTheFirstProblemOfAnAddress(email: String, issue: EmailAddressIssue) {
    #expect(EmailAddressRule.issue(in: email) == issue)
    #expect(EmailAddressRule.domain(of: email) == nil)
}

@Test func acceptsAWellFormedAddressAndReadsItsDomain() {
    #expect(EmailAddressRule.issue(in: " dev.bro+1@Mail.Example.MX ") == nil)
    #expect(EmailAddressRule.domain(of: " dev.bro+1@Mail.Example.MX ") == "mail.example.mx")
    #expect(EmailAddressRule.issue(in: "o'brien_{qa}@example.com") == nil)
}

@Test(arguments: [
    ("abcdefgh", [PasswordRequirement.minimumLength]),
    ("A", [.uppercase]),
    ("7", [.number]),
    ("?", [.specialCharacter]),
    (" ", []),
    ("Abcdef1!", PasswordRequirement.allCases)
])
func checksEachPasswordRequirement(password: String, satisfied: [PasswordRequirement]) {
    #expect(PasswordRequirement.allCases.filter { $0.isSatisfied(by: password) } == satisfied)
    #expect(PasswordRequirement.allSatisfied(by: password) == (satisfied == PasswordRequirement.allCases))
}

@Test func signUpRejectsAWeakPasswordBeforeReachingTheRepository() async throws {
    let credentials = try SignUpCredentials(email: "dev@example.com", password: "password")
    await #expect(throws: AuthenticationError.invalidInput) {
        try await SignUpUseCase(repository: RejectingRepository()).execute(credentials: credentials)
    }
}

@Test func asksForTheDomainOnlyWithAWellFormedAddress() async {
    let useCase = ValidateEmailDomainUseCase(repository: DomainRepository())
    #expect(await useCase.execute(email: "dev@Gmail.com") == .accepts)
    #expect(await useCase.execute(email: "dev@invented.test") == .rejects)
    #expect(await useCase.execute(email: "dev") == .unknown)
}

private struct DomainRepository: EmailDomainRepository {
    func status(of domain: String) async -> EmailDomainStatus {
        domain == "gmail.com" ? .accepts : .rejects
    }
}

private struct RejectingRepository: AuthenticationRepository {
    func signIn(email: String, password: String) async throws -> AuthSession { throw AuthenticationError.unavailable }
    func signUp(email: String, password: String) async throws -> SignUpResult { throw AuthenticationError.unavailable }
    func signInWithApple(idToken: String, nonce: String) async throws -> AuthSession { throw AuthenticationError.unavailable }
    func resendConfirmation(email: String) async throws {}
    func beginOAuth(_ provider: AuthProvider) async throws -> URL { throw AuthenticationError.unavailable }
    func completeCallback(_ url: URL) async throws -> AuthSession { throw AuthenticationError.unavailable }
    func signOut() async throws {}
    func getCurrentSession() async throws -> AuthSession? { nil }
    func observeAuthState() -> AsyncStream<AuthState> { AsyncStream { $0.finish() } }
}
