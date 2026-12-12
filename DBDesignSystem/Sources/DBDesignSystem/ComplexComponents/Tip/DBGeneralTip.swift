//
//  DBGeneralTip.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI
import TipKit

public struct DBGeneralTip: Tip {
    
    let titleTip: String
    let descriptionTip: String
    
    public init(titleTip: String, descriptionTip: String) {
        self.titleTip = titleTip
        self.descriptionTip = descriptionTip
    }
    
    public var title: Text {
        Text(titleTip)
    }
    
    public var description: Text {
        Text(descriptionTip)
    }
}
