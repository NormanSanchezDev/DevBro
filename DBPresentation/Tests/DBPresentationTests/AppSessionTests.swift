import DBDesignSystem
import DBDomain
import Foundation
import SwiftUI
import Testing
@testable import DBPresentation

@MainActor
func sessionFixture(progress: OnboardingProgress = .init(), authenticated: Bool = false,
                    assessments: TestAssessments = .init(), remote: TestRemote = .init(), domain: EmailDomainStatus = .accepts)
    -> (model: AppSessionViewModel, dependencies: AppDependencies, auth: TestAuth, progress: TestProgress,
        assessments: TestAssessments, remote: TestRemote) {
    let auth = TestAuth(authenticated: authenticated)
    let store = TestProgress(progress: progress)
    let dependencies = AppDependencies(
        splashIcon: Image(systemName: "swift"),
        splashDuration: .zero,
        authentication: .init(signIn: .init(repository: auth), signUp: .init(repository: auth),
                              validateEmailDomain: .init(repository: TestDomains(status: domain)),
                              provider: .init(repository: auth), resend: .init(repository: auth),
                              current: .init(repository: auth), observe: .init(repository: auth),
                              signOut: .init(repository: auth)),
        onboarding: .init(load: .init(repository: store), save: .init(repository: store),
                          complete: .init(repository: store)),
        assessment: .init(bank: TestBank(), local: assessments, remote: remote, insight: TestInsight()),
        practice: AppDependencies.preview.practice,
        assistant: AppDependencies.preview.assistant,
        school: AppDependencies.preview.school,
        providers: [.google],
        confirmationURL: URL(string: "devbro://auth/confirm")!,
        oauthURL: URL(string: "devbro://auth/oauth")!
    )
    return (AppSessionViewModel(router: AppRouter(), dependencies: dependencies), dependencies, auth, store,
            assessments, remote)
}

@MainActor
@Test func startupUsesValidSessionAndClearsNavigationOnExpiry() async {
    let fixture = sessionFixture(authenticated: true)
    await fixture.model.restore()
    #expect(fixture.model.startup == .ready)
    #expect(fixture.model.router.root == .main)
    #expect(fixture.model.progress.hasAuthenticated)
    await fixture.model.finishSignOut()
    #expect(fixture.model.session == nil)
    #expect(fixture.model.router.root == .signIn)
    #expect(fixture.model.router.path.isEmpty)
    #expect(fixture.model.progress.hasAuthenticated)
}

@MainActor
@Test func onboardingBranchesAndRecoversPersistedProgress() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    #expect(model.router.root == .welcome)
    await model.advance(from: .welcome, to: .experience)
    await model.changeExperience(.experienced)
    #expect(model.router.current == .tutorial)
    let tutorial = QuizTutorialViewModel(session: model)
    tutorial.dismissIntroduction()
    while tutorial.step != nil { tutorial.showNextTip() }
    tutorial.selectAnswer(at: 1)
    tutorial.selectAnswer(at: 2)
    tutorial.selectAnswer(at: 9)
    #expect(tutorial.uiState.question.options.map(\.isChecked) == [false, false, true])
    tutorial.finishTutorial()
    while model.router.current != .quiz { await Task.yield() }
    await completeQuiz(model, dependencies: fixture.dependencies)
    #expect(model.router.current == .seniorityAssigned)
    #expect(model.progress.assessment?.answers.count == 28)
    #expect(await fixture.assessments.stored.first?.result.estimatedLevel == .senior)
    let resumed = sessionFixture(progress: await fixture.progress.snapshot())
    await resumed.model.restore()
    #expect(resumed.model.router.path == [.programmingExperience, .tutorial, .quiz, .seniorityAssigned])
    model.router.popToRoot()
    await model.advance(from: .welcome, to: .experience)
    await model.changeExperience(.beginner)
    #expect(model.router.path == [.programmingExperience, .howItWorks])
    #expect(model.progress.assessment == nil)
    let guide = HowItWorksViewModel(session: model)
    #expect(guide.showsIntroduction)
    await guide.finish()
    #expect(model.router.current == .howItWorks)
    guide.dismissIntroduction()
    #expect(!guide.showsIntroduction)
    while guide.step != nil {
        #expect(guide.canContinue == (guide.step == .progress))
        guide.showNextTip()
    }
    guide.selectAnswer(at: 9)
    #expect(guide.uiState.selectedAnswer == nil)
    guide.selectAnswer(at: 0)
    #expect(guide.uiState.selectedAnswer == 0)
    await guide.finish()
    #expect(model.router.current == .registration)
    await TouchPointRegistrationViewModel(session: model).next()
    #expect(model.router.current == .signUp)
}

