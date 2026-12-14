//
//  HomeUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem

struct HomeUI {
    let header = DBHeaderModel(title: "home.header.title", subtitle: "home.header.subtitle", bundle: .module)
    let cards = HomeCard.allCases
}
