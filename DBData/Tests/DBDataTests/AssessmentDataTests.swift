//
//  AssessmentDataTests.swift
//  DBDataTests
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBCore
import DBDomain
import Foundation
import Supabase
import Synchronization
import Testing
@testable import DBData

// MARK: - Question bank

@Test(arguments: ["en", "es"])
func shippedBankIsCompleteAndBalanced(language: String) async throws {
    let bank = try await BankQuestionRepository().bank(language: language)
    #expect(bank.isValid)
    #expect(bank.questions.count == 84)
    for area in KnowledgeArea.allCases {
        let questions = bank.questions.filter { $0.area == area }
        #expect(questions.filter { $0.difficulty == .introductory }.count == 2)
        #expect(questions.filter { $0.difficulty == .intermediate }.count == 3)
        #expect(questions.filter { $0.difficulty == .advanced }.count == 2)
        let multiple = questions.filter(\.allowsMultipleSelection)
        #expect(multiple.map(\.difficulty) == [.intermediate])
    }
    let single = bank.questions.filter { !$0.allowsMultipleSelection }
    for letter in ["a", "b", "c", "d"] {
        #expect((12...24).contains(single.filter { $0.correctOptionIDs == [letter] }.count))
    }
    #expect(bank.version == "2.0")
}

@Test func bankDropsBrokenAndRepeatedEntries() async throws {
    let text = #"{"statement": "S", "context": "C", "options": ["1", "2", "3", "4"], "explanation": "E"}"#
    let entry = #"{"id": "q", "difficulty": 1, "topic": "t", "correct": ["a"], "en": \#(text), "es": \#(text)}"#
    let file = Data("[\(entry), \(entry), {\"id\": \"broken\"}]".utf8)
    let repository = BankQuestionRepository { $0 == .concurrency ? file : nil }
    let bank = try await repository.bank(language: "en")
    #expect(bank.questions.map(\.id) == ["q"])
    #expect(!bank.isValid)
    await #expect(throws: AssessmentError.bankUnavailable) {
        try await BankQuestionRepository { _ in nil }.bank(language: "en")
    }
}

// MARK: - Local storage

@Test func assessmentsSurviveReopeningAndReplaceById() async throws {
    let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: folder) }
    let file = folder.appending(path: "assessments.json")
    let repository = AssessmentRepositoryImpl(source: AssessmentFileDataSource(file: file))
    #expect(try await repository.records().isEmpty)
    var record = makeRecord()
    try await repository.upsert(record)
    record.syncStatus = .synced
    try await repository.upsert(record)
    try await repository.upsert(makeRecord())
    let reopened = AssessmentRepositoryImpl(source: AssessmentFileDataSource(file: file))
    #expect(try await reopened.records().count == 2)
    #expect(try await reopened.records().first == record)
}

@Test func damagedContentIsKeptAsideAndReadableRecordsRemain() async throws {
    let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: folder) }
    let file = folder.appending(path: "assessments.json")
    let source = AssessmentFileDataSource(file: file)
    let repository = AssessmentRepositoryImpl(source: source)
    let record = makeRecord()
    try await repository.upsert(record)
    let stored = try #require(try source.read())
    var json = String(decoding: stored, as: UTF8.self)
    json = json.replacingOccurrences(of: "\"records\":[", with: "\"records\":[{\"broken\":true},")
    try source.write(Data(json.utf8))
    #expect(try await repository.records() == [record])
    try source.write(Data("invalid".utf8))
    #expect(try await repository.records().isEmpty)
    let copies = try FileManager.default.contentsOfDirectory(atPath: folder.path())
        .filter { $0.contains("corrupt-") }
    #expect(copies.count == 2)
}

// MARK: - Progress migration

