//
//  FlowPage.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

public struct FlowPage<Content: View>: View {
    let header: DBHeaderModel
    @ViewBuilder let content: Content
    
    public init(header: DBHeaderModel, @ViewBuilder content: () -> Content) {
        self.header = header
        self.content = content()
    }

    public var body: some View {
        DBBackground {
            ScrollView {
                VStack(alignment: .leading, spacing: DBSpacing.small) {
                    DBHeaderView(model: header)
                        .accessibilityAddTraits(.isHeader)
                    content
                }
                .frame(maxWidth: .infinity)
                .padding(DBSpacing.medium)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
