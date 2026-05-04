//
//  OnboardingView.swift
//  Local Loop
//
//  Created by Spencer Jones on 4/26/26.
//

import SwiftUI

struct OnboardingView: View {
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage(SettingsKeys.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @State private var currentPage = 0

    private let lastPageIndex = 1

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                OnboardingSlide(
                    title: "Built for Local News.",
                    bodyText: """
                        Local Loop brings together local Omaha news
                        sources - print, TV, and digital - into one,
                        quietly designed reading experience.
                        """
                )
                .tag(0)

                OnboardingSlide(
                    title: """
                    No algorithms.
                    No comments.
                    No ads.
                    """,
                    bodyText: """
                        No engineered feeds, no sponsored clutter, 
                        and no outrage loops. Stories simply appear in
                        real time as they are published by each source,
                        without comments from bots or trolls.
                        """
                )
                .tag(1)
            }
            .tabViewStyle(.page)

            Button(action: handlePrimaryAction) {
                Text(currentPage == lastPageIndex ? "Get Started" : "Next")
                    .localLoopTextStyle(.headline, color: .white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 54)
                    .contentShape(Rectangle())
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(LLColor.accentPrimary)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(.white.opacity(0.14), lineWidth: 1)
                    )
            }
            .padding(.horizontal, 16)
            .padding(.top, 32)
            .padding(.bottom, 16)
            .buttonStyle(.plain)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .background(LLColor.surfaceBase.ignoresSafeArea())
    }

    private func handlePrimaryAction() {
        if currentPage < lastPageIndex {
            withAnimation(.easeInOut(duration: 0.2)) {
                currentPage += 1
            }
            return
        }

        withAnimation(.easeInOut(duration: 0.35)) {
            hasCompletedOnboarding = true
        }
    }

    struct OnboardingSlide: View {
        let title: String
        let bodyText: String?
        let image: Image?

        init(title: String, bodyText: String? = nil, image: Image? = nil) {
            self.title = title
            self.bodyText = bodyText
            self.image = image
        }

        var body: some View {
            VStack(spacing: 40) {
                Text(title)
                    .localLoopTextStyle(.extraLargeTitle2, color: .textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)

                if let image {
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 280)
                } else {
                    Rectangle()
                        .frame(width: 64, height: 1)
                        .foregroundStyle(LLColor.borderStrong)
                }
               
                if let bodyText {
                    Text(bodyText)
                        .multilineTextAlignment(.center)
                        .lineSpacing(8)
                        .localLoopTextStyle(.body, color: .textSecondary)
                        .padding(.horizontal, 20)
                }

            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.top, 16)
            .padding(.bottom, 8)
        }
    }
}

#Preview {
    OnboardingView()
}
