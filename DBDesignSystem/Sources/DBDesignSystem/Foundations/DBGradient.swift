import SwiftUI

/// Brand gradient and layered gradients for the cover treatment.
public enum DBGradient {
    public static let brand = LinearGradient(
        colors: [DBColor.Violet.accent, DBColor.Violet.indigo],
        startPoint: UnitPoint(x: 0.497, y: 0),
        endPoint: UnitPoint(x: 0.503, y: 1)
    )

    public static let coverBase = LinearGradient(
        stops: [
            .init(color: DBColor.Violet.electric.opacity(0), location: 0.54383),
            .init(color: DBColor.Violet.electric.opacity(0.22), location: 0.93827),
        ],
        startPoint: UnitPoint(x: 0.495, y: 0),
        endPoint: UnitPoint(x: 0.505, y: 1)
    )

    public static let coverGlow = EllipticalGradient(
        colors: [DBColor.Violet.glow.opacity(0.3), DBColor.Violet.glow.opacity(0)],
        center: UnitPoint(x: 0.78, y: 0.15),
        endRadiusFraction: 0.35
    )
}
