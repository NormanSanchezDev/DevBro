//
//  DBSpotlightShape.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// The dimmed area around a highlighted rectangle. Fill it with the even-odd rule.
struct DBSpotlightShape: Shape {
    var hole: CGRect

    var animatableData: CGRect.AnimatableData {
        get { hole.animatableData }
        set { hole.animatableData = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path(rect)
        path.addRoundedRect(in: hole, cornerSize: CGSize(width: DBRadius.radius14, height: DBRadius.radius14))
        return path
    }
}
