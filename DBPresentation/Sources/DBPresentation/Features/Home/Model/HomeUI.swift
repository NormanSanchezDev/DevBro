//
//  HomeUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem

struct HomeUI {
    let header = DBHeaderModel(title: "home.header.title", subtitle: "home.header.subtitle", bundle: .module)
    let chatButton = DBButtonModel(title: "home_open_bro", systemImage: "apple.intelligence", bundle: .module)
    let quizzesButton = DBButtonModel(title: "home_open_quizzes", type: .secondary, bundle: .module)
}
