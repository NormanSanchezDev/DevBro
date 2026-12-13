import Foundation
import Testing
@testable import DBDomain

@Test(arguments: ["wrong", "@example.com", "dev@", "a b@example.com", "a@b@c"])
func rejectsInvalidAddresses(email: String) {
    #expect(throws: AuthenticationError.invalidInput) { try SignInCredentials(email: email, password: "password") }
}

@Test func normalizesEmailAndPreservesPassword() throws {
    let credentials = try SignInCredentials(email: "  dev@example.com\n", password: " spaced ")
    #expect(credentials.email == "dev@example.com")
    #expect(credentials.password == " spaced ")
    #expect(throws: AuthenticationError.invalidInput) { try SignInCredentials(email: credentials.email, password: "") }
}

@Test func completionAssociatesOnlyTheMatchingAccount() async throws {
    let repository = ProgressRepository()
    let save = SaveOnboardingProgressUseCase(repository: repository)
    let load = GetOnboardingProgressUseCase(repository: repository)
    let complete = CompleteOnboardingUseCase(repository: repository)
    var progress = OnboardingProgress()
    progress.step = .confirmation
    progress.experience = .beginner
    let owner = UUID()
    progress.pendingUserID = owner
    try await save.execute(progress)
    let other = try await complete.execute(progress, for: UUID())
    #expect(other.pendingUserID == owner)
    #expect(other.completedUserIDs.isEmpty)
    let finished = try await complete.execute(other, for: owner)
    #expect(finished.hasAuthenticated)
    #expect(finished.step == .welcome)
    #expect(finished.pendingUserID == nil)
    #expect(finished.completedUserIDs.contains(owner))
    #expect(try await load.execute() == finished)
}

@Test func authenticationOperationsForwardToTheRepository() async throws {
    let repository = AuthRepository()
    let session = repository.session
    let credentials = try SignUpCredentials(email: "dev@example.com", password: "A-password-1")
    let signUp = try await SignUpUseCase(repository: repository).execute(credentials: credentials)
    guard case .confirmationRequired(let userID) = signUp else { Issue.record("Expected confirmation"); return }
    #expect(userID == session.user.id)
    #expect(try await SignInWithEmailUseCase(repository: repository).execute(email: credentials.email, password: credentials.password) == session)
    #expect(try await GetCurrentSessionUseCase(repository: repository).execute() == session)
    let provider = SignInWithProviderUseCase(repository: repository)
    let url = try await provider.begin(.linkedin)
    #expect(url.path == "/linkedin")
    #expect(try await provider.complete(url) == session)
    #expect(try await provider.apple(idToken: "identity", nonce: "nonce") == session)
    var iterator = ObserveAuthStateUseCase(repository: repository).execute().makeAsyncIterator()
    #expect(await iterator.next() == .authenticated(session))
    try await ResendConfirmationUseCase(repository: repository).execute(email: credentials.email)
    try await SignOutUseCase(repository: repository).execute()
    #expect(await repository.calls == ["resend:dev@example.com", "signOut"])
    #expect(!AuthSession(user: session.user, expiresAt: .distantPast).isValid)
}

private actor ProgressRepository: OnboardingRepository {
    var progress = OnboardingProgress()
    func load() -> OnboardingProgress { progress }
    func save(_ progress: OnboardingProgress) { self.progress = progress }
}

private actor AuthRepository: AuthenticationRepository {
    let session = AuthSession(user: .init(id: UUID(), email: "dev@example.com", displayName: "Dev", avatarURL: nil, isEmailVerified: true),
                              expiresAt: .distantFuture)
    var calls: [String] = []
    func signIn(email: String, password: String) -> AuthSession { session }
    func signUp(email: String, password: String) -> SignUpResult { .confirmationRequired(userID: session.user.id) }
    func beginOAuth(_ provider: AuthProvider) -> URL { URL(string: "https://example.com/\(provider.rawValue)")! }
    func completeCallback(_ url: URL) -> AuthSession { session }
    func signInWithApple(idToken: String, nonce: String) -> AuthSession { session }
    func signOut() { calls.append("signOut") }
    func getCurrentSession() -> AuthSession? { session }
    nonisolated func observeAuthState() -> AsyncStream<AuthState> {
        AsyncStream { continuation in
            continuation.yield(.authenticated(session))
            continuation.finish()
        }
    }
    func resendConfirmation(email: String) { calls.append("resend:\(email)") }
}
