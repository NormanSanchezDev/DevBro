import Foundation
import FoundationModels
import Testing
@testable import DBCore

struct BroOrchestratorTests {
    @Test func explicitRouteSkipsAnalysis() async throws {
        let model = ModelStub()
        let core = makeCore(model)
        let route = IntelligenceRequest.Route(specialist: .developer(.android), action: .brainstorm, language: .kotlin)

        let response = try await core.generate(IntelligenceRequest("Compare MVVM and MVI.", route: route))

        #expect(response == "Compare MVVM and MVI.")
        #expect(await model.analyzedRequests.isEmpty)
        let calls = await model.generationCalls
        #expect(calls.count == 1)
        let call = try #require(calls.first)
        #expect(call.configuration.route.specialist == .developer(.android))
        #expect(call.configuration.route.action == .brainstorm)
        #expect(call.configuration.route.language == .kotlin)
        #expect(call.task == nil)
        #expect(call.configuration.tools.isEmpty)
    }

    @Test func analysisRoutesOnceAndPreservesOriginalInput() async throws {
        let model = ModelStub(analysis: { _ in
            var analysis = SampleAnalysis.swiftUI
            analysis.reason = "The request specifies the component and platform."
            return analysis
        })
        let core = makeCore(model)
        let text = """
            Create a SwiftUI button that follows the HIG.
            Keep this callback: @Sendable () -> Void
            """

        #expect(try await core.generate(text) == text)

        #expect(await model.analyzedRequests == [text])
        let calls = await model.generationCalls
        #expect(calls.count == 1)
        let call = try #require(calls.first)
        #expect(call.text == text)
        #expect(call.task == SampleAnalysis.swiftUI.task)
        #expect(call.configuration.route.specialist == .developer(.iOS))
        #expect(call.configuration.route.requiredCapabilities == [.codeGeneration, .designKnowledge])
    }

    @Test func generatedSchemaRoundTripsExistingDomainTypes() throws {
        let original = SampleAnalysis.swiftUI
        let decoded = try RequestAnalysis(original.generatedContent)
        #expect(decoded.disposition == .ready)
        #expect(decoded.domain == .softwareEngineering)
        #expect(decoded.developerExpert == .iOS)
        #expect(decoded.action == .create)
        #expect(decoded.language == .swift)
        #expect(decoded.task == original.task)
        #expect(decoded.requiredCapabilities == original.requiredCapabilities)
        #expect(decoded.reason == nil)
    }

    @Test func interfaceCritiqueUsesDesignerWithoutTools() async throws {
        let model = ModelStub(analysis: { _ in
            .init(
                disposition: .ready,
                domain: .interfaceDesign,
                action: .recognize,
                task: "Critique the supplied interface description.",
                requiredCapabilities: [.designKnowledge]
            )
        })

        _ = try await makeCore(model).generate("A toolbar uses three unlabeled icons. Suggest accessibility improvements.")

        let calls = await model.generationCalls
        let call = try #require(calls.first)
        #expect(call.configuration.route.specialist == .designer)
        #expect(call.configuration.tools.isEmpty)
    }

    @Test func profilesAndNeutralActionsCompose() throws {
        let catalog = IntelligenceCatalog.standard
        for expert in DeveloperExpert.allCases {
            let identity = try #require(catalog.profiles[.developer(expert)])
            #expect(instructionText(identity).contains(expert.title))
        }
        let designer = try catalog.resolve(.init(specialist: .designer, action: .recognize))
        #expect(instructionText(designer.identity).contains("Human Interface Guidelines"))

        let expected = [
            "Review the supplied work", "Create something", "Apply the requested changes",
            "Analyze the problem", "Explore multiple possible solutions", "Identify relevant elements",
        ]
        #expect(zip(ProfileActions.allCases, expected).allSatisfy { $0.instruction.contains($1) })
    }

