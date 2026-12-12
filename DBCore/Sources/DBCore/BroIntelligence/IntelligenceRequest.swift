import FoundationModels

/// A text request with an optional execution route supplied by the caller.
///
/// ## Example
///
/// ```swift
/// let inferred = IntelligenceRequest("How can I improve this layout?")
///
/// let routed = IntelligenceRequest(
///     "How can I improve this layout?",
///     route: .init(specialist: .designer, action: .edit)
/// )
/// ```
public struct IntelligenceRequest: Sendable {
    /// Supplies the routing information needed to skip analysis.
    ///
    /// ## Example
    ///
    /// ```swift
    /// let route = IntelligenceRequest.Route(
    ///     specialist: .developer(.iOS),
    ///     action: .create,
    ///     language: .swift,
    ///     requiredCapabilities: [.codeGeneration]
    /// )
    /// ```
    public struct Route: Sendable {
        /// The specialist responsible for the request's main deliverable.
        public let specialist: IntelligenceSpecialist
        /// The operation the specialist should perform.
        public let action: ProfileActions
        /// The programming language required by the task, when applicable.
        public let language: ProgrammingLanguage?
        /// Capabilities that must be available before the specialist can run.
        public let requiredCapabilities: [IntelligenceCapability]

        /// Creates a route with a specialist, an action, and any execution requirements.
        ///
        /// - Parameters:
        ///   - specialist: The domain expert that should respond.
        ///   - action: What the specialist should do.
        ///   - language: The relevant programming language, if the task calls for one.
        ///   - requiredCapabilities: Capabilities essential to the task. A compatible
        ///     tool may be made available for a capability that needs one. The model
        ///     controls whether it calls an available tool.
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

    /// The original user text, including any code or descriptions supplied for the task.
    public let text: String
    /// The caller's route. A `nil` value asks DevBro to infer it.
    public let route: Route?

    /// Creates a text request.
    ///
    /// - Parameters:
    ///   - text: The original user request.
    ///   - route: An explicit route, or `nil` to run request analysis.
    public init(_ text: String, route: Route? = nil) {
        self.text = text
        self.route = route
    }
}
