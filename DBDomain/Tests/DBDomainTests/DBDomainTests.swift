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

@Test(arguments: 0...5)
func assessmentUsesRubricAndIgnoresStaleAnswers(correct: Int) throws {
    var assessment = try QuizAssessment(questions: questions())
    #expect(assessment.level == nil)
    assessment.answer(0, at: 1)
    assessment.answer(4, at: 0)
    #expect(assessment.answers.isEmpty)
    for index in 0..<5 {
        assessment.answer(index < correct ? 0 : 1, at: index)
        assessment.answer(1, at: index)
    }
    let expected: [LearningLevel] = [.start, .start, .foundations, .foundations, .appliedPractice, .appliedPractice]
    #expect(assessment.level == expected[correct])
    #expect(assessment.answers.count == 5)
}

@Test func rejectsIncompleteAndAmbiguousBatches() {
    let valid = questions()
    #expect(throws: AssessmentError.invalidQuestions) { try QuizAssessment(questions: Array(valid.prefix(4))) }
    #expect(throws: AssessmentError.invalidQuestions) {
        try QuizAssessment(questions: Array(repeating: valid[0], count: 5))
    }
    for invalid in [
        AssessmentQuestion(title: " ", description: "Test", swiftCode: nil, options: ["A", "B", "C", "D"], correctIndex: 0),
        AssessmentQuestion(title: "Title", description: " ", swiftCode: nil, options: ["A", "B", "C", "D"], correctIndex: 0),
        AssessmentQuestion(title: "Title", description: "Test", swiftCode: nil, options: ["A", "B", "C", "D"], correctIndex: 4),
        AssessmentQuestion(title: "Title", description: "Test", swiftCode: nil, options: ["A", " a ", "C", "D"], correctIndex: 0),
        AssessmentQuestion(title: "Title", description: "Test", swiftCode: nil, options: ["A", "B", " ", "D"], correctIndex: 0)
    ] {
        #expect(throws: AssessmentError.invalidQuestions) {
            try QuizAssessment(questions: [invalid] + Array(valid.dropFirst()))
        }
    }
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
    #expect(other.completions.isEmpty)
    let finished = try await complete.execute(other, for: owner)
    #expect(finished.hasAuthenticated)
    #expect(finished.step == .welcome)
    #expect(finished.pendingUserID == nil)
    #expect(finished.completions.keys.contains(owner))
    #expect(try await load.execute() == finished)
}

@Test func generationReturnsAValidatedAssessment() async throws {
    let result = try await GenerateOnboardingQuizUseCase(repository: QuizRepository()).execute(language: "Spanish")
    #expect(result.questions.count == 5)
    #expect(result.isValid)
}

@Test func authenticationOperationsForwardToTheRepository() async throws {
    let repository = AuthRepository()
    let session = repository.session
    let credentials = try SignUpCredentials(email: "dev@example.com", password: "a-password")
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

private func questions() -> [AssessmentQuestion] {
    (0..<5).map { .init(title: "Question \($0)", description: "Choose one.", swiftCode: nil, options: ["A", "B", "C", "D"], correctIndex: 0) }
}

private actor ProgressRepository: OnboardingRepository {
    var progress = OnboardingProgress()
    func load() -> OnboardingProgress { progress }
    func save(_ progress: OnboardingProgress) { self.progress = progress }
}

private struct QuizRepository: OnboardingQuizRepository {
    func generate(language: String) async throws -> [AssessmentQuestion] { questions() }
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
