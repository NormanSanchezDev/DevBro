public enum IntelligenceSpecialist: Hashable, Sendable {
    case developer(DeveloperExpert)
    case designer

    var routingDescription: String {
        switch self {
        case .developer(let expert): "developer(\(expert.rawValue)): \(expert.expertise)"
        case .designer: "designer: mobile interface design, accessibility, and design systems"
        }
    }
}
