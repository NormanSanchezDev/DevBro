//
//  DBChildView.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

public struct DBChildView<Content: View>: View {
    let header: DBHeaderModel?
    let content: Content
    let actions: DBButtonActions?
    
    public init(
        header: DBHeaderModel? = nil,
        actions: DBButtonActions? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.header = header
        self.actions = actions
    }
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DBSpacing.small) {
                if let header {
                    DBHeaderView(model: header)
                }
                content
                    .padding(.top, DBSpacing.medium)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, DBSpacing.medium)
        .safeAreaInset(edge: .bottom) {
            resolveTripleActions
        }
    }

    @ViewBuilder
    private var resolveTripleActions: some View {
        if let actions {
            Group {
                if actions.secondary != nil && actions.tertiary != nil {
                    VStack(spacing: DBSpacing.small) {
                        if let tertiary = actions.tertiary {
                            DBButton(model: tertiary)
                        }
                        if let secondary = actions.secondary {
                            DBButton(model: secondary)
                        }
                        DBButton(model: actions.primary)
                    }
                } else {
                    HStack(spacing: DBSpacing.small) {
                        if let tertiary = actions.tertiary {
                            DBButton(model: tertiary)
                        }
                        if let secondary = actions.secondary {
                            DBButton(model: secondary)
                        }
                        DBButton(model: actions.primary)
                    }
                }
            }
            .padding(.horizontal, DBSpacing.small)
        }
    }
}

#if DEBUG
#Preview {
    ChildViewWithSingleButton()
}

#Preview{
    ChildViewWithTwoButtons()
}

#Preview {
    ChildViewWithThreeButtons()
}
#endif
