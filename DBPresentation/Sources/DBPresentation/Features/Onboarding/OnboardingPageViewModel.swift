import DBDesignSystem
import DBDomain
import Observation
import SwiftUI
import DBShared

struct OnboardingPageUI {
    let header: DBHeaderModel
    let button: DBButtonModel

    init(title: LocalizedStringKey, summary: LocalizedStringKey, action: LocalizedStringKey = "flow_continue") {
        header = .init(title: title, subtitle: summary, bundle: .module)
        button = .init(title: action, bundle: .module)
    }
}

@MainActor
@Observable
final class OnboardingPageViewModel {
    enum Page { case quizTutorial, result, introduction, registration }

    let page: Page
    private let session: AppSessionViewModel
    private(set) var demonstrationChoice: Int?
    private(set) var demonstrationIndex = 0
    private(set) var introductionIndex = 0

    init(page: Page, session: AppSessionViewModel) {
        self.page = page
        self.session = session
    }

    var busy: Bool { session.saving }
    var feedback: FlowMessage? { session.error }

    var uiState: OnboardingPageUI {
        switch page {
        case .quizTutorial:
            .init(title: "tutorial_title", summary: "tutorial_summary", action: "tutorial_start")
        case .result:
            switch session.progress.assessment?.level {
            case .start: .init(title: "level_start", summary: "level_start_summary")
            case .foundations: .init(title: "level_foundations", summary: "level_foundations_summary")
            case .appliedPractice: .init(title: "level_applied", summary: "level_applied_summary")
            case nil: .init(title: "quiz_title", summary: "flow_quiz_failed", action: "flow_retry")
            }
        case .introduction:
            switch introductionIndex {
            case 0: .init(title: "intro_practice", summary: "intro_practice_summary")
            case 1: .init(title: "intro_progress", summary: "intro_progress_summary")
            default: .init(title: "intro_explore", summary: "intro_explore_summary")
            }
        case .registration:
            .init(title: "registration_title", summary: "registration_summary", action: "auth_sign_up")
        }
    }

    func selectDemonstration(_ option: Int) { demonstrationChoice = option }

    func advanceDemonstration() {
        guard demonstrationChoice != nil else { return }
        demonstrationIndex = (demonstrationIndex + 1) % 2
        demonstrationChoice = nil
    }

    func previousIntroduction() {
        guard introductionIndex > 0 else { return }
        introductionIndex -= 1
    }

    func next() async {
        switch page {
        case .quizTutorial:
            await session.advance(from: .tutorial, to: .quiz)
        case .result:
            if session.progress.assessment?.level != nil {
                await session.advance(from: .seniorityAssigned, to: .introduction)
            } else {
                session.router.pop()
            }
        case .introduction:
            if introductionIndex < 2 { introductionIndex += 1 }
            else { await session.advance(from: .howItWorks, to: .registration) }
        case .registration:
            await session.advance(from: .registration, to: .signUp)
        }
    }
}
