//
//  DBLottieModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

public struct DBLottieModel {
    public let lottie: String
    public let width: CGFloat
    public let height: CGFloat
    
    public init(lottie: String, width: CGFloat, height: CGFloat) {
        self.lottie = lottie
        self.width = width
        self.height = height
    }
}
