import DBCore
import DBData
import DBDesignSystem
import DBDomain
import DBPresentation
import SwiftUI

private struct TabBarPreviewHarness: View {
    @State private var selection = "home"

    var body: some View {
        DBDesignSystem.DBTabBar(
            model: .init(
                tabs: [
                    .init(id: "home", "Inicio", icon: "house"),
                    .init(id: "practice", "Práctica", icon: "brain"),
                    .init(id: "bro", "Bro", icon: "apple.intelligence")
                ],
                bundle: .main
            ),
            selection: $selection
        ) { tab in
            Text(tab.title)
        }
    }
}

@main
struct DevBroApp: App {
    @State private var dependencies: AppDependencies?

    init() {
        _dependencies = State(initialValue: Self.assemble())
    }

    var body: some Scene {
        WindowGroup {
            if ProcessInfo.processInfo.environment["DEVBRO_TAB_PREVIEW"] != nil {
                TabBarPreviewHarness()
            } else if let dependencies {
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
                bank: BankQuestionRepository(),
                local: assessments,
                remote: remoteAssessments,
                insight: BroIntelligenceInsightRepository(
                    core: BroIntelligenceCore()
                )
            ),
            providers: configuration.providers,
            confirmationURL: configuration.supabase.confirmationURL,
            oauthURL: configuration.supabase.oauthURL
        )
    }
}
