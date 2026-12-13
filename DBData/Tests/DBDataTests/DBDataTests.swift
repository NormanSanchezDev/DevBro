import DBDomain
import Foundation
import Supabase
import Testing
@testable import DBData

@Test func filePersistenceRoundTripsAndIsolatesCompletedAccounts() async throws {
    let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: folder) }
    let file = folder.appending(path: "nested").appending(path: "progress.json")
    let source = OnboardingFileDataSource(file: file)
    let repository = OnboardingRepositoryImpl(source: source)
    #expect(try await repository.load() == .init())
    let user = UUID()
    var draft = OnboardingProgress()
    draft.step = .confirmation
    draft.pendingUserID = user
    draft.pendingEmail = "dev@example.com"
    draft.completedUserIDs = [UUID(), UUID()]
    try await repository.save(draft)
    let reopened = OnboardingRepositoryImpl(source: OnboardingFileDataSource(file: file))
    #expect(try await reopened.load() == draft)
    try await source.write(Data("invalid".utf8))
    #expect(try await reopened.load() == .init())
}

@Test func resultWithoutAnAssessmentRecoversAtQuiz() async throws {
    let source = MemoryDataSource()
    let repository = OnboardingRepositoryImpl(source: source)
    var progress = OnboardingProgress()
    progress.step = .result
    progress.experience = .experienced
    try await repository.save(progress)
    #expect(try await repository.load().step == .quiz)
    #expect(try await repository.load().experience == .experienced)
}

@Test func repositoryMapsAuthenticationResultsAndEvents() async throws {
    let source = RemoteSource()
    let repository = AuthenticationRepositoryImpl(remoteSource: source)
    let userID = source.session.user.id
    let result = try await repository.signIn(email: "dev@example.com", password: "password")
    #expect(result.user.id == userID)
    #expect(result.user.email == "dev@example.com")
    #expect(result.user.isEmailVerified)
    #expect(result.user.displayName == "Dev")
    #expect(result.user.avatarURL == URL(string: "https://example.com/avatar.png"))
    #expect(result.isValid)
    if case .confirmationRequired(let id) = try await repository.signUp(email: "dev@example.com", password: "password") {
        #expect(id == userID)
    } else {
        Issue.record("Expected confirmation")
    }
    if case .authenticated(let session) = try await repository.signUp(email: "dev@example.com", password: "immediate") {
        #expect(session == result)
    } else {
        Issue.record("Expected a session")
    }
    let oauth = try await repository.beginOAuth(.linkedin)
    #expect(oauth.path == "/linkedin_oidc")
    #expect(try await repository.beginOAuth(.google).path == "/google")
    await #expect(throws: AuthenticationError.invalidInput) { try await repository.beginOAuth(.apple) }
    #expect(try await repository.completeCallback(oauth) == result)
    #expect(try await repository.signInWithApple(idToken: "apple", nonce: "nonce") == result)
    #expect(try await repository.getCurrentSession() == result)
    try await repository.resendConfirmation(email: "dev@example.com")
    try await repository.signOut()
    var states = [AuthState]()
    for await state in repository.observeAuthState() { states.append(state) }
    #expect(states == [.authenticated(result), .signedOut])
}

@Test func signUpOfAnExistingAccountReportsTheEmailAsTaken() async {
    let repository = AuthenticationRepositoryImpl(remoteSource: RemoteSource())
    await #expect(throws: AuthenticationError.emailTaken) {
        try await repository.signUp(email: "dev@example.com", password: "existing")
    }
}

@Test(arguments: [
    (ErrorCode.overEmailSendRateLimit, AuthenticationError.rateLimited),
    (.overRequestRateLimit, .rateLimited),
    (.invalidCredentials, .invalidCredentials),
    (.emailNotConfirmed, .confirmationRequired),
    (.userAlreadyExists, .emailTaken),
    (.weakPassword, .invalidInput),
    (.unexpectedFailure, .unavailable),
])
func serverCodesMapToDomainErrors(code: ErrorCode, expected: AuthenticationError) {
    let failure = AuthError.api(message: "", errorCode: code, underlyingData: Data(),
                                underlyingResponse: HTTPURLResponse())
    #expect(AuthenticationRepositoryImpl.map(failure) as? AuthenticationError == expected)
}

@Test(arguments: [
    "devbro://auth/confirm#error=access_denied&error_code=otp_expired&error_description=Email+link+is+invalid&sb=",
    "devbro://auth/confirm?error=access_denied&error_code=otp_expired",
    "devbro://auth/oauth#error_code=otp_expired",
])
func expiredLinksAreRecognizedInTheQueryOrTheFragment(link: String) async {
    let repository = AuthenticationRepositoryImpl(source: unconfiguredSource())
    await #expect(throws: AuthenticationError.linkExpired) {
        try await repository.completeCallback(URL(string: link)!)
    }
}

@Test(arguments: [
    "devbro://auth/oauth?error=access_denied&error_description=The+user+denied",
    "devbro://auth/oauth?error=access_denied#error=access_denied&sb=",
])
func denyingTheProviderConsentIsACancellation(link: String) async {
    let repository = AuthenticationRepositoryImpl(source: unconfiguredSource())
    await #expect(throws: CancellationError.self) {
        try await repository.completeCallback(URL(string: link)!)
    }
}

@Test(arguments: [
    "devbro://auth/oauth?error=server_error&error_code=unexpected_failure#error=server_error&sb=",
    "devbro://auth/confirm#access_token=fixture&refresh_token=fixture",
    "devbro://user:secret@auth/confirm?code=fixture",
])
func otherRejectedLinksAreInvalid(link: String) async {
    let repository = AuthenticationRepositoryImpl(source: unconfiguredSource())
    await #expect(throws: AuthenticationError.invalidCallback) {
        try await repository.completeCallback(URL(string: link)!)
    }
}

