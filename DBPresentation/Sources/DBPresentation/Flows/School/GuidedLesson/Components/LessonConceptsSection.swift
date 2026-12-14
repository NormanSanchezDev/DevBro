//
//  LessonConceptsSection.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

/// The pieces of the concept and what each one does.
struct LessonConceptsSection: View {
    @Environment(\.dbTheme) private var theme
    let concepts: [LessonConcept]

    var body: some View {
        VStack(alignment: .leading, spacing: DBSpacing.space12) {
            DBText(model: .init("school.guided.how", type: .headline, bundle: .module))
            ForEach(concepts) { concept in
                VStack(alignment: .leading, spacing: DBSpacing.space4) {
                    DBText(model: .lesson(concept.term, type: .headline))
                    DBText(model: .lesson(concept.text))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(DBSpacing.space16)
                .background(theme.colors.surface, in: .rect(cornerRadius: DBRadius.radius14))
                .accessibilityElement(children: .combine)
            }
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    LessonConceptsSection(concepts: [.init(term: "Condition", text: "Decides whether to go on.")])
        .padding(DBSpacing.medium)
}
#endif
