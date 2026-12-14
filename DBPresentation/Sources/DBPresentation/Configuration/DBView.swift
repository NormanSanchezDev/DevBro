//
//  DBView.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import SwiftUI

@MainActor
protocol DBView: View {
    associatedtype ViewModel
    var viewModel: ViewModel { get }
}
