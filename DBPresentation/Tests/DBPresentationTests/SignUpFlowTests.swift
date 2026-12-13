//
//  SignUpFlowTests.swift
//  DBPresentationTests
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDomain
import SwiftUI
import Testing
@testable import DBPresentation

struct TestDomains: EmailDomainRepository {
    let status: EmailDomainStatus
    func status(of domain: String) async -> EmailDomainStatus { status }
}

@MainActor
private func signUpForm(domain: EmailDomainStatus = .accepts) async
    -> (form: SignUpViewModel, model: AppSessionViewModel, auth: TestAuth) {
    let fixture = sessionFixture(domain: domain)
    await fixture.model.restore()
    let form = SignUpViewModel(session: fixture.model, useCases: fixture.dependencies.authentication,
                               providers: [.google, .apple], oauthURL: fixture.dependencies.callbackURLs[1])
    return (form, fixture.model, fixture.auth)
}

@MainActor
private func fill(_ form: SignUpViewModel) async {
    form.email = "dev@example.com"
    form.password = "Passw0rd!"
    form.confirmation = "Passw0rd!"
    await form.checkEmailDomain()
}

@MainActor
private func render(_ view: some View) throws {
    _ = try #require(ImageRenderer(content: view.frame(width: 390, height: 844)).cgImage)
}

@MainActor
@Test func theAccountButtonWaitsForEveryRule() async throws {
    let form = await signUpForm().form
    #expect(!form.canSubmit)
    #expect(!form.showsRequirements)
    #expect(form.emailError == nil)
    form.emailDidEndEditing()
    #expect(form.emailError == "email_error_empty")
    form.email = "dev"
    #expect(form.emailError == "email_error_missing_at")
    form.email = "dev@example.com"
    #expect(form.emailError == nil)
    await form.checkEmailDomain()
    form.password = "Passw0"
    #expect(form.showsRequirements)
    #expect(!form.showsConfirmation)
    form.password = "Passw0rd!"
    #expect(form.showsConfirmation)
    #expect(!form.canSubmit)
    form.confirmation = "Pass"
    #expect(form.confirmationError == nil)
    form.confirmationDidEndEditing()
    #expect(form.confirmationError == "password_mismatch")
    form.confirmation = "Passw0rd?"
    #expect(form.confirmationError == "password_mismatch")
    #expect(!form.canSubmit)
    try render(SignUpView(viewModel: form))
    form.confirmation = "Passw0rd!"
    #expect(form.confirmationError == nil)
    #expect(form.canSubmit)
    form.email = "dev@other.com"
    #expect(!form.canSubmit)
}

@MainActor
@Test func anEmailDomainWithoutMailIsRejected() async {
    let form = await signUpForm(domain: .rejects).form
    await fill(form)
    #expect(form.emailError == "email_error_domain")
    #expect(!form.canSubmit)
}

@MainActor
@Test func anUnreachableDomainCheckDoesNotBlockTheForm() async {
    let form = await signUpForm(domain: .unknown).form
    await fill(form)
    #expect(form.emailError == nil)
    #expect(form.canSubmit)
}

@MainActor
@Test func aFailedRegistrationShowsAPopupThatRetries() async throws {
    let fixture = await signUpForm()
    let form = fixture.form
    await fill(form)
    await fixture.auth.failSignUp(with: .unavailable)
    await form.submit()
    #expect(form.failure == .unavailable)
    #expect(form.popup != nil)
    #expect(form.password == "Passw0rd!")
    try render(SignUpView(viewModel: form))
    form.dismissPopup()
    #expect(form.popup == nil)
    await form.submit()
    await fixture.auth.failSignUp(with: nil)
    await form.confirmPopup()
    #expect(form.failure == nil)
    #expect(fixture.model.router.root == .confirmation)
    #expect(form.confirmation.isEmpty)
}

@MainActor
@Test func aTakenEmailIsReportedUnderItsField() async {
    let fixture = await signUpForm()
    let form = fixture.form
    await fill(form)
    await fixture.auth.failSignUp(with: .emailTaken)
    await form.submit()
    #expect(form.failure == nil)
    #expect(form.emailError == "email_error_taken")
    #expect(!form.canSubmit)
    form.email = "other@example.com"
    #expect(form.emailError == nil)
}

@MainActor
@Test func aProviderFailureOnlyNeedsAcknowledgement() async throws {
    let fixture = await signUpForm()
    let form = fixture.form
    await form.signIn(with: .google) { _, _ in throw AuthenticationError.unavailable }
    #expect(fixture.model.notice == .unavailable)
    #expect(form.popup == nil)
    try render(SignUpView(viewModel: form))
    fixture.model.dismissNotice()
    #expect(fixture.model.notice == nil)
    #expect(fixture.model.router.root != .confirmation)
}

@MainActor
@Test func signInMarksAMalformedEmailUnderItsField() async throws {
    let fixture = sessionFixture()
    await fixture.model.restore()
    let form = SignInViewModel(session: fixture.model, useCases: fixture.dependencies.authentication,
                               providers: [.google], oauthURL: fixture.dependencies.callbackURLs[1])
    #expect(form.emailError == nil)
    form.email = "dev@example"
    form.emailDidEndEditing()
    #expect(form.emailError == "email_error_missing_dot")
    #expect(form.passwordError == nil)
    await form.submit()
    #expect(form.passwordError == "password_error_empty")
    try render(SignInView(viewModel: form))
    form.password = "x"
    #expect(form.passwordError == nil)
}
