import FoundationModels

/// The source of profile instructions and compatible capabilities for routing.
///
/// The analyzer's catalog summary and the orchestrator's resolver use these same
/// registrations to keep recommendations and execution aligned.
struct IntelligenceCatalog: Sendable {
    /// Makes a registered tool eligible for one capability, specialist, and action.
    struct ToolBinding: Sendable {
        let capability: IntelligenceCapability
        let specialist: IntelligenceSpecialist
        let action: ProfileActions
        let toolName: String
    }

    private static let modelCapabilities: Set<IntelligenceCapability> = [
        .codeGeneration, .codeReview, .designKnowledge,
    ]

    let profiles: [IntelligenceSpecialist: Instructions]
    var registeredTools: [any Tool] = []
    var toolBindings: [ToolBinding] = []

    static let standard: Self = {
        var profiles: [IntelligenceSpecialist: Instructions] = [
            .designer: HumanDesignerProfile().identityInstructions,
        ]
        for expert in DeveloperExpert.allCases {
            profiles[.developer(expert)] = DeveloperProfile(developerExpert: expert).identityInstructions
        }
        return Self(profiles: profiles)
    }()

    var analyzerDescription: String {
        let specialists = profiles.keys.map(\.routingDescription).sorted().joined(separator: "\n")
        let actions = ProfileActions.allCases.map(\.rawValue).joined(separator: ", ")
        let languages = ProgrammingLanguage.allCases.map(\.rawValue).joined(separator: ", ")
        let capabilities = Self.modelCapabilities.map(\.rawValue).sorted().joined(separator: ", ")
        let tools = toolBindings.compactMap { binding -> String? in
            guard binding.capability != .imageAnalysis, binding.capability != .other,
                  registeredTools.contains(where: { $0.name == binding.toolName }) else { return nil }
            return "\(binding.capability.rawValue) for \(binding.specialist.routingDescription) with \(binding.action.rawValue)"
        }
        return """
            Specialists:
            \(specialists)
            Actions: \(actions)
            Languages: \(languages)
            Capabilities performed by the model from text: \(capabilities)
            Additional capabilities provided by tools: \(tools.isEmpty ? "none" : tools.joined(separator: "; "))
            """
    }

    func resolve(_ route: IntelligenceRequest.Route) throws -> SpecialistConfiguration {
        guard let identity = profiles[route.specialist] else {
            throw IntelligenceError.missingProfile(route.specialist)
        }

        var selectedTools: [any Tool] = []
        for capability in route.requiredCapabilities where !Self.modelCapabilities.contains(capability) {
            guard capability != .imageAnalysis, capability != .other,
                  let binding = toolBindings.first(where: {
                      $0.capability == capability && $0.specialist == route.specialist && $0.action == route.action
                  }) else {
                throw IntelligenceError.unsupportedCapability(capability)
            }
            guard let tool = registeredTools.first(where: { $0.name == binding.toolName }) else {
                throw IntelligenceError.missingTool(binding.toolName)
            }
            if !selectedTools.contains(where: { $0.name == tool.name }) {
                selectedTools.append(tool)
            }
        }

        return SpecialistConfiguration(
            route: route,
            identity: identity,
            registeredToolNames: registeredTools.map(\.name),
            tools: selectedTools
        )
    }
}
