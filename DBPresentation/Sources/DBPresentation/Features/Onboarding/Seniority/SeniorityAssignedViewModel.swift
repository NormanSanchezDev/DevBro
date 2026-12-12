//
//  SeniorityAssignedViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDomain
import Observation

@MainActor
@Observable
public final class SeniorityAssignedViewModel {

    let router: AppRouter
    private let session: AppSessionViewModel
    private let useCases: AssessmentUseCases
    private(set) var record: AssessmentRecord?
    private(set) var loading = false
    private var failure: FlowMessage?

    // MARK: - Initializer
    public init(session: AppSessionViewModel, useCases: AssessmentUseCases) {
        self.session = session
        self.router = session.router
        self.useCases = useCases
    }

    public var uiState: SeniorityAssignedUI { .init(result: record?.result) }
    var busy: Bool { loading || session.saving }
    var feedback: FlowMessage? { failure ?? session.error }

    // MARK: - Actions
    public func load(language: String) async {
        guard record == nil, !loading, let assessment = session.progress.assessment else { return }
        loading = true
        failure = nil
        do {
            record = try await useCases.complete.execute(assessment)
        } catch {
            failure = .saveFailed
        }
        loading = false
        if record != nil {
            await explain(language: language)
        }
    }

    public func next(language: String) async {
        if record != nil {
            await session.advance(from: .seniorityAssigned, to: .introduction)
        } else if session.progress.assessment?.isFinished == true {
            await load(language: language)
        } else {
            router.pop()
        }
    }

    /// Adds the personalized text once. Without it the screen keeps the catalog summary.
    private func explain(language: String) async {
        guard let id = record?.id,
              let explained = try? await useCases.explain.execute(id: id, language: language) else { return }
        record = explained
    }
}
