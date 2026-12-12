//
//  DBQuestionCardModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

public struct DBQuestionCardModel {
    let questionTitle: DBTextModel
    let questionDescription: DBTextModel
    let questionCode: String
    let disclaimer: DBTextModel
    let answers: [DBCheckModel]
    
    public init(
        questionTitle: DBTextModel,
        questionDescription: DBTextModel,
        questionCode: String,
        disclaimer: DBTextModel,
        answers: [DBCheckModel]
    ) {
        self.questionTitle = questionTitle
        self.questionDescription = questionDescription
        self.questionCode = questionCode
        self.disclaimer = disclaimer
        self.answers = answers
    }
}
