//
//  LessonGuideTests.swift
//  DBDomainTests
//
//  Created by Norman Sánchez on 14/12/26.
//

@testable import DBDomain
import Foundation
import Testing

private actor GuideStore: LevelProgressRepository, LessonTutorRepository {
    private(set) var stored: [LevelProgress] = []

    func records() -> [LevelProgress] { stored }
    func upsert(_ progress: LevelProgress) { stored.append(progress) }
    func explain(_ request: LessonRequest) -> LessonExplanation {
        LessonExplanation(sentences: [request.level.title], source: .teacher)
    }
}

struct LessonGuideTests {
    private static let json = """
    {
      "definition": ["d"], "concepts": [{"term": "t", "text": "x"}],
      "examples": [{"id": "e", "title": "t", "mission": "m", "code": "a\\nb", "explanation": [],
                    "trace": [{"line": 2, "values": "v", "note": "n"}]}],
      "check": {"id": "check", "kind": "predict", "title": "t", "mission": "m", "instructions": "i",
                "explanation": "why", "correct": "y",
                "options": [{"id": "y", "text": "yes", "feedback": ""}, {"id": "n", "text": "no", "feedback": "because"}]},
      "challenges": [{"id": "build", "kind": "arrange", "title": "t", "mission": "m", "instructions": "i",
                      "explanation": "why", "template": "for ({start}; {end})",
                      "slots": [{"id": "start", "label": "S", "answerID": "a", "feedback": "bad start"},
                                {"id": "end", "label": "E", "answerID": "b", "feedback": "bad end"}],
                      "blocks": [{"id": "a", "text": "x"}, {"id": "b", "text": "y"}, {"id": "c", "text": "y"}]}],
      "summary": ["s"]
    }
    """

    private func guide() throws -> LessonGuide {
        try JSONDecoder().decode(LessonGuide.self, from: Data(Self.json.utf8))
    }

    private func level(guide: LessonGuide?) -> CourseLevel {
        CourseLevel(
            id: "level", courseID: .programmingFoundations, order: 1, difficulty: .easy,
            title: "Title", topic: "Topic", objectives: [], keyIdeas: [], guide: guide
        )
    }

    @Test func guideIsDecodedAndConsistent() throws {
        let guide = try guide()
        #expect(guide.isConsistent && guide.analogy == nil)
        #expect(guide.concepts.first?.id == "t")
        #expect(guide.examples.first?.trace.first?.line == 2)
    }

    @Test func choiceExplainsWhyItIsRightOrWrong() throws {
        let check = try #require(try guide().check)
        #expect(ActivityEvaluator.evaluate(.choice("y"), for: check) == .init(isCorrect: true, feedback: "why"))
        #expect(ActivityEvaluator.evaluate(.choice("n"), for: check) == .init(isCorrect: false, feedback: "because"))
        #expect(ActivityEvaluator.evaluate(.choice("?"), for: check).feedback.isEmpty)
        #expect(!ActivityEvaluator.evaluate(.arrange([:]), for: check).isCorrect)
    }

    @Test func arrangementIsCorrectedByTheCodeItProduces() throws {
        let build = try #require(try guide().challenges.first)
        let right = ActivityEvaluator.evaluate(.arrange(["start": "a", "end": "c"]), for: build)
        #expect(right.isCorrect && right.feedback == "why")

        let wrong = ActivityEvaluator.evaluate(.arrange(["start": "b"]), for: build)
        #expect(!wrong.isCorrect && wrong.wrongSlotIDs == ["start", "end"] && wrong.feedback == "bad start")

        #expect(ActivityEvaluator.code(of: build, with: .arrange(["start": "a"])) == "for (x; ___)")
        #expect(ActivityEvaluator.code(of: build, with: nil) == "for (___; ___)")
    }

    @Test func chosenOptionFillsTheBlankOfTheCode() {
        let activity = LessonActivity(
            id: "a", kind: .complete, title: "t", mission: "m", instructions: "i", code: "i < ___",
            explanation: "e",
            interaction: .choice(options: [.init(id: "5", text: "5", feedback: "")], correctID: "5")
        )
        #expect(ActivityEvaluator.code(of: activity, with: .choice("5")) == "i < 5")
        #expect(ActivityEvaluator.code(of: activity, with: nil) == "i < ___")
        #expect(!activity.isSolvable)
    }

    @Test func brokenGuidesAreNotConsistent() throws {
        let valid = try guide()
        let missingSlot = LessonActivity(
            id: "b", kind: .arrange, title: "t", mission: "m", instructions: "i", explanation: "e",
            interaction: .arrange(template: "", slots: [], blocks: [])
        )
        let badTrace = CodeExample(
            id: "x", title: "t", mission: "m", code: "a", explanation: [],
            trace: [.init(line: 2, values: "", note: "")]
        )
        for guide in [
            LessonGuide(definition: ["d"], challenges: [], summary: []),
            LessonGuide(definition: ["d"], challenges: [missingSlot], summary: []),
            LessonGuide(definition: ["d"], examples: [badTrace], challenges: valid.challenges, summary: []),
            LessonGuide(definition: ["d"], challenges: valid.challenges + valid.challenges, summary: [])
        ] {
            #expect(!guide.isConsistent)
        }
    }

    @Test func levelIsStoredOnlyWhenEveryChallengeIsSolved() async throws {
        let store = GuideStore()
        let complete = CompleteLevelUseCase(progress: store)
        let level = level(guide: try guide())
        let user = UUID()
        #expect(try await !complete.execute(level, solved: [], userID: user))
        #expect(await store.stored.isEmpty)
        #expect(try await complete.execute(level, solved: ["build"], userID: user))
        #expect(try await complete.execute(level, solved: ["build"], userID: user))
        #expect(await store.stored.map(\.levelID) == ["level"])
        #expect(try await !complete.execute(self.level(guide: nil), solved: [], userID: user))
    }

    @Test func teacherIsAskedOnDemandAndGuidedLevelsHaveNoExercise() async throws {
        let store = GuideStore()
        let request = LessonRequest(level: level(guide: try guide()), learnerLevel: nil, language: "en")
        #expect(try await ExplainLevelUseCase(tutor: store).execute(request).sentences == ["Title"])
        await #expect(throws: SchoolError.curriculumUnavailable) {
            _ = try await StartLessonUseCase(tutor: store).execute(request)
        }
    }
}
