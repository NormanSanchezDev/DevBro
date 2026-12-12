//
//  AssessmentFileDataSource.swift
//  DBData
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// Stores the assessments in one protected file.
public struct AssessmentFileDataSource: AssessmentLocalDataSource {
    private let file: URL

    public init(file: URL) { self.file = file }

    public func read() throws -> Data? {
        do { return try Data(contentsOf: file) }
        catch let error as CocoaError where error.code == .fileReadNoSuchFile { return nil }
    }

    public func write(_ data: Data) throws {
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    public func quarantine() throws {
        let copy = file.appendingPathExtension("corrupt-\(UUID().uuidString)")
        try FileManager.default.copyItem(at: file, to: copy)
    }
}
