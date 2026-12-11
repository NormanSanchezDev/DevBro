protocol IntelligenceModelExecution: Sendable {
    func checkAvailability() throws
    func analyze(_ text: String, catalogDescription: String) async throws -> RequestAnalysis
    func generate(
        _ text: String, task: String?, configuration: SpecialistConfiguration
    ) async throws -> String
}
