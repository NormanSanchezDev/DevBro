//
//  FlowFeedback.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI
import DBShared

public struct FlowFeedback: View {
    let message: FlowMessage?
    let busy: Bool
    
    public init(message: FlowMessage?, busy: Bool) {
        self.message = message
        self.busy = busy
    }

    public var body: some View {
        if busy {
            ProgressView {
                Text("flow_loading", bundle: .module)
            }
        }
        if let message {
            DBText(model: .init(message.text, isMultiline: true, bundle: .module))
                .accessibilityAddTraits(.updatesFrequently)
        }
    }
}
