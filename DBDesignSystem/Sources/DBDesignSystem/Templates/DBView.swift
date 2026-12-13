//
//  DBView.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI
import Foundation

public struct DBView<Content: View>: View {
    
    let header: DBHeaderModel?
    let content: Content
    let footer: DBTripleAction?
    
    public init(
        header: DBHeaderModel? = nil,
        footer: DBTripleAction? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.header = header
        self.footer = footer
    }
    
    public var body: some View {
        DBBackground {
            VStack(alignment: .leading, spacing: DBSpacing.small) {
                if let header {
                    DBHeaderView(model: header)
                        .accessibilityAddTraits(.isHeader)
                }
                content
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom) {
            if let footer {
                DBHTripleButton(actions: footer)
            }
        }
    }
}