@Test func firstVersionProgressKeepsAccountsAndRestartsItsQuiz() async throws {
    let user = UUID()
    let json = """
    {"version": 1, "progress": {"step": "result", "experience": "experienced", "hasAuthenticated": true,
     "completions": ["\(user.uuidString)", "foundations"], "assessment": {"questions": [], "answers": []}}}
    """
    let source = ProgressBytes(data: Data(json.utf8))
    let progress = try await OnboardingRepositoryImpl(source: source).load()
    #expect(progress.hasAuthenticated)
    #expect(progress.completedUserIDs == [user])
    #expect(progress.step == .quiz)
    #expect(progress.assessment == nil)
    let unknown = ProgressBytes(data: Data(#"{"version": 9}"#.utf8))
    #expect(try await OnboardingRepositoryImpl(source: unknown).load() == .init())
}

// MARK: - Remote storage

@Test func submissionIsVerifiedAndRepeatable() async throws {
    let source = TableStub()
    let repository = AssessmentRemoteRepositoryImpl(source: source)
    let owner = UUID()
    let record = makeRecord()
    #expect(try await repository.latest(for: owner) == nil)
    try await repository.submit(record, for: owner)
    try await repository.submit(record, for: owner)
    #expect(await source.rows.count == 1)
    let stored = try #require(try await repository.latest(for: owner))
    #expect(stored.result == record.result && stored.ownerID == owner && stored.syncStatus == .synced)
    await #expect(throws: AssessmentRemoteRepositoryImpl.SubmissionError.unverified) {
        try await repository.submit(record, for: UUID())
    }
}

@Test func supabaseRequestsIgnoreDuplicatesAndFilterByOwner() async throws {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [TableURLProtocol.self]
    let client = SupabaseClient(
        supabaseURL: URL(string: "https://table.example")!,
        supabaseKey: "sb_publishable_fixture",
        options: .init(
            auth: .init(accessToken: { "fixture" }),
            global: .init(session: URLSession(configuration: configuration))
        )
    )
    let source = SupabaseAssessmentDataSource(client: client)
    let owner = UUID()
    try await source.insert(.init(record: makeRecord(), userID: owner))
    #expect(try await source.row(id: UUID()) == nil)
    #expect(try await source.latest(userID: owner) == nil)
    let requests = TableURLProtocol.log.withLock { $0 }
    #expect(requests.count == 3)
    #expect(requests[0].method == "POST")
    #expect(requests[0].prefer.contains("resolution=ignore-duplicates"))
    #expect(requests[0].query.contains("on_conflict=id"))
    #expect(requests[1].query.contains("id=eq."))
    #expect(requests[2].query.contains("user_id=eq."))
    #expect(requests[2].query.contains("order=completed_at.desc"))
}

@Test func insightSummaryReportsUnevaluatedAreasSeparately() {
    let summary = BroIntelligenceInsightRepository.summary(of: makeRecord().result)
    #expect(summary.contains("Estimated level: junior"))
    #expect(summary.contains("Strengths: concurrency"))
    #expect(summary.contains("To improve: none"))
    #expect(summary.contains("Not evaluated: systemsDesign"))
}

// MARK: - Fixtures

private func makeRecord() -> AssessmentRecord {
    .init(
        result: .init(
            assessmentID: UUID(), assessmentVersion: "1.0", estimatedLevel: .junior, overallScore: 60,
            confidence: .medium, completedAt: Date(timeIntervalSince1970: 1_800_000_000),
            dimensions: [.fundamentals: 60],
            knowledgeAreas: [.init(area: .concurrency, answered: 2, correct: 2, score: 100),
                             .init(area: .systemsDesign, answered: 0, correct: 0, score: nil)],
            recommendedLearningTopics: ["deadlocks"]
        ),
        answers: [.init(questionID: "q", optionIDs: ["a"], area: .concurrency, difficulty: .advanced,
                        topic: "deadlocks", isCorrect: true)]
    )
}

private actor ProgressBytes: OnboardingLocalDataSource {
    var data: Data?
    init(data: Data) { self.data = data }
    func read() -> Data? { data }
    func write(_ data: Data) { self.data = data }
}

private actor TableStub: AssessmentRemoteDataSource {
    var rows: [UUID: AssessmentRow] = [:]
    func insert(_ row: AssessmentRow) {
        if rows[row.id] == nil { rows[row.id] = row }
    }
    func row(id: UUID) -> AssessmentRow? { rows[id] }
    func latest(userID: UUID) -> AssessmentRow? { rows.values.first { $0.userID == userID } }
}

private final class TableURLProtocol: URLProtocol, @unchecked Sendable {
    struct Entry: Sendable {
        let method: String
        let prefer: String
        let query: String
    }

    static let log = Mutex<[Entry]>([])

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        Self.log.withLock {
            $0.append(.init(method: request.httpMethod ?? "",
                            prefer: request.value(forHTTPHeaderField: "Prefer") ?? "",
                            query: request.url?.query() ?? ""))
        }
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil,
                                       headerFields: ["Content-Type": "application/json"])!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data("[]".utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
}
