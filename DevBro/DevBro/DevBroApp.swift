import DBCore
import DBData
import DBDomain
import DBPresentation
import SwiftUI

@main
struct DevBroApp: App {
    @State private var dependencies: AppDependencies?

    init() {
        _dependencies = State(initialValue: Self.assemble())
    }

    var body: some Scene {
        WindowGroup {
            if let dependencies {
                RootView(dependencies: dependencies)
            } else {
                AppConfigurationErrorView { dependencies = Self.assemble() }
            }
        }
    }

    static func assemble(
        configuration: ApplicationConfiguration? = ApplicationConfiguration()
    ) -> AppDependencies? {
        guard let configuration,
              let support = FileManager.default.urls(
                for: .applicationSupportDirectory, in: .userDomainMask
              ).first else {
            return nil
        }
        var progressFile = support.appending(
            path: GlobalConstants.progressFilePath
        )
        var assessmentsFile = support.appending(
            path: GlobalConstants.assessmentsFilePath
        )
        var quizzesFile = support.appending(
            path: GlobalConstants.quizzesFilePath
        )
        var chatFile = support.appending(
            path: GlobalConstants.chatStorePath
        )
        #if DEBUG
        if let id = ProcessInfo.processInfo
            .environment[GlobalConstants.environmentVariableUITestRun]
            .flatMap(UUID.init(uuidString:)
            ) {
                progressFile = FileManager.default.temporaryDirectory.appending(
                    path: GlobalConstants.getTemporaryPath(id)
                )
                assessmentsFile = FileManager.default.temporaryDirectory.appending(
                    path: GlobalConstants.getTemporaryAssessmentsPath(id)
                )
                quizzesFile = FileManager.default.temporaryDirectory.appending(
                    path: GlobalConstants.getTemporaryQuizzesPath(id)
                )
                chatFile = FileManager.default.temporaryDirectory.appending(
                    path: GlobalConstants.getTemporaryChatPath(id)
                )
            }
        #endif
        let client = SupabaseClientProvider.makeClient(
            configuration: configuration.supabase
        )
        
        let authentication: any AuthenticationRepository = ProcessInfo.processInfo.environment["DEVBRO_VERIFY_MAIN"] != nil
            ? VerificationAuth()
            : AuthenticationRepositoryImpl(
            source: SupabaseAuthenticationDataSource(
                client: client,
                configuration: configuration.supabase
            )
        )
        let progress = OnboardingRepositoryImpl(
            source: OnboardingFileDataSource(
                file: progressFile
            )
        )
        let assessments = AssessmentRepositoryImpl(
            source: AssessmentFileDataSource(
                file: assessmentsFile
            )
        )
        let remoteAssessments = AssessmentRemoteRepositoryImpl(
            source: SupabaseAssessmentDataSource(
                client: client
            )
        )
        guard let chat = try? ChatStore.make(file: chatFile) else { return nil }
        let quizzes = QuizRepositoryImpl(
            source: AssessmentFileDataSource(
                file: quizzesFile
            )
        )
        let bank = BankQuestionRepository()
        let intelligence = BroIntelligenceCore()
        return AppDependencies(
            splashIcon:
                Image("BroImage", bundle: .main)
                .resizable()
            ,
            authentication: .init(
                signIn: .init(
                    repository: authentication
                ),
                signUp: .init(
                    repository: authentication
                ),
                validateEmailDomain: .init(
                    repository: EmailDomainRepositoryImpl()
                ),
                provider: .init(
                    repository: authentication
                ),
                resend: .init(
                    repository: authentication
                ),
                current: .init(
                    repository: authentication
                ),
                observe: .init(
                    repository: authentication
                ),
                signOut: .init(
                    repository: authentication
                )
            ),
            onboarding: .init(
                load: .init(repository: progress),
                save: .init(repository: progress),
                complete: .init(repository: progress)
            ),
            assessment: .init(
                bank: bank,
                local: assessments,
                remote: remoteAssessments,
                insight: BroIntelligenceInsightRepository(
                    core: intelligence
                )
            ),
            practice: .init(
                bank: bank,
                quizzes: quizzes,
                assessments: assessments,
                conversations: chat
            ),
            assistant: .init(
                conversations: chat,
                memory: chat,
                assistant: BroIntelligenceAssistantRepository(core: intelligence),
                embedding: BroEmbeddingRepository()
            ),
            providers: configuration.providers,
            confirmationURL: configuration.supabase.confirmationURL,
            oauthURL: configuration.supabase.oauthURL
        )
    }
}

private actor VerificationAuth: AuthenticationRepository {
    private var signedIn = true
    let session = AuthSession(
        user: .init(id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!, email: "bro@devbro.app",
                    displayName: "Bro", avatarURL: nil, isEmailVerified: true),
        expiresAt: .distantFuture
    )
    func signIn(email: String, password: String) throws -> AuthSession { session }
    func signUp(email: String, password: String) throws -> SignUpResult { .confirmationRequired(userID: session.user.id) }
    func beginOAuth(_ provider: AuthProvider) -> URL { URL(string: "https://example.com")! }
    func completeCallback(_ url: URL) throws -> AuthSession { session }
    func signInWithApple(idToken: String, nonce: String) -> AuthSession { session }
    func signOut() { signedIn = false }
    func getCurrentSession() -> AuthSession? { signedIn ? session : nil }
    nonisolated func observeAuthState() -> AsyncStream<AuthState> { AsyncStream { $0.finish() } }
    func resendConfirmation(email: String) throws {}
}
