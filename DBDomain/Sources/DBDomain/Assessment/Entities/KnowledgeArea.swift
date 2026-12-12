//
//  KnowledgeArea.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// One of the twelve software engineering areas covered by the assessment.
public enum KnowledgeArea: String, Codable, Sendable, CaseIterable {
    case programmingFundamentals
    case dataStructuresAndAlgorithms
    case programmingParadigms
    case objectOrientedProgramming
    case designPrinciples
    case designPatterns
    case softwareArchitecture
    case concurrency
    case testingAndQuality
    case dataAndPersistence
    case systemsDesign
    case engineeringPractices
}
