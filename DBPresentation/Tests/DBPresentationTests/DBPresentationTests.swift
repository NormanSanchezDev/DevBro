import SwiftUI
import Testing
@testable import DBPresentation

@MainActor
@Test func welcomeOpensExperienceAndBackReturnsToWelcome() {
    let router = AppRouter()
    let viewModel = WelcomeViewModel(router: router)

    #expect(viewModel.uiState.buttonModel.type == .primary)
    #expect(viewModel.uiState.disclaimerAI.title == "Powered by")
    #expect(viewModel.uiState.disclaimerAI.title2 == "Apple Intelligence")
    #expect(viewModel.uiState.disclaimerAI.imagePlacement == .bottom)
    #expect(viewModel.uiState.disclaimerAI.animatesSystemImage)

    viewModel.start()
    viewModel.start()
    #expect(router.path == [.programmingExperience])

    router.pop()
    #expect(router.path.isEmpty)
    #expect(router.root == .welcome)
}

@MainActor
@Test func clearingOrReplacingTheRootDismissesExperience() {
    let router = AppRouter()
    let welcome = WelcomeViewModel(router: router)

    welcome.start()
    router.popToRoot()
    #expect(router.root == .welcome)
    #expect(router.path.isEmpty)

    welcome.start()
    router.setRoot(.programmingExperience)
    #expect(router.root == .programmingExperience)
    #expect(router.path.isEmpty)
}

@MainActor
@Test func experienceOffersBothOptionsInOrder() {
    let viewModel = ProgrammingExperienceViewModel()
    #expect(viewModel.uiState.options.map(\.experience) == [.experienced, .beginner])

    viewModel.select(.experienced)
    #expect(!viewModel.busy)
}

@MainActor
@Test func tutorialContinueUnlocksOnlyAfterTheTour() async {
    let router = AppRouter()
    let viewModel = QuizTutorialViewModel(router: router, tipDelay: .zero)
    #expect(!viewModel.canContinue)
    viewModel.showNextTip()
    viewModel.finishTutorial()
    #expect(viewModel.tour == .waiting)
    #expect(router.path.isEmpty)

    await viewModel.startTour()
    var visited: [TutorialStep] = []
    while let step = viewModel.step {
        visited.append(step)
        #expect(viewModel.canContinue == (step == .continueButton))
        viewModel.showNextTip()
    }
    #expect(visited == TutorialStep.allCases)
    #expect(viewModel.tour == .finished)

    await viewModel.startTour()
    #expect(viewModel.tour == .finished)
    viewModel.finishTutorial()
    #expect(router.path == [.quiz])
}

@MainActor
@Test func leavingBeforeTheDelayKeepsTheTourPending() async {
    let viewModel = QuizTutorialViewModel(router: AppRouter(), tipDelay: .seconds(60))
    let task = Task { await viewModel.startTour() }
    task.cancel()
    await task.value
    #expect(viewModel.tour == .waiting)
}

@MainActor
@Test(arguments: [DynamicTypeSize.large, .accessibility5])
func programmingExperienceRendersOnCompactScreens(textSize: DynamicTypeSize) {
    let viewModel = ProgrammingExperienceViewModel()
    let screen = ProgrammingExperienceView(viewModel: viewModel)
        .environment(\.dynamicTypeSize, textSize)
        .environment(\.colorScheme, textSize.isAccessibilitySize ? .light : .dark)
        .frame(width: 320, height: 568)

    let renderer = ImageRenderer(content: screen)
    #expect(renderer.cgImage?.size == CGSize(width: 320, height: 568))
}

@MainActor
@Test func startupAndWelcomeRenderOnCompactScreens() {
    let size = CGSize(width: 320, height: 568)
    let welcome = WelcomeView(viewModel: .init(router: AppRouter()))
    let dependencies = sessionFixture().dependencies
    let welcomeImage = ImageRenderer(content: welcome.frame(width: size.width, height: size.height)).cgImage
    let startup = ImageRenderer(content: RootView(dependencies: dependencies))
    startup.proposedSize = .init(size)

    #expect(welcomeImage?.size == size)
    #expect(startup.cgImage?.size == size)
}
