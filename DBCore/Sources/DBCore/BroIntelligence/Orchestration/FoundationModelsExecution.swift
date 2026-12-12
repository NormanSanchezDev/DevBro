import FoundationModels
import OSLog

/// Executes analysis and specialist generation in request-local Foundation Models sessions.
struct FoundationModelsExecution: IntelligenceModelExecution {
    /// Distinguishes catalog membership and session selection from runtime calls and outputs.
    /// These events contain only tool names and call identifiers.
    enum ToolEvent: Equatable, Sendable {
        case registered([String])
        case selected([String])
        case invoked(name: String, callID: String)
        case returned(name: String, callID: String)
    }

    let observeToolEvent: @Sendable (ToolEvent) async -> Void

    init(observeToolEvent: @escaping @Sendable (ToolEvent) async -> Void = Self.logToolEvent) {
        self.observeToolEvent = observeToolEvent
    }

    func checkAvailability() throws {
        try Self.checkAvailability(SystemLanguageModel.default.availability)
    }

    static func checkAvailability(_ availability: SystemLanguageModel.Availability) throws {
        switch availability {
        case .available:
            return
        case .unavailable(let reason):
            let unavailability: IntelligenceError.Unavailability = switch reason {
            case .deviceNotEligible: .deviceNotEligible
            case .appleIntelligenceNotEnabled: .appleIntelligenceNotEnabled
            case .modelNotReady: .modelNotReady
            @unknown default: .unknown
            }
            throw IntelligenceError.modelUnavailable(unavailability)
        }
    }

    func analyze(_ text: String, catalogDescription: String) async throws -> RequestAnalysis {
        let session = LanguageModelSession(profile: AnalyzerProfile(catalogDescription: catalogDescription))
        do {
            return try await session.respond(
                to: text,
                generating: RequestAnalysis.self,
                options: GenerationOptions(samplingMode: .greedy)
            ).content
        } catch is GeneratedContent.ParsingError {
            try Task.checkCancellation()
            throw IntelligenceError.invalidAnalysis
        }
    }

    func generate(
        _ text: String, task: String?, configuration: SpecialistConfiguration
    ) async throws -> String {
        await observeToolEvent(.registered(configuration.registeredToolNames))
        await observeToolEvent(.selected(configuration.tools.map(\.name)))
        try Task.checkCancellation()

        let session = LanguageModelSession(
            profile: ExecutionProfile(configuration: configuration)
                .model(SystemLanguageModel.default)
                .onToolCall { call in
                    await observeToolEvent(.invoked(name: call.toolName, callID: call.id))
                }
                .onToolOutput { call, output in
                    await observeToolEvent(.returned(name: output.toolName, callID: call.id))
                }
        )
        return try await session.respond {
            if let task {
                "Task summary: \(task)"
            }
            "Original user request:"
            text
        }.content
    }

    func generateOnboardingQuestions(language: String) async throws -> [GeneratedAssessmentQuestion] {
        let session = LanguageModelSession(profile: InterviewerProfile())
        let batch = try await session.respond(
            to: """
            Write five distinct questions on programming fundamentals for an initial learning assessment.
            Use (language) for all learner-facing text. Cover control flow, functions, collections,
            debugging, and application state. Give each question four unique choices and one correct answer.
            Use a zero-based correct-answer index. Use Swift only when a snippet clarifies the question.
            """,
            generating: OnboardingQuestionBatch.self
        ).content
        return batch.questions.map(GeneratedAssessmentQuestion.init)
    }

    private static func logToolEvent(_ event: ToolEvent) {
        let logger = Logger(subsystem: "DevBro.DBCore", category: "Intelligence")
        switch event {
        case .registered(let names):
            logger.debug("Registered tools: \(names.joined(separator: ", "), privacy: .public)")
        case .selected(let names):
            logger.debug("Selected tools: \(names.joined(separator: ", "), privacy: .public)")
        case .invoked(let name, let callID):
            logger.debug("Invoked tool: \(name, privacy: .public), call: \(callID)")
        case .returned(let name, let callID):
            logger.debug("Tool returned output: \(name, privacy: .public), call: \(callID)")
        }
    }
}

private struct ExecutionProfile: LanguageModelSession.DynamicProfile {
    let configuration: SpecialistConfiguration

    var body: some DynamicProfile {
        Profile {
            configuration.identity
            Instructions {
                configuration.route.action.instruction
                if let language = configuration.route.language, language != .other {
                    "The requested programming language is \(language.displayName)."
                }
                """
                Help the user understand the reasoning and trade-offs behind your answer.
                Acknowledge uncertainty and distinguish suggestions from verified results.
                """
            }
            configuration.tools
        }
    }
}
