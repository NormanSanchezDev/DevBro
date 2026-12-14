//
//  SchoolContainerView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI

struct SchoolContainerView: View {
    @State private var viewModel: SchoolContainerViewModel
    private let dependencies: AppDependencies

    // MARK: - Initializer
    init(viewModel: SchoolContainerViewModel, dependencies: AppDependencies) {
        _viewModel = State(initialValue: viewModel)
        self.dependencies = dependencies
    }

    // MARK: - Body
    var body: some View {
        @Bindable var router = viewModel.router
        NavigationStack(path: $router.path) {
            SchoolView(viewModel: .init(router: viewModel.router))
                .navigationDestination(for: SchoolRoute.self) { route in
                    destination(for: route)
                }
        }
    }

    // MARK: - Navigation
    @ViewBuilder
    private func destination(for route: SchoolRoute) -> some View {
        switch route {
        case .course(let course):
            CoursePathView(viewModel: .init(course: course, user: viewModel.user,
                                            router: viewModel.router, school: dependencies.school))
        case .lesson(let level):
            if let guide = level.guide {
                GuidedLessonView(viewModel: .init(
                    level: level, guide: guide, user: viewModel.user, router: viewModel.router,
                    school: dependencies.school, assessments: dependencies.assessment.get
                ))
            } else {
                LessonView(viewModel: .init(level: level, user: viewModel.user, router: viewModel.router,
                                            school: dependencies.school, assessments: dependencies.assessment.get))
            }
        case .exercise(let lesson):
            ExerciseView(viewModel: .init(lesson: lesson, user: viewModel.user,
                                          router: viewModel.router, school: dependencies.school))
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    SchoolContainerView(viewModel: .init(user: .preview), dependencies: .preview)
}
#endif
