//
//  AssessmentConfidence.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// How much evidence supports an estimated level.
public enum AssessmentConfidence: String, Codable, Sendable {
    case low
    case medium
    case high
}