    @Test func rejectsBlankInputAndUnavailableModelBeforeAnalysis() async {
        let unavailable = IntelligenceError.modelUnavailable(.appleIntelligenceNotEnabled)
        let model = ModelStub(unavailability: unavailable)
        let core = makeCore(model)

        await #expect(throws: IntelligenceError.emptyRequest) {
            try await core.generate(" \n ")
        }
        await #expect(throws: unavailable) {
            try await core.generate("Explain a Swift protocol.")
        }
        #expect(await model.analyzedRequests.isEmpty)
        #expect(await model.generationCalls.isEmpty)
    }

    @Test func rejectsInvalidOrIncompleteAnalysisBeforeGeneration() async {
        var missingAction = SampleAnalysis.swiftUI
        missingAction.action = nil
        let missingActionModel = ModelStub(analysis: { [missingAction] _ in missingAction })
        await #expect(throws: IntelligenceError.invalidAnalysis) {
            try await makeCore(missingActionModel).generate("Create a SwiftUI button.")
        }
        #expect(await missingActionModel.generationCalls.isEmpty)

        var contradictory = SampleAnalysis.swiftUI
        contradictory.domain = .interfaceDesign
        let contradictoryModel = ModelStub(analysis: { [contradictory] _ in contradictory })
        await #expect(throws: IntelligenceError.invalidAnalysis) {
            try await makeCore(contradictoryModel).generate("Create a button.")
        }
        #expect(await contradictoryModel.generationCalls.isEmpty)
    }

    @Test func returnsClarificationAndUnsupportedDisposition() async {
        for (disposition, expectedError) in [
            (RequestAnalysis.Disposition.needsInformation, IntelligenceError.needsInformation("Please paste the code.")),
            (.unsupported, .unsupportedRequest("Please paste the code.")),
        ] {
            let model = ModelStub(analysis: { _ in
                .init(disposition: disposition, requiredCapabilities: [], reason: "Please paste the code.")
            })
            await #expect(throws: expectedError) {
                try await makeCore(model).generate("Review it.")
            }
            #expect(await model.generationCalls.isEmpty)
        }
    }

    @Test func rejectsUnregisteredProfileAndUnavailableCapability() async {
        let model = ModelStub()
        let missing = IntelligenceRequest("Audit the interface.", route: .init(
            specialist: .designer, action: .think
        ))
        await #expect(throws: IntelligenceError.missingProfile(.designer)) {
            try await makeCore(model, catalog: .init(profiles: [:])).generate(missing)
        }

        let imageRequest = IntelligenceRequest("Audit the screenshot.", route: .init(
            specialist: .designer, action: .recognize, requiredCapabilities: [.imageAnalysis]
        ))
        await #expect(throws: IntelligenceError.unsupportedCapability(.imageAnalysis)) {
            try await makeCore(model).generate(imageRequest)
        }
        #expect(await model.analyzedRequests.isEmpty)
        #expect(await model.generationCalls.isEmpty)
    }

    @Test func toolResolutionUsesCapabilitySpecialistAndAction() async throws {
        let model = ModelStub()
        let tool = GlossaryTool()
        var catalog = IntelligenceCatalog.standard
        catalog.toolBindings = [.init(
            capability: .externalRetrieval, specialist: .developer(.iOS), action: .think, toolName: tool.name
        )]
        let request = IntelligenceRequest("Look up an entry.", route: .init(
            specialist: .developer(.iOS), action: .think, requiredCapabilities: [.externalRetrieval, .externalRetrieval]
        ))
        await #expect(throws: IntelligenceError.missingTool(tool.name)) {
            try await makeCore(model, catalog: catalog).generate(request)
        }

        catalog.registeredTools = [tool]
        let incompatible = IntelligenceRequest("Look up an entry.", route: .init(
            specialist: .developer(.android), action: .think, requiredCapabilities: [.externalRetrieval]
        ))
        await #expect(throws: IntelligenceError.unsupportedCapability(.externalRetrieval)) {
            try await makeCore(model, catalog: catalog).generate(incompatible)
        }
        _ = try await makeCore(model, catalog: catalog).generate(request)
        let calls = await model.generationCalls
        #expect(calls.count == 1)
        #expect(calls.first?.configuration.registeredToolNames == [tool.name])
        #expect(calls.first?.configuration.tools.map(\.name) == [tool.name])
    }

    @Test func preservesExecutionFailure() async {
        let model = ModelStub(generation: { _ in throw FixtureError.execution })
        let request = IntelligenceRequest("Explain Swift.", route: .init(specialist: .developer(.iOS), action: .think))
        await #expect(throws: FixtureError.execution) {
            try await makeCore(model).generate(request)
        }
    }

    @Test func cancellationDuringAnalysisPreventsSpecialistExecution() async {
        let gate = TestGate()
        let model = ModelStub(analysis: { _ in
            await gate.wait()
            return SampleAnalysis.swiftUI
        })
        let task = Task { try await makeCore(model).generate("Create a SwiftUI button.") }
        await gate.waitUntilEntered()
        task.cancel()
        gate.open()

        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(await model.generationCalls.isEmpty)
    }

    @Test func routedRequestsCanProceedConcurrently() async throws {
        let gate = TestGate()
        let model = ModelStub(generation: { text in
            if text == "first" { await gate.wait() }
            return text
        })
        let core = makeCore(model)
        let route = IntelligenceRequest.Route(specialist: .developer(.iOS), action: .think)
        let first = Task { try await core.generate(IntelligenceRequest("first", route: route)) }
        await gate.waitUntilEntered()
        defer { gate.open() }

        #expect(try await core.generate(IntelligenceRequest("second", route: route)) == "second")
        gate.open()
        #expect(try await first.value == "first")
    }

    @Test func fixedSessionPreservesStateAndRejectsOverlap() async throws {
        let gate = TestGate()
        let history = FixedSessionHistory()
        let fixedSession = FixedProfileSession { text in
            if text == "first" { await gate.wait() }
            return await history.record(text)
        }
        let model = ModelStub()
        let core = BroIntelligenceCore(orchestrator: .init(model: model, catalog: .standard), fixedSession: fixedSession)
        let first = Task { try await core.generate("first") }
        await gate.waitUntilEntered()
        defer { gate.open() }

        await #expect(throws: IntelligenceError.concurrentRequests) { try await core.generate("overlap") }
        gate.open()
        #expect(try await first.value == "first")
        #expect(try await core.generate("next") == "first, next")

        let directed = IntelligenceRequest("separate", route: .init(specialist: .designer, action: .think))
        #expect(try await core.generate(directed) == "separate")
        #expect(await model.generationCalls.count == 1)
    }

    private func makeCore(_ model: ModelStub, catalog: IntelligenceCatalog = .standard) -> BroIntelligenceCore {
        BroIntelligenceCore(orchestrator: .init(model: model, catalog: catalog))
    }

    private func instructionText(_ instructions: Instructions) -> String {
        let session = LanguageModelSession(model: SystemLanguageModel.default, instructions: instructions)
        return session.transcript.compactMap { entry in
            guard case .instructions(let instructions) = entry else { return nil as String? }
            return instructions.segments.compactMap { segment in
                guard case .text(let text) = segment else { return nil as String? }
                return text.content
            }.joined(separator: "\n")
        }.joined(separator: "\n")
    }
}

