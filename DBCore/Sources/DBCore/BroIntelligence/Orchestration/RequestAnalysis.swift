import FoundationModels

/// The analyzer's structured recommendation, subject to orchestration validation.
///
/// A ready result needs a domain, action, and task. Software engineering routes
/// also need a developer specialization. Clarifications and unsupported outcomes
/// need a user-facing reason.
@Generable
struct RequestAnalysis: Sendable {
    @Generable
    enum Disposition: Sendable {
        case ready
        case needsInformation
        case unsupported
    }

    @Generable
    enum Domain: Sendable {
        case softwareEngineering
        case interfaceDesign
    }

    var disposition: Disposition
    @Guide(description: "Use softwareEngineering for programming, code, or software architecture. Use interfaceDesign for visual design, UX, or accessibility as the main deliverable.")
    var domain: Domain?
    @Guide(description: "The developer specialization for softwareEngineering, such as iOS for Swift on Apple platforms. Omit for interfaceDesign.")
    var developerExpert: DeveloperExpert?
    var action: ProfileActions?
    @Guide(description: "The programming language if relevant. Use Other for an unlisted language and preserve its name in the task.")
    var language: ProgrammingLanguage?
    @Guide(description: "A short restatement of the requested work when ready.")
    var task: String?
    @Guide(description: "Capabilities essential to completing the request. Use an empty list for an ordinary explanation.")
    var requiredCapabilities: [IntelligenceCapability]
    @Guide(description: "The clarification question for needsInformation or an explanation for unsupported. Used only for those dispositions.")
    var reason: String?
}
