//
//  AssessmentLocalDataSource.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Byte storage of the completed assessments. Calls are synchronous so that the
/// repository can read and write without being interleaved.
public protocol AssessmentLocalDataSource: Sendable {
    func read() throws -> Data?
    func write(_ data: Data) throws
    /// Keeps a copy of unreadable content before it gets replaced.
    func quarantine() throws
}
