//
//  DBQuestionCardModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

public struct DBQuestionCardModel {
    let caption: DBTextModel?
    let questionTitle: DBTextModel
    let questionDescription: DBTextModel
    let questionCode: String
    let disclaimer: DBTextModel
    let answers: [DBCheckModel]
    
    public init(
        caption: DBTextModel? = nil,
        questionTitle: DBTextModel,
        questionDescription: DBTextModel,
        questionCode: String,
        disclaimer: DBTextModel,
        answers: [DBCheckModel]
    ) {
        self.caption = caption
        self.questionTitle = questionTitle
        self.questionDescription = questionDescription
        self.questionCode = questionCode
        self.disclaimer = disclaimer
        self.answers = answers
    }
}
