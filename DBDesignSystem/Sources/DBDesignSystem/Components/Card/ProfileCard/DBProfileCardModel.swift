//
//  DBProfileCardModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Provides profile text, background and avatar images, and footer action content.
///
/// ## Example
///
/// ```swift
/// let model = DBProfileCardModel(
///     title: "profile_name",
///     status: "profile_connecting",
///     image: .init(url: coverURL),
///     avatar: .init(systemImage: "person.fill"),
///     username: "@devbro",
///     timestamp: "23m",
///     actionTitle: "profile_add",
///     imageMode: .fill,
///     bundle: .module
/// )
/// ```
public struct DBProfileCardModel {

    /// The localization key of the heading.
    public let title: LocalizedStringKey
    /// The localization key of the line beside the progress indicator.
    public let status: LocalizedStringKey

    /// The image that fills the card.
    public let image: DBImageModel
    /// The small circular image in the footer.
    public let avatar: DBImageModel

    /// The user name, shown as written.
    public let username: String
    /// The time description, shown as written.
    public let timestamp: String

    /// The localization key of the footer button.
    public let actionTitle: LocalizedStringKey
    /// The SF Symbol of the footer button.
    public let actionIcon: String
    /// How ``image`` occupies the card.
    public let imageMode: DBImageContentMode
    /// The bundle that owns the keys. `nil` uses the design system bundle.
    public let bundle: Bundle?

    /// Creates the profile content.
    ///
    /// - Parameters:
    ///   - title: The localization key of the heading.
    ///   - status: The localization key of the status line.
    ///   - image: The background image.
    ///   - avatar: The footer avatar.
    ///   - username: The user name, already formatted.
    ///   - timestamp: The time description, already formatted.
    ///   - actionTitle: The localization key of the footer button.
    ///   - actionIcon: The SF Symbol of the footer button.
    ///   - imageMode: How the background image occupies the card.
    ///   - bundle: The bundle that owns the keys.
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
