//
//  LessonUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import SwiftUI

struct LessonUI {
    let preparingKey: LocalizedStringKey = "school.lesson.preparing"
    let offlineKey: LocalizedStringKey = "school.lesson.offline"
    let analogyKey: LocalizedStringKey = "school.lesson.analogy"
    let exampleKey: LocalizedStringKey = "school.lesson.example"
    let pictureKey: LocalizedStringKey = "school.lesson.picture"
    let practice = DBButtonModel(title: "school.lesson.practice", bundle: .module)
}
