//
//  HowItWorksView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI
import DBDesignSystem

struct HowItWorksView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State var viewModel: OnboardingPageViewModel

    var body: some View {
        OnboardingPage(viewModel: viewModel) {
            let index = viewModel.introductionIndex
            ProgressView(value: Double(index + 1), total: 3) {
                Text("intro_progress_count \(index + 1)", bundle: .module)
            }
            Group {
                switch index {
                case 0:
                    CodeVisualizer(code: "let completed = 2\nlet goal = 3\nlet remaining = goal - completed")
                        .frame(minHeight: DBSize.size105)
                case 1:
                    DBText(model: .init("intro_progress_example", isMultiline: true, bundle: .module))
                default:
                    DBText(model: .init("intro_explore_example", isMultiline: true, bundle: .module))
                }
            }
            .id(index)
            .transition(.opacity)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.22), value: index)
        } secondaryActions: {
            if viewModel.introductionIndex > 0 {
                DBButton(model: .init(title: "flow_previous", type: .tertiary, bundle: .module),
                         onAction: viewModel.previousIntroduction)
            }
        }
    }
}
