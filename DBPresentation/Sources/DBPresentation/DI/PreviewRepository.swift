//
//  PreviewRepository.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

#if DEBUG
import DBDomain
import SwiftUI

/// An in-memory repository that only feeds SwiftUI previews.
struct PreviewRepository: AuthenticationRepository, OnboardingRepository,
    QuestionBankRepository, AssessmentRepository, AssessmentRemoteRepository, AssessmentInsightRepository,
    EmailDomainRepository, QuizRepository, ConversationRepository, MemoryRepository,
    ChatAssistantRepository, TextEmbeddingRepository {

    // MARK: - Practice
    func attempts(ownerID: UUID) async throws -> [QuizAttempt] { [] }
    func save(_ attempt: QuizAttempt) async throws {}

    // MARK: - Assistant
    func conversations(ownerID: UUID) async throws -> [Conversation] { [] }
    func messages(conversationID: UUID) async throws -> [ChatMessage] { [] }
    func save(_ conversation: Conversation, appending messages: [ChatMessage]) async throws {}
    func delete(conversationID: UUID) async throws {}
    func memories(ownerID: UUID) async throws -> [MemoryItem] { [] }
    func add(_ memory: MemoryItem) async throws {}
    func deleteMemories(ownerID: UUID) async throws {}
    func reply(to message: String, context: AssistantContext) async throws -> String { message }
    func summarize(previous: String?, messages: [ChatMessage]) async throws -> String { "" }
    func memory(question: String, answer: String) async throws -> MemoryDraft { .init(text: question, concepts: []) }
    func vector(for text: String) async -> [Float]? { nil }

    // MARK: - Authentication
    func signIn(email: String, password: String) async throws -> AuthSession { throw AuthenticationError.unavailable }
    func signUp(email: String, password: String) async throws -> SignUpResult { throw AuthenticationError.unavailable }
    func signInWithApple(idToken: String, nonce: String) async throws -> AuthSession { throw AuthenticationError.unavailable }
    func resendConfirmation(email: String) async throws {}
    func beginOAuth(_ provider: AuthProvider) async throws -> URL { throw AuthenticationError.unavailable }
    func completeCallback(_ url: URL) async throws -> AuthSession { throw AuthenticationError.unavailable }
    func signOut() async throws {}
    func getCurrentSession() async throws -> AuthSession? { nil }
    func observeAuthState() -> AsyncStream<AuthState> { AsyncStream { $0.finish() } }

    // MARK: - Email domain
    func status(of domain: String) async -> EmailDomainStatus { .accepts }

    // MARK: - Onboarding
    func load() async throws -> OnboardingProgress { .init() }
    func save(_ progress: OnboardingProgress) async throws {}

    // MARK: - Assessment
    func bank(language: String) async throws -> QuestionBank { throw AssessmentError.bankUnavailable }
    func records() async throws -> [AssessmentRecord] { [] }
    func upsert(_ record: AssessmentRecord) async throws {}
    func submit(_ record: AssessmentRecord, for userID: UUID) async throws {}
    func latest(for userID: UUID) async throws -> AssessmentRecord? { nil }
    func explain(_ result: AssessmentResult, language: String) async throws -> String { "" }
}

extension AppDependencies {
    static var preview: AppDependencies {
        let repository = PreviewRepository()
        return .init(
            splashIcon: Image(systemName: "swift"),
            authentication: .init(
                signIn: .init(repository: repository),
                signUp: .init(repository: repository),
                validateEmailDomain: .init(repository: repository),
                provider: .init(repository: repository),
                resend: .init(repository: repository),
                current: .init(repository: repository),
                observe: .init(repository: repository),
                signOut: .init(repository: repository)
            ),
            onboarding: .init(
                load: .init(repository: repository),
                save: .init(repository: repository),
                complete: .init(repository: repository)
            ),
            assessment: .init(bank: repository, local: repository, remote: repository, insight: repository),
            practice: .init(bank: repository, quizzes: repository, assessments: repository, conversations: repository),
            assistant: .init(conversations: repository, memory: repository, assistant: repository, embedding: repository),
            providers: [.google, .apple],
            confirmationURL: URL(filePath: "/preview/confirm"),
            oauthURL: URL(filePath: "/preview/oauth")
        )
    }
}

extension AuthUser {
    static var preview: AuthUser {
        .init(id: UUID(), email: "bro@devbro.app", displayName: "Bro", avatarURL: nil, isEmailVerified: true)
    }
}

extension AppSessionViewModel {
    static func preview(root: AppRoute = .welcome) -> AppSessionViewModel {
        .init(router: AppRouter(root: root), dependencies: .preview)
    }
}
#endif
