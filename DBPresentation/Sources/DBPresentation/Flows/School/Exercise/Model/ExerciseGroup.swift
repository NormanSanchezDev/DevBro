//
//  ExerciseGroup.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain

/// Something to answer by picking one option: an item to classify or a question.
struct ExerciseGroup: Identifiable, Hashable {
    let id: String
    let prompt: String
    let options: [ExercisePiece]
}
