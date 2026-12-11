//
//  DBProfileCardModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Provides profile text, background and avatar images, and footer action content.
public struct DBProfileCardModel {

    public let title: LocalizedStringKey
    public let status: LocalizedStringKey

    public let image: DBImageModel
    public let avatar: DBImageModel

    public let username: String
    public let timestamp: String

    public let actionTitle: LocalizedStringKey
    public let actionIcon: String
    public let imageMode: DBImageContentMode
    public let bundle: Bundle?

    public init(
        title: LocalizedStringKey,
        status: LocalizedStringKey,
        image: DBImageModel,
        avatar: DBImageModel,
        username: String,
        timestamp: String,
        actionTitle: LocalizedStringKey,
        actionIcon: String = "plus",
        imageMode: DBImageContentMode = .fit,
        bundle: Bundle? = nil
    ) {
        self.title = title
        self.status = status
        self.image = image
        self.avatar = avatar
        self.username = username
        self.timestamp = timestamp
        self.actionTitle = actionTitle
        self.actionIcon = actionIcon
        self.imageMode = imageMode
        self.bundle = bundle
    }
}
