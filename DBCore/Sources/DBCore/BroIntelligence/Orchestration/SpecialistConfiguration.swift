import FoundationModels

/// A validated route with the instructions and tools needed to configure a session.
struct SpecialistConfiguration: Sendable {
    let route: IntelligenceRequest.Route
    let identity: Instructions
    let registeredToolNames: [String]
    let tools: [any Tool]
}
