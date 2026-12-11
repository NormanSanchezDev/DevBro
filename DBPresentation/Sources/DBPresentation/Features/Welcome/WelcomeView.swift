//
//  WelcomeView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI
import DBDesignSystem

public struct WelcomeView: View {
    public var body: some View {
        VStack {
            DBImage(model: .init(imageName: "DevBro"))
        }
    }
}

#Preview {
    WelcomeView()
}
