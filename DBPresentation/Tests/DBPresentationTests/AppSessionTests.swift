import DBDesignSystem
import DBDomain
import Foundation
import SwiftUI
import Testing
@testable import DBPresentation

@MainActor
func sessionFixture(progress: OnboardingProgress = .init(), authenticated: Bool = false)
    -> (model: AppSessionViewModel, dependencies: AppDependencies, auth: TestAuth, progress: TestProgress) {
    let auth = TestAuth(authenticated: authenticated)
    let store = TestProgress(progress: progress)
    let dependencies = AppDependencies(
        splashIcon: Image(systemName: "swift"),
        splashDuration: .zero,
        authentication: .init(signIn: .init(repository: auth), signUp: .init(repository: auth),
                              provider: .init(repository: auth), resend: .init(repository: auth),
                              current: .init(repository: auth), observe: .init(repository: auth),
                              signOut: .init(repository: auth)),
        onboarding: .init(load: .init(repository: store), save: .init(repository: store),
                          complete: .init(repository: store), quiz: .init(repository: TestQuiz())),
        providers: [.google],
        confirmationURL: URL(string: "devbro://auth/confirm")!,
        oauthURL: URL(string: "devbro://auth/oauth")!
    )
    return (AppSessionViewModel(router: AppRouter(), dependencies: dependencies), dependencies, auth, store)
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
    let tutorial = QuizTutorialViewModel(session: model, tipDelay: .zero)
    await tutorial.startTour()
    while tutorial.step != nil { tutorial.showNextTip() }
    tutorial.selectAnswer(at: 1)
    tutorial.selectAnswer(at: 2)
    tutorial.selectAnswer(at: 9)
    #expect(tutorial.uiState.question.options.map(\.isChecked) == [false, false, true])
    tutorial.finishTutorial()
    while model.router.current != .quiz { await Task.yield() }
    let quiz = QuizViewModel(session: model, generate: fixture.dependencies.onboarding.quiz)
    await quiz.load(language: "Spanish")
    #expect(quiz.total == 5)
    for index in 0..<5 {
        quiz.select(0)
        await quiz.advance(expectedIndex: index)
        await quiz.advance(expectedIndex: index)
    }
    #expect(model.router.current == .seniorityAssigned)
    #expect(model.progress.assessment?.level == .appliedPractice)
    let resumed = sessionFixture(progress: await fixture.progress.snapshot())
    await resumed.model.restore()
    #expect(resumed.model.router.path == [.programmingExperience, .tutorial, .quiz, .seniorityAssigned])
    model.router.popToRoot()
    await model.advance(from: .welcome, to: .experience)
    await model.changeExperience(.beginner)
    #expect(model.router.path == [.programmingExperience, .howItWorks])
    #expect(model.progress.assessment == nil)
    let guide = HowItWorksViewModel(session: model)
    await guide.next()
    guide.previous()
    #expect(guide.uiState.step == 0)
    await guide.next()
    await guide.next()
    await guide.next()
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
    form.password = "password"
    await form.submit()
    #expect(model.router.root == .confirmation)
    #expect(form.password.isEmpty)
    let resumed = sessionFixture(progress: await fixture.progress.snapshot())
    await resumed.model.restore()
    #expect(resumed.model.router.root == .confirmation)
    let confirmation = EmailConfirmationViewModel(session: model, resend: fixture.dependencies.authentication.resend)
    await confirmation.resendLink()
    #expect(confirmation.feedback == .emailSent)
    await model.receive(URL(string: "devbro://other/confirm?code=valid")!)
    #expect(model.router.root == .confirmation)
    await model.receive(URL(string: "devbro://auth/confirm?code=bad")!)
    #expect(model.error == .linkFailed)
    #expect(model.router.root == .confirmation)
    let valid = URL(string: "devbro://auth/confirm?code=valid")!
    await model.receive(valid)
    await model.receive(valid)
    #expect(model.router.root == .main)
    #expect(model.progress.pendingUserID == nil)
    #expect(model.progress.completions.keys.contains(fixture.auth.session.user.id))
    #expect(await fixture.auth.callbacks == 2)
}

