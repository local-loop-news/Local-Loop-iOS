import SwiftUI

struct SplashView: View {
    var body: some View {
        VStack(spacing: 14) {
            Text("Local Loop")
                .localLoopTextStyle(.title, color: LLColor.textPrimary)

            Text("Putting you in the loop...")
                .localLoopTextStyle(.body, color: LLColor.textTertiary)

            ProgressView()
                .tint(LLColor.accentPrimary)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(LLColor.surfaceBase.ignoresSafeArea())
        .hotReloadable()
    }
}

#Preview {
    SplashView()
}
