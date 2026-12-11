//
//  DBImageModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//
//

import SwiftUI

public struct DBImageModel {
    public let imageName: String?
    public let imageResource: ImageResource?
    public let systemImage: String?
    public let url: URL?
    public let placeholder: Image?

    public init(
        imageName: String? = nil,
        imageResource: ImageResource? = nil,
        systemImage: String? = nil,
        url: URL? = nil,
        placeholder: Image? = nil
    ) {
        self.imageName = imageName
        self.imageResource = imageResource
        self.systemImage = systemImage
        self.url = url
        self.placeholder = placeholder
    }
}
