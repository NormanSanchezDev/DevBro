import FoundationModels

public struct IntelligenceRequest: Sendable {
    public struct Route: Sendable {
        public let specialist: IntelligenceSpecialist
        public let action: ProfileActions
        public let language: ProgrammingLanguage?
        public let requiredCapabilities: [IntelligenceCapability]

        public init(
            specialist: IntelligenceSpecialist,
            action: ProfileActions,
            language: ProgrammingLanguage? = nil,
            requiredCapabilities: [IntelligenceCapability] = []
        ) {
            self.specialist = specialist
            self.action = action
            self.language = language
            self.requiredCapabilities = requiredCapabilities
        }
    }

    public let text: String
    public let route: Route?

    public init(_ text: String, route: Route? = nil) {
        self.text = text
        self.route = route
    }
}
