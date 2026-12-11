//
//  RootView.swift
//  DevBro
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

public struct RootView: View {
    
    @State private var router = AppRouter()
    @State private var isShowingSplash = true
    let dependencies: AppDependencies
    
    public init(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }
    
    public var body: some View {
        NavigationStack(path: $router.path) {
            handleNavigation(for: router.root)
                .navigationDestination(for: AppRoute.self) { route in
                    handleNavigation(for: route)
                }
        }
        .environment(\.isIntroFinished, !isShowingSplash)
        .overlay {
            if isShowingSplash {
                SplashView(
                    icon: dependencies.splashIcon,
                    duration: dependencies.splashDuration
                ) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        isShowingSplash = false
                    }
                }
                .transition(.opacity)
                .zIndex(1)
            }
        }
    }

    @ViewBuilder
    private func handleNavigation(for route: AppRoute) -> some View {
        switch route {
        case .welcome:
            WelcomeView(viewModel: .init(router: router))
        case .programmingExperience:
            ProgrammingExperienceView(viewModel: .init())
        case .tutorial:
            EmptyView()
        case .chat:
            EmptyView()
        case .quiz:
            EmptyView()
        }
    }
}
