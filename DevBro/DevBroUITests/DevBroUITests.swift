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
        let app = launchSpanishOnboarding()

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
        beginner.tap()
        XCTAssertTrue(app.staticTexts["Aprende al practicar"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(question.waitForExistence(timeout: 5))
        XCTAssertFalse(beginner.isSelected)
        if !experienced.isHittable {
            app.swipeDown()
        }

        experienced.tap()
        XCTAssertTrue(app.staticTexts["Tutorial de la prueba tecnica"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(question.waitForExistence(timeout: 5))
        XCTAssertFalse(experienced.isSelected)

        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(start.waitForExistence(timeout: 5))
    }

    @MainActor
    func testTutorialTourUnlocksContinueAndOpensQuiz() {
        let app = launchSpanishOnboarding()
        let start = app.buttons["Empezar"]
        XCTAssertTrue(start.waitForExistence(timeout: 8))
        start.tap()
        let experienced = app.buttons.containing(NSPredicate(format: "label CONTAINS %@", "Ya sé programar")).firstMatch
        XCTAssertTrue(experienced.waitForExistence(timeout: 5))
        if !experienced.isHittable { app.swipeUp() }
        experienced.tap()

        let next = app.buttons["Continuar"]
        XCTAssertTrue(next.waitForExistence(timeout: 5))
        XCTAssertFalse(next.isEnabled)

        let tipButton = app.buttons["spotlight_continue"]
        let titles = ["La pregunta", "La descripción", "El código", "La instrucción", "Las opciones", "Continuar"]
        for (index, title) in titles.enumerated() {
            XCTAssertTrue(app.staticTexts[title].waitForExistence(timeout: index == 0 ? 10 : 5))
            XCTAssertTrue(tipButton.isHittable)
            let screenshot = XCTAttachment(screenshot: app.screenshot())
            screenshot.name = "Tutorial paso \(index + 1)"
            screenshot.lifetime = .keepAlways
            add(screenshot)
            tipButton.tap()
        }

        XCTAssertTrue(tipButton.waitForNonExistence(timeout: 5))
        XCTAssertTrue(next.isEnabled)
        Thread.sleep(forTimeInterval: 3)
        NSLog("DBTRACE test tap1")
        next.tap()
        Thread.sleep(forTimeInterval: 3)
        NSLog("DBTRACE test tap2")
        if next.exists { next.tap() }
        Thread.sleep(forTimeInterval: 3)
        NSLog("DBTRACE test press")
        if next.exists { next.press(forDuration: 0.2) }
        let leftTutorial = app.staticTexts["Tutorial de la prueba tecnica"].waitForNonExistence(timeout: 10)
        let destination = XCTAttachment(screenshot: app.screenshot())
        destination.name = "Después del tutorial"
        destination.lifetime = .keepAlways
        add(destination)
        XCTAssertTrue(leftTutorial)
    }

    @MainActor
    func testBeginnerResumesAtRegistrationAndValidatesEmptyForm() throws {
        let app = launchSpanishOnboarding()
        let start = app.buttons["Empezar"]
        XCTAssertTrue(start.waitForExistence(timeout: 8))
        start.tap()
        let beginner = app.buttons.containing(NSPredicate(format: "label CONTAINS %@", "Empiezo desde cero")).firstMatch
        XCTAssertTrue(beginner.waitForExistence(timeout: 5))
        if !beginner.isHittable { app.swipeUp() }
        beginner.tap()

        for title in ["Aprende al practicar", "Retoma tu aprendizaje", "Explora con Apple Intelligence"] {
            XCTAssertTrue(app.staticTexts[title].waitForExistence(timeout: 5))
            let next = app.buttons["Continuar"]
            XCTAssertTrue(next.exists)
            if !next.isHittable { app.swipeUp() }
            next.tap()
        }

        let ready = app.staticTexts["Casi todo listo"]
        XCTAssertTrue(ready.waitForExistence(timeout: 5))
        app.terminate()
        app.launch()
        XCTAssertTrue(ready.waitForExistence(timeout: 8))
        app.buttons["Crear cuenta"].tap()
        XCTAssertTrue(app.textFields.firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.secureTextFields.firstMatch.exists)
        app.buttons["Crear cuenta"].tap()
        XCTAssertTrue(app.staticTexts["Revisa tu correo y contraseña."].waitForExistence(timeout: 5))
        try app.performAccessibilityAudit(for: [.sufficientElementDescription, .trait, .hitRegion])
    }

    @MainActor
    private func launchSpanishOnboarding() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX"]
        app.launchEnvironment["DEVBRO_SUPABASE_URL"] = "https://devbro-ui.example"
        app.launchEnvironment["DEVBRO_SUPABASE_PUBLISHABLE_KEY"] = "sb_publishable_ui_fixture"
        app.launchEnvironment["DEVBRO_UI_TEST_RUN"] = UUID().uuidString
        app.launch()
        return app
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
