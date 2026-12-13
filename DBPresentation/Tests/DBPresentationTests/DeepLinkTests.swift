//
//  DeepLinkTests.swift
//  DBPresentationTests
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain
import Foundation
import Testing
@testable import DBPresentation

private let confirmationLink = URL(string: "devbro://auth/confirm?code=valid")!
private let oauthLink = URL(string: "devbro://auth/oauth?code=valid")!

// MARK: - Rejected links

@MainActor
@Test(arguments: [
    (AuthenticationError.linkExpired, FlowMessage.linkExpired),
    (.unavailable, .unavailable),
    (.rateLimited, .rateLimited),
    (.invalidCallback, .linkNeedsSignIn),
])
func rejectedConfirmationLinkReportsOneNotice(failure: AuthenticationError, expected: FlowMessage) async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    await fixture.auth.failCallback(with: failure)
    await model.receive(confirmationLink)
    #expect(model.notice == expected)
    #expect(model.session == nil)
    model.dismissNotice()
    #expect(model.notice == nil)
}

@MainActor
@Test(arguments: [
    (AuthenticationError.linkExpired, FlowMessage.linkExpired),
    (.unavailable, .unavailable),
    (.invalidCallback, .linkFailed),
])
func rejectedProviderLinkReportsOneNotice(failure: AuthenticationError, expected: FlowMessage) async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    await fixture.auth.failCallback(with: failure)
    await model.receive(oauthLink)
    #expect(model.notice == expected)
}

@MainActor
@Test(arguments: [confirmationLink, oauthLink])
func cancelledLinkSaysNothing(link: URL) async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    await fixture.auth.failCallback(with: CancellationError())
    await model.receive(link)
    #expect(model.notice == nil)
    #expect(model.session == nil)
    #expect(!model.authenticating)
}

@MainActor
@Test func aLaterSaveDoesNotHideALinkNotice() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    await fixture.auth.failCallback(with: AuthenticationError.linkExpired)
    await model.receive(confirmationLink)
    await model.advance(from: .welcome, to: .experience)
    #expect(model.router.current == .programmingExperience)
    #expect(model.notice == .linkExpired)
}

// MARK: - Links that arrive at a bad moment

@MainActor
@Test func aLinkThatArrivesWhileBusyIsHandledAfterwards() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    #expect(model.beginAuthentication())
    await model.receive(confirmationLink)
    #expect(await fixture.auth.callbacks == 0)
    await model.finishAuthentication()
    #expect(await fixture.auth.callbacks == 1)
    #expect(model.router.root == .main)
}

@MainActor
@Test func aLinkIsHandledWhenStartupRecoversFromAStoredSessionEvent() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await fixture.progress.failNextLoad()
    await model.receive(confirmationLink)
    await model.restore()
    #expect(model.startup == .failed)
    await model.restore()
    #expect(model.router.root == .main)
    #expect(await fixture.auth.callbacks == 1)
}

@MainActor
@Test func aLinkOpenedWhileSignedInIsIgnored() async {
    let fixture = sessionFixture(authenticated: true)
    let model = fixture.model
    await model.restore()
    await model.receive(confirmationLink)
    #expect(await fixture.auth.callbacks == 0)
    #expect(model.notice == nil)
}

// MARK: - Screens

@MainActor
@Test func resendReportsItsOutcomeInTheDialog() async {
    var progress = OnboardingProgress()
    progress.step = .confirmation
    progress.pendingEmail = "dev@example.com"
    let fixture = sessionFixture(progress: progress)
    let model = fixture.model
    await model.restore()
    let viewModel = EmailConfirmationViewModel(session: model, resend: fixture.dependencies.authentication.resend)
    await fixture.auth.failResend(with: .rateLimited)
    await viewModel.resendLink()
    #expect(model.notice == .rateLimited)
    await fixture.auth.failResend(with: nil)
    await viewModel.resendLink()
    #expect(model.notice == .emailSent)
}

@MainActor
@Test func rateLimitedSignUpOffersToRetry() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    let form = SignUpViewModel(session: model, useCases: fixture.dependencies.authentication,
                               providers: [], oauthURL: fixture.dependencies.callbackURLs[1])
    form.email = "dev@example.com"
    form.password = "Passw0rd!"
    form.confirmation = "Passw0rd!"
    await form.checkEmailDomain()
    await fixture.auth.failSignUp(with: .rateLimited)
    await form.submit()
    #expect(form.failure == .rateLimited)
    #expect(form.popup != nil)
    #expect(model.notice == nil)
    await fixture.auth.failSignUp(with: nil)
    await form.confirmPopup()
    #expect(form.popup == nil)
    #expect(model.router.root == .confirmation)
}
