//
//  DeveloperKnowledgeLevel.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// The estimated alignment of a person's current knowledge. It is not a seniority certification.
public enum DeveloperKnowledgeLevel: String, Codable, Sendable, CaseIterable {
    case beginner
    case junior
    case midLevel
    case senior
}
