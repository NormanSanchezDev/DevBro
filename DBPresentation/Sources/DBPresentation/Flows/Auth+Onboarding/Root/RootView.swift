//
//  RootView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import SwiftUI

public struct RootView: View {
    @State private var router: AppRouter
    @State private var session: AppSessionViewModel
    @State private var isShowingSplash = true
    @Environment(\.scenePhase) private var scenePhase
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
        flow
        .dbPopup(noticePopup) {
            session.dismissNotice()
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
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { session.synchronize() }
        }
        .onOpenURL { url in Task { await session.receive(url) } }
    }

    /// The main flow has its own stacks, one per section, so it stays outside the one of sign in.
    @ViewBuilder
    private var flow: some View {
        if session.startup == .ready, router.root == .main, let user = session.session?.user {
            MainContainerView(viewModel: .init(user: user, session: session), dependencies: dependencies)
                .id(user.id)
        } else {
            NavigationStack(path: $router.path) {
                Group {
                    switch session.startup {
                    case .loading:
                        DBBackground(isAnimated: false) {
                            ProgressView { Text("flow_loading", bundle: .module) }
                        }
                    case .failed:
                        DBFlowPage(header: .init(title: "flow_startup_title", subtitle: "flow_unavailable", bundle: .module)) {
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
        }
    }

    private var noticePopup: DBPopupModel? {
        isShowingSplash ? nil : session.notice.map(DBPopupModel.init(notice:))
    }

    @ViewBuilder
    private func handleNavigation(for route: AppRoute) -> some View {
        switch route {
        case .welcome:
            WelcomeView(viewModel: .init(session: session))
        case .programmingExperience:
            ProgrammingExperienceView(viewModel: .init(session: session))
        case .tutorial:
            QuizTutorialView(viewModel: .init(session: session))
        case .quiz:
            QuizView(viewModel: .init(session: session, useCases: dependencies.assessment))
        case .seniorityAssigned:
            SeniorityAssignedView(viewModel: .init(session: session, useCases: dependencies.assessment))
        case .howItWorks:
            HowItWorksView(viewModel: .init(session: session))
        case .registration:
            TouchPointRegistrationView(viewModel: .init(session: session))
        case .signIn:
            SignInView(viewModel: .init(session: session, useCases: dependencies.authentication,
                                       providers: dependencies.providers, oauthURL: dependencies.callbackURLs[1]))
        case .signUp:
            SignUpView(viewModel: .init(session: session, useCases: dependencies.authentication,
                                       providers: dependencies.providers, oauthURL: dependencies.callbackURLs[1]))
        case .confirmation:
            EmailConfirmationView(viewModel: .init(session: session, resend: dependencies.authentication.resend))
        case .main:
            EmptyView()
        }
    }
}
