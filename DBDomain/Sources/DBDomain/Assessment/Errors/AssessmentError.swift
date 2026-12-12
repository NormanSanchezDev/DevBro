//
//  AssessmentError.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Failures of the assessment flow.
public enum AssessmentError: Error, Equatable, Sendable {
    case bankUnavailable
    case invalidBank
    case invalidAnswer
    case incomplete
}
