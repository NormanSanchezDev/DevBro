//
//  ExplainLevelUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Asks the tutor for another way of explaining a level, on demand.
public struct ExplainLevelUseCase: Sendable {
    private let tutor: any LessonTutorRepository

    public init(tutor: any LessonTutorRepository) {
        self.tutor = tutor
    }

    /// Unlike ``StartLessonUseCase`` it has no fallback: the lesson already explains the level.
    public func execute(_ request: LessonRequest) async throws -> LessonExplanation {
        try await tutor.explain(request)
    }
}