@MainActor
@Test func pendingRegistrationResumesAndOnlyVerifiedCallbackOpensMain() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    let form = SignUpViewModel( session: model, useCases: fixture.dependencies.authentication,
                               providers: [], oauthURL: fixture.dependencies.callbackURLs[1])
    form.email = "dev@example.com"
    form.password = "Passw0rd!"
    form.confirmation = "Passw0rd!"
    await form.checkEmailDomain()
    await form.submit()
    #expect(model.router.root == .confirmation)
    #expect(form.password.isEmpty)
    let resumed = sessionFixture(progress: await fixture.progress.snapshot())
    await resumed.model.restore()
    #expect(resumed.model.router.root == .confirmation)
    let confirmation = EmailConfirmationViewModel(session: model, resend: fixture.dependencies.authentication.resend)
    await confirmation.resendLink()
    #expect(model.notice == .emailSent)
    await model.receive(URL(string: "devbro://other/confirm?code=valid")!)
    #expect(model.router.root == .confirmation)
    await model.receive(URL(string: "devbro://auth/confirm?code=bad")!)
    #expect(model.notice == .linkNeedsSignIn)
    #expect(model.router.root == .confirmation)
    #expect(model.router.current == .signIn)
    await model.receive(URL(string: "devbro://auth/confirm?error_code=otp_expired")!)
    #expect(model.notice == .linkExpired)
    let valid = URL(string: "devbro://auth/confirm?code=valid")!
    await model.receive(valid)
    await model.receive(valid)
    #expect(model.router.root == .main)
    #expect(model.progress.pendingUserID == nil)
    #expect(model.progress.completedUserIDs.contains(fixture.auth.session.user.id))
    #expect(await fixture.auth.callbacks == 3)
}

@MainActor
@Test func failedSignInShowsADialogAndKeepsTheEmail() async {
    var progress = OnboardingProgress()
    progress.hasAuthenticated = true
    let fixture = sessionFixture(progress: progress)
    let model = fixture.model
    await model.restore()
    #expect(model.router.root == .signIn)
    let form = SignInViewModel(session: model, useCases: fixture.dependencies.authentication,
                               providers: [], oauthURL: fixture.dependencies.callbackURLs[1])
    await form.submit()
    #expect(form.emailError == "email_error_empty")
    #expect(form.passwordError == "password_error_empty")
    #expect(model.router.current == .signIn)
    form.email = "dev@example.com"
    form.password = "wrong"
    await form.submit()
    #expect(model.router.current == .signIn)
    #expect(model.notice == .invalidCredentials)
    #expect(form.email == "dev@example.com")
    #expect(form.password.isEmpty)
    model.dismissNotice()
    #expect(model.notice == nil)
    form.password = "password"
    await form.submit()
    #expect(model.router.root == .main)
    #expect(model.router.path.isEmpty)
    let settings = SettingsViewModel(user: fixture.auth.session.user, session: model,
                                     signOut: fixture.dependencies.authentication.signOut,
                                     forget: fixture.dependencies.assistant.forget)
    await settings.leave()
    #expect(model.router.root == .signIn)
}

@MainActor
@Test func confirmationCanRestartWithoutCompletingOnboarding() async {
    var progress = OnboardingProgress()
    progress.step = .confirmation
    progress.pendingEmail = "dev@example.com"
    progress.pendingUserID = UUID()
    let fixture = sessionFixture(progress: progress)
    let model = fixture.model
    await model.restore()
    let viewModel = EmailConfirmationViewModel(session: model, resend: fixture.dependencies.authentication.resend)
    viewModel.signIn()
    #expect(model.router.current == .signIn)
    model.router.pop()
    await viewModel.restart()
    #expect(model.router.root == .welcome)
    #expect(model.progress.pendingEmail == nil)
    #expect(model.progress.completedUserIDs.isEmpty)
}

