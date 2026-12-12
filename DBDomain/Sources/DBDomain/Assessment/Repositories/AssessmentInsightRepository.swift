//
//  AssessmentInsightRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Writes a personalized explanation of a result. It never changes scores or level.
public protocol AssessmentInsightRepository: Sendable {
    func explain(_ result: AssessmentResult, language: String) async throws -> String
}
