//
//  HeaderModel.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 10/12/26.
//


import SwiftUI

struct HeaderModel {
    let title: String
    let subtitle: String
}

struct ProfileModel {
    let image: Image
    let name: String
    let subtitle: String
    let info: String
}

struct ButtonModel {
    let title: String
    let icon: String
    let appearance: ButtonAppearance
    let action: () -> Void

    init(
        title: String,
        icon: String,
        appearance: ButtonAppearance = .default,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.appearance = appearance
        self.action = action
    }
}

struct ButtonAppearance {
    var color: Color
    var cornerRadius: CGFloat
    var shadowRadius: CGFloat

    static let `default` = ButtonAppearance(
        color: .blue,
        cornerRadius: 12,
        shadowRadius: 4
    )
}

// MARK: - CardView
import SwiftUI

@available(iOS 26.0, *)
struct CardView: View {

    let backgroundImage: Image?
    let buttonModel: ButtonModel
    let profileModel: ProfileModel
    let headerModel: HeaderModel

    init(
        backgroundImage: Image? = nil,
        buttonModel: ButtonModel,
        profileModel: ProfileModel,
        headerModel: HeaderModel
    ) {
        self.backgroundImage = backgroundImage
        self.buttonModel = buttonModel
        self.profileModel = profileModel
        self.headerModel = headerModel
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            headerView
            profileView
            buttonView
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            backgroundView
        }
        .clipShape(
            RoundedRectangle(
                cornerRadius: 24,
                style: .continuous
            )
        )
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(
                    .white.opacity(0.15),
                    lineWidth: 1
                )
        }
    }

    // MARK: - Background

    @ViewBuilder
    private var backgroundView: some View {
        if let backgroundImage {
            backgroundImage
                .resizable()
                .scaledToFill()
                .overlay {
                    Color.black.opacity(0.45)
                }
        } else {
            LinearGradient(
                colors: [
                    Color.indigo,
                    Color.purple,
                    Color.blue
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    // MARK: - Header

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(headerModel.title)
                .font(.title2.bold())

            Text(headerModel.subtitle)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
        }
        .foregroundStyle(.white)
    }

    // MARK: - Profile

    private var profileView: some View {
        HStack(spacing: 12) {
            profileModel.image
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(profileModel.name)
                    .font(.headline)

                Text(profileModel.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))

                Text(profileModel.info)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .foregroundStyle(.white)
    }

    // MARK: - Button

    private var buttonView: some View {
        Button(action: buttonModel.action) {
            Label(
                buttonModel.title,
                systemImage: buttonModel.icon
            )
            .font(.headline)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 44)
        }
        .buttonStyle(.glassProminent)
        .tint(buttonModel.appearance.color)
    }
}

#Preview {
    VStack {
        CardView(buttonModel: .init(title: "Hola", icon: "house", action: {
            
        }), profileModel: .init(image: Image(systemName: ""), name: "Norman", subtitle: "como estas?", info: "Info"), headerModel: .init(title: "Title", subtitle: "we"))
        .frame(width: 300, height: 300)
    }.frame(maxWidth: .infinity, maxHeight: .infinity)
}
