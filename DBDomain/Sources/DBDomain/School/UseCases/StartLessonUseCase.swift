//
//  StartLessonUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Prepares one visit to a level: a fresh explanation and a fresh exercise.
public struct StartLessonUseCase: Sendable {
    private let tutor: any LessonTutorRepository

    public init(tutor: any LessonTutorRepository) {
        self.tutor = tutor
    }

    /// When the tutor cannot answer, the level is explained with its own key ideas, so the
    /// lesson never depends on the model being available.
    public func execute(_ request: LessonRequest) async throws -> Lesson {
        let explanation: LessonExplanation
        do {
            explanation = try await tutor.explain(request)
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            explanation = LessonExplanation(sentences: request.level.keyIdeas, source: .curriculum)
        }
        try Task.checkCancellation()
        guard let blueprint = request.level.blueprint else { throw SchoolError.curriculumUnavailable }
        var generator = SystemRandomNumberGenerator()
        return Lesson(
            level: request.level,
            explanation: explanation,
            exercise: ExerciseBuilder.exercise(from: blueprint, using: &generator)
        )
    }
}
