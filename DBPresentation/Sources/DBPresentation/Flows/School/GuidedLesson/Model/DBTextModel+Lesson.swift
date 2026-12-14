//
//  DBTextModel+Lesson.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import SwiftUI

extension DBTextModel {
    /// A text of the curriculum, already in the person's language. Inline Markdown such as
    /// `code` is shown formatted and HTML is never interpreted.
    static func lesson(_ text: String, type: DBTextType = .body) -> DBTextModel {
        DBTextModel(LocalizedStringKey(text), type: type, isMultiline: true, isFromHtml: false)
    }
}
