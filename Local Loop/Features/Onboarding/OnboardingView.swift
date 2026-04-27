//
//  OnboardingView.swift
//  Local Loop
//
//  Created by Spencer Jones on 4/26/26.
//

import SwiftUI

struct OnboardingView: View {
    
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        TabView {
            Tab {
                OnboardingSlide(
                    title: "Local Loop",
                    bodyText: """
                    Local Loop brings together local Omaha news 
                    sources — TV, print, and digital — into one,
                    quietly designed reading experience.
                    """,
                    image: nil
                )
            }
            Tab {
                OnboardingSlide(
                    title: "Local, Trusted Sources.",
                    //bodyText: "No ads. No comments."
                    image: Image(
                        colorScheme == .dark ? .screenSourcesDark : .screenSourcesLight
                    )
                )
            }
            Tab {
                OnboardingSlide(
                    title: "Weather When It Matters",
                    image: Image(
                        colorScheme == .dark ? .screenFeedWeatherDark: .screenFeedWeatherLight)
                )
            }
        }
        .tabViewStyle(.page)
        
        Button(action: {
            
        }) {
            Label("Get Started", systemImage: "")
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
        .buttonStyle(.plain)
    }
    
    struct OnboardingSlide: View {
        var title: String
        var subtitle: String?
        var bodyText: String?
        var image: Image?
        
        init(
            title: String,
            subtitle: String? = nil,
            bodyText: String? = nil,
            image: Image? = nil
        ) {
            self.title = title
            self.subtitle = subtitle
            self.bodyText = bodyText
            self.image = image
        }
        
        var body: some View {
            VStack(spacing: 40) {
                Text(title)
                    .localLoopTextStyle(.extraLargeTitle2, color: .textPrimary)
                
                if let image {
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 256)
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
                }
                
            }
        }
    }
}

#Preview {
    OnboardingView()
}
