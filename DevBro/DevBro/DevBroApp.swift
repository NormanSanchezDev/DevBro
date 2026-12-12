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
        #if DEBUG
        if let id = ProcessInfo.processInfo
            .environment[GlobalConstants.environmentVariableUITestRun]
            .flatMap(UUID.init(uuidString:)
            ) {
                progressFile = FileManager.default.temporaryDirectory.appending(
                    path: GlobalConstants.getTemporaryPath(id)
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
        let quiz = BroIntelligenceQuizRepository(
            core: BroIntelligenceCore()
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
                complete: .init(repository: progress),
                quiz: .init(repository: quiz)
            ),
            providers: configuration.providers,
            confirmationURL: configuration.supabase.confirmationURL,
            oauthURL: configuration.supabase.oauthURL
        )
    }
}
