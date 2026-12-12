//
//  ErrorViewModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 11/12/26.
//

import Foundation

struct ErrorViewModel {
    let message: FlowMessage
    let retry: @MainActor () -> Void
}
