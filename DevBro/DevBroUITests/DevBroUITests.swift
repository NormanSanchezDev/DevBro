//
//  DevBroUITests.swift
//  DevBroUITests
//
//  Created by Norman Sánchez on 10/12/26.
//

import XCTest

final class DevBroUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testWelcomeOpensExperienceInSpanish() {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX"]
        app.launch()

        let start = app.buttons["Empezar"]
        XCTAssertTrue(start.waitForExistence(timeout: 8))
        let attribution = app.staticTexts.matching(
            NSPredicate(format: "label CONTAINS %@ AND label CONTAINS %@", "Powered by", "Apple Intelligence")
        ).firstMatch
        XCTAssertTrue(attribution.exists)
        let welcomeScreenshot = XCTAttachment(screenshot: app.screenshot())
        welcomeScreenshot.name = "Welcome con Apple Intelligence"
        welcomeScreenshot.lifetime = .keepAlways
        add(welcomeScreenshot)
        start.tap()

        let question = app.staticTexts["¿Sabes programar?"]
        XCTAssertTrue(question.waitForExistence(timeout: 5))
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Experiencia de programación"
        screenshot.lifetime = .keepAlways
        add(screenshot)
        let beginner = app.buttons.containing(
            NSPredicate(format: "label CONTAINS %@", "Empiezo desde cero")
        ).firstMatch
        XCTAssertTrue(beginner.exists)
        if !beginner.isHittable {
            app.swipeUp()
        }
        let experienced = app.buttons.containing(
            NSPredicate(format: "label CONTAINS %@", "Ya sé programar")
        ).firstMatch
        let beginnerFrame = beginner.frame
        let experiencedFrame = experienced.frame

        beginner.tap()
        XCTAssertTrue(beginner.isSelected)
        XCTAssertEqual(beginner.frame, beginnerFrame)
        XCTAssertEqual(experienced.frame, experiencedFrame)

        experienced.tap()
        XCTAssertTrue(experienced.isSelected)
        XCTAssertFalse(beginner.isSelected)
        XCTAssertEqual(beginner.frame, beginnerFrame)
        XCTAssertEqual(experienced.frame, experiencedFrame)

        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(start.waitForExistence(timeout: 5))
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
