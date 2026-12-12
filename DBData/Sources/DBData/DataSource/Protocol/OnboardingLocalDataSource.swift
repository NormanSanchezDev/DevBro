//
//  OnboardingLocalDataSource.swift
//  DBData
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

public protocol OnboardingLocalDataSource: Sendable {
    func read() async throws -> Data?
    func write(_ data: Data) async throws
}
