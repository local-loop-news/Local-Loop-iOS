//
//  DonateCallToActionCard.swift
//  Local Loop
//
//  Created by Spencer Jones on 4/21/26.
//

import SwiftUI

struct CallToActionCard: View {
    let title: String
    let message: String
    let buttonTitle: String
    let buttonSystemImage: String
    let buttonAccessibilityHint: String
    let action: () -> Void

    init(
        title: String = "No ads, no algorithms. Just the news.",
        message: String = """
        Local Loop will always be free to use, but your support ensures that those who maintain it can continue to prioritize it.
        """,
        buttonTitle: String = "Donate",
        buttonSystemImage: String = "heart.fill",
        buttonAccessibilityHint: String = "Opens donation options",
        action: @escaping () -> Void = {}
    ) {
        self.title = title
        self.message = message
        self.buttonTitle = buttonTitle
        self.buttonSystemImage = buttonSystemImage
        self.buttonAccessibilityHint = buttonAccessibilityHint
        self.action = action
    }

    var body: some View {
        VStack(spacing: 16) {
            Text(title)
                .localLoopTextStyle(.articleHeadline, color: LLColor.textPrimary)

            Text(message)
                .localLoopTextStyle(.body, color: LLColor.textSecondary)
                .multilineTextAlignment(.center)

            Button(action: action) {
                Label(buttonTitle, systemImage: buttonSystemImage)
                    .localLoopTextStyle(.headline, color: .white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 54)
                    .contentShape(Rectangle())
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(LLColor.accentPrimary)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(.white.opacity(0.14), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(buttonTitle)
            .accessibilityHint(buttonAccessibilityHint)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(LLColor.surfaceElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(LLColor.borderSubtle, lineWidth: 1)
                )
        )
        .hotReloadable()
    }
}

#Preview {
    VStack(spacing: 16) {

        CallToActionCard(buttonTitle: "Support Local Loop")
    }
    .padding(20)
    .background(LLColor.surfaceBase)
}
