//
//  ShowLocationTip.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI
import TipKit

public struct ShowLocationTip: Tip {
    public var title: Text {
        Text("This is the title")
    }

    public var message: Text? {
        Text("Tap the compass to highlight your location")
    }

    public var image: Image? {
        Image(systemName: "location.circle")
    }

}

#if DEBUG

struct ShowLocationTipExample: View {

    private let tip = ShowLocationTip()

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {
            Text("This is a Title")
                .font(.title)
            TipView(tip)
            Spacer()
        }
        .padding()

        .task {

            try? Tips.configure()

        }

    }

}

#Preview {

    Tips.showAllTipsForTesting()

    return ShowLocationTipExample()

}

#endif
