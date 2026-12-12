//
//  OnboardingRepositoryImpl.swift
//  DBData
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation
import DBDomain

public struct OnboardingRepositoryImpl: OnboardingRepository {
    private struct Snapshot: Codable {
        let version: Int
        var progress: OnboardingProgress
    }

    private struct Header: Decodable {
        let version: Int
    }

    private struct LegacySnapshot: Decodable {
        let progress: LegacyProgress
    }

    private struct LegacyProgress: Decodable {
        let step: OnboardingStep
        let experience: ProgrammingExperience?
        let pendingUserID: UUID?
        let pendingEmail: String?
        let pendingOAuthRegistration: Bool?
        let pendingEmailConfirmed: Bool?
        let hasAuthenticated: Bool
        let completions: [UUID: String?]

        var migrated: OnboardingProgress {
            var progress = OnboardingProgress()
            progress.step = step == .result ? .quiz : step
            progress.experience = experience
            progress.pendingUserID = pendingUserID
            progress.pendingEmail = pendingEmail
            progress.pendingOAuthRegistration = pendingOAuthRegistration
            progress.pendingEmailConfirmed = pendingEmailConfirmed
            progress.hasAuthenticated = hasAuthenticated
            progress.completedUserIDs = Set(completions.keys)
            return progress
        }
    }

    private static let version = 2

    private let source: any OnboardingLocalDataSource

    public init(source: any OnboardingLocalDataSource) { self.source = source }

    public func load() async throws -> OnboardingProgress {
        guard let data = try await source.read(), var progress = decode(data) else { return .init() }
        if progress.step == .result && progress.assessment?.isFinished != true {
            progress.step = .quiz
        }
        return progress
    }

    public func save(_ progress: OnboardingProgress) async throws {
        try await source.write(JSONEncoder().encode(Snapshot(version: Self.version, progress: progress)))
    }

    private func decode(_ data: Data) -> OnboardingProgress? {
        let decoder = JSONDecoder()
        switch (try? decoder.decode(Header.self, from: data))?.version {
        case Self.version:
            return (try? decoder.decode(Snapshot.self, from: data))?.progress
        case 1:
            return (try? decoder.decode(LegacySnapshot.self, from: data))?.progress.migrated
        default:
            return nil
        }
    }
}
