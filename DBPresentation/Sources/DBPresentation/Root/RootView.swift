//
//  RootView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import SwiftUI
import DBShared

public struct RootView: View {
    @State private var router: AppRouter
    @State private var session: AppSessionViewModel
    @State private var isShowingSplash = true
    let dependencies: AppDependencies

    public init(dependencies: AppDependencies) {
        self.init(dependencies: dependencies, session: .init(router: AppRouter(), dependencies: dependencies))
    }

    init(dependencies: AppDependencies, session: AppSessionViewModel, showsSplash: Bool = true) {
        self.dependencies = dependencies
        _router = State(initialValue: session.router)
        _session = State(initialValue: session)
        _isShowingSplash = State(initialValue: showsSplash)
    }

    public var body: some View {
        NavigationStack(path: $router.path) {
            Group {
                switch session.startup {
                case .loading:
                    DBBackground(isAnimated: false) {
                        ProgressView { Text("flow_loading", bundle: .module) }
                    }
                case .failed:
                    FlowPage(header: .init(title: "flow_startup_title", subtitle: "flow_unavailable", bundle: .module)) {
                        DBButton(model: .init(title: "flow_retry", bundle: .module)) {
                            Task { await session.restore() }
                        }
                    }
                case .ready:
                    handleNavigation(for: router.root)
                }
            }
            .navigationDestination(for: AppRoute.self) { route in
                handleNavigation(for: route)
            }
        }
        .allowsHitTesting(!isShowingSplash)
        .accessibilityHidden(isShowingSplash)
        .environment(\.isIntroFinished, !isShowingSplash && session.startup == .ready)
        .overlay {
            if isShowingSplash {
                SplashView(icon: dependencies.splashIcon, duration: dependencies.splashDuration) {
                    withAnimation(.easeOut(duration: 0.3)) { isShowingSplash = false }
                }
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .task { await session.run() }
        .task(id: session.session?.expiresAt) {
            if let expiry = session.session?.expiresAt { await session.revalidate(expiry) }
        }
        .onOpenURL { url in Task { await session.receive(url) } }
    }

    @ViewBuilder
    private func handleNavigation(for route: AppRoute) -> some View {
        switch route {
        case .welcome:
            WelcomeView(viewModel: .init(session: session))
        case .programmingExperience:
            ProgrammingExperienceView(viewModel: .init(session: session))
        case .tutorial:
            QuizTutorialView(viewModel: .init(page: .quizTutorial, session: session))
        case .quiz:
            QuizView(viewModel: .init(session: session, generate: dependencies.onboarding.quiz))
        case .seniorityAssigned:
            SeniorityAssignedView(viewModel: .init(page: .result, session: session))
        case .howItWorks:
            HowItWorksView(viewModel: .init(page: .introduction, session: session))
        case .registration:
            TouchPointRegistrationView(viewModel: .init(page: .registration, session: session))
        case .signIn:
            SignInView(viewModel: authenticationModel(.signIn))
        case .signUp:
            SignUpView(viewModel: authenticationModel(.signUp))
        case .confirmation:
            EmailConfirmationView(viewModel: .init(session: session, resend: dependencies.authentication.resend))
        case .authenticationError:
            ErrorView(viewModel: .init(message: session.signInError, retry: { router.pop() }))
        case .main:
            if let user = session.session?.user {
                MainContainerView(viewModel: .init(user: user, session: session, signOut: dependencies.authentication.signOut))
                    .id(user.id)
            }
        case .chat:
            EmptyView()
        }
    }

    private func authenticationModel(_ mode: AuthMode) -> AuthenticationViewModel {
        .init(mode: mode, session: session, useCases: dependencies.authentication,
              providers: dependencies.providers, oauthURL: dependencies.callbackURLs[1])
    }
}
