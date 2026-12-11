import FoundationModels

struct SpecialistConfiguration: Sendable {
    let route: IntelligenceRequest.Route
    let identity: Instructions
    let registeredToolNames: [String]
    let tools: [any Tool]
}