private func unconfiguredSource() -> SupabaseAuthenticationDataSource {
    let options = SupabaseConfiguration(projectURL: URL(string: "https://no-session-\(UUID()).example")!,
        publishableKey: "sb_publishable_fixture", confirmationURL: URL(string: "devbro://auth/confirm")!,
        oauthURL: URL(string: "devbro://auth/oauth")!)
    return SupabaseAuthenticationDataSource(client: SupabaseClientProvider.makeClient(configuration: options),
                                            configuration: options)
}

@Test func repositoryMapsMissingSessionsAndCallbackFailures() async throws {
    let repository = AuthenticationRepositoryImpl(remoteSource: RemoteSource(fail: true))
    #expect(try await repository.getCurrentSession() == nil)
    await #expect(throws: AuthenticationError.unavailable) {
        try await repository.signIn(email: "dev@example.com", password: "password")
    }
    await #expect(throws: AuthenticationError.invalidCallback) {
        try await repository.completeCallback(URL(string: "https://example.com/bad")!)
    }
    await #expect(throws: AuthenticationError.unavailable) {
        try await repository.completeCallback(URL(string: "https://example.com/offline")!)
    }
}

@Test func dataSourceRejectsUnregisteredReturnURL() async {
    let options = SupabaseConfiguration(projectURL: URL(string: "https://example.com")!,
        publishableKey: "sb_publishable_fixture", confirmationURL: URL(string: "devbro://auth/confirm")!,
        oauthURL: URL(string: "devbro://auth/oauth")!)
    let source = SupabaseAuthenticationDataSource(client: SupabaseClientProvider.makeClient(configuration: options),
                                                  configuration: options)
    let url = URL(string: "devbro://auth/other?code=fixture")!
    await #expect(throws: SupabaseAuthenticationDataSource.CallbackError.unexpectedURL) { try await source.complete(url) }
    let oauth = try? source.beginOAuth(.google)
    #expect(oauth?.host == options.projectURL.host)
    #expect(oauth?.path == "/auth/v1/authorize")
}

private actor MemoryDataSource: OnboardingLocalDataSource {
    var data: Data?
    func read() -> Data? { data }
    func write(_ data: Data) { self.data = data }
}

private struct RemoteSource: AuthenticationRemoteDataSource {
    let fail: Bool
    let session: Session

    init(fail: Bool = false) {
        self.fail = fail
        let user = User(id: UUID(), appMetadata: [:],
                        userMetadata: ["name": .string("Dev"), "avatar_url": .string("https://example.com/avatar.png")],
                        aud: "authenticated", email: "dev@example.com", createdAt: .now, emailConfirmedAt: .now, updatedAt: .now)
        session = .init(accessToken: "fixture", tokenType: "bearer", expiresIn: 300,
                        expiresAt: Date().addingTimeInterval(300).timeIntervalSince1970, refreshToken: "fixture", user: user)
    }

    func signIn(email: String, password: String) throws -> Session {
        if fail { throw URLError(.notConnectedToInternet) }
        return session
    }
    func signUp(email: String, password: String) -> AuthResponse {
        if password == "immediate" { return .session(session) }
        var user = session.user
        if password == "existing" { user.identities = [] }
        return .user(user)
    }
    func beginOAuth(_ provider: Provider) -> URL { URL(string: "https://example.com/\(provider.rawValue)")! }
    func complete(_ callback: URL) throws -> Session {
        if callback.path == "/offline" { throw URLError(.notConnectedToInternet) }
        if fail { throw SupabaseAuthenticationDataSource.CallbackError.unexpectedURL }
        return session
    }
    func signInWithApple(idToken: String, nonce: String) -> Session { session }
    func signOut() {}
    func currentSession() throws -> Session {
        if fail { throw AuthError.sessionMissing }
        return session
    }
    func states() -> AsyncStream<(event: AuthChangeEvent, session: Session?)> {
        AsyncStream {
            $0.yield((.initialSession, session))
            $0.yield((.signedIn, session))
            $0.yield((.signedOut, nil))
            $0.finish()
        }
    }
    func resend(email: String) {}
}

@Test func installedSDKDoesNotRestoreOrExchangeWithoutSessionData() async throws {
    let options = SupabaseConfiguration(projectURL: URL(string: "https://no-session-\(UUID()).example")!,
        publishableKey: "sb_publishable_fixture", confirmationURL: URL(string: "devbro://auth/confirm")!,
        oauthURL: URL(string: "devbro://auth/oauth")!)
    let source = SupabaseAuthenticationDataSource(client: SupabaseClientProvider.makeClient(configuration: options),
                                                  configuration: options)
    let repository = AuthenticationRepositoryImpl(source: source)
    #expect(try await repository.getCurrentSession() == nil)
    await #expect(throws: AuthenticationError.invalidCallback) { try await repository.completeCallback(options.oauthURL) }
    await #expect(throws: AuthenticationError.invalidCallback) {
        try await repository.completeCallback(URL(string: "devbro://auth/confirm?code=missing-verifier")!)
    }
    let expired = "devbro://auth/confirm?error=access_denied&error_code=otp_expired#error_code=otp_expired&sb="
    await #expect(throws: AuthenticationError.linkExpired) {
        try await repository.completeCallback(URL(string: expired)!)
    }
    var states = source.states().makeAsyncIterator()
    let initial = await states.next()
    #expect(initial?.event == .initialSession)
    #expect(initial?.session == nil)
    try await repository.signOut()
}
