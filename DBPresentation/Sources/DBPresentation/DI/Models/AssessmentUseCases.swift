//
//  AssessmentUseCases.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDomain
import Foundation

public struct AssessmentUseCases: Sendable {
    let start: StartAssessmentUseCase
    let answer: AnswerAssessmentUseCase
    let complete: CompleteAssessmentUseCase
    let get: GetAssessmentUseCase
    let synchronize: SyncAssessmentsUseCase
    let explain: ExplainAssessmentUseCase

    public init(
        start: StartAssessmentUseCase,
        answer: AnswerAssessmentUseCase = .init(),
        complete: CompleteAssessmentUseCase,
        get: GetAssessmentUseCase,
        synchronize: SyncAssessmentsUseCase,
        explain: ExplainAssessmentUseCase
    ) {
        self.start = start
        self.answer = answer
        self.complete = complete
        self.get = get
        self.synchronize = synchronize
        self.explain = explain
    }

    /// Wires every assessment use case from its repositories.
    public init(
        bank: any QuestionBankRepository,
        local: any AssessmentRepository,
        remote: any AssessmentRemoteRepository,
        insight: any AssessmentInsightRepository
    ) {
        self.init(
            start: .init(repository: bank),
            complete: .init(repository: local),
            get: .init(repository: local, remote: remote),
            synchronize: .init(repository: local, remote: remote),
            explain: .init(repository: local, insight: insight)
        )
    }
}
