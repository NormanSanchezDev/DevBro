//
//  DBLearningPathConnector.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI

/// The curve that joins two consecutive points, given how far each one sits from the center.
struct DBLearningPathConnector: Shape {
    let start: CGFloat
    let end: CGFloat

    func path(in rect: CGRect) -> Path {
        Path { path in
            let from = CGPoint(x: rect.midX + start, y: rect.minY)
            let to = CGPoint(x: rect.midX + end, y: rect.maxY)
            path.move(to: from)
            path.addCurve(
                to: to,
                control1: CGPoint(x: from.x, y: rect.midY),
                control2: CGPoint(x: to.x, y: rect.midY)
            )
        }
    }
}