@MainActor
@Test func failedSignInPreservesEmailAndRetriesWithEmptyStack() async {
    var progress = OnboardingProgress()
    progress.hasAuthenticated = true
    let fixture = sessionFixture(progress: progress)
    let model = fixture.model
    await model.restore()
    #expect(model.router.root == .signIn)
    let form = SignInViewModel(session: model, useCases: fixture.dependencies.authentication,
                               providers: [], oauthURL: fixture.dependencies.callbackURLs[1])
    await form.submit()
    #expect(form.message == .invalidInput)
    form.email = "dev@example.com"
    form.password = "wrong"
    await form.submit()
    #expect(model.router.current == .authenticationError)
    #expect(model.signInError == .invalidCredentials)
    #expect(form.email == "dev@example.com")
    #expect(form.password.isEmpty)
    model.router.pop()
    form.password = "password"
    await form.submit()
    #expect(model.router.root == .main)
    #expect(model.router.path.isEmpty)
    let main = MainContainerViewModel(user: fixture.auth.session.user, session: model, signOut: fixture.dependencies.authentication.signOut)
    await main.leave()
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
    #expect(model.progress.completions.isEmpty)
}

actor TestAuth: AuthenticationRepository {
    let session = AuthSession(user: .init(id: UUID(), email: "dev@example.com", displayName: nil, avatarURL: nil, isEmailVerified: true),
                              expiresAt: Date().addingTimeInterval(600))
    var authenticated: Bool
    var callbacks = 0
    var retainsCallbackSession = true

    func dropCallbackSession() { retainsCallbackSession = false }

    init(authenticated: Bool) { self.authenticated = authenticated }
    func signIn(email: String, password: String) throws -> AuthSession {
        guard password == "password" else { throw AuthenticationError.invalidCredentials }
        authenticated = true
        return session
    }
    func signUp(email: String, password: String) -> SignUpResult { .confirmationRequired(userID: session.user.id) }
    func beginOAuth(_ provider: AuthProvider) -> URL { URL(string: "https://example.com")! }
    func completeCallback(_ url: URL) throws -> AuthSession {
        callbacks += 1
        guard url.query == "code=valid" else { throw AuthenticationError.invalidCallback }
        authenticated = retainsCallbackSession
        return session
    }
    func signInWithApple(idToken: String, nonce: String) -> AuthSession { session }
    func signOut() { authenticated = false }
    func getCurrentSession() -> AuthSession? { authenticated ? session : nil }
    nonisolated func observeAuthState() -> AsyncStream<AuthState> { AsyncStream { $0.finish() } }
    func resendConfirmation(email: String) {}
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

struct TestQuiz: OnboardingQuizRepository {
    func generate(language: String) async throws -> [AssessmentQuestion] {
        (0..<5).map {
            .init(title: "Question \($0)", description: "Choose one.", swiftCode: nil, options: ["A", "B", "C", "D"], correctIndex: 0)
        }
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
    let tutorial = QuizTutorialViewModel(router: model.router, tipDelay: .zero)
    try render(QuizTutorialView(viewModel: tutorial))
    tutorial.selectAnswer(at: 1)
    await tutorial.startTour()
    while tutorial.step != nil {
        try render(QuizTutorialView(viewModel: tutorial))
        tutorial.showNextTip()
    }
    try render(QuizTutorialView(viewModel: tutorial))
    let intro = HowItWorksViewModel(session: model)
    for _ in 0..<3 {
        try render(HowItWorksView(viewModel: intro))
        await intro.next()
    }
    try render(TouchPointRegistrationView(viewModel: .init(session: model)))

    let form = SignInViewModel( session: model, useCases: fixture.dependencies.authentication,
                                       providers: [.google, .linkedin, .apple], oauthURL: fixture.dependencies.callbackURLs[1])
    try render(SignInView(viewModel: form))
    let registration = SignUpViewModel(session: model, useCases: fixture.dependencies.authentication,
                                               providers: [], oauthURL: fixture.dependencies.callbackURLs[1])
    try render(SignUpView(viewModel: registration))
    registration.email = "dev@example.com"
    registration.password = "password"
    await registration.submit()
    try render(EmailConfirmationView(viewModel: .init(session: model, resend: fixture.dependencies.authentication.resend)))
    try render(ErrorView(viewModel: .init(router: model.router, message: .invalidCredentials)))
    try render(MainContainerView(viewModel: .init(user: fixture.auth.session.user, session: model,
                                                 signOut: fixture.dependencies.authentication.signOut)))
    for message in FlowMessage.allCases {
        try render(DBFlowFeedback(model: .init(message: message, busy: true)))
    }
}

@Test(arguments: FlowMessage.allCases)
func everyFlowMessageHasTextInThePresentationCatalog(message: FlowMessage) {
    let localized = String(localized: String.LocalizationValue(message.key), bundle: .module)
    #expect(localized != message.key)
}

@MainActor
@Test func quizRecoversFromGenerationErrorWithoutAdvancing() async {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    await model.advance(from: .welcome, to: .experience)
    await model.changeExperience(.experienced)
    await model.advance(from: .tutorial, to: .quiz)
    let quiz = QuizViewModel(session: model, generate: .init(repository: UnavailableQuiz()))
    await quiz.load(language: "English")
    #expect(quiz.feedback == .intelligenceDisabled)
    #expect(quiz.question == nil)
    #expect(model.router.current == .quiz)
    let renderer = ImageRenderer(content: QuizView(viewModel: quiz).frame(width: 320, height: 568))
    #expect(renderer.cgImage?.size == CGSize(width: 320, height: 568))
}

private struct UnavailableQuiz: OnboardingQuizRepository {
    func generate(language: String) async throws -> [AssessmentQuestion] { throw AssessmentError.intelligenceDisabled }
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
    #expect(model.progress.completions.isEmpty)
    let resumed = sessionFixture(progress: await fixture.progress.snapshot())
    await resumed.model.restore()
    #expect(resumed.model.router.root == .signIn)
}

@MainActor
@Test func generatedQuizAndLearningRecommendationRender() async throws {
    let fixture = sessionFixture()
    let model = fixture.model
    await model.restore()
    await model.advance(from: .welcome, to: .experience)
    await model.changeExperience(.experienced)
    await model.advance(from: .tutorial, to: .quiz)
    let viewModel = QuizViewModel(session: model, generate: fixture.dependencies.onboarding.quiz)
    await viewModel.load(language: "English")
    viewModel.select(1)
    let size = CGSize(width: 320, height: 568)
    let quiz = ImageRenderer(content: QuizView(viewModel: viewModel).frame(width: size.width, height: size.height))
    #expect(quiz.cgImage?.size == size)
    for index in 0..<5 {
        viewModel.select(index < 3 ? 0 : 1)
        await viewModel.advance(expectedIndex: index)
    }
    let resultModel = SeniorityAssignedViewModel(session: model)
    let result = ImageRenderer(content: SeniorityAssignedView(viewModel: resultModel)
        .frame(width: size.width, height: size.height))
    #expect(result.cgImage?.size == size)
    await resultModel.next()
    #expect(model.router.current == .howItWorks)
    #expect(model.progress.assessment?.level == .foundations)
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
    #expect(model.error == .saveFailed)
    #expect(model.router.current == .welcome)
    await model.advance(from: .welcome, to: .experience)
    #expect(model.error == nil)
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
    #expect(viewModel.message == .unavailable)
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
    #expect(viewModel.message == nil)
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
