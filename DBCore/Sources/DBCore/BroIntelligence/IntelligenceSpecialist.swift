/// The expertise used to configure a specialist session.
///
/// ## Example
///
/// ```swift
/// let engineer = IntelligenceSpecialist.developer(.backend)
/// let designer = IntelligenceSpecialist.designer
/// ```
public enum IntelligenceSpecialist: Hashable, Sendable {
    /// A software engineering specialist with the associated expertise.
    case developer(DeveloperExpert)
    /// A specialist in interface design, usability, and accessibility.
    case designer

    var routingDescription: String {
        switch self {
        case .developer(let expert): "developer(\(expert.rawValue)): \(expert.expertise)"
        case .designer: "designer: mobile interface design, accessibility, and design systems"
        }
    }
}
