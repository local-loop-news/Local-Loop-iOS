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
    let action: () -> Void

    init(
        title: String = "No ads, no algorithms. Just the news.",
        message: String = "This app is built and maintained locally in Omaha. Your support helps keep this an ad-free experience for everyone.",
        buttonTitle: String = "Donate",
        buttonSystemImage: String = "heart.fill",
        action: @escaping () -> Void = {}
    ) {
        self.title = title
        self.message = message
        self.buttonTitle = buttonTitle
        self.buttonSystemImage = buttonSystemImage
        self.action = action
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .localLoopTextStyle(.articleHeadline, color: LLColor.fixedLight())
                .fixedSize(horizontal: false, vertical: true)

            Text(message)
                .localLoopTextStyle(.callout, color: fixedBodyColor)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            Button(action: action) {
                Label(buttonTitle, systemImage: buttonSystemImage)
                    .localLoopTextStyle(.headline, color: .white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 54)
                    .contentShape(Rectangle())
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(LLColor.primaryAccent)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(.white.opacity(0.14), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(buttonTitle)
            .accessibilityHint("Opens donation options")
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(LLColor.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(LLColor.divider, lineWidth: 1)
                )
        )
    }

    private var fixedHeadlineColor: Color {
        Color(red: 26.0 / 255.0, green: 26.0 / 255.0, blue: 26.0 / 255.0)
    }
    
    private var fixedBodyColor: Color {
        Color(red: 68.0 / 255.0, green: 68.0 / 255.0, blue: 68.0 / 255.0)
    }
}

#Preview {
    VStack(spacing: 16) {

        CallToActionCard(buttonTitle: "Support Local Loop")
    }
    .padding(20)
    .background(LLColor.background)
}
