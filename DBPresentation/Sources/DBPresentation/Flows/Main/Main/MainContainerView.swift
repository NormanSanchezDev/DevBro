//
//  MainContainerView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDesignSystem
import SwiftUI

struct MainContainerView: View {
    @State var viewModel: MainContainerViewModel
    private let dependencies: AppDependencies

    // MARK: - Initializer
    init(viewModel: MainContainerViewModel, dependencies: AppDependencies) {
        _viewModel = State(initialValue: viewModel)
        self.dependencies = dependencies
    }

    // MARK: - Body
    var body: some View {
        @Bindable var router = viewModel.router
        DBTabBar(model: viewModel.uiState.tabBar, selection: $router.selection) { tab in
            if let section = MainTab(rawValue: tab.id) {
                stack(for: section)
            }
        }
        .fullScreenCover(isPresented: $router.isShowingSchool) {
            SchoolContainerView(viewModel: .init(user: viewModel.user), dependencies: dependencies)
        }
    }

    // MARK: - Navigation
    private func stack(for tab: MainTab) -> some View {
        @Bindable var router = viewModel.router
        return NavigationStack(path: $router[path: tab]) {
            screen(for: tab)
                .navigationDestination(for: MainRoute.self) { route in
                    destination(for: route)
                }
        }
    }

    @ViewBuilder
    private func screen(for tab: MainTab) -> some View {
        switch tab {
        case .home:
            HomeView(viewModel: .init(user: viewModel.user, session: viewModel.session,
                                      router: viewModel.router, assessments: dependencies.assessment.get))
        case .achievements:
            AchievementsView(viewModel: .init(user: viewModel.user, session: viewModel.session,
                                              get: dependencies.practice.achievements))
        case .quizzes:
            QuizesView(viewModel: .init(user: viewModel.user, session: viewModel.session,
                                        router: viewModel.router, list: dependencies.practice.list))
        case .settings:
            SettingsView(viewModel: .init(user: viewModel.user, session: viewModel.session,
                                          signOut: dependencies.authentication.signOut,
                                          forget: dependencies.assistant.forget))
        case .bro:
            ChatView(viewModel: .init(user: viewModel.user, session: viewModel.session,
                                      router: viewModel.router, assistant: dependencies.assistant))
                .toolbarVisibility(.hidden, for: .tabBar)
        }
    }

    @ViewBuilder
    private func destination(for route: MainRoute) -> some View {
        switch route {
        case .quiz(let area):
            PracticeQuizView(viewModel: .init(area: area, user: viewModel.user, session: viewModel.session,
                                              router: viewModel.router, practice: dependencies.practice,
                                              assessments: dependencies.assessment.get))
        case .chatHistory:
            ChatHistoryView(viewModel: .init(user: viewModel.user, session: viewModel.session,
                                             router: viewModel.router, assistant: dependencies.assistant))
                .toolbarVisibility(.hidden, for: .tabBar)
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    MainContainerView(
        viewModel: .init(user: .preview, session: .preview(root: .main)),
        dependencies: .preview
    )
}
#endif
