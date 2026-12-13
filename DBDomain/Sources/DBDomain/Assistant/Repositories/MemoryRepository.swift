//
//  MemoryRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Storage of what the assistant remembers.
public protocol MemoryRepository: Sendable {
    func memories(ownerID: UUID) async throws -> [MemoryItem]
    func add(_ memory: MemoryItem) async throws
    func deleteMemories(ownerID: UUID) async throws
}
