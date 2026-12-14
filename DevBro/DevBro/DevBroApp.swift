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
        var schoolFile = support.appending(
            path: GlobalConstants.schoolProgressFilePath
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
                schoolFile = FileManager.default.temporaryDirectory.appending(
                    path: GlobalConstants.getTemporarySchoolPath(id)
                )
            }
        #endif
        let client = SupabaseClientProvider.makeClient(
            configuration: configuration.supabase
        )
        
        let authentication = AuthenticationRepositoryImpl(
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
            school: .init(
                curriculum: BundledCurriculumRepository(),
                tutor: BroIntelligenceTutorRepository(core: intelligence),
                progress: LevelProgressRepositoryImpl(
                    source: AssessmentFileDataSource(file: schoolFile)
                ),
                remote: LevelProgressRemoteRepositoryImpl(
                    source: SupabaseLevelProgressDataSource(client: client)
                )
            ),
            providers: configuration.providers,
            confirmationURL: configuration.supabase.confirmationURL,
            oauthURL: configuration.supabase.oauthURL
        )
    }
}
