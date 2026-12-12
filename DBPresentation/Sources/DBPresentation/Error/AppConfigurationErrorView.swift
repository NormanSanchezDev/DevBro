//
//  AppConfigurationErrorView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI
import DBDesignSystem
import DBShared

public struct AppConfigurationErrorView: View {
    private let retry: () -> Void

    public init(retry: @escaping () -> Void) { self.retry = retry }

    public var body: some View {
        FlowPage(
            header: .init(title: "flow_startup_title", subtitle: "flow_configuration_failed", bundle: .module)
        )  {
            DBButton(model: .init(title: "flow_retry", bundle: .module), onAction: retry)
        }
    }
}
