//
//  DBChildStructPreviews.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

struct ChildViewWithTwoButtons: View {
    var body: some View {
        DBChildView(header: ChildViewSample.header) {
            ChildViewSample.text
        } actions: {
            DBButton(model: .init(title: "Primary button"))
            DBButton(model: .init(title: "Secondary button", type: .secondary))
        }
    }
}

struct ChildViewWithThreeButtons: View {
    var body: some View {
        DBChildView(header: ChildViewSample.header) {
            ChildViewSample.text
        } actions: {
            DBButton(model: .init(title: "Primary button"))
            DBButton(model: .init(title: "Secondary button", type: .secondary))
            DBButton(model: .init(title: "Tertiary button", type: .tertiary))
        }
    }
}

struct ChildViewWithSingleButton: View {
    var body: some View {
        DBChildView(header: ChildViewSample.header) {
            ChildViewSample.text
        } actions: {
            DBButton(model: .init(title: "Primary button"))
        }
    }
}

// MARK: - Sample Content
@MainActor
private enum ChildViewSample {
    static var header: DBHeaderModel {
        .init(
            title: "Dummy Title",
            subtitle: "Lorem ipsum dolor sit amet, consectetur adipiscing elit.",
            bundle: .module
        )
    }

    static var text: DBText {
        DBText(model: .init("Child View", type: .title, textAlignment: .leading, bundle: .module))
    }
}
