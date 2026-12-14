//
//  CurriculumRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// The reviewed curriculum of the school.
public protocol CurriculumRepository: Sendable {
    func course(_ id: CourseID, language: String) async throws -> Course
}