actor TestAuth: AuthenticationRepository {
    let session = AuthSession(user: .init(id: UUID(), email: "dev@example.com", displayName: nil, avatarURL: nil, isEmailVerified: true),
                              expiresAt: Date().addingTimeInterval(600))
    var authenticated: Bool
    var callbacks = 0
    var retainsCallbackSession = true
    var signUpError: AuthenticationError?
    var callbackError: (any Error)?
    var resendError: AuthenticationError?

    func failSignUp(with error: AuthenticationError?) { signUpError = error }

    func failCallback(with error: (any Error)?) { callbackError = error }

    func failResend(with error: AuthenticationError?) { resendError = error }

    func dropCallbackSession() { retainsCallbackSession = false }

    init(authenticated: Bool) { self.authenticated = authenticated }
    func signIn(email: String, password: String) throws -> AuthSession {
        guard password == "password" else { throw AuthenticationError.invalidCredentials }
        authenticated = true
        return session
    }
    func signUp(email: String, password: String) throws -> SignUpResult {
        if let signUpError { throw signUpError }
        return .confirmationRequired(userID: session.user.id)
    }
    func beginOAuth(_ provider: AuthProvider) -> URL { URL(string: "https://example.com")! }
    func completeCallback(_ url: URL) throws -> AuthSession {
        callbacks += 1
        if let callbackError { throw callbackError }
        if url.query == "error_code=otp_expired" { throw AuthenticationError.linkExpired }
        guard url.query == "code=valid" else { throw AuthenticationError.invalidCallback }
        authenticated = retainsCallbackSession
        return session
    }
    func signInWithApple(idToken: String, nonce: String) -> AuthSession { session }
    func signOut() { authenticated = false }
    func getCurrentSession() -> AuthSession? { authenticated ? session : nil }
    nonisolated func observeAuthState() -> AsyncStream<AuthState> { AsyncStream { $0.finish() } }
    func resendConfirmation(email: String) throws {
        if let resendError { throw resendError }
    }
}

actor TestProgress: OnboardingRepository {
    var progress: OnboardingProgress
    private var failingLoad = false
    private var failingSave = false

    init(progress: OnboardingProgress) { self.progress = progress }
    func snapshot() -> OnboardingProgress { progress }
    func failNextLoad() { failingLoad = true }
    func failNextSave() { failingSave = true }

    func load() throws -> OnboardingProgress {
        if failingLoad {
            failingLoad = false
            throw CocoaError(.fileReadNoPermission)
        }
        return progress
    }

    func save(_ progress: OnboardingProgress) throws {
        if failingSave {
            failingSave = false
            throw CocoaError(.fileWriteNoPermission)
        }
        self.progress = progress
    }
}

@MainActor
@Test func authenticationAndOnboardingScreensRenderAtAccessibilitySize() async throws {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    func render(_ view: some View) throws {
        let size = CGSize(width: 320, height: 568)
        let renderer = ImageRenderer(content: view
            .environment(\.dynamicTypeSize, .accessibility5)
            .environment(\.colorScheme, .dark)
            .frame(width: size.width, height: size.height))
        let image = try #require(renderer.cgImage)
        #expect(image.size == size)
    }

    try render(AppConfigurationErrorView(retry: {}))
    try render(SplashView(icon: Image(systemName: "swift"), duration: .zero, onFinish: {}))
    try render(RootView(dependencies: fixture.dependencies, session: model, showsSplash: false))
    let tutorial = QuizTutorialViewModel(router: model.router)
    try render(QuizTutorialView(viewModel: tutorial))
    tutorial.selectAnswer(at: 1)
    tutorial.dismissIntroduction()
    while tutorial.step != nil {
        try render(QuizTutorialView(viewModel: tutorial))
        tutorial.showNextTip()
    }
    try render(QuizTutorialView(viewModel: tutorial))
    let intro = HowItWorksViewModel(session: model)
    try render(HowItWorksView(viewModel: intro))
    intro.dismissIntroduction()
    while intro.step != nil {
        try render(HowItWorksView(viewModel: intro))
        intro.showNextTip()
    }
    try render(HowItWorksView(viewModel: intro))
    try render(TouchPointRegistrationView(viewModel: .init(session: model)))

    let form = SignInViewModel( session: model, useCases: fixture.dependencies.authentication,
                                       providers: [.google, .linkedin, .apple], oauthURL: fixture.dependencies.callbackURLs[1])
    try render(SignInView(viewModel: form))
    let registration = SignUpViewModel(session: model, useCases: fixture.dependencies.authentication,
                                               providers: [], oauthURL: fixture.dependencies.callbackURLs[1])
    try render(SignUpView(viewModel: registration))
    registration.email = "dev@example.com"
    registration.password = "Passw0rd!"
    registration.confirmation = "Passw0rd!"
    await registration.checkEmailDomain()
    await registration.submit()
    try render(EmailConfirmationView(viewModel: .init(session: model, resend: fixture.dependencies.authentication.resend)))
    try render(MainContainerView(viewModel: .init(user: fixture.auth.session.user, session: model),
                                 dependencies: fixture.dependencies))
    try render(DBFlowFeedback(model: .init(busy: true)))
    for message in FlowMessage.allCases {
        model.report(message)
        try render(RootView(dependencies: fixture.dependencies, session: model, showsSplash: false))
        try render(DBPopup(model: .init(notice: message), onConfirm: model.dismissNotice))
    }
}

