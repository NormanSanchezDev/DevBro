import DBDomain
import Foundation

public protocol OnboardingLocalDataSource: Sendable {
    func read() async throws -> Data?
    func write(_ data: Data) async throws
}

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

public struct OnboardingRepositoryImpl: OnboardingRepository {
    private struct Snapshot: Codable {
        let version: Int
        var progress: OnboardingProgress
    }

    private let source: any OnboardingLocalDataSource

    public init(source: any OnboardingLocalDataSource) { self.source = source }

    public func load() async throws -> OnboardingProgress {
        guard let data = try await source.read(),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data),
              snapshot.version == 1 else { return .init() }
        var progress = snapshot.progress
        if progress.assessment?.isValid == false || (progress.step == .result && progress.assessment?.level == nil) {
            progress.assessment = nil
            progress.step = .quiz
        }
        return progress
    }

    public func save(_ progress: OnboardingProgress) async throws {
        try await source.write(JSONEncoder().encode(Snapshot(version: 1, progress: progress)))
    }
}
