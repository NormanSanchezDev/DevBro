//
//  LessonTutorRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Explains a level in simple words. It never corrects answers.
public protocol LessonTutorRepository: Sendable {
    func explain(_ request: LessonRequest) async throws -> LessonExplanation
}
