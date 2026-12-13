//
//  VerificationUITests.swift
//  DevBroUITests
//
//  Created by Norman Sánchez on 13/12/26.
//

import XCTest

final class VerificationUITests: XCTestCase {
    private let run = "77777777-7777-7777-7777-777777777777"

    @MainActor
    func testWalkMainFlow() throws {
        continueAfterFailure = true
        let app = launch()
        XCTAssertTrue(app.tabBars.firstMatch.waitForExistence(timeout: 30))
        shoot("01-home")

        app.tabBars.buttons["Logros"].tap()
        shoot("02-achievements-empty")
        app.tabBars.buttons["Quizzes"].tap()
        shoot("03-quizzes")
        app.buttons["quiz_programmingFundamentals"].tap()
        let done = app.buttons["Listo"]
        for round in 0..<6 where !done.waitForExistence(timeout: 2) {
            let answer = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'answer_'")).firstMatch
            XCTAssertTrue(answer.waitForExistence(timeout: 10))
            answer.tap()
            if round == 0 { shoot("04-question") }
            app.buttons["Continuar"].tap()
        }
        shoot("05-result")
        done.tap()
        shoot("06-quizzes-after")
        app.tabBars.buttons["Logros"].tap()
        shoot("07-achievements-unlocked")

        app.tabBars.buttons["Bro"].tap()
        shoot("08-chat-new")
        send("Mi proyecto se llama Halcón y usa actores de Swift. ¿Qué es un actor?", app)
        shoot("09-chat-first")
        send("Dame un ejemplo corto de eso", app)
        shoot("10-chat-followup")
        send("Dame una receta de lasaña", app)
        shoot("10b-chat-last")

        app.terminate()
        let again = launch()
        XCTAssertTrue(again.tabBars.firstMatch.waitForExistence(timeout: 30))
        again.tabBars.buttons["Bro"].tap()
        let resume = again.buttons["Sí, retomar"]
        XCTAssertTrue(resume.waitForExistence(timeout: 10))
        shoot("11-resume-popup")
        resume.tap()
        shoot("12-history")
        again.buttons.matching(NSPredicate(format: "label CONTAINS 'Mi proyecto'")).firstMatch.tap()
        shoot("13-resumed")

        again.tabBars.buttons["Ajustes"].tap()
        shoot("14-settings")
        again.buttons["Borrar la memoria de Bro"].tap()
        shoot("15-forget-popup")
        again.buttons["Cancelar"].tap()
        again.buttons["Cerrar sesión"].tap()
        sleep(3)
        shoot("16-signed-out")
    }

    @MainActor
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(es)", "-AppleLocale", "es_MX"]
        app.launchEnvironment["DEVBRO_SUPABASE_URL"] = "https://devbro-ui.example"
        app.launchEnvironment["DEVBRO_SUPABASE_PUBLISHABLE_KEY"] = "sb_publishable_ui_fixture"
        app.launchEnvironment["DEVBRO_UI_TEST_RUN"] = run
        app.launchEnvironment["DEVBRO_VERIFY_MAIN"] = "1"
        app.launch()
        return app
    }

    @MainActor
    private func send(_ text: String, _ app: XCUIApplication) {
        let field = app.descendants(matching: .any)["chat_field"].firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText(text)
        app.buttons["chat_send"].tap()
        sleep(45)
        let understood = app.buttons["Entendido"]
        if understood.exists {
            shoot("error-\(text.prefix(8))")
            understood.tap()
        }
    }

    @MainActor
    private func shoot(_ name: String) {
        sleep(1)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
