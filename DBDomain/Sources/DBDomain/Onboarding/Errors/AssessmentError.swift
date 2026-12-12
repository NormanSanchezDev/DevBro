//
//  AssessmentError.swift
//  DBShared
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public enum AssessmentError: Error, Equatable, Sendable {
    case invalidQuestions
    case deviceUnsupported
    case intelligenceDisabled
    case modelPreparing
    case generationFailed
}