private actor ModelStub: IntelligenceModelExecution {
    struct GenerationCall: Sendable {
        let text: String
        let task: String?
        let configuration: SpecialistConfiguration
    }

    private let unavailability: IntelligenceError?
    private let generation: @Sendable (String) async throws -> String
    private let analysis: @Sendable (String) async throws -> RequestAnalysis
    private(set) var analyzedRequests: [String] = []
    private(set) var generationCalls: [GenerationCall] = []

    init(
        unavailability: IntelligenceError? = nil,
        generation: @escaping @Sendable (String) async throws -> String = { $0 },
        analysis: @escaping @Sendable (String) async throws -> RequestAnalysis = { _ in SampleAnalysis.swiftUI }
    ) {
        self.unavailability = unavailability
        self.generation = generation
        self.analysis = analysis
    }

    nonisolated func checkAvailability() throws {
        if let unavailability { throw unavailability }
    }

    func explainAssessment(_ summary: String, language: String) async throws -> String {
        "\(language): \(summary)"
    }

    func teach(_ brief: LessonBrief) async throws -> TeacherLesson {
        TeacherLesson(
            explanation: [brief.prompt],
            analogy: "Analogy",
            example: "Example",
            scene: [.init(symbol: .box, caption: "Box")],
            mission: "Mission"
        )
    }

    private(set) var conversationContexts: [ConversationContext] = []

    func converse(
        _ text: String, task: String?, configuration: SpecialistConfiguration, context: ConversationContext
    ) async throws -> String {
        conversationContexts.append(context)
        return try await generate(text, task: task, configuration: configuration)
    }

    func summarize(_ transcript: String) async throws -> String {
        "summary: \(transcript)"
    }

    func extractMemory(_ exchange: String) async throws -> MemoryExtraction {
        .init(fact: exchange, concepts: ["swift"])
    }

    func analyze(_ text: String, catalogDescription: String) async throws -> RequestAnalysis {
        analyzedRequests.append(text)
        return try await analysis(text)
    }

    func generate(_ text: String, task: String?, configuration: SpecialistConfiguration) async throws -> String {
        generationCalls.append(.init(text: text, task: task, configuration: configuration))
        return try await generation(text)
    }
}

