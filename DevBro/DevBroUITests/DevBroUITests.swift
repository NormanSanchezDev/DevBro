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
        XCTAssertTrue(app.buttons["popup_confirm"].exists)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(question.waitForExistence(timeout: 5))
        XCTAssertFalse(beginner.isSelected)
        if !experienced.isHittable {
            app.swipeDown()
        }

        experienced.tap()
        XCTAssertTrue(app.buttons["popup_confirm"].waitForExistence(timeout: 5))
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
        let gotIt = app.buttons["popup_confirm"]
        XCTAssertTrue(gotIt.waitForExistence(timeout: 5))
        XCTAssertEqual(gotIt.label, "¡Entendido!")
        XCTAssertTrue(app.staticTexts["¡Aprendamos a hacer tu prueba técnica!"].exists)
        XCTAssertFalse(app.buttons["popup_cancel"].exists)
        XCTAssertFalse(tipButton.exists)
        let introductionScreenshot = XCTAttachment(screenshot: app.screenshot())
        introductionScreenshot.name = "Popup de introducción"
        introductionScreenshot.lifetime = .keepAlways
        add(introductionScreenshot)
        gotIt.tap()
        let titles = ["La pregunta", "La descripción", "El código", "La instrucción", "Las opciones", "Continuar"]
        for (index, title) in titles.enumerated() {
            XCTAssertTrue(app.staticTexts[title].waitForExistence(timeout: 5))
            XCTAssertFalse(gotIt.exists)
            XCTAssertTrue(tipButton.isHittable)
            let screenshot = XCTAttachment(screenshot: app.screenshot())
            screenshot.name = "Tutorial paso \(index + 1)"
            screenshot.lifetime = .keepAlways
            add(screenshot)
            tipButton.tap()
        }

        XCTAssertTrue(tipButton.waitForNonExistence(timeout: 5))
        XCTAssertTrue(next.isEnabled)
        let finishedScreenshot = XCTAttachment(screenshot: app.screenshot())
        finishedScreenshot.name = "Tutorial terminado"
        finishedScreenshot.lifetime = .keepAlways
        add(finishedScreenshot)
        next.tap()
        let leftTutorial = app.staticTexts["Fase 1 — Fundamentos"].waitForExistence(timeout: 10)
        let destination = XCTAttachment(screenshot: app.screenshot())
        destination.name = "Después del tutorial"
        destination.lifetime = .keepAlways
        add(destination)
        XCTAssertTrue(leftTutorial)

        let confirm = app.buttons["popup_confirm"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["Fase 1 — Fundamentos"].exists)
        XCTAssertEqual(confirm.label, "Comenzar fase")
        let popupScreenshot = XCTAttachment(screenshot: app.screenshot())
        popupScreenshot.name = "Introducción de la fase 1"
        popupScreenshot.lifetime = .keepAlways
        add(popupScreenshot)
        confirm.tap()
        XCTAssertTrue(confirm.waitForNonExistence(timeout: 5))

        XCTAssertTrue(app.staticTexts["Fase 1 · Pregunta 1 de 8"].waitForExistence(timeout: 8))
        let answer = app.descendants(matching: .any)["answer_a"].firstMatch
        XCTAssertTrue(answer.waitForExistence(timeout: 5))
        let firstScreenshot = XCTAttachment(screenshot: app.screenshot())
        firstScreenshot.name = "Primera pregunta"
        firstScreenshot.lifetime = .keepAlways
        add(firstScreenshot)
        if !answer.isHittable { app.swipeUp() }
        answer.tap()
        XCTAssertTrue(next.isEnabled)
        XCTAssertTrue(answer.isSelected)
        let selectionScreenshot = XCTAttachment(screenshot: app.screenshot())
        selectionScreenshot.name = "Respuesta seleccionada"
        selectionScreenshot.lifetime = .keepAlways
        add(selectionScreenshot)
        next.tap()
        let second = app.staticTexts["Fase 1 · Pregunta 2 de 8"]
        XCTAssertTrue(second.waitForExistence(timeout: 5))
        let quizScreenshot = XCTAttachment(screenshot: app.screenshot())
        quizScreenshot.name = "Segunda pregunta"
        quizScreenshot.lifetime = .keepAlways
        add(quizScreenshot)

        app.terminate()
        app.launch()
        XCTAssertTrue(second.waitForExistence(timeout: 10))
        XCTAssertFalse(confirm.exists)
    }

    @MainActor
    func testCancellingTheQuizReturnsToWelcome() {
        let app = launchSpanishOnboarding()
        let start = app.buttons["Empezar"]
        XCTAssertTrue(start.waitForExistence(timeout: 8))
        start.tap()
        let experienced = app.buttons.containing(NSPredicate(format: "label CONTAINS %@", "Ya sé programar")).firstMatch
        XCTAssertTrue(experienced.waitForExistence(timeout: 5))
        if !experienced.isHittable { app.swipeUp() }
        experienced.tap()

        let gotIt = app.buttons["popup_confirm"]
        XCTAssertTrue(gotIt.waitForExistence(timeout: 5))
        gotIt.tap()
        let tipButton = app.buttons["spotlight_continue"]
        XCTAssertTrue(tipButton.waitForExistence(timeout: 10))
        for _ in 0..<6 {
            XCTAssertTrue(tipButton.waitForExistence(timeout: 5))
            tipButton.tap()
        }
        XCTAssertTrue(tipButton.waitForNonExistence(timeout: 5))
        app.buttons["Continuar"].tap()

        let cancel = app.buttons["popup_cancel"]
        XCTAssertTrue(cancel.waitForExistence(timeout: 8))
        cancel.tap()
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        XCTAssertFalse(app.navigationBars.buttons.firstMatch.exists)
        app.terminate()
        app.launch()
        XCTAssertTrue(start.waitForExistence(timeout: 8))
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

        let gotIt = app.buttons["popup_confirm"]
        XCTAssertTrue(gotIt.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Aprende al practicar"].exists)
        keepScreenshot(of: app, named: "Popup para principiantes")
        gotIt.tap()
        let tipButton = app.buttons["spotlight_continue"]
        let titles = ["La pregunta", "La descripción", "El ejemplo", "Copiar el código", "Practica", "Retoma tu aprendizaje"]
        for (index, title) in titles.enumerated() {
            XCTAssertTrue(app.staticTexts[title].waitForExistence(timeout: 5))
            XCTAssertTrue(tipButton.isHittable)
            keepScreenshot(of: app, named: "Principiante paso \(index + 1)")
            tipButton.tap()
        }
        XCTAssertTrue(tipButton.waitForNonExistence(timeout: 5))
        keepScreenshot(of: app, named: "Principiante terminado")
        app.buttons["Continuar"].tap()

        let ready = app.staticTexts["Casi todo listo"]
        XCTAssertTrue(ready.waitForExistence(timeout: 5))
        app.terminate()
        app.launch()
        XCTAssertTrue(ready.waitForExistence(timeout: 8))
        app.buttons["Crear cuenta"].tap()
        let email = app.textFields.firstMatch
        XCTAssertTrue(email.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Crear cuenta"].isEnabled)
        keepScreenshot(of: app, named: "Registro vacío")
        email.tap()
        email.typeText("dev")
        let password = app.secureTextFields.firstMatch
        password.tap()
        XCTAssertTrue(app.staticTexts["Al correo le falta la @."].waitForExistence(timeout: 5))
        let suggestion = app.buttons["xmark"]
        if suggestion.waitForExistence(timeout: 3) {
            suggestion.tap()
            password.tap()
        }
        password.typeText("Passw0rd")
        XCTAssertTrue(app.descendants(matching: .any)["1 carácter especial"].waitForExistence(timeout: 5))
        keepScreenshot(of: app, named: "Registro requisitos")
        password.typeText("!")
        let confirmation = app.secureTextFields["Repite tu contraseña"]
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Continuar con Google"].exists)
        app.buttons["input_reveal"].firstMatch.tap()
        keepScreenshot(of: app, named: "Registro contraseña visible")
        XCTAssertTrue(app.staticTexts["Crea una cuenta para conservar tu progreso de aprendizaje."].isHittable)
        XCTAssertFalse(app.buttons["Crear cuenta"].exists)
        app.typeText("\n")
        XCTAssertTrue(confirmation.isHittable)
        XCTAssertTrue(app.buttons["Continuar con Google"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Continuar con Google"].isEnabled)
        XCTAssertFalse(app.buttons["Crear cuenta"].isEnabled)
        keepScreenshot(of: app, named: "Registro sin teclado")
        try app.performAccessibilityAudit(for: [.sufficientElementDescription, .trait, .hitRegion])
    }

    @MainActor
    func testExpiredLinkShowsADialogOnEveryAccessScreen() throws {
        let app = launchSpanishOnboarding()
        XCTAssertTrue(app.buttons["Empezar"].waitForExistence(timeout: 8))
        let link = try XCTUnwrap(URL(string:
            "dev.normansanchez.devbro://auth/confirm#error=access_denied&error_code=otp_expired"))
        app.open(link)
        expectExpiredLinkDialog(in: app, screenshot: "Enlace vencido en arranque en frío")

        app.buttons["Ya tengo cuenta"].tap()
        XCTAssertTrue(app.textFields.firstMatch.waitForExistence(timeout: 5))
        deliver(link, to: app)
        expectExpiredLinkDialog(in: app, screenshot: "Enlace vencido al iniciar sesión")
        XCTAssertTrue(app.textFields.firstMatch.exists)
        app.navigationBars.buttons.firstMatch.tap()

        reachSignUpAsBeginner(in: app)
        deliver(link, to: app)
        expectExpiredLinkDialog(in: app, screenshot: "Enlace vencido al crear la cuenta")
        XCTAssertTrue(app.textFields.firstMatch.exists)
    }

    /// Hands a link to the running app the way the system does, accepting its confirmation prompt.
    @MainActor
    private func deliver(_ link: URL, to app: XCUIApplication) {
        XCUIDevice.shared.system.open(link)
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let accept = springboard.buttons.matching(NSPredicate(format: "label IN %@", ["Open", "Abrir"])).firstMatch
        if accept.waitForExistence(timeout: 3) { accept.tap() }
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
    }

    /// Checks that only a dialog reports the rejected link, and that nothing stays on screen after it.
    @MainActor
    private func expectExpiredLinkDialog(in app: XCUIApplication, screenshot name: String) {
        let confirm = app.buttons["popup_confirm"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["Sobre tu enlace"].exists)
        let message = app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH %@", "Este enlace venció"))
        XCTAssertEqual(message.count, 1)
        keepScreenshot(of: app, named: name)
        confirm.tap()
        XCTAssertTrue(confirm.waitForNonExistence(timeout: 5))
        XCTAssertFalse(message.firstMatch.exists)
    }

    @MainActor
    private func reachSignUpAsBeginner(in app: XCUIApplication) {
        let start = app.buttons["Empezar"]
        XCTAssertTrue(start.waitForExistence(timeout: 8))
        start.tap()
        let beginner = app.buttons.containing(NSPredicate(format: "label CONTAINS %@", "Empiezo desde cero")).firstMatch
        XCTAssertTrue(beginner.waitForExistence(timeout: 5))
        if !beginner.isHittable { app.swipeUp() }
        beginner.tap()
        let gotIt = app.buttons["popup_confirm"]
        XCTAssertTrue(gotIt.waitForExistence(timeout: 5))
        gotIt.tap()
        let tipButton = app.buttons["spotlight_continue"]
        XCTAssertTrue(tipButton.waitForExistence(timeout: 5))
        while tipButton.waitForExistence(timeout: 2) {
            tipButton.tap()
        }
        app.buttons["Continuar"].tap()
        let create = app.buttons["Crear cuenta"]
        XCTAssertTrue(create.waitForExistence(timeout: 5))
        create.tap()
        XCTAssertTrue(app.textFields.firstMatch.waitForExistence(timeout: 5))
    }

    @MainActor
    private func keepScreenshot(of app: XCUIApplication, named name: String) {
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = name
        screenshot.lifetime = .keepAlways
        add(screenshot)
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
