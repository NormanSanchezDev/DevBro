//
//  DBQuestionCard.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

public struct DBQuestionCard: View {
    @Environment(\.dbTheme) var theme
    let model: DBQuestionCardModel
    
    public init(model: DBQuestionCardModel) {
        self.model = model
    }
    
    public var body: some View {
        VStack(alignment: .leading) {
            headerQuestion
            
            DBCodeVisualizer(code: model.questionCode)
            
            DBText(model: model.disclaimer)
                .padding(.vertical, DBSpacing.space8)
            ForEach(1...model.answers.count, id: \.self) { index in
                DBCheck(model: model.answers[index - 1])
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                RoundedRectangle(
                    cornerRadius: DBRadius.radius24
                )
                .fill(
                    theme.colors.surface
                )
                .frame(maxWidth: .infinity)

            }
    }
    
    @ViewBuilder
    private var headerQuestion: some View {
        VStack(alignment: .leading) {
            DBText(model: model.questionTitle)
            DBText(model: model.questionDescription)
        }
        
    }
}