private enum SampleAnalysis {
    static let swiftUI = RequestAnalysis(
        disposition: .ready,
        domain: .softwareEngineering,
        developerExpert: .iOS,
        action: .create,
        language: .swift,
        task: "Create a SwiftUI button following the Human Interface Guidelines.",
        requiredCapabilities: [.codeGeneration, .designKnowledge]
    )
}

private enum FixtureError: Error {
    case execution
}

private actor FixedSessionHistory {
    private var prompts: [String] = []

    func record(_ prompt: String) -> String {
        prompts.append(prompt)
        return prompts.joined(separator: ", ")
    }
}

private struct TestGate: Sendable {
    private let entered = AsyncStream<Void>.makeStream()
    private let opened = AsyncStream<Void>.makeStream()

    func wait() async {
        entered.continuation.yield(())
        entered.continuation.finish()
        for await _ in opened.stream {}
    }

    func waitUntilEntered() async {
        for await _ in entered.stream {}
    }

    func open() {
        opened.continuation.finish()
    }
}

@Test func assessmentExplanationReusesCoreAvailabilityAndExecution() async throws {
    let model = ModelStub()
    let core = BroIntelligenceCore(orchestrator: .init(model: model, catalog: .standard))
    #expect(try await core.explainAssessment("Level: junior", language: "Spanish") == "Spanish: Level: junior")
    #expect(await model.analyzedRequests.isEmpty)
    let unavailable = BroIntelligenceCore(orchestrator: .init(
        model: ModelStub(unavailability: .modelUnavailable(.deviceNotEligible)), catalog: .standard
    ))
    await #expect(throws: IntelligenceError.modelUnavailable(.deviceNotEligible)) {
        try await unavailable.explainAssessment("Level: junior", language: "Spanish")
    }
}

@Test func teachingReusesCoreAvailabilityAndExecution() async throws {
    let brief = LessonBrief(
        title: "Algorithms", topic: "Steps", objectives: [], facts: [], learner: "new", language: "English"
    )
    let core = BroIntelligenceCore(orchestrator: .init(model: ModelStub(), catalog: .standard))
    #expect(try await core.teach(brief).explanation == [brief.prompt])
    let unavailable = BroIntelligenceCore(orchestrator: .init(
        model: ModelStub(unavailability: .modelUnavailable(.deviceNotEligible)), catalog: .standard
    ))
    await #expect(throws: IntelligenceError.modelUnavailable(.deviceNotEligible)) {
        try await unavailable.teach(brief)
    }
}

