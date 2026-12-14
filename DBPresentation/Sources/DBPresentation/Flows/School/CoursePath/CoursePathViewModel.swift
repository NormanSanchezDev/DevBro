//
//  CoursePathViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import DBDomain
import Observation

@MainActor
@Observable
final class CoursePathViewModel {
    let uiState = CoursePathUI()
    let card: SchoolCard
    private(set) var steps: [PathStep] = []
    private(set) var hasFailed = false
    private let user: AuthUser
    private let router: SchoolRouter
    private let school: SchoolUseCases

    // MARK: - Initializer
    init(course: CourseID, user: AuthUser, router: SchoolRouter, school: SchoolUseCases) {
        card = SchoolCard(course)
        self.user = user
        self.router = router
        self.school = school
    }

    var nodes: [DBLearningPathNode] {
        steps.map { step in
            let state: DBLearningPathNode.State = switch step.state {
            case .completed: .completed
            case .current: .current
            case .locked: .locked
            }
            return DBLearningPathNode(id: step.id, title: step.level.title, state: state)
        }
    }

    // MARK: - Actions

    /// Shows the progress stored on the device at once and refreshes it after synchronizing.
    func load(language: String) async {
        await refresh(language: language)
        _ = try? await school.synchronize.execute(for: user.id)
        await refresh(language: language)
    }

    func open(_ levelID: String) {
        guard let step = steps.first(where: { $0.id == levelID }), step.state != .locked else { return }
        router.push(.lesson(step.level))
    }

    private func refresh(language: String) async {
        do {
            steps = try await school.path.execute(card.course, for: user.id, language: language)
            hasFailed = false
        } catch {
            hasFailed = steps.isEmpty
        }
    }
}
