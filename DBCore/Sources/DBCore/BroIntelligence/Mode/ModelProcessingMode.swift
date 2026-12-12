//
//  PromptType.swift
//  DBCore
//
//  Created by Norman Sánchez on 10/12/26.
//

/// Names the ways a prompt could be processed.
///
/// - Warning: No API accepts this type yet. To choose how a request runs, use
///   ``IntelligenceRequest/Route``.
///
/// ## Example
///
/// ```swift
/// let mode = ModelProcessingMode.coder
/// ```
public enum ModelProcessingMode {
    /// A request without a specialty.
    case general
    /// Plain text processing.
    case textPlain
    /// Reading text from an image.
    case ocr
    /// Identifying interface components.
    case recognizeComponents
    /// Writing code.
    case coder
    /// Asking interview questions.
    case interviewer
    /// iOS engineering.
    case iOSDeveloper
    /// Android engineering.
    case androidDeveloper
    /// Python engineering.
    case pythonDeveloper
    /// AI engineering.
    case aiDeveloper
    /// Creative design.
    case creativeDesigner
}
