//
//  Assessment+Extensions.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDomain
import SwiftUI

/// Catalog keys for the assessment's domain values. The keys are built as `String`
/// first: interpolating inside `LocalizedStringKey` would look up a format key instead.
extension DeveloperKnowledgeLevel {
    var nameCatalogKey: String { "level_" + rawValue }
    var alignmentCatalogKey: String { "assessment_alignment_" + rawValue }
    var nameKey: LocalizedStringKey { LocalizedStringKey(nameCatalogKey) }
    var alignmentKey: LocalizedStringKey { LocalizedStringKey(alignmentCatalogKey) }
}

extension KnowledgeArea {
    var nameCatalogKey: String { "area_" + rawValue }
    var nameKey: LocalizedStringKey { LocalizedStringKey(nameCatalogKey) }
}