@Test(arguments: FlowMessage.allCases)
func everyFlowMessageHasATitleAndTextInThePresentationCatalog(message: FlowMessage) {
    for key in [message.key, message.titleKey] {
        #expect(String(localized: String.LocalizationValue(key), bundle: .module) != key)
    }
}

@MainActor
@Test func verifiedEmailWithoutCurrentSessionAsksForSignInAndResumesThere() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    _ = await model.registerPending(email: "dev@example.com", userID: fixture.auth.session.user.id, confirmation: true)
    await fixture.auth.dropCallbackSession()
    await model.receive(URL(string: "devbro://auth/confirm?code=valid")!)
    #expect(model.router.root == .signIn)
    #expect(model.session == nil)
    #expect(model.progress.pendingEmailConfirmed == true)
    #expect(model.progress.completedUserIDs.isEmpty)
    let resumed = sessionFixture(progress: await fixture.progress.snapshot())
    await resumed.model.restore()
    #expect(resumed.model.router.root == .signIn)
}

@MainActor
@Test func coldStartCallbackIsProcessedAfterProgressRestores() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.receive(URL(string: "devbro://auth/confirm?code=valid")!)
    #expect(model.session == nil)
    await model.restore()
    #expect(model.router.root == .main)
    #expect(await fixture.auth.callbacks == 1)
}

@MainActor
@Test func startupAndProgressWritesRecoverWithoutAdvancingOnFailure() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await fixture.progress.failNextLoad()
    await model.restore()
    #expect(model.startup == .failed)
    #expect(model.session == nil)
    await model.restore()
    #expect(model.startup == .ready)

    await fixture.progress.failNextSave()
    await model.advance(from: .welcome, to: .experience)
    #expect(model.notice == .saveFailed)
    #expect(model.router.current == .welcome)
    await model.advance(from: .welcome, to: .experience)
    #expect(model.notice == nil)
    #expect(model.router.current == .programmingExperience)
}

@MainActor
@Test func failedBrowserLaunchClearsOAuthRegistrationWithoutGrantingAccess() async {
    var progress = OnboardingProgress()
    progress.step = .signUp
    progress.experience = .beginner
    let fixture = sessionFixture(progress: progress)
    let model = fixture.model
    await model.restore()
    let viewModel = SignUpViewModel(session: model, useCases: fixture.dependencies.authentication,
                                            providers: [.google], oauthURL: URL(string: "missing-scheme")!)
    await viewModel.signIn(with: .google) { _, _ in throw AuthenticationError.unavailable }
    #expect(model.router.current == .signUp)
    #expect(model.session == nil)
    #expect(model.progress.pendingOAuthRegistration == nil)
    #expect(model.notice == .unavailable)
    #expect(viewModel.popup == nil)
    #expect(!viewModel.busy)
}

@MainActor
@Test func closingTheBrowserLeavesNoMessage() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    let viewModel = SignInViewModel(session: model, useCases: fixture.dependencies.authentication,
                                            providers: [.google], oauthURL: fixture.dependencies.callbackURLs[1])
    await viewModel.signIn(with: .google) { _, _ in throw CancellationError() }
    #expect(model.notice == nil)
    #expect(model.session == nil)
    #expect(!viewModel.busy)
}

@MainActor
@Test func browserCallbackSignsTheUserIn() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    let viewModel = SignInViewModel(session: model, useCases: fixture.dependencies.authentication,
                                            providers: [.google], oauthURL: fixture.dependencies.callbackURLs[1])
    await viewModel.signIn(with: .google) { _, returnURL in returnURL.appending(queryItems: [.init(name: "code", value: "valid")]) }
    #expect(model.router.root == .main)
    #expect(await fixture.auth.callbacks == 1)
    #expect(!viewModel.busy)
}