@Test func programmingAndDesignToolsCarryTheSelectedContext() async throws {
    let coder = CoderTool()
    let design = DesignTool()
    #expect(coder.name == "coder")
    #expect(design.name == "design")
    let code = try await coder.call(arguments: .init(programmingLanguage: .kotlin, request: "collections"))
    #expect(code.contains("Kotlin"))
    #expect(code.contains("collections"))
    for style in DesignStyle.allCases {
        #expect(!style.title.isEmpty)
        let output = try await design.call(arguments: .init(style: style))
        #expect(output.contains(style.rawValue))
    }
}

@Test(arguments: [
    IntelligenceError.emptyRequest,
    .modelUnavailable(.deviceNotEligible), .modelUnavailable(.appleIntelligenceNotEnabled),
    .modelUnavailable(.modelNotReady), .modelUnavailable(.unknown),
    .needsInformation("Which language?"), .unsupportedRequest("Outside the catalog."),
    .unsupportedCapability(.imageAnalysis), .unsupportedCapability(.codeValidation),
    .unsupportedCapability(.externalRetrieval), .unsupportedCapability(.codeGeneration),
    .invalidAnalysis, .missingProfile(.designer), .missingTool("coder"), .concurrentRequests
])
func errorsHavePresentationMessages(error: IntelligenceError) {
    #expect(error.errorDescription?.isEmpty == false)
}

@Test func interviewerAndAnalyzerProfilesBuildRequestLocalSessions() {
    let interviewer = LanguageModelSession(profile: InterviewerProfile())
    let analyzer = LanguageModelSession(profile: AnalyzerProfile(catalogDescription: "Swift and Android"))
    #expect(!interviewer.isResponding)
    #expect(!analyzer.isResponding)
}

@Test func coreMapsUnavailableOnDeviceModelsWithoutInferring() async throws {
    typealias Availability = SystemLanguageModel.Availability
    try FoundationModelsExecution.checkAvailability(Availability.available)
    #expect(throws: IntelligenceError.modelUnavailable(.deviceNotEligible)) {
        try FoundationModelsExecution.checkAvailability(.unavailable(.deviceNotEligible))
    }
    #expect(throws: IntelligenceError.modelUnavailable(.appleIntelligenceNotEnabled)) {
        try FoundationModelsExecution.checkAvailability(.unavailable(.appleIntelligenceNotEnabled))
    }
    #expect(throws: IntelligenceError.modelUnavailable(.modelNotReady)) {
        try FoundationModelsExecution.checkAvailability(.unavailable(.modelNotReady))
    }
    let core = BroIntelligenceCore()
    await #expect(throws: IntelligenceError.emptyRequest) { try await core.generate(" ") }
    let instance = FoundationModelsExecution()
    if case .available = SystemLanguageModel.default.availability {
        try instance.checkAvailability()
    } else {
        #expect(throws: IntelligenceError.self) { try instance.checkAvailability() }
    }
}

// MARK: - Conversations

@Test func replyRoutesWithAnExcerptAndPassesTheContext() async throws {
    let model = ModelStub()
    let core = BroIntelligenceCore(orchestrator: .init(model: model, catalog: .standard))
    let context = ConversationContext(
        turns: [.init(speaker: .user, text: "first"), .init(speaker: .assistant, text: "second"),
                .init(speaker: .user, text: "third")],
        summary: "resumen",
        memories: ["Prefers Swift."]
    )
    #expect(try await core.reply(to: "show me that", context: context) == "show me that")
    let analyzed = try #require(await model.analyzedRequests.last)
    #expect(analyzed.contains("resumen") && analyzed.contains("DevBro: second") && analyzed.contains("Person: third"))
    #expect(!analyzed.contains("Person: first"))
    #expect(await model.conversationContexts == [context])
    _ = try await core.reply(to: "alone")
    #expect(await model.analyzedRequests.last == "alone")
    await #expect(throws: IntelligenceError.emptyRequest) { try await core.reply(to: "  ") }
    #expect(try await core.summarize("talk") == "summary: talk")
    let memory = try await core.extractMemory(question: "q", answer: "a")
    #expect(memory.fact.contains("q") && memory.fact.contains("a"))
    #expect(memory.concepts == ["swift"])
}

