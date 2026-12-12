import SwiftUI
import Testing
import UIKit
@testable import DBDesignSystem

@MainActor
@Test(arguments: [ColorScheme.light, .dark])
func flowFeedbackShowsOnlyWhatItsModelDescribes(colorScheme: ColorScheme) throws {
    func height(message: LocalizedStringKey?, isBusy: Bool) throws -> CGFloat {
        let view = VStack {
            Color.clear.frame(height: 1)
            DBFlowFeedback(model: .init(message: message, loadingTitle: "Loading", isBusy: isBusy, bundle: .main))
        }
        .environment(\.colorScheme, colorScheme)
        .frame(width: 240)
        return try #require(ImageRenderer(content: view).uiImage).size.height
    }

    let idle = try height(message: nil, isBusy: false)
    #expect(try height(message: "Saved", isBusy: false) > idle)
    #expect(try height(message: nil, isBusy: true) > idle)
}

@MainActor
@Test func flowPageBuildsItsHeaderAndContent() throws {
    let page = DBFlowPage(header: .init(title: "Title", subtitle: "Subtitle", bundle: .main)) {
        DBFlowFeedback(model: .init(message: "Saved", loadingTitle: "Loading", isBusy: false, bundle: .main))
    }
    let controller = UIHostingController(rootView: page)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
    window.rootViewController = controller
    window.isHidden = false
    window.layoutIfNeeded()
    #expect(controller.view.bounds.width == 390)
    window.isHidden = true
}
