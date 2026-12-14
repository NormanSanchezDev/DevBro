//
//  SchoolUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem

struct SchoolUI {
    let header = DBHeaderModel(title: "school.title", subtitle: "school.subtitle", bundle: .module)
    let cards = SchoolCard.allCases
}
