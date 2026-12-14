//
//  ClassifiableItem.swift
//  DBDomain
//
//  Created by Norman Sánchez on 14/12/26.
//

/// Something to place in a category, with the category it belongs to.
public struct ClassifiableItem: Hashable, Sendable, Identifiable {
    public let id: String
    public let text: String
    public let categoryID: String

    public init(id: String, text: String, categoryID: String) {
        self.id = id
        self.text = text
        self.categoryID = categoryID
    }
}
