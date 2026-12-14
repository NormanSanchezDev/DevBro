//
//  ExerciseViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain
import Observation

@MainActor
@Observable
final class ExerciseViewModel {
    /// What the last check has to tell the person.
    enum Feedback {
        case passed
        case retry
        case failed
    }

    let uiState = ExerciseUI()
    let lesson: Lesson
    private(set) var order: [String] = []
    private(set) var picks: [String: String] = [:]
    private(set) var wrongIDs: Set<String> = []
    private(set) var feedback: Feedback?
    private(set) var isChecking = false
    private let user: AuthUser
    private let router: SchoolRouter
    private let school: SchoolUseCases

    // MARK: - Initializer
    init(lesson: Lesson, user: AuthUser, router: SchoolRouter, school: SchoolUseCases) {
        self.lesson = lesson
        self.user = user
        self.router = router
        self.school = school
    }

    /// The steps still to place, or none when the exercise is not about order.
    var remainingSteps: [ExercisePiece] {
        guard case .order(let steps, _) = lesson.exercise else { return [] }
        return steps.filter { !order.contains($0.id) }
    }

    var chosenSteps: [ExercisePiece] {
        guard case .order(let steps, _) = lesson.exercise else { return [] }
        return order.compactMap { id in steps.first { $0.id == id } }
    }

    var groups: [ExerciseGroup] {
        switch lesson.exercise {
        case .order:
            []
        case .classify(let categories, let items):
            items.map { ExerciseGroup(id: $0.id, prompt: $0.text, options: categories) }
        case .choice(let questions):
            questions.map { ExerciseGroup(id: $0.id, prompt: $0.prompt, options: $0.options) }
        }
    }

    var canCheck: Bool {
        guard !isChecking else { return false }
        return switch lesson.exercise {
        case .order(let steps, _): order.count == steps.count
        case .classify, .choice: picks.count == groups.count
        }
    }

    // MARK: - Actions
    func place(_ stepID: String) {
        guard !order.contains(stepID) else { return }
        order.append(stepID)
        wrongIDs = []
    }

    func remove(_ stepID: String) {
        order.removeAll { $0 == stepID }
        wrongIDs = []
    }

    func pick(_ optionID: String, for groupID: String) {
        picks[groupID] = optionID
        wrongIDs.remove(groupID)
    }

    func check() async {
        guard canCheck else { return }
        isChecking = true
        defer { isChecking = false }
        let answer: ExerciseAnswer = switch lesson.exercise {
        case .order: .order(order)
        case .classify: .classify(picks)
        case .choice: .choice(picks)
        }
        do {
            let outcome = try await school.submit.execute(answer, for: lesson, userID: user.id)
            wrongIDs = outcome.wrongIDs
            feedback = outcome.isPassed ? .passed : .retry
        } catch {
            feedback = .failed
        }
    }

    /// Closes the dialog. A passed level goes back to the path of its course.
    func acknowledge() {
        let passed = feedback == .passed
        feedback = nil
        if passed { router.popToCourse() }
    }
}
