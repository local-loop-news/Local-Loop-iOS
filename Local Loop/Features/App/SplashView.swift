import SwiftUI

struct SplashView: View {
    var body: some View {
        VStack(spacing: 14) {
            Text("Local Loop")
                .localLoopTextStyle(.title, color: LLColor.headlineText)

            Text("Putting you in the loop...")
                .localLoopTextStyle(.body, color: LLColor.subheadlineText)

            ProgressView()
                .tint(LLColor.primaryAccent)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(LLColor.background.ignoresSafeArea())
    }
}

#Preview {
    SplashView()
}
