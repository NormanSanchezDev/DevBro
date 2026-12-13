//
//  DBTripleButtonModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

public typealias DBTripleAction = (
    primary: DBButtonModel,
    secondary: DBButtonModel?,
    tertiary: DBButtonModel?
)

public struct DBTripleButtonModel {
    let actions: DBTripleAction
    
    public init(actions: DBTripleAction) {
        self.actions = actions
    }
}
