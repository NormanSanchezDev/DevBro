//
//  OnboardingFileDataSource.swift
//  DBData
//
//  Created by Norman Sánchez on 11/12/26.
//

import DBDomain
import Foundation

public actor OnboardingFileDataSource: OnboardingLocalDataSource {
    private let file: URL

    public init(file: URL) { self.file = file }

    public func read() async throws -> Data? {
        do { return try Data(contentsOf: file) }
        catch let error as CocoaError where error.code == .fileReadNoSuchFile { return nil }
    }

    public func write(_ data: Data) async throws {
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }
}
