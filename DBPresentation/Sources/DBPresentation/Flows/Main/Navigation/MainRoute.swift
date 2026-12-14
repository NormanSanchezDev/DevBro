//
//  MainRoute.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDomain

/// A destination pushed inside one of the sections of the main flow.
enum MainRoute: Hashable, Sendable {
    case quiz(KnowledgeArea)
    case chatHistory
}