@Test func budgetKeepsTheNewestTurnsAndBoundsMemoriesAndSummary() async {
    let budget = ContextBudget(contextSize: 80) { $0.count }
    let context = ConversationContext(
        turns: [.init(speaker: .user, text: String(repeating: "a", count: 40)),
                .init(speaker: .assistant, text: String(repeating: "b", count: 20))],
        summary: String(repeating: "s", count: 10),
        memories: [String(repeating: "m", count: 8), String(repeating: "n", count: 8)]
    )
    let fitted = await budget.fit(context, prompt: "")
    #expect(fitted.memories.count == 1)
    #expect(fitted.summary == context.summary)
    #expect(fitted.turns == [context.turns[1]])
    let tiny = await ContextBudget(contextSize: 16) { $0.count }.fit(context, prompt: "")
    #expect(tiny == ConversationContext())
}

@Test(.timeLimit(.minutes(1))) func embedderNeverWaitsForTheAssetDownload() async {
    let embedder = TextEmbedder()
    #expect(await embedder.vector(for: "") == nil)
    for _ in 0..<2 {
        if let vector = await embedder.vector(for: "How do actors protect state?") {
            #expect(vector.contains { $0 != 0 })
        }
    }
}

@Test(arguments: [
    RequestAnalysis(disposition: .needsInformation, requiredCapabilities: [], reason: nil),
    RequestAnalysis(disposition: .unsupported, requiredCapabilities: [], reason: "out"),
    RequestAnalysis(disposition: .ready, requiredCapabilities: []),
    RequestAnalysis(disposition: .ready, domain: .softwareEngineering, developerExpert: .iOS, action: .think,
                    task: "look", requiredCapabilities: [.imageAnalysis])
])
private func aConversationAlwaysGetsAReply(analysis: RequestAnalysis) async throws {
    let model = ModelStub(analysis: { _ in analysis })
    let core = BroIntelligenceCore(orchestrator: .init(model: model, catalog: .standard))
    #expect(try await core.reply(to: "hola") == "hola")
    let call = try #require(await model.generationCalls.last)
    #expect(call.configuration.route.specialist == .developer(.iOS))
}

@Test func theReplyLanguageFollowsTheText() {
    #expect(FoundationModelsExecution.languageName(of: "Dame un ejemplo corto de eso, por favor") == "Spanish")
    #expect(FoundationModelsExecution.languageName(of: "Show me a short example of that, please") == "English")
}

@Test func budgetReservesTheResponseAndShortensLongTextsInsteadOfDroppingThem() async {
    let budget = ContextBudget(contextSize: 800) { $0.count }
    #expect(budget.responseTokens == 200)
    let context = ConversationContext(
        turns: [.init(speaker: .assistant, text: String(repeating: "a", count: 900))],
        summary: String(repeating: "s", count: 400),
        excerpts: [String(repeating: "e", count: 500), String(repeating: "f", count: 40)],
        memories: [String(repeating: "m", count: 300), "short"]
    )
    let fitted = await budget.fit(context, prompt: "")
    #expect(fitted.memories == ["short"])
    #expect(fitted.excerpts == [String(repeating: "f", count: 40)])
    let summary = fitted.summary ?? ""
    let turn = fitted.turns.first?.text ?? ""
    #expect(summary.hasSuffix("…") && summary.count < 400)
    #expect(turn.hasSuffix("…") && turn.count < 900)
    let used = 5 + 40 + summary.count + turn.count
    #expect(used <= 800 - 200 - 100)
}
